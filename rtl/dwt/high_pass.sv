module high_pass #(
    parameter int unsigned BIT_DEPTH = 25,  // max integer bit depth allowed
    parameter int unsigned N         = 36   // dimension of pixel
) (
    input  logic unsigned [$clog2(N)-1:0] j,       // index of pixel
    input  logic signed   [BIT_DEPTH-1:0] X_neg2,  // X_(2j-2)
    input  logic signed   [BIT_DEPTH-1:0] X_0,     // X_2j
    input  logic signed   [BIT_DEPTH-1:0] X_1,     // X_(2j+1)
    input  logic signed   [BIT_DEPTH-1:0] X_2,     // X_(2j+2)
    input  logic signed   [BIT_DEPTH-1:0] X_4,     // X_(2j+4)
    output logic signed   [BIT_DEPTH+1:0] D        // coefficient might overflow twice
                                                   // with negative inputs
);
  logic j_real;
  always_comb begin : jConversion
    if (j < 5) begin
      j_real = (N - 5 + j) / 2;
    end else begin
      j_real = (j - 5) / 2;
    end
  end

  always_comb begin : high_pass_filter
    case (j_real)  // j-5 calculated based on cycle delay until the C_0 is loaded
      0: D = X_1 - ((9 * (X_0 + X_2) - (X_2 + X_4) + 8) >>> 4);
      default: D = X_1 - ((9 * (X_0 + X_2) - (X_neg2 + X_4) + 8) >>> 4);
      N / 2 - 2: D = X_1 - ((9 * (X_0 + X_2) - (X_neg2 + X_2) + 8) >>> 4);
      N / 2 - 1: D = X_1 - ((9 * X_0 - X_neg2 + 4) >>> 3);
    endcase
  end

endmodule
