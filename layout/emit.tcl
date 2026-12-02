proc emit_draw {file top pos rowx res W H xmin ymin nets} {
    global INSTS RowPitch XSTART
    set f [open $file w]
    puts $f "tech load SCN6M_DEEP.09.tech27\nload $top\nselect top cell\nerase *\nproc R {layer x1 y1 x2 y2} { box \$x1 \$y1 \$x2 \$y2 ; paint \$layer }"
    foreach i $INSTS { lassign $i name type row conn ; lassign [dict get $pos $name] x y ; puts $f "getcell $type child 0 0 parent $x $y\nidentify $name" }
    # rails, straps, taps
    set xr 0 ; dict for {r x} $rowx { if {$x > $xr} { set xr $x } } ; set xl -24 ; set xrr [expr {$xr+24}]
    set rows [lsort -integer [dict keys $rowx]] ; set ytop 0 ; set ybot 0
    foreach r $rows {
        set y0 [expr {$r*$RowPitch}] ; set xe [dict get $rowx $r]
        puts $f "R metal1 $xl [expr {$y0+12}] $xrr [expr {$y0+18}]\nR metal1 $xl [expr {$y0+154}] $xrr [expr {$y0+160}]"
        foreach tx [list 12 $xe] {   ;# taps: p+ tie on the Gnd rail, n+ tie in the n-well on the Vdd rail
            puts $f "R nwell [expr {$tx-6}] [expr {$y0+100}] [expr {$tx+30}] [expr {$y0+166}]"
            puts $f "R psubstratepcontact [expr {$tx+8}] [expr {$y0+14}] [expr {$tx+12}] [expr {$y0+18}]\nR nsubstratencontact [expr {$tx+8}] [expr {$y0+154}] [expr {$tx+12}] [expr {$y0+158}]"
        }
        puts $f "R m2contact -23 [expr {$y0+13}] -18 [expr {$y0+18}]"                        ;# Gnd strap contact (left)
        puts $f "R m2contact [expr {$xrr-3}] [expr {$y0+155}] [expr {$xrr+2}] [expr {$y0+160}]" ;# Vdd strap contact (right)
        if {$ybot == 0 && $ytop == 0} { set ybot [expr {$y0+13}] }
        set ytop [expr {$y0+160}]
    }
    puts $f "R metal2 -22 [expr {$ybot}] -19 [expr {$ytop-141}]\nR metal2 [expr {$xrr-2}] [expr {$ybot+142}] [expr {$xrr+1}] $ytop"
    puts $f "box -22 13 -19 14 ; label Gnd! center metal2 ; box [expr {$xrr-2}] 155 [expr {$xrr+1}] 156 ; label Vdd! center metal2"
    # routed wires
    set N [expr {$W*$H}]
    dict for {n segs} $res {
        foreach s $segs {
            lassign $s u v
            set bu [expr {$u % $N}] ; set bv [expr {$v % $N}]
            set xu [expr {$xmin+($bu % $W)*12}] ; set yu [expr {$ymin+($bu / $W)*12}] ; set xv [expr {$xmin+($bv % $W)*12}] ; set yv [expr {$ymin+($bv / $W)*12}]
            if {($u>=$N) != ($v>=$N)} { puts $f "R m4contact [expr {$xu-2}] [expr {$yu-2}] [expr {$xu+3}] [expr {$yu+3}]"
            } elseif {$u >= $N} { puts $f "R metal4 [expr {min($xu,$xv)-1}] [expr {$yu-1}] [expr {max($xu,$xv)+2}] [expr {$yu+2}]"
            } else { puts $f "R metal3 [expr {$xu-1}] [expr {min($yu,$yv)-1}] [expr {$xu+2}] [expr {max($yu,$yv)+2}]" }
        }
    }
    # labels on the first pin of every named net
    dict for {n ps} $nets { if {[string first . $n] >= 0} continue ; lassign [lindex $ps 0] x y ; puts $f "R metal3 [expr {$x-1}] [expr {$y-1}] [expr {$x+2}] [expr {$y+2}]\nbox $x $y [expr {$x+1}] [expr {$y+1}] ; label $n center metal3" }
    puts $f "save $top\ndrc on ; drc check ; drc catchup\nputs \"DRCTOTAL \[drc listall count\]\"\nbox 0 0 0 0\nfor {set i 0} {\$i<12} {incr i} { drc find ; puts \"ERRBOX \[box values\]\" ; puts \[drc why\] }"
    puts $f "flatten ${top}_flat\nload ${top}_flat\nsave ${top}_flat\nextract do capacitance ; extract all\next2spice lvs ; ext2spice cthresh 0 ; ext2spice -o ${top}_ext.spice\nquit"
    close $f
}
