#!/bin/bash
cd "$(dirname "$0")"
k=$1
ngspice -b tb4_fmax_$k.sp 2>&1 | grep -E "^RESULT|rror" > fmax4_$k.txt
ngspice -b tb4_power_$k.sp 2>&1 | grep -E "^RESULT|rror" > power4_$k.txt
echo done $k