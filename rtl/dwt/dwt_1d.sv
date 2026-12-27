module dwt_1d #(
    parameter int unsigned BIT_DEPTH = 8,
    parameter int unsigned N = 36,
    parameter int unsigned NUM_TAP_H = 7,
    parameter int unsigned NUM_TAP_L = 9
) (
    input logic clk,
    input logic rstn,

    output logic in_ready,
    input logic in_valid,
    input logic signed [BIT_DEPTH-1:0] in_data,  // pixel value
    input logic unsigned [$clog2(N)-1:0] j,

    input logic out_ready,
    output logic out_valid,
    output logic signed [BIT_DEPTH+1:0] out_data
    // maybe split out_data into high and low and have separate valid signals
);

  // shift reg pixels
  parameter int unsigned DEPTH_REG_P = $clog2(NUM_TAP_H);
  logic [DEPTH_REG_P-1:0][BIT_DEPTH-1:0] reg_pixels;

  always_ff @(posedge clock) begin : regPixels  // no reset; use valid/ready instead
    if (in_valid) begin
      reg_pixels <= {reg_pixels[DEPTH_REG_P-2:0], in_data};
    end
  end

  // high pass

  // shift reg high pass coefs

  // low pass

  // valid/ready stuff (driven by flipflops?) TODO
  assign in_ready  = '1;
  assign out_valid = '1;

endmodule
