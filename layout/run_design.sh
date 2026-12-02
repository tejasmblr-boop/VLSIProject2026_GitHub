#!/bin/bash
# usage: bash run_design.sh base8|simd8   (leaf cells must be built: bash run_cells.sh)
cd "$(dirname "$0")"
d=$1
rm -f $d.mag $d.ext ${d}_flat.*
tclsh route_design.tcl $d 2>&1 | tail -14
magic -dnull -noconsole -T SCN6M_DEEP.09 < ${d}_draw.tcl 2>&1 | grep -E "^DRCTOTAL|^ERRBOX|spacing|width <|overlap|overhang|rror" | grep -v "ERRBOX 0 0 0 0" | sort | uniq -c | sort -rn | head -12
grep -c '^M' ${d}_ext.spice