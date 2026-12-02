#!/bin/bash
# refine the 4-bit fmax: periods run one after the other (ngspice already uses several threads)
cd "$(dirname "$0")"
rm -f fb_*.txt fb_*.sp
for k in sch lay; do echo "== $k"; for T in 7.0e-10 6.9e-10 6.8e-10 6.7e-10 6.6e-10 6.5e-10 6.4e-10 6.3e-10 6.2e-10 6.0e-10; do
  sed "s/foreach Tv .*/foreach Tv $T/" tb4_fmax_$k.sp > fb_${k}_$T.sp
  ngspice -b fb_${k}_$T.sp 2>&1 | grep -E "^RESULT|rror" | awk -v T=$T '{e+=$NF; c++} END{printf "T=%s chunks=%d error_windows=%g\n", T, c, e}'
done; done