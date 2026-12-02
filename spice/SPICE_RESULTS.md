> **Note (13 Nov 2026):** these are the original-size schematic results (1.41 GHz, 475/555 ps, 2.11 mW). The final comparison uses widths rounded to integer lambda so that schematic and layout are identical in sizing: schematic 0.66 ns (1.52 GHz), worst 534 ps, 2.11 mW; post-layout 0.69 ns (1.45 GHz), 535 ps, 2.19 mW. See `layout/README_LAYOUT.md` and `report/`.

# Part I - 4-bit CLA adder: schematic-level SPICE results (TSMC 180 nm, VDD = 1.8 V, L = 0.18 um, NGSPICE 45)

Everything is plain NGSPICE (+ one shell script): `bash run_all.sh` in WSL re-runs all of it.

## Final architecture (Fig. 1(i) of the handout)
- 9 input + 5 output **9-transistor TSPC positive-edge registers** (inverting). Because a full adder is self-dual
  (sum(~a,~b,~c) = ~sum, carry likewise), inverted inputs -> adder -> inverting output registers = correct sum.
- **Adder core, static CMOS, 2-bit-group carry look-ahead** (`adder/cla4.sub`):
  - Level 1: `gn_i = NAND(x_i,y_i)`, `tn_i = NOR(x_i,y_i)` (active-low generate / transmit), `p_i = XOR(x_i,y_i)`.
  - Level 2 (OAI/NOR on the active-low signals): `c1 = g0 + t0 c0`; `G01 = g1 + t1 g0`, `T01 = t1 t0`; `G23`, `T23`; `G21 = g2 + t2 g1`, `T21 = t2 t1`.
  - Level 3 (AOI): `c2n = ~(G01 + T01 c0)`, `c3n = ~(G21 + T21 c1)`, `c4n = ~(G23 + T23 G01 + T23 T01 c0)` then `c4 = INV(c4n)`.
  - Sum: `s_i = p_i xor c_i` (XOR or XNOR chosen to match the polarity of the carry that arrives).
  - XOR/XNOR = two inverters + AOI22 (full-swing static CMOS). Every gate is sized by its longest series stack
    (logical-effort style) times a drive multiplier m (values in the testbench `.param` line).
- Transistor count: core 192 + registers 14 x 9 = 126 -> **318 transistors**.
- Alternative tried (`adder/cla4_v2_group3.sub`): computing c3 directly from c0 with a 3-bit group (`G02`, `T02`, 3-deep OAI).
  Slower (first failing period 0.78 ns versus 0.70 ns) because of the heavy 3-stack gate and extra load on c0, so it was rejected.
- Sizing multipliers (found by a one-factor-at-a-time search, log in `adder/sizing_search_log.txt`):
  mg=1.5 mt=1.5 mx=1.5 mi=2 mo=2 ma=2 mc4=2 ms=1.5; registers: mf1=1.5 mf2=3, input stage-3 mfi=4, output stage-3 mfo=4 (unit NMOS 0.45 um, PMOS 0.9 um).

## Results (schematic, no layout parasitics)
| Item | Result | Testbench |
|---|---|---|
| Functional check | all 512 input combinations pass, error windows = 0 (T = 1 ns); 2-clock latency | `adder/tb_func.sp` |
| Checker is not vacuous | error windows appear as the clock is shortened: 1 failing vector at 0.70 ns, 2-3 per 128-vector chunk at 0.66 ns (same testbench, shorter period) | `adder/tb_fmax_scan.sp` |
| Minimum clock period (all 512 vectors correct) | **0.71 ns** (0.70 ns shows 1 failing vector) -> **fmax = 1.41 GHz**; use 0.72 ns (1.39 GHz) as the operating point | `adder/tb_fmax_scan.sp` |
| Worst-case core delay, handout case A=1111, B=0000, C0 0->1 | **475 ps** (to S3; S0 131, S1 301, S2 305, C4 240 ps) | `adder/tb_delay.sp` |
| C0 1->0 | 447 ps (to S3) | `adder/tb_delay.sp` |
| Worst of all cases tried (a0 or b0 toggling, B=1111 / A=1111, C0 = 0) | **555 ps** (x0 -> S3) | `adder/tb_delay.sp` |
| Average power at 0.72 ns, 28 cycles of consecutive exhaustive vectors, three start points | 2.23 / 2.06 / 2.04 mW, mean **2.11 mW** (includes the 5 load inverters) | `adder/tb_power.sp` |
| Power-delay product (2.11 mW x 475 ps, C0 case) | **1.0 pJ** (1.17 pJ with the 555 ps worst case) | - |

Delay definition: 50% VDD of the toggling core input (output of the input register) to the 50% VDD of the last crossing
of each core output, measured with `.meas`. Core signals are in the inverted (raw) polarity, which does not change the delay.

Plots (titles in the handout format `Name-RollNo-Question-Part`): `adder/plot_delay_ps.png`, `adder/plot_func_ps.png`,
`ff/tgms_tcq.png`, `ff/tspc_tcq.png`. For screenshots in the report you can also run `ngspice adder/tb_plot_delay.sp`
without `-b`, which opens the interactive plot window.

## Known limitations (state them in the report)
- The TSPC registers are dynamic: the registered adder fails at a 4 ns clock period (leakage), works from 1.0 ns to 0.71 ns.
- Schematic numbers only. Post-layout parasitics will increase delay and power.
- Simulation needs `.tran ... 0 10p` (explicit maximum step); see `ff/RESULTS.md`.

