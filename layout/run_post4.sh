#!/bin/bash
cd "$(dirname "$0")"
tclsh mkpost.tcl
# the schematic subcircuits need the leaf cells; the layout one is self-contained
sed -i 's#^.include adder4_sch.sub#.include cells_lay.sub\n.include adder4_sch.sub#' tb4_func_sch.sp
for k in sch lay; do echo "== functional, $k"; ngspice -b tb4_func_$k.sp 2>&1 | grep -E "RESULT|rror" ; done