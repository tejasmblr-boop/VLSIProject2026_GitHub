# Basic standard cells in TSMC 0.18 um (SCN6M_DEEP.09, lambda = 0.09 um):  inverter, NAND2, NOR2.
# Run (WSL):  cd magic ; magic -dnull -noconsole -T SCN6M_DEEP.09 < cells.tcl
# Sizes match spice/adder/cells.sub with m=1:  inv  Wn=5 Wp=10 lambda ; nand2 Wn=10 Wp=10 ; nor2 Wn=5 Wp=20  (L = 2 lambda = 0.18 um)
tech load SCN6M_DEEP.09.tech27
proc R {layer x1 y1 x2 y2} { box $x1 $y1 $x2 $y2; paint $layer }
proc LBL {name layer x1 y1 x2 y2} { box $x1 $y1 $x2 $y2; label $name center $layer }
proc newcell {name} { load $name; select top cell; erase * }
proc frame {x1 x2 yrail wellTop} {            ;# rails, n-well and body ties common to all cells
    R metal1 [expr $x1-4] -10 [expr $x2+16] -4                   ;# Gnd rail
    R metal1 [expr $x1-4] [expr $yrail] [expr $x2+16] [expr $yrail+6]  ;# Vdd rail
    R nwell [expr $x1-6] 14 [expr $x2+12] $wellTop
}
proc finish {name} {
    save $name; drc on; drc check; drc catchup
    puts "CELL $name : DRC [drc listall count]"
    box 0 0 0 0
    for {set i 0} {$i<3} {incr i} { drc find; puts "ERRBOX $name [box values]"; puts [drc why] }
    extract do capacitance; extract all
    ext2spice lvs; ext2spice cthresh 0; ext2spice -o ${name}_ext.spice
    puts "CELL $name : extracted"
}
# ---------------------------------------------------------------- inverter (nMOS 5/2, pMOS 10/2)
newcell inv
R ndiffusion 0 0 16 5 ; R pdiffusion 0 20 16 30 ; R polysilicon 7 -3 9 33 ; R nwell -6 14 28 36
R ndcontact 0 0 4 4 ; R ndcontact 12 0 16 4 ; R pdcontact 0 22 4 26 ; R pdcontact 12 22 16 26
R metal1 -4 -10 28 -4 ; R metal1 -4 38 28 44 ; R metal1 0 -10 4 4 ; R metal1 0 22 4 44 ; R metal1 12 0 16 26
R psubstratepcontact 20 -9 24 -5 ; R nsubstratencontact 20 22 24 26 ; R metal1 20 22 24 44
LBL A polysilicon 7 -3 9 -1 ; LBL Y metal1 12 8 16 12 ; LBL Gnd! metal1 0 -10 4 -4 ; LBL Vdd! metal1 0 38 4 44
finish inv
# ---------------------------------------------------------------- NAND2 (series nMOS 10/2 each, parallel pMOS 10/2 each)
newcell nand2
R ndiffusion 0 0 28 10 ; R pdiffusion 0 24 28 34 ; R polysilicon 7 -3 9 37 ; R polysilicon 19 -3 21 37 ; R nwell -6 18 40 40
R ndcontact 0 0 4 4 ; R ndcontact 24 0 28 4 ; R pdcontact 0 26 4 30 ; R pdcontact 12 26 16 30 ; R pdcontact 24 26 28 30
R metal1 -4 -10 44 -4 ; R metal1 -4 42 44 48 ; R metal1 0 -10 4 4 ; R metal1 0 26 4 48 ; R metal1 24 26 28 48
R metal1 24 0 28 12 ; R metal1 12 8 28 12 ; R metal1 12 8 16 30
R psubstratepcontact 32 -9 36 -5 ; R nsubstratencontact 32 26 36 30 ; R metal1 32 26 36 48
LBL A polysilicon 7 -3 9 -1 ; LBL B polysilicon 19 -3 21 -1 ; LBL Y metal1 12 16 16 20 ; LBL Gnd! metal1 0 -10 4 -4 ; LBL Vdd! metal1 0 42 4 48
finish nand2
# ---------------------------------------------------------------- NOR2 (parallel nMOS 5/2 each, series pMOS 20/2 each)
newcell nor2
R ndiffusion 0 0 28 5 ; R pdiffusion 0 20 28 40 ; R polysilicon 7 -3 9 43 ; R polysilicon 19 -3 21 43 ; R nwell -6 14 40 46
R ndcontact 0 0 4 4 ; R ndcontact 12 0 16 4 ; R ndcontact 24 0 28 4 ; R pdcontact 0 22 4 26 ; R pdcontact 24 22 28 26
R metal1 -4 -10 44 -4 ; R metal1 -4 48 44 54 ; R metal1 0 -10 4 4 ; R metal1 24 -10 28 4 ; R metal1 0 22 4 54
R metal1 12 0 16 12 ; R metal1 12 8 28 12 ; R metal1 24 8 28 26
R psubstratepcontact 32 -9 36 -5 ; R nsubstratencontact 32 22 36 26 ; R metal1 32 22 36 54
LBL A polysilicon 7 -3 9 -1 ; LBL B polysilicon 19 -3 21 -1 ; LBL Y metal1 24 14 28 18 ; LBL Gnd! metal1 0 -10 4 -4 ; LBL Vdd! metal1 0 48 4 54
finish nor2
quit