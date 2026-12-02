#!/bin/bash
# sequential 8-bit delay + power (run after the fmax scan)  usage: bash seq8.sh 9.0e-10 4.5n 13.5n
cd "$(dirname "$0")"
export OMP_NUM_THREADS=1
tclsh mk8.tcl > /dev/null
rm -f delay8.out power8.out
for f in tb8_delay_*.sp; do ngspice -b $f 2>&1 | grep -E "^RESULT|rror" >> delay8.out; done
for f in tb8_power_*.sp; do sed "s/@TPOW@/$1/; s/@PFROM@/$2/; s/@PTO@/$3/" $f > run_$f; ngspice -b run_$f 2>&1 | grep -E "^RESULT|rror" >> power8.out; done
echo SEQ8_DONE >> power8.out