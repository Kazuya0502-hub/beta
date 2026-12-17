module alu (
  input  logic [31:0] a, 
  input  logic [31:0] b,
  input  logic [3:0]  alufn,
  output logic [31:0] y
);

always_comb begin
  y=32'b0;
  case (alufn)
    4'b0000: y = a + b;
    4'b0001: y = a - b;
    4'b0100: y = (a == b) ? 32'b1 : 32'b0;
    4'b0101: y = ($signed(a) < $signed(b)) ? 32'b1 : 32'b0;
    4'b0110: y = ($signed(a) <= $signed(b)) ? 32'b1 : 32'b0;
    4'b1000: y = a & b;
    4'b1001: y = a | b;
    4'b1010: y = a ^ b;
    4'b1100: y = a << b[4:0];
    4'b1101: y = a >> b[4:0];
    4'b1110: y = $signed(a) >>> b[4:0];
    4'b1111: y = a;
    default: y = 32'd0;
  endcase
end

endmodule
