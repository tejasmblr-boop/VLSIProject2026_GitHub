#!/bin/bash
cd "$(dirname "$0")"
tclsh mkpost.tcl
for k in sch lay; do echo "== worst-case delays, $k"; ngspice -b tb4_delay_$k.sp 2>&1 | grep -E "^RESULT|rror"; done