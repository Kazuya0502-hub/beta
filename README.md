# Beta CPU (single-cycle)

A SystemVerilog implementation of the MIT 6.004 Beta CPU. Single-cycle; supports the normal instruction set, illegal-opcode exceptions, and interrupts.

## Layout

| Directory | Contents |
|---|---|
| `rtl/` | `alu` `regfile` `imm_gen` `control` `pc` `imem` `dmem` `beta` (top) |
| `tb/` | `alu_tb` `regfile_tb` `imm_gen_tb` `control_tb` `beta_tb` |
| `sim/` | `program*.hex` test programs. `imem` reads `program.hex` from the directory the simulator runs in |

## Instructions

| Kind | Instructions (opcode) |
|---|---|
| ALU (register) | ADD 20, SUB 21, CMPEQ 24, CMPLT 25, CMPLE 26, AND 28, OR 29, XOR 2A, SHL 2C, SHR 2D, SRA 2E |
| ALU (constant) | Same opcodes plus 0x10 (ADDC 30 ... SRAC 3E) |
| Memory | LD 18, ST 19, LDR 1F |
| Branch | JMP 1B, BEQ 1D, BNE 1E |
| Not implemented (trap as illegal) | MUL 22, DIV 23 and their constant forms |

Any opcode not listed above is treated as an illegal opcode (IllOp).

## Data path

```mermaid
flowchart LR
  PC["pc"] --> IMEM["imem"]
  IMEM -->|opcode| CTRL["control"]
  IMEM -->|"Rb / Rc"| RA2SEL{"RA2SEL"}
  RA2SEL --> RF["regfile"]
  IMEM -->|lit| IMM["imm_gen"]
  RF -->|rd1| ASEL{"ASEL"}
  BT["branch_target"] --> ASEL
  RF -->|rd2| BSEL{"BSEL"}
  IMM --> BSEL
  ASEL --> ALU["alu"]
  BSEL --> ALU
  ALU -->|addr| DMEM["dmem"]
  RF -->|"rd2 (ST)"| DMEM
  DMEM -->|mem_rd| WDSEL{"WDSEL"}
  ALU -->|alu_y| WDSEL
  PC4["pc_plus4"] --> WDSEL
  WDSEL -->|wd| RF
```

## Next-PC selection

```mermaid
flowchart LR
  PC4["pc_plus4 (0)"] --> PCSEL{"PCSEL"}
  BT["branch_target (1)"] --> PCSEL
  JT["jmp_target (2)"] --> PCSEL
  IL["IllOp 0x8000_0004 (3)"] --> PCSEL
  XA["Xadr 0x8000_0008 (4)"] --> PCSEL
  CTRL["control (opcode, z, irq_ok)"] -.->|pcsel| PCSEL
  PCSEL --> PC["pc"]
```

## Control signals

| Instruction | pcsel | wasel | asel | bsel | ra2sel | alufn | wdsel | werf | mwr | moe |
|---|---|---|---|---|---|---|---|---|---|---|
| OP | 0 | 0 | 0 | 0 | 0 | opcode[3:0] | 1 | 1 | 0 | 0 |
| OPC | 0 | 0 | 0 | 1 | 0 | opcode[3:0] | 1 | 1 | 0 | 0 |
| LD | 0 | 0 | 0 | 1 | 0 | ADD | 2 | 1 | 0 | 1 |
| ST | 0 | 0 | 0 | 1 | 1 | ADD | - | 0 | 1 | 0 |
| LDR | 0 | 0 | 1 | - | 0 | A (1111) | 2 | 1 | 0 | 1 |
| JMP | 2 | 0 | 0 | - | 0 | - | 0 | 1 | 0 | 0 |
| BEQ | z ? 1 : 0 | 0 | 0 | - | 0 | - | 0 | 1 | 0 | 0 |
| BNE | z ? 0 : 1 | 0 | 0 | - | 0 | - | 0 | 1 | 0 | 0 |
| Illegal opcode | 3 | 1 | 0 | - | 0 | - | 0 | 1 | 0 | 0 |
| Interrupt | 4 | 1 | 0 | - | 0 | - | 0 | 1 | 0 | 0 |

- `wdsel`: 0 = PC+4, 1 = ALU result, 2 = memory read data
- `z` is `rd1 == 0`, not an ALU output
- An interrupt (`irq & ~pc[31]`) overrides every instruction. The fetched instruction is discarded (even a ST does not write memory)

## Exceptions and interrupts

- Save `PC+4` into `XP` (R30), then jump to the handler entry
- Entries: illegal opcode = `0x8000_0004`, interrupt = `0x8000_0008`
- PC bit 31 is the supervisor bit. It becomes 1 on an exception and is cleared by JMP. While it is 1, interrupts are ignored (so `XP` is not overwritten)
- Return from an illegal opcode with `JMP(XP)` (resumes at the next instruction)
- Return from an interrupt with `ADDC(XP, -4, XP)` then `JMP(XP)` (re-executes the interrupted instruction)

## Tests

`beta_tb.sv` is edited per test program for now (to be split per instruction later).

| Program | Expected output | Status |
|---|---|---|
| OP / OPC | `x1=5 x2=10 x3=15 x4=10` | verified |
| LD / ST | `x1=100 x2=42 x3=42 x4=43 mem[25]=42` | verified |
| Loop (BNE) | `x1=0 x2=99 pc=16` | verified |
| JMP | `x1=16 x2=8 x3=x x4=7 pc=20` | not yet verified |
| LDR | `x1=55 x2=55 mem[3]=55 pc=12` | verified |
| Illegal opcode | `x1=1 x2=2 x5=77 x30=20 pc=24` | verified |
| Interrupt | `x1=3 x8=1 x30=24 pc=32` | verified |

Run:

```bash
cd sim
iverilog -g2012 -o beta_sim ../rtl/*.sv ../tb/beta_tb.sv && vvp -n beta_sim
```

## Design notes

### Adding a feature
1. Decide the new path on the data path diagram
2. Make a behavior-preserving change first and confirm the old tests still pass (e.g. tie `pc_next = pc_plus4`)
3. Add the new signals to every file that uses them
4. Enable the feature by adding the instruction to `control`
5. Add a test for the new feature

Adding one instruction touches three places:
- the path in the data path
- a new input on the relevant mux
- the values in `control`

### Lessons learned
- HDL describes a circuit, not a sequence of steps. Line order is not execution order
- No `assign` inside `always_comb`. A missing default value infers a latch
- An unconnected input is `z` (a missing `moe` on `dmem` forced reads to 0)
- A mux `case` with a missing branch falls into `default` and yields a plausible-looking 0, which is hard to spot
- `pc_plus4` (adder output) and `pc_next` (result of `pcsel`) are different signals

### Power
- `dmem` reads are gated with `moe`, so the read output does not follow `addr` when no load is happening
- How an `always_comb` is written does not change power. Switching activity (toggle count) does

## Roadmap

- Pipelining
- Measure toggle counts to quantify low-power changes
- Synthesis with Yosys
