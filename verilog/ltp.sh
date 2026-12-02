#!/bin/bash
cd "$(dirname "$0")/synth"
: > ltp_summary.txt
for t in cla4 simd_add8 add8_baseline; do
  yosys -p "read_verilog ${t}_gates.v; hierarchy -top $t; ltp -noff" 2>&1 | grep -E "Longest topological path" | sed "s/^/$t: /" | tee -a ltp_summary.txt
done