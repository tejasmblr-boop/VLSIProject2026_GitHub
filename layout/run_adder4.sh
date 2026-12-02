#!/bin/bash
cd "$(dirname "$0")"
rm -f adder4.mag adder4.ext adder4_flat.*; tclsh route4.tcl 2>&1 | tail -12
magic -dnull -noconsole -T SCN6M_DEEP.09 < adder4_draw.tcl 2>&1 | grep -v -E "Contact size|scmos|Input style|section drc|OK types|Assuming|width x|microns|lambda:|Root cell|Magic|Starting|Using|Processing|Error area|^$|There are no|No errors|Creating|couldn|No such|ERRBOX" | sort | uniq -c | sort -rn | head -40