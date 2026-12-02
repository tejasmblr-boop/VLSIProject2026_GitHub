# =====================================================================================================================
# Standard-cell generator for the 4-bit CLA project (TSMC 0.18 um, Magic tech SCN6M_DEEP.09, lambda = 0.09 um)
# One cell = one row of gate columns (pitch 12 lambda, poly 2 lambda wide), n-row at the bottom, p-row at the top.
#   y (lambda, cell-local):  0 = input pin row | 12..18 Gnd rail | 24 n-diffusion bottom (n devices grow up) |
#                            60,72,84,96 = metal2 tracks (net bars) | 148 p-diffusion top (p devices grow down) | 154..160 Vdd rail | 168 = cell height
#   x: column j has its centre at X_j = 12 (j+1); node i (between column i-1 and i) has its centre at 12 i + 6; cell width = 12 (C+1)
# Pins: every gate column ends in a poly-contact + metal1/2/3 via stack at (X_j, 0); the output y is a metal3 via on its metal2 track.
# All pins sit on the 12-lambda routing grid.   Only Tcl (runs inside Magic or tclsh), no other language.
# =====================================================================================================================
set PX 12 ; set YN 24 ; set YP 148 ; set CH 168
set TRK {60 72 84 96}
array set DEV_MODEL {n CMOSN p CMOSP}

# ---------------------------------------------------------------- cell specifications (widths in lambda; 1 lambda = 0.09 um)
# a column is {gate ndev pdev}; ndev / pdev = {netU netV W} or {} when the column has no device in that row
proc spec_inv {wn wp}      { return [list pins {A Y} cols [list [list A [list Gnd Y $wn] [list Vdd Y $wp]]]] }
proc spec_nand2 {wn wp}    { return [list pins {A B Y} cols [list \
        [list A [list Gnd m $wn] [list Vdd Y $wp]] [list B [list m Y $wn] [list Vdd Y $wp]]]] }
proc spec_nor2 {wn wp}     { return [list pins {A B Y} cols [list \
        [list A [list Gnd Y $wn] [list Vdd m $wp]] [list B [list Gnd Y $wn] [list m Y $wp]]]] }
proc spec_aoi21 {} {   ;# y = ~(a b + c)   m=2 sizes: n 20 20 10, p 40 40 40
    return [list pins {A B C Y} cols [list \
        [list A [list Y n1 20]   [list Vdd p1 40]] \
        [list B [list n1 Gnd 20] [list Vdd p1 40]] \
        [list C [list Y Gnd 10]  [list p1 Y 40]]]] }
proc spec_oai21 {} {   ;# y = ~((a+b) c)   m=2 sizes: n 20 20 20, p 40 40 20
    return [list pins {A B C Y} cols [list \
        [list A [list Y n1 20]   [list Vdd p1 40]] \
        [list B [list Y n1 20]   [list p1 Y 40]] \
        [list C [list n1 Gnd 20] [list Vdd Y 20]]]] }
proc spec_aoi22 {} {   ;# y = ~(a b + c d)   n 15, p 30
    return [list pins {A B C D Y} cols [list \
        [list A [list Y n1 15]   [list Vdd p1 30]] \
        [list B [list n1 Gnd 15] [list Vdd p1 30]] \
        [list C [list Y n4 15]   [list p1 Y 30]] \
        [list D [list n4 Gnd 15] [list p1 Y 30]]]] }
proc spec_aoi321h {} { ;# half of aoi321 (m=1): y = ~(a + b c + d e f);  n 5 10 10 15 15 15, p 30 x6
    return [list pins {A B C D E F Y} cols [list \
        [list A [list Y Gnd 5]    [list Vdd p1 30]] \
        [list B [list Y n2 10]    [list p1 p2 30]] \
        [list C [list n2 Gnd 10]  [list p1 p2 30]] \
        [list D [list Y n5 15]    [list p2 Y 30]] \
        [list E [list n5 n6 15]   [list p2 Y 30]] \
        [list F [list n6 Gnd 15]  [list p2 Y 30]]]] }
proc spec_tspc {} {    ;# 9T TSPC flop, stage sizes m1=1.5 (p15 n8), m2=3 (p30 n15), m3=4 (p40 n20); Q is the inverted data
    return [list pins {D CLK Q} cols [list \
        [list CLK [list b2 Gnd 15] [list Vdd a1 15]] \
        [list CLK [list b3 Gnd 20] [list Vdd y 30]] \
        [list D   [list x Gnd 8]   [list a1 x 15]] \
        [list x   [list y b2 15]   {}] \
        [list y   [list Q b3 20]   [list Vdd Q 40]]]] }

