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
  logic en_shift_pixel;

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
    if (en_shift_coef) begin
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


  // flags

  // in_ready (try wire then reg)
  // out_valid (reg)
  // en_shift_pixel (wire)
  // en_shift_coef (wire)

  logic loaded = 0; //loaded could be completely replaced by loaded_coef
  logic loaded_coef = 0;
  always_ff @(posedge clock) begin : regLoaded
    if (en_shift_pixel && j == 5) begin
      loaded <= 1'b1;
    end
    if (en_shift_coef) begin
      loaded_coef <= 1'b1;
    end
  end

  assign en_shift_pixel = in_ready & in_valid;
  assign en_shift_coef = en_shift_pixel & (j % 2 == 0) & loaded;
  assign in_ready = ~loaded | !out_valid | out_ready & out_valid | ~(j % 2 == 0);

  always_ff @(posedge clock) begin : regValid
    if (out_valid && out_ready) begin
      out_valid <= 1'b0;
    end
    if (en_shift_coef && loaded_coef) begin
      out_valid <= 1'b1;
    end
  end

  // test case: prime/reset, backpressure (no drain)

  //xx01234 xx  loaded in_ready shift_coef
  //x012345 x0  loaded_coef in_ready
  //0123456 x0  shift_coef in_ready
  //1234567 00  out_valid out_ready in_ready
  //2345678 00  shift_coef in_ready

  //1234567 00  out_valid in_ready
  //2345678 00  out_valid
  //2345678 00  out_valid out_ready in_ready shift_coef

  // add drain TODO

endmodule

// future work: loading both even and odd pixel at once
//              will give more time for combination path
// alternatively have a second pixel register and
// latch the value from shift reg onto it every en_shift_coef
