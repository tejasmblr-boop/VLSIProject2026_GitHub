#!/bin/bash
# titled post-layout plots (extracted netlists): 4-bit functional, 8-bit SIMD delays
cd "$(dirname "$0")"
ps2png(){ gs -q -dSAFER -dBATCH -dNOPAUSE -sDEVICE=png16m -r110 -dEPSCrop -sOutputFile=$1.png $1.ps; }
n=$(grep -n '^\.control' tb4_func_lay.sp | head -1 | cut -d: -f1)
head -$((n-1)) tb4_func_lay.sp > plot_func_lay.sp
cat >> plot_func_lay.sp <<'EOT'
.control
alterparam nstart = 0
alterparam T = 1n
reset
tran 5p 20n 0 10p
set hcopydevtype=postscript
hardcopy plot_func_lay.ps xlimit 3n 20n v(clk) v(expv)/4+2 v(actv)/4+2 v(errv)+4 title "Tejas Muralidhar-2025112012-Q1-PartI-6-post-layout-functional-test (expected vs actual sum)"
quit
.endc
.end
EOT
ngspice -b plot_func_lay.sp > /dev/null 2>&1; ps2png plot_func_lay
mk8(){ # $1 deck $2 out $3 mode-title $4 trig low $5 probes
  n=$(grep -n '^\.control' $1 | head -1 | cut -d: -f1)
  head -$((n-1)) $1 > $2.sp
  cat >> $2.sp <<EOT
.control
tran 5p 12n 0 10p
set hcopydevtype=postscript
hardcopy $2.ps v(clk) $5 title "$3"
quit
.endc
.end
EOT
  ngspice -b $2.sp > /dev/null 2>&1; ps2png $2
}
mk8 tb8_delay_simd8_lay_m0.sp plot_simd_m0_lay "Tejas Muralidhar-2025112012-Q3-PartII-3-SIMD_MODE=0 post-layout (A=FF B=00 cin 0->1)" x "v(xdut.c0)+2 v(xdut.sl3)+4 v(xdut.sh3)+6 v(qc)+8"
mk8 m1_lay.sp plot_simd_m1_lay "Tejas Muralidhar-2025112012-Q3-PartII-3-SIMD_MODE=1 post-layout (a0,a4 toggle, B=FF)" x "v(xdut.x0)+2 v(xdut.sl3)+4 v(xdut.x4)+6 v(xdut.sh3)+8"
ls -la plot_*lay.png plot_simd*.png