# ---------------------------------------------------------------- column order search (minimise extra empty columns)
proc permutations {l} {
    if {[llength $l] <= 1} { return [list $l] }
    set out {}
    for {set i 0} {$i < [llength $l]} {incr i} {
        set rest [lreplace $l $i $i]
        foreach p [permutations $rest] { lappend out [linsert $p 0 [lindex $l $i]] }
    }
    return $out
}
# orient the devices of one row for a given column order; returns list of {left right W} or {} per position
proc orient_row {devs} {
    set res {} ; set prevR "" ; set n [llength $devs]
    for {set k 0} {$k < $n} {incr k} {
        set d [lindex $devs $k]
        if {$d eq {}} { lappend res {} ; set prevR "" ; continue }
        lassign $d u v w
        if {$prevR ne "" && $u eq $prevR} { set l $u ; set r $v } elseif {$prevR ne "" && $v eq $prevR} { set l $v ; set r $u } else {
            set nx [expr {$k+1 < $n ? [lindex $devs [expr {$k+1}]] : {}}]
            if {$nx ne {} && ([lindex $nx 0] eq $v || [lindex $nx 1] eq $v)} { set l $u ; set r $v } elseif {$nx ne {} && ([lindex $nx 0] eq $u || [lindex $nx 1] eq $u)} { set l $v ; set r $u } else { set l $u ; set r $v }
        }
        lappend res [list $l $r $w] ; set prevR $r
    }
    return $res
}
proc eval_order {cols perm} {
    set nd {} ; set pd {}
    foreach i $perm { lappend nd [lindex $cols $i 1] ; lappend pd [lindex $cols $i 2] }
    set on [orient_row $nd] ; set op [orient_row $pd] ; set conf 0 ; set nreg 0
    for {set k 0} {$k < [llength $perm]-1} {incr k} {
        foreach o [list $on $op] {
            set a [lindex $o $k] ; set b [lindex $o [expr {$k+1}]]
            if {$a ne {} && $b ne {}} { if {[lindex $a 1] ne [lindex $b 0]} { incr conf ; break } }
        }
    }
    return [list $conf $on $op]
}
# returns the final column list: {gate nL nR nW pL pR pW} ; empty entries have gate "-" ; plus the empty-column count
proc order_cols {cols} {
    set idx {} ; for {set i 0} {$i < [llength $cols]} {incr i} { lappend idx $i }
    set best 1000 ; set bestperm {} ; set bon {} ; set bop {}
    foreach perm [permutations $idx] {
        lassign [eval_order $cols $perm] c on op
        if {$c < $best} { set best $c ; set bestperm $perm ; set bon $on ; set bop $op }
    }
    set out {} ; set k 0
    foreach i $bestperm {
        set g [lindex $cols $i 0] ; set a [lindex $bon $k] ; set b [lindex $bop $k]
        if {$k > 0} {
            set pa [lindex $bon [expr {$k-1}]] ; set pb [lindex $bop [expr {$k-1}]]
            set need 0
            if {$pa ne {} && $a ne {} && [lindex $pa 1] ne [lindex $a 0]} { set need 1 }
            if {$pb ne {} && $b ne {} && [lindex $pb 1] ne [lindex $b 0]} { set need 1 }
            if {$need} { lappend out [list - {} {}] }
        }
        lappend out [list $g $a $b] ; incr k
    }
    return [list $out $best]
}

# ---------------------------------------------------------------- drawing helpers
proc R {layer x1 y1 x2 y2} { box $x1 $y1 $x2 $y2 ; paint $layer }
proc PAD3 {layer x y} { R $layer [expr {$x-2}] [expr {$y-2}] [expr {$x+3}] [expr {$y+3}] }   ;# 5x5 via composite centred on grid node (x,y)

