module dwt_1d #(
    parameter int unsigned BIT_DEPTH = 8,
    parameter int unsigned N = 36,
    parameter int unsigned NUM_TAP_H = 7
) (
    input logic clk,
    input logic rstn,

    output logic in_ready,
    input logic in_valid,
    input logic signed [BIT_DEPTH-1:0] in_data,  // pixel value
    input logic unsigned [$clog2(N)-1:0] j_i,

    input logic out_ready,
    output logic out_valid,
    output logic signed [BIT_DEPTH+1:0] out_data
    // maybe split out_data into high and low and have separate valid signals
);

  // shift reg pixels
  parameter int unsigned DEPTH_REG_P = $clog2(NUM_TAP_H);
  logic [4:-2][BIT_DEPTH-1:0] reg_pixels;

  always_ff @(posedge clock) begin : regPixels  // no reset; use valid/ready instead
    if (in_valid&&out_ready) begin  //TODO need to be ready
      reg_pixels <= {reg_pixels[3:-2], in_data};
    end
  end

  // high pass
  //TODO figure out how reg_pixels is passed to high pass
  //TODO fix highpass
  //TODO determine j input here
  logic signed [$clog2(N):0] j_h = j_i - 2;
  high_pass #(
      .BIT_DEPTH(BIT_DEPTH),
      .N        (N)
  ) u_high_pass (
      .j     (j_h),
      .X_neg2(reg_pixels[-2]),
      .X_0   (reg_pixels[0]),
      .X_1   (reg_pixels[1]),
      .X_2   (reg_pixels[2]),
      .X_4   (reg_pixels[4]),
      .D     (D)
  );


  // shift reg high pass coefs

  // low pass

  // valid/ready stuff (driven by flipflops?) TODO
  assign in_ready  = '1;
  assign out_valid = '1;

endmodule
