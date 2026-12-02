#!/bin/bash
cd /mnt/c/Users/tejas/Downloads/VLSI_Project/layout
while pgrep -f fmax8.sh > /dev/null; do sleep 5; done
bash seq8.sh 9.0e-10 4.5n 13.5n