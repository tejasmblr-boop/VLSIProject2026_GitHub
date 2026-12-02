#!/bin/bash
# re-run the report plots with colour (hcopypscolor=1); sequential
V=/mnt/c/Users/tejas/Downloads/VLSI_Project
ps2png(){ gs -q -dSAFER -dBATCH -dNOPAUSE -sDEVICE=png16m -r120 -dEPSCrop -sOutputFile=$1.png $1.ps; }
cd $V/layout
for d in plot_func_lay plot_worst_lay plot_delay_lay plot_simd_m0_lay plot_simd_m1_lay; do
  grep -q hcopypscolor $d.sp || sed -i 's/^\(\s*\)hardcopy /\1set hcopypscolor=1\n\1hardcopy /' $d.sp
  echo "== $d"; ngspice -b $d.sp > /dev/null 2>&1; ps2png $d; ls -la $d.png | awk '{print $5}'
done
grep -q hcopypscolor tb_ff_lay.sp || sed -i 's/^\(\s*\)hardcopy /\1set hcopypscolor=1\n\1hardcopy /' tb_ff_lay.sp
echo "== ff_lay"; ngspice -b tb_ff_lay.sp > /dev/null 2>&1; ps2png ff_lay_tcq
cd $V/spice/ff
grep -q hcopypscolor tb_tspc.sp || sed -i 's/^\(\s*\)hardcopy /\1set hcopypscolor=1\n\1hardcopy /' tb_tspc.sp
echo "== tspc"; ngspice -b tb_tspc.sp > /dev/null 2>&1; ps2png tspc_tcq
echo ALLDONE