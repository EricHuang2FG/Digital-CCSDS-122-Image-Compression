module dwt_1d #(
    parameter int unsigned BIT_DEPTH = 8,  //bits per pixel
    parameter int unsigned N = 36  //1d dimension of pixels; different from blue book
) (
    input logic clock,
    input logic rstn,   //unused

    output logic in_ready,
    input logic in_valid,
    input logic signed [BIT_DEPTH-1:0] in_pixel,  // pixel value
    input logic unsigned [$clog2(N)-1:0] j,  //index of pixel input; different from blue book

    input logic out_ready,
    output logic out_valid,
    output logic signed [BIT_DEPTH+1:0] out_coef_h,  // same index
    output logic signed [BIT_DEPTH+1:0] out_coef_l  //
);

  // shift reg pixels
  logic [4:-2][BIT_DEPTH-1:0] reg_pixels;
  logic en_shift_pixel = in_valid & out_ready;

  always_ff @(posedge clock) begin : regPixels
    if (en_shift_pixel) begin
      reg_pixels <= {in_pixel, reg_pixels[4:-1]};
    end
  end


  // high pass
  logic signed [BIT_DEPTH+1:0] coef_h;

  high_pass #(
      .BIT_DEPTH(BIT_DEPTH),
      .N        (N)
  ) u_high_pass (
      .j     (j),
      .X_neg2(reg_pixels[-2]),
      .X_0   (reg_pixels[0]),
      .X_1   (reg_pixels[1]),
      .X_2   (reg_pixels[2]),
      .X_4   (reg_pixels[4]),
      .D     (coef_h)
  );


  // shift reg high pass coefs
  logic [1:0][BIT_DEPTH+1:0] reg_coefs_h;
  logic en_shift_coef;

  always_ff @(posedge clock) begin : regCoefsH
    if (en_shift_coef) begin  //TODO assign en_shift: valid, ready, j
      reg_coefs_h <= {coef_h, reg_coefs_h[1]};
    end
  end


  // low pass
  logic signed [BIT_DEPTH+1:0] coef_l;

  low_pass #(  //TODO match lowpass ports
      .BIT_DEPTH(BIT_DEPTH),
      .N        (N)
  ) u_low_pass (
      .j(j),
      .X_0(reg_pixels[-2]),
      .D_neg1(coef_h[0]),
      .D_0(coef_h[1]),
      .C(coef_l)
  );


  //outputs
  always_ff @(posedge clock) begin : regOutputs
    if (en_shift_coef) begin
      out_coef_h <= reg_coefs_h[1];
      out_coef_l <= coef_l;
    end
  end


  // valid/ready stuff (driven by flipflops?) TODO
  assign in_ready  = out_ready;
  assign out_valid = loaded & in_valid | ended;

  logic loaded, ended;
  //ended is triggered when pixel N-1 is registered until all pixels of previous row are cleared
  always_ff @(posedge clock) begin : regValid
    loaded <= (j >= 6);
  end

  //TODO signals to check j to confirm loaded and confirm last pixel

endmodule

// future work: loading both even and odd pixel at once
//              will give more time for combination path
// alternatively have a second pixel register and
// latch the value from shift reg onto it every en_shift_coef
