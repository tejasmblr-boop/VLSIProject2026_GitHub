#!/bin/bash
# Worst-case vector found by crit4_search.sh, re-run for schematic and layout: per-output delays, rise/fall, and the titled plot (handout item 9).
cd "$(dirname "$0")"
A0=${A0:-12}; B0=${B0:-11}; C0=${C0:-0}; A1=${A1:-14}; B1=${B1:-11}; C1=${C1:-0}; TRIG=${TRIG:-xdut.x1}
for k in lay sch; do
  F=crit4_worst_$k.sp
  head -n 51 tb4_delay_$k.sp > $F
  cat >> $F <<EOT
.control
alterparam abefore=$A0
alterparam aafter=$A1
alterparam bbefore=$B0
alterparam bafter=$B1
alterparam cbefore=$C0
alterparam cafter=$C1
reset
tran 5p 12n 0 10p
meas tran d_s0 trig v($TRIG) val=0.9 cross=1 td=5.5n targ v(xdut.s0) val=0.9 cross=last td=5.5n
meas tran d_s1 trig v($TRIG) val=0.9 cross=1 td=5.5n targ v(xdut.s1) val=0.9 cross=last td=5.5n
meas tran d_s2 trig v($TRIG) val=0.9 cross=1 td=5.5n targ v(xdut.s2) val=0.9 cross=last td=5.5n
meas tran d_s3 trig v($TRIG) val=0.9 cross=1 td=5.5n targ v(xdut.s3) val=0.9 cross=last td=5.5n
meas tran d_c4 trig v($TRIG) val=0.9 cross=1 td=5.5n targ v(xdut.c4) val=0.9 cross=last td=5.5n
meas tran i_s0 find v(xdut.s0) at=5.4n
meas tran i_s1 find v(xdut.s1) at=5.4n
meas tran i_s2 find v(xdut.s2) at=5.4n
meas tran i_s3 find v(xdut.s3) at=5.4n
meas tran i_c4 find v(xdut.c4) at=5.4n
meas tran f_s0 find v(xdut.s0) at=11n
meas tran f_s1 find v(xdut.s1) at=11n
meas tran f_s2 find v(xdut.s2) at=11n
meas tran f_s3 find v(xdut.s3) at=11n
meas tran f_c4 find v(xdut.c4) at=11n
quit
.endc
.end
EOT
  echo "== $k  A $A0->$A1  B $B0->$B1  C $C0->$C1  trig $TRIG"
  ngspice -b $F 2>&1 | grep -E "^(d|i|f)_(s[0-3]|c4) "
done
# titled plot (layout)
head -n 51 tb4_delay_lay.sp > plot_worst_lay.sp
cat >> plot_worst_lay.sp <<EOT
.control
alterparam abefore=$A0
alterparam aafter=$A1
alterparam bbefore=$B0
alterparam bafter=$B1
alterparam cbefore=$C0
alterparam cafter=$C1
reset
tran 5p 12n 0 10p
set hcopydevtype=postscript
hardcopy plot_worst_lay.ps xlimit 5n 8n v(clk) v($TRIG)+2 v(xdut.s1)+4 v(xdut.s2)+6 v(xdut.s3)+8 title "Tejas Muralidhar-2025112012-Q1-PartI-9-post-layout-own-worst-case-delay (a1 toggles)"
quit
.endc
.end
EOT
ngspice -b plot_worst_lay.sp > /dev/null 2>&1
gs -q -dSAFER -dBATCH -dNOPAUSE -sDEVICE=png16m -r110 -dEPSCrop -sOutputFile=plot_worst_lay.png plot_worst_lay.ps
ls -la plot_worst_lay.png