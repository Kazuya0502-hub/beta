`timescale 1ns / 1ps
module regress_tb;
  logic clk = 0;
  logic rst = 1;
  logic irq = 0;
  logic fired = 0;
  int cycles = 20;
  int irq_pc = -1;
  always #5 clk = ~clk;
  beta dut (.*);

  always @(negedge clk) begin
    if (irq_pc >= 0 && !fired && dut.pc == irq_pc) begin
      irq   <= 1;
      fired <= 1;
    end else begin
      irq <= 0;
    end
  end

  initial begin
    void'($value$plusargs("cycles=%d", cycles));
    void'($value$plusargs("irq_pc=%d", irq_pc));
    repeat (2) @(posedge clk);
    #1 rst = 0;
    repeat (cycles) @(posedge clk);
    #1;
    $display("RESULT x1=%0d x2=%0d x3=%0d x4=%0d x5=%0d x6=%0d x7=%0d x8=%0d x30=%0d pc=%0d mem3=%0d mem25=%0d ",
      dut.u_regfile.regs[1], dut.u_regfile.regs[2], dut.u_regfile.regs[3], dut.u_regfile.regs[4],
      dut.u_regfile.regs[5], dut.u_regfile.regs[6], dut.u_regfile.regs[7], dut.u_regfile.regs[8],
      dut.u_regfile.regs[30], dut.pc, dut.u_dmem.mem[3], dut.u_dmem.mem[25]);
    $finish;
  end
endmodule
