#!/bin/bash
cd "$(dirname "$0")"
for n in a0 cin clk q0 c0 s0 c4 x0 gn0; do echo "$n: $(grep -c -w $n adder4_lay.sub)"; done
grep -c "/" adder4_lay.sub