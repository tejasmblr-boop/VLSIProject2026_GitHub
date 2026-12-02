# =====================================================================================================================
# Chip-level tools (pure Tcl, run with tclsh):  netlist DSL, row placement, SPICE (schematic) netlist writer, maze router (metal3 vertical / metal4 horizontal)
# Grid: 12 lambda in x and y.  Pins are m3 pads on that grid (see gen.tcl).  Rows are 192 lambda apart, cells abut inside a row.
# =====================================================================================================================
set RowPitch 192
set XSTART 36            ;# left margin (supply strap + left tap)
array set CELLW {} ; array set CELLPINS {}
proc load_cell {type} {
    global CELLW CELLPINS
    set pf [open ${type}.pins] ; gets $pf hdr ; set CELLW($type) [lindex $hdr 3] ; set CELLPINS($type) {}
    while {[gets $pf l] >= 0} { lassign $l tag lab net x y ; lappend CELLPINS($type) [list $lab $net $x $y] }
    close $pf
}
# ---- netlist DSL
set INSTS {}                 ;# list of {name type row connmap}
proc inst {name type row conn} { global INSTS ; lappend INSTS [list $name $type $row $conn] }
# ---- placement: order within rows as given by the order of inst calls with the same row; returns dict name -> {x y}
proc place_rows {{gaps {}}} {
    global INSTS CELLW RowPitch XSTART
    set cur [dict create] ; set pos [dict create] ; set rowx [dict create]
    foreach i $INSTS {
        lassign $i name type row conn ; if {![info exists CELLW($type)]} { load_cell $type }
        if {![dict exists $rowx $row]} { dict set rowx $row $XSTART }
        set x [dict get $rowx $row]
        if {[dict exists $gaps $name]} { incr x [dict get $gaps $name] }
        dict set pos $name [list $x [expr {$row*$RowPitch}]]
        dict set rowx $row [expr {$x+$CELLW($type)}]
    }
    return [list $pos $rowx]
}
# ---- nets with absolute pin coordinates: dict net -> list of {x y label inst}
proc collect_nets {pos} {
    global INSTS CELLPINS
    set nets [dict create]
    foreach i $INSTS {
        lassign $i name type row conn
        lassign [dict get $pos $name] x0 y0
        foreach p $CELLPINS($type) {
            lassign $p lab net px py
            if {[dict exists $conn $net]} { set nn [dict get $conn $net] } else { set nn "$name.$net" }
            dict lappend nets $nn [list [expr {$x0+$px}] [expr {$y0+$py}] $lab $name]
        }
    }
    return $nets
}
# ---- schematic SPICE of the netlist (uses cells_lay.sub subcircuits, spec pin order) ; ground = 0
proc spice_netlist {specs} {
    global INSTS
    set s "" ; array set seen {}
    foreach i $INSTS {
        lassign $i name type row conn
        set pins [dict get [eval [dict get $specs $type]] pins] ; set cn {}
        foreach p $pins { if {[dict exists $conn $p]} { lappend cn [dict get $conn $p] } else { lappend cn "$name.$p" } }
        append s "X$name [string map {. _} [string tolower [join $cn { }]]] vdd $type\n"
    }
    return $s
}

