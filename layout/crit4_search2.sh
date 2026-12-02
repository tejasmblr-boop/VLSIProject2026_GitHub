#!/bin/bash
# Critical-path search on the post-layout 4-bit adder (own vectors, handout item 9).
# Every single-input toggle (input bit k, 0->1 or 1->0) over all backgrounds of the other 8 inputs in which s3 or c4 changes.
cd "$(dirname "$0")"
LAYK=${KLIST:-"0 4 8 1 5 2 6"}
NET=${NET:-lay}
OUT=crit4_part_${KLIST// /_}.out; : > $OUT
for k in $LAYK; do
  F=crit4_k${k}_${NET}_p.sp
  head -n 51 tb4_delay_${NET}.sp > $F
  echo ".control" >> $F
  n=0
  for ((v=0; v<512; v++)); do
    v2=$((v ^ (1<<k)))
    A=$((v&15)); B=$(((v>>4)&15)); C=$(((v>>8)&1))
    A2=$((v2&15)); B2=$(((v2>>4)&15)); C2=$(((v2>>8)&1))
    d=$(( ((A+B+C) ^ (A2+B2+C2)) & 24 ))
    [ $d -eq 0 ] && continue
    if [ $k -lt 4 ]; then trig="xdut.x$k"; elif [ $k -lt 8 ]; then trig="xdut.y$((k-4))"; else trig="xdut.c0"; fi
    {
    echo "echo CASE k=$k A=$A B=$B C=$C to A=$A2 B=$B2 C=$C2"
    echo "alterparam abefore=$A"; echo "alterparam aafter=$A2"
    echo "alterparam bbefore=$B"; echo "alterparam bafter=$B2"
    echo "alterparam cbefore=$C"; echo "alterparam cafter=$C2"
    echo "reset"; echo "tran 5p 12n 0 10p"
    for o in s0 s1 s2 s3 c4; do echo "meas tran d_$o trig v($trig) val=0.9 cross=1 td=5.5n targ v(xdut.$o) val=0.9 cross=last td=5.5n"; done
    } >> $F
    n=$((n+1))
  done
  echo "quit" >> $F; echo ".endc" >> $F; echo ".end" >> $F
  echo "k=$k cases=$n" >> $OUT
  ngspice -b $F 2>&1 | grep -E "^CASE|^d_s|^d_c4" >> $OUT
done
echo DONE >> $OUT