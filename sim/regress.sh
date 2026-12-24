#!/bin/bash
# Run all Beta test programs and compare against expected register/memory values.
SIM="$(cd "$(dirname "$0")" && pwd)"
cd "$SIM" || exit 1
mkdir -p build
iverilog -g2012 -o build/regress_sim ../rtl/*.sv ../tb/regress_tb.sv 2>&1 | grep -v "sorry"
if [ ! -f build/regress_sim ]; then echo "compile failed"; exit 1; fi

pass=0
fail=0

# usage: run_test NAME CYCLES IRQ_PC "expected tokens" < program-hex
run_test() {
  local name=$1 cycles=$2 irq_pc=$3 expect=$4
  local dir out tok ok
  dir=$(mktemp -d)
  cat > "$dir/program.hex"
  out=$(cd "$dir" && vvp -n "$SIM/build/regress_sim" +cycles=$cycles +irq_pc=$irq_pc | grep '^RESULT')
  ok=1
  for tok in $expect; do
    case " $out " in
      *" $tok "*) ;;
      *) ok=0; echo "  missing: $tok" ;;
    esac
  done
  if [ $ok -eq 1 ]; then
    echo "PASS  $name"
    pass=$((pass+1))
  else
    echo "FAIL  $name"
    echo "  got: $out"
    fail=$((fail+1))
  fi
  rm -rf "$dir"
}

run_test "op_opc"  12 -1 "x1=5 x2=10 x3=15 x4=10 pc=16" <<'HEX'
c03f0005
c05f000a
80611000
84830800
77ffffff
HEX

run_test "ld_st"   12 -1 "x1=100 x2=42 x3=42 x4=43 mem25=42 pc=20" <<'HEX'
c03f0064
c05f002a
64410000
60610000
c0830001
77ffffff
HEX

run_test "loop_bne" 30 -1 "x1=0 x2=99 pc=16" <<'HEX'
c03f0003
c021ffff
7be1fffe
c05f0063
77ffffff
HEX

run_test "jmp"     12 -1 "x1=16 x2=8 x3=x x4=7 pc=20" <<'HEX'
c03f0010
6c410000
c07f006f
c07f00de
c09f0007
77ffffff
HEX

run_test "ldr"     12 -1 "x1=55 x2=55 mem3=55 pc=12" <<'HEX'
c05f0037
645f000c
7c200000
77ffffff
HEX

run_test "illop"   30 -1 "x1=1 x2=2 x5=77 x30=20 pc=24" <<'HEX'
77ff0002
c0bf004d
6ffe0000
c03f0001
00000000
c05f0002
77ffffff
HEX

run_test "irq"     30 24 "x1=3 x8=1 x30=24 pc=32" <<'HEX'
77ff0004
00000000
c11f0001
c3defffc
6ffe0000
c03f0001
c0210001
c0210001
77ffffff
HEX

echo "----"
echo "passed: $pass  failed: $fail"
[ $fail -eq 0 ]
