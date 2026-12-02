#!/bin/bash
cd "$(dirname "$0")"
tclsh cellcheck.tcl 2>&1 | tail -30