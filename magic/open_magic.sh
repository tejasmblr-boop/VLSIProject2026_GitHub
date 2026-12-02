#!/bin/bash
# Open a cell in the Magic GUI (needs WSLg).   Usage: bash open_magic.sh nand2     (inv, nand2 or nor2)
cd "$(dirname "$0")"
magic -T SCN6M_DEEP.09 ${1:-inv}.mag &