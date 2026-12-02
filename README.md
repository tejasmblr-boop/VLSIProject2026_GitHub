# Registered 4-bit CLA adder and SIMD-reconfigurable 8-bit adder

VLSI Design course project, IIIT Hyderabad, Monsoon 2026.
Author: Tejas Muralidhar (2025112012)

A 4-bit carry look-ahead adder with registered inputs and outputs, and an 8-bit adder built from two such blocks that can be switched into two independent 4-bit adders (SIMD mode). Designed in a 180 nm process (TSMC models, SCN6M_DEEP.09 rules), drawn in Magic, simulated with NGSPICE, described in Verilog and implemented on a Real Digital Boolean Board (XC7S50).

## Folders
| Folder | Contents |
|---|---|
| `verilog/` | RTL (`rtl`), self-checking testbenches (`tb`), Yosys synthesis results (`synth`); `run_rtl.sh` runs all testbenches; `open_wave.sh` opens a waveform in GTKWave |
| `layout/` | Magic layouts (`.mag`), the Tcl cell generator (`gen.tcl`) and router (`chip.tcl`), SPICE netlists (`.sub`, `.sp`), delay, power and plot scripts (`.sh`); `open_cell.sh` opens a cell in Magic |
| `spice/` | Transistor models and schematic-level simulations (cells, flip-flops, adders) |
| `magic/` | Technology file and the first cells (inverter, NAND2, NOR2) |
| `fpga/` | Boolean Board wrappers (LED and Pmod versions), pin constraints, Vivado Tcl scripts, ready-made bitstreams in `bitfiles/` |
| `figures/` | Screenshots used in the report: Magic cells and layouts, GTKWave waveforms, oscilloscope and LED photographs |

## Main results
| | Schematic | Post-layout |
|---|---|---|
| 4-bit adder, minimum clock period | 0.66 ns (1.52 GHz) | 0.69 ns (1.45 GHz) |
| 4-bit adder, worst-case delay (own vector) | 581 ps | 587 ps |
| 4-bit adder, PDP at own f_max | 1.34 pJ | 1.34 pJ |
| SIMD 8-bit vs baseline (mode 0) | delay -2.6 % | delay -2.4 %, power +5.4 %, EDP +0.4 % |

FPGA (oscilloscope, 100 MHz clock): registered outputs follow the carry-in after 20 ns (two clock periods); unregistered outputs after 1.0 ns (4-bit) and 1.8 ns (8-bit).

## Reproducing the results
Tools: Icarus Verilog, GTKWave, Magic 8.3, NGSPICE, Yosys (WSL/Ubuntu); Vivado 2026.1 for the FPGA.

- **Verilog simulation:** `cd verilog` then `bash run_rtl.sh`
- **Waveforms:** `bash verilog/open_wave.sh cla4_reg` (also `cla4`, `simd_add8`)
- **Layout, extraction and post-layout simulation:** run the scripts in `layout/`, for example `run_adder4.sh`, `run_delay4.sh`, `run_power4.sh`, `run_fmax4.sh`
- **View a cell in Magic:** `bash layout/open_cell.sh nand2` (also `inv_x2`, `nor2_t`, `aoi21`, `oai21`, `aoi22`, `aoi321h`, `tspc`)
- **Coloured plots:** `bash layout/colour_plots.sh`
- **FPGA build:** `vivado -mode batch -source fpga/run_vivado.tcl -tclargs top_cla4 10.0`; the Pmod versions use `fpga/pmod/build_pmod.tcl`. Ready-made `.bit` files are in `fpga/bitfiles/`.
- **FPGA pins:** `fpga/boolean_pins.xdc` (board) and `fpga/pmod/*.xdc` (Pmod headers)

All layout drawing is done by Tcl scripts; no other language is used for the design flow.
