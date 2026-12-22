`timescale 1ns / 1ps
module beta_tb;
  logic clk = 0;
  logic rst = 1;
  logic irq = 0;
  always #5 clk = ~clk;
  beta dut (.*);
  initial begin
    repeat (2) @(posedge clk);
    #1 rst = 0;
    wait (dut.pc == 32'd24);
    #1 irq = 1;
    @(posedge clk);
    #1 irq = 0;
    repeat (20) @(posedge clk);
    #1;
    $display("x1=%0d x8=%0d x30=%0d pc=%0d",
      dut.u_regfile.regs[1], dut.u_regfile.regs[8], dut.u_regfile.regs[30], dut.pc);
    $finish;
  end
endmodule
