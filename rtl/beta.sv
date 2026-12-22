module beta (
  input logic clk,
  input logic rst,
  input logic irq
);

  logic irq_ok;
  // ---------- 信号の宣言 ----------
  logic [31:0] pc, pc_plus4, pc_next, instr;
  logic [4:0]  rc_wr;

  // 命令フィールド
  logic [5:0]  opcode;
  logic [4:0]  ra, rb, rc;
  logic [15:0] lit;

  // control の出力
  logic [2:0] pcsel;
  logic       wasel, asel, bsel, ra2sel, werf, mwr, moe;
  logic [3:0] alufn;
  logic [1:0] wdsel;

  // データパス
  logic [4:0]  ra2;
  logic [31:0] rd1, rd2, sext_lit, alu_b, alu_y, wd;
  logic [31:0] mem_rd;

  logic        z;
  logic [31:0] branch_target, jmp_target, alu_a;
  // ---------- 命令の分解 ----------
  // TODO 1: instr から opcode, rc, ra, rb, lit を取り出す
  //   ヒント: opcode=[31:26], rc=[25:21], ra=[20:16], rb=[15:11], lit=[15:0]
  assign opcode = instr[31:26];
  assign rc     = instr[25:21];
  assign ra     = instr[20:16];
  assign rb     = instr[15:11];
  assign lit    = instr[15:0];

  // ---------- PC ----------
  assign pc_plus4 = pc + 32'd4;
  // TODO 2: pc.sv と imem.sv をインスタンス化する
  //   次の PC は今は pc_plus4 だけでよい
  pc   u_pc   (.clk(clk), .rst(rst), .pc_next(pc_next), .pc_out(pc));
  imem u_imem (.addr(pc), .instr(instr));

  // ---------- 制御 ----------
  control u_control (
    .opcode(opcode), .z(z), .pcsel(pcsel), .wasel(wasel), .asel(asel),
    .bsel(bsel), .ra2sel(ra2sel), .alufn(alufn), .wdsel(wdsel),
    .werf(werf), .mwr(mwr), .moe(moe), .irq(irq_ok)
  );

  // ---------- RA2SEL ----------
  // TODO 3: ra2sel が 1 なら rc、0 なら rb を ra2 にする（assign と ?:）
  assign ra2 = ra2sel ? rc : rb;

  // ---------- レジスタファイル ----------
  // TODO 4: regfile をインスタンス化する
  //   .we は werf、.ra は ra、.rb は ra2、.rc は rc、.wd は wd
  regfile u_regfile (
    .clk(clk), .we(werf), .ra(ra), .rb(ra2), .rc(rc_wr), .wd(wd),
    .rd1(rd1), .rd2(rd2)
  );

  // ---------- 即値 ----------
  // TODO 5: imm_gen をインスタンス化する（lit → sext_lit）
  imm_gen u_imm_gen (.lit(lit), .c(sext_lit));

  // ---------- BSEL ----------
  // TODO 6: bsel が 1 なら sext_lit、0 なら rd2 を alu_b にする
  assign alu_b = bsel ? sext_lit : rd2;

  // ---------- ALU ----------
  // TODO 7: alu をインスタンス化する（a は rd1、b は alu_b、alufn、y は alu_y）
  alu u_alu (.a(alu_a), .b(alu_b), .alufn(alufn), .y(alu_y));

  // function for load and store
  dmem u_dmem (.clk(clk), .mwr(mwr), .moe(moe), .addr(alu_y), .wd(rd2), .rd(mem_rd));

  // ---------- WDSEL ----------
  // TODO 8: always_comb + case で wd を選ぶ
  //   wdsel=0 → pc_next、wdsel=1 → alu_y、それ以外 → 32'd0（default を忘れずに）
  always_comb begin
    case(wdsel)
      2'd0: wd = pc_plus4;
      2'd1: wd = alu_y;
      2'd2: wd = mem_rd;
      default: wd = 32'd0;
    endcase
  end

  //BQEBNE intructions and JUMP function
  assign z = (rd1 == 32'd0);

  assign branch_target = pc_plus4 + (sext_lit << 2);

  assign jmp_target = {1'b0, rd1[30:2], 2'b00};

  assign alu_a = asel ? branch_target : rd1;

  always_comb begin
    case (pcsel) 
      3'd0: pc_next = pc_plus4;
      3'd1: pc_next = branch_target;
      3'd2: pc_next = jmp_target;
      3'd3: pc_next = 32'h8000_0004;
      3'd4: pc_next = 32'h8000_0008;
      default: pc_next = pc_plus4;
    endcase 
  end

  assign rc_wr = wasel ? 5'd30 : rc;

  assign irq_ok = irq & ~pc[31];

endmodule
