# generic runner:  tclsh route_design.tcl <design>      design = base8 | simd8
set design [lindex $argv 0]
source adder8.tcl
source emit.tcl
build_adder8 [expr {$design eq "simd8"}]
lassign [place_rows] pos rowx
puts "$design: instances [llength $INSTS]"
dict for {r x} $rowx { puts "row $r width [expr {$x-$XSTART}] lambda" }
set nets [collect_nets $pos]
set xmax 0 ; set ymin 1000000 ; set ymax -1000000
dict for {n ps} $nets { foreach p $ps { lassign $p x y ; if {$x>$xmax} {set xmax $x} ; if {$y>$ymax} {set ymax $y} ; if {$y<$ymin} {set ymin $y} } }
set xmax [expr {(($xmax+36)/12)*12}] ; set xmin 0 ; set ymin [expr {(($ymin-24)/12)*12}] ; set ymax [expr {$ymax+24}]
puts "nets: [dict size $nets]   grid x 0..$xmax y $ymin..$ymax"
set t0 [clock milliseconds]
lassign [route $nets $xmin $xmax $ymin $ymax] res failed W H
puts "routed [dict size $res] nets in [expr {[clock milliseconds]-$t0}] ms ; failed: $failed"
set len3 0 ; set len4 0 ; set vias 0 ; set N [expr {$W*$H}]
dict for {n segs} $res { foreach s $segs { lassign $s u v ; if {($u>=$N) != ($v>=$N)} { incr vias } elseif {$u >= $N} { incr len4 } else { incr len3 } } }
puts "wire length: metal3 [expr {$len3*12}] lambda, metal4 [expr {$len4*12}] lambda, vias $vias"
emit_draw ${design}_draw.tcl $design $pos $rowx $res $W $H $xmin $ymin $nets
set ports "a0 a1 a2 a3 a4 a5 a6 a7 b0 b1 b2 b3 b4 b5 b6 b7 cin [expr {$design eq {simd8} ? {mode} : {}}] clk q0 q1 q2 q3 q4 q5 q6 q7 [expr {$design eq {simd8} ? {qlo} : {}}] qc vdd"
set sf [open ${design}_sch.sub w]
puts $sf ".subckt ${design}sch $ports"
puts -nonewline $sf [spice_netlist [dict create {*}[array get SPECS]]]
puts $sf ".ends ${design}sch"
close $sf
puts "wrote ${design}_draw.tcl and ${design}_sch.sub"