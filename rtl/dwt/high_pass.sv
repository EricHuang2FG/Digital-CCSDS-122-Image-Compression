module high_pass #(
    parameter integer BIT_DEPTH = 8,
    parameter integer COLS = 36
) (
    input  integer                      j,
    input  logic signed [  BIT_DEPTH:0] X_neg2,  // 9 bits because signed
    input  logic signed [  BIT_DEPTH:0] X_0,
    input  logic signed [  BIT_DEPTH:0] X_1,
    input  logic signed [  BIT_DEPTH:0] X_2,
    input  logic signed [  BIT_DEPTH:0] X_4,
    output logic signed [BIT_DEPTH+1:0] D        // coefficient might overflow
);
  always_comb begin : high_pass_filter
    case (j)  // maybe better to handle edge cases in module wiring
      0: D = X_1 - (9 * (X_0 + X_2) - (X_2 + X_4) + 8) / 16;
      default: D = X_1 - (9 * (X_0 + X_2) - (X_neg2 + X_4) + 8) / 16;
      COLS - 2: D = X_1 - (9 * (X_0 + X_2) - (X_neg2 + X_2) + 8) / 16;
      COLS - 1: D = X_1 - (9 * X_0 - X_neg2 + 4) / 8;
    endcase
  end

endmodule
