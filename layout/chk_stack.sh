#!/bin/bash
cd "$(dirname "$0")"
magic -dnull -noconsole -T SCN6M_DEEP.09 < t_stack.tcl 2>&1 | grep -E "^DRC|spacing|width|overlap|ERRAT [^0]" | uniq
for s in s8 s9; do echo "== $s"; grep -E '^M' $s.spice; done
echo == s10; grep -v '^\*' s10.spice | head