#!/bin/bash
cd "$(dirname "$0")"
for c in adder4 base8 simd8; do echo -n "$c: "; awk -f bbox.awk ${c}_flat.mag; done
for c in inv_x2 inv_x15 nand2 nand2_g nor2_t nor2_o aoi21 oai21 aoi22 aoi321h tspc; do echo -n "$c: "; awk -f bbox.awk $c.mag; done