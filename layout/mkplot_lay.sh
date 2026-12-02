#!/bin/bash
# post-layout delay waveform plot (extracted netlist) with the handout title
cd "$(dirname "$0")"
n=$(grep -n '^\.control' tb4_delay_lay.sp | head -1 | cut -d: -f1)
head -$((n-1)) tb4_delay_lay.sp | grep -v '^\.end' > plot_delay_lay.sp
cat >> plot_delay_lay.sp <<'EOT'
.control
alterparam abefore=15
alterparam aafter=15
alterparam bbefore=0
alterparam bafter=0
alterparam cbefore=0
alterparam cafter=1
reset
tran 5p 12n 0 10p
set hcopydevtype=postscript
hardcopy plot_delay_lay.ps v(clk) v(xdut.c0)+2 v(xdut.s3)+4 v(q3)+6 title "Tejas Muralidhar-2025112012-Q1-PartI-9-post-layout-worst-case-delay"
quit
.endc
.end
EOT
ngspice -b plot_delay_lay.sp > /dev/null 2>&1
gs -q -dSAFER -dBATCH -dNOPAUSE -sDEVICE=png16m -r110 -dEPSCrop -sOutputFile=plot_delay_lay.png plot_delay_lay.ps
ls -la plot_delay_lay.*