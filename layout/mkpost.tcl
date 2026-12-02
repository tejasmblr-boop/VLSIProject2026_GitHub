# build the post-layout and the schematic testbenches from the existing schematic test (spice/adder/tb_func.sp) -- pure Tcl text processing
# primary node name -> top-level alias (equiv records of the flat .ext file)
proc alias_map {extf} {
    set m [dict create] ; set f [open $extf] ; set txt [read $f] ; close $f
    foreach l [split $txt \n] {
        if {![string match "equiv *" $l]} continue
        lassign $l tag p a ; if {[string first / $a] < 0 && ![string match *! $a]} { dict set m $p $a } elseif {[string first / $p] < 0 && [string first / $a] >= 0 && ![string match *! $p]} { dict set m $a $p }
    }
    return $m
}
proc wrap_flat {extfile subname ports} {
    set am [alias_map adder4_flat.ext]
    set ef [open $extfile] ; set body {}
    while {[gets $ef l] >= 0} {
        if {[string match ".global*" $l] || $l eq ".end" || [string index $l 0] eq "*" || $l eq ""} continue
        regsub -all { nfet } $l { CMOSN } l ; regsub -all { pfet } $l { CMOSP } l ; regsub -all {\mGnd\M} $l 0 l
        set nt {} ; foreach tk [split $l " "] { if {[dict exists $am $tk]} { lappend nt [dict get $am $tk] } else { lappend nt $tk } }
        set l [join $nt " "]
        lappend body $l
    }
    close $ef
    return ".subckt $subname $ports\n[join $body \n]\n.ends $subname\n"
}
set ports "a0 a1 a2 a3 b0 b1 b2 b3 cin clk q0 q1 q2 q3 qc Vdd"
set f [open adder4_lay.sub w] ; puts $f [wrap_flat adder4_ext.spice adder4lay $ports] ; close $f
proc mktb {src dst inc dut} {
    set sf [open $src] ; set s [read $sf] ; close $sf ; set out {}
    foreach l [split $s \n] {
        if {[string match ".include ../TSMC_180nm.txt" $l]} { lappend out ".include TSMC_180nm.txt" ; lappend out ".include $inc" ; continue }
        if {[string match ".include cells.sub" $l] || [string match ".include tspc.sub" $l] || [string match ".include cla4.sub" $l]} continue
        if {[string match ".param wn0*" $l] || [string match ".param mg=*" $l]} continue
        if {[string match "Xdut*" $l]} { lappend out "Xdut a0 a1 a2 a3 b0 b1 b2 b3 cin clk q0 q1 q2 q3 qc vdd $dut" ; continue }
        lappend out $l
    }
    set df [open $dst w] ; puts $df [join $out \n] ; close $df
}
proc mktb2 {src dst incs dut {map {}}} {
    set sf [open $src] ; set s [read $sf] ; close $sf ; set out {}
    foreach l [split $s \n] {
        if {[string match ".include ../TSMC_180nm.txt" $l]} { lappend out ".include TSMC_180nm.txt" ; foreach i $incs { lappend out ".include $i" } ; continue }
        if {[string match ".include cells.sub" $l] || [string match ".include tspc.sub" $l] || [string match ".include cla4.sub" $l]} continue
        if {[string match ".param wn0*" $l] || [string match ".param mg=*" $l]} continue
        if {[string match "Xdut*" $l]} { lappend out "Xdut a0 a1 a2 a3 b0 b1 b2 b3 cin clk q0 q1 q2 q3 qc vdd $dut" ; continue }
        lappend out [string map $map $l]
    }
    set df [open $dst w] ; puts $df [join $out \n] ; close $df
}
set schinc {cells_lay.sub adder4_sch.sub} ; set layinc {adder4_lay.sub}
set fm_lay [list "foreach Tv 7.3e-10 7.2e-10 7.1e-10 7.0e-10" "foreach Tv 1.3e-9 1.1e-9 1.0e-9 9.0e-10 8.0e-10 7.2e-10"]
foreach {k inc dut} [list sch $schinc adder4sch lay $layinc adder4lay] {
    mktb2 ../spice/adder/tb_func.sp tb4_func_$k.sp $inc $dut
    mktb2 ../spice/adder/tb_delay.sp tb4_delay_$k.sp $inc $dut
    mktb2 ../spice/adder/tb_power.sp tb4_power_$k.sp $inc $dut
    mktb2 ../spice/adder/tb_fmax_scan.sp tb4_fmax_$k.sp $inc $dut [expr {$k eq "lay" ? $fm_lay : {}}]
}
puts "testbenches written"