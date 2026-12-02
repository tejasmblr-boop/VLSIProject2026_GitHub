#!/bin/bash
# usage: bash power4.sh <sch|lay> <T in ns>   -> average power over 28 cycles for three stream positions
cd "$(dirname "$0")"
k=$1; T=$2
from=$(awk -v t=$T 'BEGIN{printf "%.4f", 8*t}'); to=$(awk -v t=$T 'BEGIN{printf "%.4f", 36*t}')
sed "s/alterparam T = 0.72n/alterparam T = ${T}n/; s/from=5.76n to=25.92n/from=${from}n to=${to}n/" tb4_power_$k.sp > p4_${k}_$T.sp
ngspice -b p4_${k}_$T.sp 2>&1 | grep -E "^RESULT" | awk -v k=$k -v T=$T '{p=$NF; s+=p; printf "%s T=%sns start %s power %.3f mW\n",k,T,$5,p*1e3} END{printf "%s T=%sns MEAN %.3f mW\n",k,T,s/NR*1e3}'