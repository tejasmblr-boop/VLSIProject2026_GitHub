# Minimal VCD -> SVG waveform renderer (pure Tcl).
# usage: tclsh vcd2svg.tcl in.vcd out.svg "Title" t0_ns t1_ns "sig1 sig2 ..." ["note text|note text"]
# Only signals of the top scope (first $scope) are available.  Bus values are written in hex.
lassign $argv vcdf outf title t0 t1 sigs notes
set f [open $vcdf] ; set txt [read $f] ; close $f
set scale 1.0
if {[regexp {\$timescale\s+(\d+)\s*(\w+)} $txt -> n u]} { set scale [expr {$n * [dict get {s 1e9 ms 1e6 us 1e3 ns 1 ps 1e-3 fs 1e-6} $u]}] }
array set id2name {} ; array set width {} ; array set ch {} ; set depth 0 ; set cur 0
foreach l [split $txt \n] {
    set l [string trim $l]
    if {[string match {$scope*} $l]} { incr depth ; continue }
    if {[string match {$upscope*} $l]} { incr depth -1 ; continue }
    if {$depth == 1 && [regexp {^\$var\s+\w+\s+(\d+)\s+(\S+)\s+(\S+)} $l -> w id nm]} { set width($nm) $w ; set nm2id($nm) $id ; set id2name($id) $nm ; set ch($nm) {} ; continue }
    if {[regexp {^#(\d+)$} $l -> t]} { set cur [expr {$t*$scale}] ; continue }
    if {[regexp {^([01xz])(\S+)$} $l -> v id] && [info exists id2name($id)]} { lappend ch($id2name($id)) [list $cur $v] ; continue }
    if {[regexp {^b([01xz]+)\s+(\S+)$} $l -> v id] && [info exists id2name($id)]} {
        if {[regexp {[xz]} $v]} { set h x } else { set h [format %X [expr "0b$v"]] }
        lappend ch($id2name($id)) [list $cur $h] }
}
set W 900 ; set lm 90 ; set rm 20 ; set rowh 34 ; set top 46
set n [llength $sigs] ; set H [expr {$top + $n*$rowh + 30 + 18*[llength [split $notes |]]}]
proc X {t} { global t0 t1 lm W rm ; return [expr {$lm + ($t-$t0)*($W-$lm-$rm)/double($t1-$t0)}] }
set o "<svg xmlns='http://www.w3.org/2000/svg' width='$W' height='$H' viewBox='0 0 $W $H' font-family='Arial' font-size='11'>\n<rect width='$W' height='$H' fill='white'/>\n"
append o "<text x='[expr {$W/2}]' y='22' text-anchor='middle' font-size='15' font-weight='bold'>$title</text>\n"
# time axis
set step [expr {($t1-$t0) > 400 ? 100 : (($t1-$t0) > 150 ? 20 : 10)}]
for {set t [expr {int(ceil($t0/double($step))*$step)}]} {$t <= $t1} {incr t $step} {
    set x [X $t] ; append o "<line x1='$x' y1='$top' x2='$x' y2='[expr {$top+$n*$rowh}]' stroke='#ddd'/><text x='$x' y='[expr {$top+$n*$rowh+14}]' text-anchor='middle' fill='#555'>$t</text>\n" }
append o "<text x='[expr {$W-$rm}]' y='[expr {$top+$n*$rowh+28}]' text-anchor='end' fill='#555'>time (ns)</text>\n"
set row 0
foreach s $sigs {
    set y0 [expr {$top + $row*$rowh + 6}] ; set y1 [expr {$y0 + $rowh - 14}]
    append o "<text x='[expr {$lm-6}]' y='[expr {$y0+($y1-$y0)/2+4}]' text-anchor='end' font-weight='bold'>$s</text>\n"
    set ev $ch($s) ; set w $width($s)
    # value at t0
    set v0 x ; set pts {}
    foreach e $ev { lassign $e t v ; if {$t <= $t0} { set v0 $v } else { lappend pts $e } }
    set pts [linsert $pts 0 [list $t0 $v0]]
    set k 0
    foreach e $pts {
        lassign $e t v ; set ta [expr {max($t,$t0)}]
        set tb [expr {$k+1 < [llength $pts] ? [lindex $pts [expr {$k+1}] 0] : $t1}] ; if {$tb > $t1} { set tb $t1 }
        if {$ta >= $t1} break
        set xa [X $ta] ; set xb [X $tb]
        if {$w == 1} {
            set y [expr {$v eq "1" ? $y0 : $y1}]
            append o "<line x1='$xa' y1='$y' x2='$xb' y2='$y' stroke='#12285a' stroke-width='1.6'/>\n"
            if {$k+1 < [llength $pts] && $tb < $t1} { append o "<line x1='$xb' y1='$y0' x2='$xb' y2='$y1' stroke='#12285a' stroke-width='1.6'/>\n" }
        } else {
            append o "<polygon points='[expr {$xa+2}],[expr {($y0+$y1)/2}] [expr {$xa+5}],$y0 [expr {$xb-5}],$y0 [expr {$xb-2}],[expr {($y0+$y1)/2}] [expr {$xb-5}],$y1 [expr {$xa+5}],$y1' fill='#e8eefb' stroke='#12285a'/>\n"
            if {($xb-$xa) > 14} { append o "<text x='[expr {($xa+$xb)/2}]' y='[expr {($y0+$y1)/2+4}]' text-anchor='middle'>$v</text>\n" }
        }
        incr k
    }
    incr row
}
set ny [expr {$top + $n*$rowh + 44}]
foreach nt [split $notes |] { if {$nt ne ""} { append o "<text x='$lm' y='$ny' fill='#c0392b'>$nt</text>\n" ; incr ny 18 } }
append o "</svg>\n"
set fo [open $outf w] ; puts -nonewline $fo $o ; close $fo