# =====================================================================================================================
#  maze router.  nodes (gx,gy,l): l=3 vertical edges only, l=4 horizontal edges only, via between layers.
# =====================================================================================================================
proc route {nets xmin xmax ymin ymax {viacost 5}} {
    set W [expr {($xmax-$xmin)/12+1}] ; set H [expr {($ymax-$ymin)/12+1}]
    array set occ {} ; set result [dict create] ; set failed {}
    # pins occupy their metal3 nodes
    dict for {n pins} $nets { foreach p $pins { lassign $p x y; set gx [expr {($x-$xmin)/12}] ; set gy [expr {($y-$ymin)/12}] ; set occ([expr {$gy*$W+$gx}]) $n ; set pinnode([expr {$gy*$W+$gx}]) 1 } }   ;# no via may sit on a pin pad (stacked contacts cannot be mixed)
    # order: small bounding box first
    set order {}
    dict for {n pins} $nets {
        if {[llength $pins] < 2} continue
        set xs {} ; set ys {} ; foreach p $pins { lappend xs [lindex $p 0] ; lappend ys [lindex $p 1] }
        lappend order [list [expr {([tcl::mathfunc::max {*}$xs]-[tcl::mathfunc::min {*}$xs]) + ([tcl::mathfunc::max {*}$ys]-[tcl::mathfunc::min {*}$ys])}] $n]
    }
    set order [lsort -integer -index 0 $order]
    set N [expr {$W*$H}]
    foreach o $order {
        set n [lindex $o 1] ; set pins [dict get $nets $n]
        # tree node set: layer3 id = gy*W+gx ; layer4 id = N + gy*W+gx
        array unset tree ; set segs {}
        set p0 [lindex $pins 0] ; set t0 [expr {(([lindex $p0 1]-$ymin)/12)*$W+([lindex $p0 0]-$xmin)/12}] ; set tree($t0) 1
        set ok 1
        foreach p [lrange $pins 1 end] {
            set s [expr {(([lindex $p 1]-$ymin)/12)*$W+([lindex $p 0]-$xmin)/12}]
            if {[info exists tree($s)]} continue
            # Dijkstra with buckets from s to any tree node
            array unset dist ; array unset prev ; set maxc 4000 ; set buckets [lrepeat [expr {$maxc+1}] {}]
            set dist($s) 0 ; lset buckets 0 [list $s] ; set found -1
            for {set c 0} {$c <= $maxc && $found < 0} {incr c} {
                foreach u [lindex $buckets $c] {
                    if {$dist($u) != $c} continue
                    if {[info exists tree($u)]} { set found $u ; break }
                    set l [expr {$u >= $N ? 4 : 3}] ; set b [expr {$u % $N}] ; set gx [expr {$b % $W}] ; set gy [expr {$b / $W}]
                    set nb {}
                    if {$l == 3} {
                        if {$gy > 0} { lappend nb [list [expr {$u-$W}] 1] } ; if {$gy < $H-1} { lappend nb [list [expr {$u+$W}] 1] }
                    } else {
                        if {$gx > 0} { lappend nb [list [expr {$u-1}] 1] } ; if {$gx < $W-1} { lappend nb [list [expr {$u+1}] 1] }
                    }
                    if {![info exists pinnode($b)]} { lappend nb [list [expr {$l==3 ? $u+$N : $u-$N}] $viacost] }
                    foreach e $nb {
                        lassign $e v w ; set vb [expr {$v % $N}]
                        # node usable if free or ours; metal3 nodes at foreign pins are occupied
                        set oc ""; if {[info exists occ3($vb)] && $v < $N} { set oc $occ3($vb) } ; if {[info exists occ4($vb)] && $v >= $N} { set oc $occ4($vb) }
                        if {$v < $N && [info exists occ($vb)] && $occ($vb) ne $n} { continue }
                        if {$oc ne "" && $oc ne $n} { continue }
                        set nd [expr {$c+$w}] ; if {$nd > $maxc} continue
                        if {![info exists dist($v)] || $nd < $dist($v)} { set dist($v) $nd ; set prev($v) $u ; lset buckets $nd [linsert [lindex $buckets $nd] end $v] }
                    }
                }
            }
            if {$found < 0} { set ok 0 ; lappend failed $n ; break }
            # walk back, add to tree, record occupancy
            set u $found
            while {1} {
                set tree($u) 1 ; set vb [expr {$u % $N}] ; if {$u >= $N} { set occ4($vb) $n } else { set occ3($vb) $n }
                if {$u == $s} break
                lappend segs [list $u $prev($u)] ; set u $prev($u)
            }
        }
        # tree occupancy for the first pin too
        set vb [expr {$t0 % $N}] ; set occ3($vb) $n
        dict set result $n $segs
    }
    return [list $result $failed $W $H]
}
