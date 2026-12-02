# Flip-flop selection (TSMC 180 nm models, VDD = 1.8 V, L = 0.18 um, Q drives the handout load inverter)

Run (WSL): `cd spice/ff && ngspice -b tb_tgms.sp` and `ngspice -b tb_tspc.sp`  (or `bash ../run_all.sh`).
Pure NGSPICE testbenches. Plots: the `hardcopy` PostScript files are converted to PNG with ghostscript.

| Metric | TG master-slave (static) | TSPC 9T (dynamic) |
|---|---|---|
| Transistors | 26 (incl. local clock inverter) | 9 |
| Output polarity | non-inverting | inverting |
| clk->Q, Q rising (ps) | 97.0 | 97.0 |
| clk->Q, Q falling (ps) | 128.6 | 44.4 |
| Setup, D rising / falling (ps) | 49.5 / 33.7 | -13.8 / -10.8 |
| Hold, old data held for (ps) | <= 0 (no hold needed) | +13.8 / +10.8 |
| Worst setup + clk->Q (ps) | 162 | 86 |
| Average power at 500 MHz, data toggling every cycle (uW, incl. load inverter, 10 cycles) | 77.5 | 36.2 |

Setup/hold definition: bisection on the offset between the 50% points of the data and clock edges; "captured" means Q has
the correct logic value at 3.9 ns (clock edge at 3 ns). Setup(new data) = -delta*, hold(old data) = +delta*.

Choice: **TSPC** - about 1.9x faster (setup + clk->Q), about half the power, a third of the transistors.
Costs: inverted output (free here: a full adder is self-dual, so inverting input registers + adder + inverting output
registers give the true result), dynamic nodes (minimum clock frequency because of leakage: the registered adder fails at a
4 ns period but works from 1.0 ns down to 0.71 ns), small positive hold time, small output droop while the clock is low.

Note: `.tran` needs an explicit maximum step (`.tran 2p tstop 0 10p`); with the default step NGSPICE aborts with
"timestep too small" after about 16 ns with these BSIM3 models. Do not put `set curplottitle` inside batch runs with `.meas`
loops (it crashed NGSPICE 45); pass the title to `hardcopy` instead (done in the testbenches).
