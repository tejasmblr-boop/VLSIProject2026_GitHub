#!/bin/bash
# Layout -> DRC -> extraction -> post-layout ngspice, schematic vs layout, for inv / nand2 / nor2.   Run in WSL:  cd magic ; bash run_magic.sh
cd "$(dirname "$0")"
rm -f *_ext.spice *_sim.spice *.ext tb_*_sch.sp tb_*_lay.sp *.log
echo "== Magic: draw, DRC, extract =="
magic -dnull -noconsole -T SCN6M_DEEP.09 < cells.tcl 2>&1 | grep -E "^CELL|^Total DRC|Error area|spacing" | tee magic_run.log
echo "== ngspice: schematic vs layout (load 10 fF, 50 ps input edges, VDD=1.8 V) =="
printf "%-7s %-10s %10s %10s\n" cell netlist tpHL_ps tpLH_ps > delays.txt
for c in inv nand2 nor2; do
  sed -E -e 's/ nfet / CMOSN /; s/ pfet / CMOSP /; s/^\.global.*//; s/\bGnd\b/0/g' ${c}_ext.spice > ${c}_ext_sim.spice
  case $c in
    inv)   SCH="X1 A Y Vdd inv params: m=1";        BT="";;
    nand2) SCH="X1 A B Y Vdd nand2 params: m=1";    BT="Vb B 0 1.8";;
    nor2)  SCH="X1 A B Y Vdd nor2 params: m=1";     BT="Vb B 0 0";;
  esac
  for v in sch lay; do
    f=tb_${c}_${v}.sp
    { echo "* $c $v"; echo ".include ../spice/TSMC_180nm.txt"
      if [ $v = sch ]; then echo ".param wn0=0.45u wp0=0.9u lch=0.18u ld=0.5u"; echo ".include ../spice/adder/cells.sub"; echo "$SCH"; else echo ".include ${c}_ext_sim.spice"; fi
      echo "Vdd Vdd 0 1.8"; echo "Va A 0 pulse(0 1.8 0.5n 50p 50p 1n 2n)"; [ -n "$BT" ] && echo "$BT"; echo "Cl Y 0 10f"
      echo ".tran 2p 4n 0 10p"
      echo ".meas tran tphl trig v(A) val=0.9 rise=1 targ v(Y) val=0.9 fall=1"
      echo ".meas tran tplh trig v(A) val=0.9 fall=1 targ v(Y) val=0.9 rise=1"; echo ".end"; } > $f
    out=$(ngspice -b $f 2>&1)
    hl=$(echo "$out" | grep -i "^tphl" | head -1 | sed 's/^[a-z]* *= *\([-0-9.e+]*\).*/\1/'); lh=$(echo "$out" | grep -i "^tplh" | head -1 | sed 's/^[a-z]* *= *\([-0-9.e+]*\).*/\1/')
    awk -v c=$c -v v=$v -v a="$hl" -v b="$lh" 'BEGIN{printf "%-7s %-10s %10.1f %10.1f\n",c,v,a*1e12,b*1e12}' >> delays.txt
  done
done
cat delays.txt
echo '== extracted devices (must match the schematic sizes) and cell size =='
for c in inv nand2 nor2; do
  echo "-- $c: $(grep -c '^M' ${c}_ext.spice) transistors"
  grep '^M' ${c}_ext.spice | awk '{print "   ",$1,$2,$3,$4,$6,$7,$8}'
  awk -f bbox.awk ${c}.mag
done | tee devices.txt