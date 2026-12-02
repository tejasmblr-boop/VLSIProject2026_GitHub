#!/bin/bash
# Post-synthesis flow with Yosys (run from the verilog/ folder in WSL)
set -e
cd "$(dirname "$0")"; mkdir -p synth sim
GATES="AND,NAND,OR,NOR,XOR,XNOR,ANDNOT,ORNOT,MUX"
# ---- (1) generic gate-level synthesis (technology independent) ----
for top in cla4 cla4_reg simd_add8 add8_baseline; do
  case $top in cla4) src="rtl/cla4.v";; cla4_reg) src="rtl/cla4_reg.v rtl/cla4.v";; simd_add8) src="rtl/simd_add8.v rtl/cla4.v";; add8_baseline) src="rtl/add8_baseline.v rtl/cla4.v";; esac
  printf "read_verilog $src\nhierarchy -top $top\nsynth -top $top -flatten\nabc -g $GATES\nopt_clean\ntee -o synth/${top}_gates_stat.txt stat\nltp -noff\nwrite_verilog -noattr synth/${top}_gates.v\n" > synth/${top}_gates.ys
  yosys -q -s synth/${top}_gates.ys > synth/${top}_gates_log.txt 2>&1
  # ---- (2) Xilinx 7-series (Spartan-7 class) LUT mapping for FPGA resource estimate ----
  yosys -q -p "read_verilog $src; hierarchy -top $top; synth_xilinx -top $top -family xc7 -flatten; tee -o synth/${top}_xc7_stat.txt stat; write_verilog -noattr synth/${top}_xc7.v" > synth/${top}_xc7_log.txt 2>&1
done
# ---- (3) post-synthesis simulation: same test benches, synthesised gate-level netlists ----
iverilog -g2005 -o sim/ps_cla4.vvp     tb/tb_cla4.v      synth/cla4_gates.v
iverilog -g2005 -o sim/ps_cla4_reg.vvp tb/tb_cla4_reg.v  synth/cla4_reg_gates.v
# simd8 test bench needs two netlists that both contain a flattened 'cla4': they are flattened, so no clash
iverilog -g2005 -o sim/ps_simd8.vvp    tb/tb_simd_add8.v synth/simd_add8_gates.v synth/add8_baseline_gates.v
for t in cla4 cla4_reg simd8; do echo "== post-synthesis $t"; vvp sim/ps_$t.vvp | grep -E "PASS|FAIL" | head -3 | tee sim/ps_$t.log; done