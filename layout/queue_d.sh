#!/bin/bash
cd /mnt/c/Users/tejas/Downloads/VLSI_Project/layout
bash fmax8.sh "8.4e-10 8.3e-10 8.2e-10 8.1e-10" base8_sch > fmax8d.out 2>&1
bash fmax8.sh "6.8e-10 6.6e-10 6.4e-10 6.2e-10" simd8_lay_m1 >> fmax8d.out 2>&1
bash fmax8.sh "6.8e-10 6.6e-10 6.4e-10 6.2e-10" simd8_sch_m1 >> fmax8d.out 2>&1
echo FIN >> fmax8d.out