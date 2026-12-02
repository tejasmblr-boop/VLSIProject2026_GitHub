#!/bin/bash
cd "$(dirname "$0")/synth"
for t in cla4 cla4_reg simd_add8 add8_baseline; do
  echo "===== $t : generic gate-level (Yosys abc)"
  grep -E "cells$|Number of cells|^ +[0-9]+ +\\$_|\\$_" ${t}_gates_stat.txt | head -14
  grep -iE "longest|Length" ${t}_gates_log.txt ${t}_gates_stat.txt | head -3
  echo "----- $t : Xilinx 7-series mapping"
  grep -E "cells$|LUT|FD|CARRY|MUXF" ${t}_xc7_stat.txt | head -10
done