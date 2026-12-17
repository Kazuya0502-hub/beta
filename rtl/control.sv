module control (
  input  logic [5:0] opcode,
  input  logic       z,
  output logic [2:0] pcsel,
  output logic       wasel,
  output logic       asel,
  output logic       bsel,
  output logic       ra2sel,
  output logic [3:0] alufn,
  output logic [1:0] wdsel,
  output logic       werf,
  output logic       mwr,
  output logic       moe
);

always_comb begin
  werf   = opcode[5];
  bsel   = opcode[4];
  alufn  = opcode[3:0];
  pcsel  = 3'd0;
  wasel  = 1'b0;
  asel   = 1'b0;
  ra2sel = 1'b0;
  mwr    = 1'b0;
  moe    = 1'b0;
  wdsel  = 2'd1;

  case (opcode)
    6'h18: begin
      alufn = 4'b0;
      werf  = 1'b1;
      wdsel = 2'b10;
      moe   = 1'b1;
    end
    6'h19: begin
      alufn  = 4'b0;
      ra2sel = 1'b1;
      mwr    = 1'b1;
    end
    6'h1b: begin
      pcsel = 3'd2;
      wdsel = 2'd0;
      werf  = 1'b1;
    end
    6'h1d: begin
      pcsel = z ? 3'd1 : 3'd0;
      wdsel = 2'd0;
      werf  = 1'b1;
    end
    6'h1e: begin
      pcsel = z ? 3'd0 : 3'd1;
      wdsel = 2'd0;
      werf  = 1'b1;
    end
    6'h1f: begin
      asel  = 1'b1;
      alufn = 4'b1111;
      wdsel = 2'd2;
      werf  = 1'b1;
      moe   = 1'b1;
    end
    default: ;
  endcase
end



endmodule
