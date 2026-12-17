`timescale 1ns / 1ps

module alu_tb;

  logic [31:0] a, b, y;
  logic [3:0]  alufn;

  int fail_count = 0;

  alu dut (.*);

  task automatic check(
    input string       name,
    input logic [3:0]  fn,
    input logic [31:0] in_a,
    input logic [31:0] in_b,
    input logic [31:0] exp_y
  );
    alufn = fn;
    a     = in_a;
    b     = in_b;
    #10;
    if (y === exp_y) $display("[PASS] %s", name);
    else begin
      $error("[FAIL] %s | got %h exp %h", name, y, exp_y);
      fail_count++;
    end
  endtask

  initial begin
    // 算術
    check("ADD",         4'b0000, 32'd10,        32'd5,         32'd15);
    check("ADD wrap",    4'b0000, 32'hFFFF_FFFF, 32'd1,         32'd0);
    check("SUB",         4'b0001, 32'd20,        32'd5,         32'd15);
    check("SUB neg",     4'b0001, 32'd5,         32'd10,        32'hFFFF_FFFB);

    // 比較
    check("CMPEQ true",  4'b0100, 32'd5,         32'd5,         32'd1);
    check("CMPEQ false", 4'b0100, 32'd5,         32'd6,         32'd0);
    check("CMPLT signed",4'b0101, 32'hFFFF_FFFF, 32'd1,         32'd1);   // -1 < 1
    check("CMPLT equal", 4'b0101, 32'd5,         32'd5,         32'd0);
    check("CMPLT false", 4'b0101, 32'd7,         32'd5,         32'd0);
    check("CMPLE equal", 4'b0110, 32'd5,         32'd5,         32'd1);
    check("CMPLE less",  4'b0110, 32'd3,         32'd5,         32'd1);
    check("CMPLE false", 4'b0110, 32'd7,         32'd5,         32'd0);

    // 論理
    check("AND",         4'b1000, 32'hFF00_FF00, 32'h0F0F_0F0F, 32'h0F00_0F00);
    check("OR",          4'b1001, 32'hFF00_FF00, 32'h0F0F_0F0F, 32'hFF0F_FF0F);
    check("XOR",         4'b1010, 32'hFF00_FF00, 32'h0F0F_0F0F, 32'hF00F_F00F);

    // シフト
    check("SHL",         4'b1100, 32'd1,         32'd4,         32'd16);
    check("SHL mask",    4'b1100, 32'd1,         32'd36,        32'd16);  // 36 -> 下位5ビット = 4
    check("SHR",         4'b1101, 32'h8000_0000, 32'd4,         32'h0800_0000);
    check("SRA",         4'b1110, 32'h8000_0000, 32'd4,         32'hF800_0000);

    // A(そのまま通す)
    check("A",           4'b1111, 32'h1234_5678, 32'd0,         32'h1234_5678);

    // 未定義の番号
    check("undefined",   4'b0010, 32'd5,         32'd5,         32'd0);

    if (fail_count == 0) $display("ALL PASSED");
    else                 $display("%0d FAILED", fail_count);
    $finish;
  end

endmodule