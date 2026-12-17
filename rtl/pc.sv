module pc (
  input  logic        clk,
  input  logic        rst,
  output logic [31:0] pc_out
);

  always_ff @(posedge clk) begin
    pc_out <= (rst==0) ? pc_out + 4 : 32'h0000_0000;
  end

endmodule
