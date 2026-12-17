`timescale 1ns / 1ps
module beta_tb;
  logic clk = 0;
  logic rst = 1;
  always #5 clk = ~clk;
  beta dut (.*);
  initial begin
    repeat (2) @(posedge clk);
    #1 rst = 0;
    repeat (8) @(posedge clk);
    #1;
    $display("x1=%0d x2=%0d mem[3]=%0d pc=%0d", dut.u_regfile.regs[1], dut.u_regfile.regs[2], dut.u_dmem.mem[3], dut.pc);
    $finish;
  end
endmodule
