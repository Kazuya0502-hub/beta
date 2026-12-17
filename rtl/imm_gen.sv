module imm_gen (
  input  logic [15:0] lit,
  output logic [31:0] c
);

assign c = {{16{lit[15]}}, lit};

endmodule
