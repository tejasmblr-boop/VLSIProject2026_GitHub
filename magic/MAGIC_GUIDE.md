# Magic part (basic): inverter, NAND2, NOR2 in TSMC 0.18 um (SCN6M_DEEP.09, lambda = 0.09 um)

Everything is scripted, so it can be re-run and re-checked at any time (WSL):

    cd /mnt/c/Users/tejas/Downloads/VLSI_Project/magic
    bash run_magic.sh          # draw (cells.tcl) -> DRC -> extract with parasitics -> ngspice schematic vs layout
    bash open_magic.sh nand2   # open a cell in the Magic GUI (inv, nand2, nor2)

## Files
| File | What it is |
|---|---|
| `cells.tcl` | draws the three cells as rectangles (one line per rectangle), runs DRC and extraction |
| `inv.mag`, `nand2.mag`, `nor2.mag` | the layouts (open in the GUI) |
| `*_ext.spice` | extracted netlists with device sizes and parasitic capacitances (`extract do capacitance`, `cthresh 0`) |
| `*_ext_sim.spice` | same, with `nfet/pfet` renamed to the model names `CMOSN/CMOSP` and `Gnd` to node 0 |
| `tb_*_sch.sp`, `tb_*_lay.sp` | ngspice testbenches (schematic from `spice/adder/cells.sub` and the extracted layout) |
| `delays.txt`, `devices.txt`, `magic_run.log` | results of the last run |

## Results (last run)
All three cells: **0 DRC errors**. Extracted devices equal the schematic sizes (L = 0.18 um).

| Cell | Transistors | Widths (um) | Size | tpHL schematic / layout (ps) | tpLH schematic / layout (ps) |
|---|---|---|---|---|---|
| inverter | 2 | n 0.45, p 0.90 | 34 x 54 lambda (3.06 x 4.86 um, 14.9 um^2) | 55.1 / 56.2 | 66.1 / 67.4 |
| NAND2 | 4 | n 0.90 (series), p 0.90 (parallel) | 50 x 58 lambda (23.5 um^2) | 56.4 / 62.1 | 78.5 / 90.9 |
| NOR2 | 4 | n 0.45 (parallel), p 1.80 (series) | 50 x 64 lambda (25.9 um^2) | 86.8 / 84.8 | 89.9 / 88.4 |

Test conditions: VDD = 1.8 V, 10 fF load on Y, 50 ps input edges on A with B at its non-controlling value, delay at 50 % VDD.
Layout minus schematic is +2 % (inverter), up to +16 % (NAND2 tpLH) and -2 % (NOR2): the extra comes from the diffusion
areas/perimeters and the wire capacitances that only the layout has.

## Layout rules used (lambda, 1 lambda = 0.09 um) - the DRC errors I hit while building them
poly width 2 (so L = 0.18 um); contacts are drawn as 4x4 composite layers (`ndcontact`, `pdcontact`, body ties
`psubstratepcontact`, `nsubstratencontact`); metal1 width/spacing >= 3; contact to gate >= 3; n-diffusion to p-diffusion >= 12;
n-well to n-diffusion >= 6; body ties >= 4 from other diffusion. (NAND2 first failed on the n/p diffusion spacing, so the
p-row was moved up.)

## Using the GUI (what to do for the screenshots)
1. `bash open_magic.sh nand2`. Keys in the layout window: `z` zoom to the box, `v` view all, `s` select, `d` delete selection, `u` undo;
   type colon commands in the window or in the console: `:drc check`, `:drc why`, `:extract all`, `:ext2spice lvs`, `:ext2spice`.
2. To see what each layer is, use `:what` after selecting something, or toggle layers with the layer palette.
3. For the report take screenshots (Win+Shift+S) of: each layout with labels visible, the DRC-clean message (`:drc count`), and the plot of
   schematic vs layout delay: run `ngspice tb_nand2_sch.sp` and `ngspice tb_nand2_lay.sp` without `-b` and use `plot a y`.
4. Annotate (arrows / text) the inputs A and B, the output Y, Vdd/Gnd rails, n-well and which transistors are series or parallel.

## What is done and what is not
Done (basic): three cell layouts, DRC clean, extraction with parasitics, post-layout versus schematic comparison.
Not done yet: layouts of the larger cells (OAI/AOI, XOR, TSPC register), the 4-bit adder floorplan and post-layout fmax/power,
the SIMD (Part II) layout. The same recipe (`R layer x1 y1 x2 y2` per rectangle in `cells.tcl`) extends to them; each cell is checked the same way
before being placed in the adder. Cells are single-contact and not area-optimized.