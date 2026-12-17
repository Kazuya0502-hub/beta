module dmem (
  input  logic        clk,
  input  logic        mwr,
  input  logic        moe,
  input  logic [31:0] wd,
  input  logic [31:0] addr,
  output logic [31:0] rd
);

logic [31:0] mem [0:255];

always_ff @(posedge clk) begin
    if(mwr==1'd1)
      mem[addr[9:2]] <= wd;
end

assign rd = (moe == 1'b1) ? mem[addr[9:2]] : rd;

endmodule
