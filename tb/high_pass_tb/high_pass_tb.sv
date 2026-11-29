`timescale 1ns/1ps

module high_pass_tb;
  localparam int BIT_DEPTH = 8;
  localparam int COLS      = 36;

  integer                      j;
  logic signed [  BIT_DEPTH:0] X_neg2;
  logic signed [  BIT_DEPTH:0] X_0;
  logic signed [  BIT_DEPTH:0] X_1;
  logic signed [  BIT_DEPTH:0] X_2;
  logic signed [  BIT_DEPTH:0] X_4;
  logic signed [BIT_DEPTH+1:0] D;

  int errors = 0;

  high_pass #(
      .BIT_DEPTH(BIT_DEPTH),
      .COLS     (COLS)
  ) dut (
      .j     (j),
      .X_neg2(X_neg2),
      .X_0   (X_0),
      .X_1   (X_1),
      .X_2   (X_2),
      .X_4   (X_4),
      .D     (D)
  );

  function automatic logic signed [BIT_DEPTH+1:0] expected_d(
      input int col_j,
      input logic signed [BIT_DEPTH:0] xn2,
      input logic signed [BIT_DEPTH:0] x0,
      input logic signed [BIT_DEPTH:0] x1,
      input logic signed [BIT_DEPTH:0] x2,
      input logic signed [BIT_DEPTH:0] x4
  );
    case (col_j)
      0:        expected_d = x1 - (9 * (x0 + x2) - (x2 + x4) + 8) / 16;
      COLS - 2: expected_d = x1 - (9 * (x0 + x2) - (xn2 + x2) + 8) / 16;
      COLS - 1: expected_d = x1 - (9 * x0 - xn2 + 4) / 8;
      default:  expected_d = x1 - (9 * (x0 + x2) - (xn2 + x4) + 8) / 16;
    endcase
  endfunction

  task automatic check_case(
      input string case_name,
      input int col_j,
      input logic signed [BIT_DEPTH:0] xn2,
      input logic signed [BIT_DEPTH:0] x0,
      input logic signed [BIT_DEPTH:0] x1,
      input logic signed [BIT_DEPTH:0] x2,
      input logic signed [BIT_DEPTH:0] x4
  );
    logic signed [BIT_DEPTH+1:0] exp_val;
    begin
      j      = col_j;
      X_neg2 = xn2;
      X_0    = x0;
      X_1    = x1;
      X_2    = x2;
      X_4    = x4;
      #1;

      exp_val = expected_d(col_j, xn2, x0, x1, x2, x4);
      if (D !== exp_val) begin
        $error("[%s] j=%0d mismatch: got D=%0d (0x%0h), expected %0d (0x%0h)",
               case_name, j, D, D, exp_val, exp_val);
        errors++;
      end else begin
        $display("[PASS] [%s] j=%0d -> D=%0d", case_name, j, D);
      end
    end
  endtask

  initial begin
    // 1. Left boundary (j == 0)
    check_case("j = 0", 0, 9'sd10, 9'sd40, 9'sd50, 9'sd30, 9'sd20);

    // 2. Interior column (default branch)
    check_case("default (interior)", 10, 9'sd15, 9'sd40, 9'sd60, 9'sd35, 9'sd25);

    // 3. Right edge minus 2 (j == COLS - 2)
    check_case("j = COLS - 2", COLS - 2, 9'sd12, 9'sd45, 9'sd55, 9'sd25, 9'sd18);

    // 4. Right boundary (j == COLS - 1)
    check_case("j = COLS - 1", COLS - 1, 9'sd20, 9'sd50, 9'sd65, 9'sd30, 9'sd10);

    if (errors == 0)
      $display("ALL 4 CASES PASSED.");
    else
      $fatal(1, "TEST FAILED with %0d error(s).", errors);

    $finish;
  end
endmodule