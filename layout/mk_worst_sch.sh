cd "$(dirname "$0")"
head -n 51 tb4_delay_sch.sp > plot_worst_sch.sp
cat >> plot_worst_sch.sp <<EOT
.control
alterparam abefore=12
alterparam aafter=14
alterparam bbefore=11
alterparam bafter=11
alterparam cbefore=0
alterparam cafter=0
reset
tran 5p 12n 0 10p
set hcopydevtype=postscript
hardcopy plot_worst_sch.ps xlimit 5n 8n v(clk) v(xdut.x1)+2 v(xdut.s1)+4 v(xdut.s2)+6 v(xdut.s3)+8 title "Tejas Muralidhar-2025112012-Q1-PartI-9-schematic-own-worst-case-delay (a1 toggles)"
quit
.endc
.end
EOT
ngspice -b plot_worst_sch.sp > /dev/null 2>&1
gs -q -dSAFER -dBATCH -dNOPAUSE -sDEVICE=png16m -r110 -dEPSCrop -sOutputFile=plot_worst_sch.png plot_worst_sch.ps
ls -la plot_worst_sch.png