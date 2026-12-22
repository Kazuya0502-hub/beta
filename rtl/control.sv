module control (
  input  logic [5:0] opcode,
  input  logic       z,
  input  logic       irq,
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
    6'h20, 6'h21, 6'h24, 6'h25, 6'h26, 6'h28, 6'h29, 6'h2a, 6'h2c, 6'h2d, 6'h2e,
    6'h30, 6'h31, 6'h34, 6'h35, 6'h36, 6'h38, 6'h39, 6'h3a, 6'h3c, 6'h3d, 6'h3e: ;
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
    default: begin 
      wasel = 1'b1;
      pcsel = 3'd3;
      wdsel = 2'd0;
      werf = 1;
      mwr  = 1'b0;
    end
  endcase
  if (irq) begin
    pcsel = 4;
    wasel = 1;
    wdsel = 0;
    werf  = 1;
    mwr   = 0;
    moe   = 0;
  end
end



endmodule
