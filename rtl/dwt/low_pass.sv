module low_pass #(
    parameter int unsigned BIT_DEPTH = 25,
    parameter int unsigned N = 36
) (
    input logic HighPass_valid,  //is_valid signal to indicate
                                 //there are enough high pass coefiicients
    input logic unsigned [$clog2(N)-1:0] j,
    input logic signed [BIT_DEPTH-1:0] X_0,  // X_2j
    input logic signed [BIT_DEPTH+1:0] D_jneg1,  // D_j-1
    input logic signed [BIT_DEPTH+1:0] D_j,  // D_j
    output logic signed [BIT_DEPTH+1:0] C
);

  always_comb begin : low_pass_filter
    if (HighPass_valid) begin
      case (j)
        0: C = X_0 - ((-D_j + 1) >> 1);
        default: C = X_0 - ((-D_jneg1 + D_j + 2) >> 2);
      endcase
    end

  end

endmodule


