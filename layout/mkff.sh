#!/bin/bash
# D-flip-flop characterisation of the layout-sized TSPC register: schematic and extracted layout
cd "$(dirname "$0")"
src=../spice/ff/tb_tspc.sp
for k in sch lay; do
  if [ $k = sch ]; then inc=".include cells_lay.sub"; dut="Xff d clk q vdd tspc"; else inc=".include cells_ext.sub"; dut="Xff d clk q n1 n2 n3 n4 n5 vdd tspc_x"; fi
  sed -e "s#^.include ../TSMC_180nm.txt#.include TSMC_180nm.txt#; s#^.include ff_tspc.sub#$inc#; s#^Xff d clk q vdd tspc#$dut#; s#tspc_tcq.ps#ff_${k}_tcq.ps#" $src > tb_ff_$k.sp
  echo "== $k"; ngspice -b tb_ff_$k.sp 2>&1 | grep -E "^RESULT|rror|inverting"
done