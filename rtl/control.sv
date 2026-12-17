module control (
  input  logic [5:0] opcode,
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

  assign werf = opcode[5];
  assign bsel = opcode[4];
  assign alufn= opcode[3:0];

  assign pcsel  = 3'd0;
  assign wasel  = 1'b0;
  assign asel   = 1'b0;
  assign ra2sel = 1'b0;
  assign wdsel  = 2'd1;
  assign mwr    = 1'b0;
  assign moe    = 1'b0;

endmodule