# build one cell from its spec; writes <name>.mag, <name>.pins and returns {name width empty-columns}
proc build_cell {name spec} {
    global PX YN YP CH TRK
    set pins [dict get $spec pins] ; set cols [dict get $spec cols] ; set outnet [lindex $pins end]
    lassign [order_cols $cols] ord nbrk
    set C [llength $ord] ; set W [expr {$PX*($C+1)}]
    load $name ; select top cell ; erase *
    set pinout {} ; set posts {} ; array set txs {} ; array set reg {n {} p {}}
    R metal1 0 12 $W 18 ; R metal1 0 154 $W 160 ; R nwell -6 100 [expr {$W+6}] 166
    # gate nets that are not external pins are internal nets that the chip router connects (pin on the poly and on the net's track)
    set intnets {}
    foreach c $ord { set g [lindex $c 0] ; if {$g ne "-" && [lsearch $pins [string toupper $g]] < 0 && [lsearch $intnets $g] < 0} { lappend intnets $g } }
    # ---- devices and node regions of each row
    foreach row {n p} {
        set ri [expr {$row eq "n" ? 1 : 2}] ; set devs {}
        foreach c $ord { set g [lindex $c 0] ; set d [lindex $c $ri] ; if {$g eq "-" || $d eq {}} { lappend devs {} } else { lappend devs [list $g {*}$d] } }
        for {set j 0} {$j < $C} {incr j} {
            set d [lindex $devs $j] ; if {$d eq {}} continue
            lassign $d g l r w ; set x [expr {$PX*($j+1)}]
            if {$row eq "n"} { R ndiffusion [expr {$x-1}] $YN [expr {$x+1}] [expr {$YN+$w}] } else { R pdiffusion [expr {$x-1}] [expr {$YP-$w}] [expr {$x+1}] $YP }
        }
        for {set i 0} {$i <= $C} {incr i} {
            set L [expr {$i-1 >= 0 ? [lindex $devs [expr {$i-1}]] : {}}] ; set Rr [expr {$i < $C ? [lindex $devs $i] : {}}] ; set cx [expr {$PX*$i+6}]
            if {$L ne {} && $Rr ne {}} {
                lappend reg($row) [list $i [lindex $L 2] [expr {max([lindex $L 3],[lindex $Rr 3])}] [expr {$cx-5}] [expr {$cx+5}] [lindex $L 3] [lindex $Rr 3]]
            } elseif {$L ne {}} { lappend reg($row) [list $i [lindex $L 2] [lindex $L 3] [expr {$cx-5}] [expr {$cx+2}] [lindex $L 3] [lindex $L 3]]
            } elseif {$Rr ne {}} { lappend reg($row) [list $i [lindex $Rr 1] [lindex $Rr 3] [expr {$cx-2}] [expr {$cx+5}] [lindex $Rr 3] [lindex $Rr 3]] }
        }
        foreach r $reg($row) { lassign $r i net h x1 x2 hl hr
            set hm [expr {min($hl,$hr)}] ; set xa $x1 ; set xb $x2
            if {$hl > $hr} { set xb [expr {$x2-1}] } elseif {$hr > $hl} { set xa [expr {$x1+1}] }
            if {$row eq "n"} { R ndiffusion $x1 $YN $x2 [expr {$YN+$hm}] ; R ndiffusion $xa $YN $xb [expr {$YN+$h}] } else { R pdiffusion $x1 [expr {$YP-$hm}] $x2 $YP ; R pdiffusion $xa [expr {$YP-$h}] $xb $YP } }
    }
    set cnt [dict create]
    foreach row {n p} { foreach r $reg($row) { dict incr cnt [lindex $r 1] } }
    # ---- poly columns with their pin stacks (poly contact + metal1/2/3 via at the 12-lambda grid)
    array set npin {}
    for {set j 0} {$j < $C} {incr j} {
        set g [lindex $ord $j 0] ; if {$g eq "-"} continue
        set x [expr {$PX*($j+1)}]
        if {![info exists npin($g)]} { set npin($g) 1 ; set lab [string toupper $g] } else { incr npin($g) ; set lab "[string toupper $g]_$npin($g)" }
        R polysilicon [expr {$x-1}] -2 [expr {$x+1}] 151
        R polycontact [expr {$x-2}] -2 [expr {$x+2}] 2 ; R metal1 [expr {$x-2}] -9 [expr {$x+2}] -2     ;# poly contact + metal1 link down to the via stack (poly contacts cannot be stacked)
        PAD3 m123contact $x -12
        box [expr {$x-1}] -12 [expr {$x+1}] -11 ; label $lab center metal3
        lappend pinout [list $lab [string toupper $g] $x -12]
    }
    # ---- contacts and posts
    foreach row {n p} { foreach r $reg($row) {
        lassign $r i net h x1 x2 hl hr ; set cx [expr {$PX*$i+6}] ; set sup [expr {$net eq "Gnd" || $net eq "Vdd"}]
        if {!($sup || $net eq $outnet || [lsearch $intnets $net] >= 0 || [dict get $cnt $net] >= 2)} continue
        if {$row eq "n"} {
            set cy0 [expr {$net eq "Gnd" ? $YN : $YN+$h-4}]
            R ndcontact [expr {$cx-2}] $cy0 [expr {$cx+2}] [expr {$cy0+4}]
            if {$net eq "Gnd"} { R metal1 [expr {$cx-2}] 16 [expr {$cx+2}] [expr {$cy0+4}] } else { lappend posts [list $net $cx [expr {$cy0+4}] n] }
        } else {
            set cy0 [expr {$net eq "Vdd" ? $YP-4 : $YP-$h}]
            R pdcontact [expr {$cx-2}] $cy0 [expr {$cx+2}] [expr {$cy0+4}]
            if {$net eq "Vdd"} { R metal1 [expr {$cx-2}] $cy0 [expr {$cx+2}] 156 } else { lappend posts [list $net $cx $cy0 p] }
        }
    } }
    # ---- one metal2 track per signal net with contacts; pin via on the tracks of the output and internal gate nets
    set tn {} ; foreach p $posts { set n [lindex $p 0] ; if {[lsearch $tn $n] < 0} { lappend tn $n } }
    if {[llength $tn] > 4} { error "too many tracks in $name: $tn" }
    set trk [dict create] ; set ti 0 ; foreach n $tn { dict set trk $n [lindex $TRK $ti] ; incr ti }
    foreach p $posts {
        lassign $p net cx ye side ; set ty [dict get $trk $net]
        if {$side eq "n"} { R metal1 [expr {$cx-2}] $ye [expr {$cx+2}] [expr {$ty+2}] } else { R metal1 [expr {$cx-2}] [expr {$ty-2}] [expr {$cx+2}] $ye }
        PAD3 m2contact $cx $ty ; lappend txs($net) $cx
    }
    foreach net $tn {
        set ty [dict get $trk $net] ; set xs $txs($net) ; set px ""
        if {$net eq $outnet || [lsearch $intnets $net] >= 0} {
            set med [lindex [lsort -integer $xs] [expr {[llength $xs]/2}]]
            set px [expr {$PX*int(round($med/double($PX)))}] ; if {$px < $PX} { set px $PX } ; if {$px > $PX*$C} { set px [expr {$PX*$C}] }
            lappend xs $px
        }
        R metal2 [expr {[tcl::mathfunc::min {*}$xs]-2}] [expr {$ty-2}] [expr {[tcl::mathfunc::max {*}$xs]+3}] [expr {$ty+3}]
        if {$px ne ""} { PAD3 m3contact $px $ty ; box [expr {$px-1}] $ty [expr {$px+1}] [expr {$ty+1}] ; set lab [string toupper $net] ; if {$net ne $outnet} { append lab _T } ; label $lab center metal3 ; lappend pinout [list $lab [string toupper $net] $px $ty] }
    }
    box 0 12 6 18 ; label Gnd! center metal1 ; box 0 154 6 160 ; label Vdd! center metal1
    save $name
    set pf [open "${name}.pins" w] ; puts $pf "cell $name width $W height $CH cols $C empty $nbrk"
    foreach p $pinout { puts $pf "pin [lindex $p 0] [lindex $p 1] [lindex $p 2] [lindex $p 3]" }
    close $pf
    return [list $name $W $nbrk]
}
# schematic subckt text of a spec (nets: A.. pins, Y, Vdd, Gnd=0) with the same integer-lambda widths as the layout
proc spice_cell {name spec} {
    set pins [dict get $spec pins] ; set cols [dict get $spec cols] ; set k 0
    set s ".subckt $name [string tolower [join $pins { }]] vdd\n"
    foreach c $cols { set g [string tolower [lindex $c 0]]
        foreach {row idx model} {n 1 CMOSN p 2 CMOSP} {
            set d [lindex $c $idx] ; if {$d eq {}} continue
            lassign $d u v w ; incr k ; set wu [expr {$w*0.09}]
            set bulk [expr {$row eq "n" ? "0" : "vdd"}]
            foreach nm {u v} { set $nm [string map {Gnd 0 Vdd vdd} [set $nm]] ; set $nm [expr {[set $nm] eq "0" || [set $nm] eq "vdd" ? [set $nm] : [string tolower [set $nm]]}] }
            append s [format "M%s%d %s %s %s %s %s W=%.3fu L=0.18u AD=%.4fp AS=%.4fp PD=%.3fu PS=%.3fu\n" $row $k $u $g $v $bulk $model $wu [expr {$wu*0.5}] [expr {$wu*0.5}] [expr {2*($wu+0.5)}] [expr {2*($wu+0.5)}]]
        }
    }
    append s ".ends $name\n"
    return $s
}
