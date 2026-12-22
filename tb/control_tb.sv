`timescale 1ns / 1ps

module control_tb;

  logic [5:0] opcode;
  logic       irq = 1'b0;
  logic [2:0] pcsel;
  logic       wasel, asel, bsel, ra2sel, werf, mwr, moe;
  logic [3:0] alufn;
  logic [1:0] wdsel;
  logic       z = 1'b0;

  int fail_count = 0;

  control dut(.*);

  task automatic check(
    input string      name,
    input logic [5:0] op,
    input logic       exp_werf,
    input logic       exp_bsel,
    input logic [3:0] exp_alufn,
    input logic [1:0] exp_wdsel
    );
    opcode = op;
    #10;
    if (werf === exp_werf && bsel === exp_bsel && alufn === exp_alufn &&
        wdsel === exp_wdsel &&
        pcsel === 3'd0 && wasel === 1'b0 && asel === 1'b0 &&
        ra2sel === 1'b0 && mwr === 1'b0 && moe === 1'b0)
        $display("[PASS] %s", name);
    else begin
      $error("[FAIL] %s | werf=%b bsel=%b alufn=%b wdsel=%b", name, werf, bsel, alufn, wdsel);
      fail_count++;
    end
  endtask

  initial begin
    check("ADD",   6'b100000, 1'b1, 1'b0, 4'b0000, 2'd1);
    check("SUB",   6'b100001, 1'b1, 1'b0, 4'b0001, 2'd1);
    check("CMPLT", 6'b100101, 1'b1, 1'b0, 4'b0101, 2'd1);
    check("ADDC",  6'b110000, 1'b1, 1'b1, 4'b0000, 2'd1);
    check("SRAC",  6'b111110, 1'b1, 1'b1, 4'b1110, 2'd1);
    
    if (fail_count == 0) $display("ALL PASSED");
    else $display("%0d FAILED", fail_count);
    $finish;
  end

endmodule