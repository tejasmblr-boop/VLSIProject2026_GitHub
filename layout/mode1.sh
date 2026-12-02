#!/bin/bash
# SIMD mode-1 worst case: a0 and a4 toggle 0->1 with B=0xFF, cin=0 (both 4-bit blocks switch together)
cd "$(dirname "$0")"
export OMP_NUM_THREADS=1
rm -f delay8_m1.out
for k in sch lay; do
  f=tb8_delay_simd8_${k}_m1.sp
  grep -v -E '^ +meas|^Bxa|^Bxb|^Bxc|echo "RESULT|^ +tran|^\.control|^quit|^\.endc|^\.end' $f > m1_$k.sp
  cat >> m1_$k.sp <<'EOT'
Bxa xa 0 V = 17*u(time-5n)
Bxb xb 0 V = 255
Bxc xc 0 V = 0
.control
tran 5p 12n 0 10p
meas tran dl0 trig v(xdut.x0) val=0.9 cross=1 td=5.5n targ v(xdut.sl0) val=0.9 cross=last td=5.5n
meas tran dl1 trig v(xdut.x0) val=0.9 cross=1 td=5.5n targ v(xdut.sl1) val=0.9 cross=last td=5.5n
meas tran dl2 trig v(xdut.x0) val=0.9 cross=1 td=5.5n targ v(xdut.sl2) val=0.9 cross=last td=5.5n
meas tran dl3 trig v(xdut.x0) val=0.9 cross=1 td=5.5n targ v(xdut.sl3) val=0.9 cross=last td=5.5n
meas tran dh0 trig v(xdut.x4) val=0.9 cross=1 td=5.5n targ v(xdut.sh0) val=0.9 cross=last td=5.5n
meas tran dh1 trig v(xdut.x4) val=0.9 cross=1 td=5.5n targ v(xdut.sh1) val=0.9 cross=last td=5.5n
meas tran dh2 trig v(xdut.x4) val=0.9 cross=1 td=5.5n targ v(xdut.sh2) val=0.9 cross=last td=5.5n
meas tran dh3 trig v(xdut.x4) val=0.9 cross=1 td=5.5n targ v(xdut.sh3) val=0.9 cross=last td=5.5n
echo "RESULT mode1 $k (a0,a4 toggle, B=FF, cin=0) low s0..s3 then high s4..s7:" $&dl0 $&dl1 $&dl2 $&dl3 $&dh0 $&dh1 $&dh2 $&dh3
quit
.endc
.end
EOT
  sed -i "s/\$k/$k/" m1_$k.sp
  ngspice -b m1_$k.sp 2>&1 | grep -E "^RESULT|rror" >> delay8_m1.out
done
cat delay8_m1.out