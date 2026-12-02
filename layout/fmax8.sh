#!/bin/bash
# 8-bit fmax scan, sequential.   usage: bash fmax8.sh "1.2e-9 1.1e-9 ..." [tag-filter]
cd "$(dirname "$0")"
tclsh mk8.tcl > /dev/null
for f in tb8_func_*${2}*.sp; do tag=${f#tb8_func_}; tag=${tag%.sp}
  for T in $1; do
    sed "s/@TLIST@/$T/" $f > f8_${tag}_$T.sp
    ngspice -b f8_${tag}_$T.sp 2>&1 | grep -E "^RESULT|rror" | awk -v tag=$tag -v T=$T '{e+=$NF; c++} END{printf "%s T=%s chunks=%d error_windows=%g\n", tag, T, c, e}'
  done
done