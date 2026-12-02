tech load SCN6M_DEEP.09.tech27
proc shot {cell x1 y1 x2 y2 w} { load $cell ; box $x1 $y1 $x2 $y2 ; plot pnm plot_$cell $w }
shot nand2 -8 -16 44 168 700
shot tspc -8 -16 92 168 900
shot aoi321h -8 -16 104 168 1000
shot adder4 -30 -20 940 780 2200
quit