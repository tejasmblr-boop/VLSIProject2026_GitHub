#!/bin/bash
cd "$(dirname "$0")"
export OMP_NUM_THREADS=1
sed 's/@TLIST@/1.2e-9/; s/foreach ns 0 300/foreach ns 0/' tb8_func_base8_lay_m0.sp > time1.sp
/usr/bin/time -f "%e s elapsed" ngspice -b time1.sp 2>&1 | grep -E "RESULT|elapsed"