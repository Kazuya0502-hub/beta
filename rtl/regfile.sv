module regfile(
  input  logic       clk,
  input  logic       we,
  input  logic [4:0] ra,
  input  logic [4:0] rb,
  input  logic [4:0] rc,
  input  logic [31:0] wd,
  output logic [31:0] rd1,
  output logic [31:0] rd2
);

  logic [31:0] regs [31:0];

  always_ff @( posedge clk ) begin : writing
    if(we == 1 && rc != 5'd31)
      regs[rc] <= wd;
  end

  assign rd1 = (ra==5'd31) ? 32'd0 : regs[ra];

  assign rd2 = (rb==5'd31) ? 32'd0 : regs[rb];

endmodule

