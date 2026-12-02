#!/bin/bash
cd /mnt/c/Users/tejas/Downloads/VLSI_Project/verilog
export DISPLAY=:0
exec gtkwave sim/$1.vcd > /tmp/gtk.log 2>&1
