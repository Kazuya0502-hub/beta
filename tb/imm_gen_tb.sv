`timescale 1ns / 1ps

module imm_gen_tb;

  logic [15:0] lit;
  logic [31:0] c;

  int fail_count = 0;

  imm_gen dut (.*);

  task automatic check(
    input string       name,
    input logic [31:0] exp_c,
    input logic [15:0] in_lit
    );
    lit = in_lit;
    #10;
    if (c === exp_c)
      $display("[PASS] %s", name);
    else begin
      $error("[FAIL] %s | got %h (expected %h)", name, c, exp_c);
      fail_count++;
    end
  endtask

  initial begin
    check("pos 5",  32'h0000_0005, 16'h0005);
    check("neg -1", 32'hffff_ffff, 16'hffff);
    check("min",    32'hffff_8000, 16'h8000);
    check("max",    32'h0000_7fff, 16'h7fff);

    if (fail_count == 0)
      $display("ALL PASSED");
    else
      $display("%0d FAILED", fail_count);
    $finish;
  end
endmodule