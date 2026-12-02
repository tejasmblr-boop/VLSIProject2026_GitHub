#!/bin/bash
# build, DRC-check and extract all leaf cells
cd "$(dirname "$0")"
magic -dnull -noconsole -T SCN6M_DEEP.09 < mkcells.tcl 2>&1 | grep -E '^BUILT|^DRC|too many|expected|invalid|rror' | grep -v 'There are no'