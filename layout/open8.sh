#!/bin/bash
cd /mnt/c/Users/tejas/Downloads/VLSI_Project/layout
export DISPLAY=:0
exec magic -T SCN6M_DEEP.09 simd8.mag > /tmp/magic8.log 2>&1
