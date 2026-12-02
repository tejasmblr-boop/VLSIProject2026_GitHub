#!/bin/bash
cd /mnt/c/Users/tejas/Downloads/VLSI_Project/layout
export DISPLAY=:0
exec magic -T SCN6M_DEEP.09 $1.mag > /tmp/m1.log 2>&1
