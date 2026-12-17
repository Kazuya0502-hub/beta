`timescale 1ns / 1ps

module regfile_tb;

  logic [31:0] wd, rd1, rd2;
  logic [4:0]  ra, rb, rc;
  logic        clk = 0;
  logic        we;

  int fail_count = 0;

  regfile dut(.*);

  always #5 clk = ~clk;

  task automatic write_reg(input logic [4:0] addr, input logic [31:0] data);
    @(negedge clk);
    we = 1;
    rc = addr;
    wd = data;
    @(negedge clk);
    we = 0;
  endtask

  task automatic check_reg(input logic [4:0] addr, input logic [31:0] exp);
    ra = addr;
    rb = addr;
    #1;
    if (rd1 !== exp || rd2 !== exp) begin
      $error("[FAIL] R%0d rd1=%h rd2=%h exp=%h", addr, rd1, rd2, exp);
      fail_count++;
    end else
      $display("[PASS] R%0d = %h", addr, rd1);
  endtask

  initial begin
    we = 0;
    
    write_reg(5'd1, 32'h1234_5678);
    check_reg(5'd1, 32'h1234_5678);

    write_reg(5'd0, 32'hDEAD_5678);
    check_reg(5'd0, 32'hDEAD_5678);

    write_reg(5'd31, 32'hBBBB_BBBB);
    check_reg(5'd31, 32'd0);

    write_reg(5'd30, 32'hCCCC_CCCC);
    check_reg(5'd30, 32'hCCCC_CCCC);

    @(negedge clk);
    we = 0;
    rc = 5'd1;
    wd = 32'hAAAA_AAAA;
    @(negedge clk);
    check_reg(5'd1, 32'h1234_5678);
    if (fail_count == 0) $display("ALL PASSED");
    else                 $display("%0d FAILED", fail_count);
    $finish;
  end

endmodule