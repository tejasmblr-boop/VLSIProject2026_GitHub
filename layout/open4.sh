#!/bin/bash
cd /mnt/c/Users/tejas/Downloads/VLSI_Project/layout
export DISPLAY=:0
magic -T SCN6M_DEEP.09 adder4.mag > /tmp/magic4.log 2>&1 &
sleep 6
tail -3 /tmp/magic4.log
pgrep -a magic
