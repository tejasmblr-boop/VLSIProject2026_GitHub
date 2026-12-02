#!/bin/bash
# RTL simulation of all test benches (run from the verilog/ folder in WSL)
set -e
cd "$(dirname "$0")"; mkdir -p sim
iverilog -g2005 -o sim/cla4.vvp      tb/tb_cla4.v          rtl/cla4.v
iverilog -g2005 -o sim/cla4_reg.vvp  tb/tb_cla4_reg.v      rtl/cla4_reg.v rtl/cla4.v
iverilog -g2005 -o sim/simd8.vvp     tb/tb_simd_add8.v     rtl/simd_add8.v rtl/add8_baseline.v rtl/cla4.v
for t in cla4 cla4_reg simd8; do vvp sim/$t.vvp | tee sim/$t.log | tail -3; done