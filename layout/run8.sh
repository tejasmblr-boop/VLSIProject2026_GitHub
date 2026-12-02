#!/bin/bash
# usage: bash run8.sh func "1.5e-9"      -> functional/fmax scan of all 8-bit decks with the given periods
#        bash run8.sh delay              -> worst-case carry delays
#        bash run8.sh power <T> <from> <to>
cd "$(dirname "$0")"
export OMP_NUM_THREADS=1
tclsh mk8.tcl > /dev/null
what=$1
case $what in
 func)  for f in tb8_func_*.sp; do sed "s/@TLIST@/$2/" $f > run_$f; ( ngspice -b run_$f 2>&1 | grep -E "^RESULT|rror" > res_${f%.sp}.txt ) & done; wait; cat res_tb8_func_*.txt;;
 delay) for f in tb8_delay_*.sp; do ( ngspice -b $f 2>&1 | grep -E "^RESULT|rror" > res_${f%.sp}.txt ) & done; wait; cat res_tb8_delay_*.txt;;
 power) for f in tb8_power_*.sp; do sed "s/@TPOW@/$2/; s/@PFROM@/$3/; s/@PTO@/$4/" $f > run_$f; ( ngspice -b run_$f 2>&1 | grep -E "^RESULT|rror" > res_${f%.sp}.txt ) & done; wait; cat res_tb8_power_*.txt;;
esac