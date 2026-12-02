# Leaf-cell verification (run with tclsh in the layout directory, after run_cells.sh):
#   * the schematic netlist is generated from the SAME spec the layout is drawn from (cells_lay.sub)
#   * the extracted netlist (with parasitics) is wrapped as a subcircuit and compared with the truth table and with the schematic
#   * delay comparison (schematic vs extracted layout) for a canonical transition of each cell
source gen.tcl
set cells {
  inv_x2   {spec_inv 10 20}     {expr {!$a}}
  inv_x15  {spec_inv 8 15}      {expr {!$a}}
  nand2    {spec_nand2 15 15}   {expr {!($a && $b)}}
  nand2_g  {spec_nand2 20 20}   {expr {!($a && $b)}}
  nor2_t   {spec_nor2 8 30}     {expr {!($a || $b)}}
  nor2_o   {spec_nor2 10 40}    {expr {!($a || $b)}}
  aoi21    {spec_aoi21}         {expr {!(($a && $b) || $c)}}
  oai21    {spec_oai21}         {expr {!(($a || $b) && $c)}}
  aoi22    {spec_aoi22}         {expr {!(($a && $b) || ($c && $d))}}
  aoi321h  {spec_aoi321h}       {expr {!($a || ($b && $c) || ($d && $e && $f))}}
  tspc     {spec_tspc}          SEQ
}
# transition used for the delay table: {toggled input, other inputs held at}
array set DELAYSET {inv_x2 {a {}} inv_x15 {a {}} nand2 {a {b 1}} nand2_g {a {b 1}} nor2_t {a {b 0}} nor2_o {a {b 0}} aoi21 {a {b 1 c 0}} oai21 {a {b 0 c 1}} aoi22 {a {b 1 c 0 d 0}} aoi321h {d {a 0 b 0 c 0 e 1 f 1}}}

proc run_ng {deck} { return [catch {exec ngspice -b $deck} out] ; }
proc ng {deck} { catch {exec ngspice -b $deck 2>@1} out ; return $out }
proc meas_val {out name} { if {[regexp -line "^$name\\s*=\\s*(\[-+0-9.eE\]+)" $out -> v]} { return $v } ; return "" }

# wrap the extracted netlist as a subcircuit: ports = lower-case pin labels + Vdd ; duplicate pins of one net are tied with 0 V sources
proc wrap_ext {cell} {
    set pins {} ; set bynet [dict create]
    set pf [open ${cell}.pins] ; gets $pf hdr
    while {[gets $pf l] >= 0} { lassign $l tag lab net x y ; lappend pins $lab ; dict lappend bynet $net $lab }
    close $pf
    # ports in the order of the schematic subcircuit (spec pins first), then any extra labels
    set sp [dict get [eval $::SPECOF($cell)] pins] ; set ord {}
    foreach p $sp { lappend ord $p } ; foreach p $pins { if {[lsearch $ord $p] < 0} { lappend ord $p } } ; set pins $ord
    set ef [open ${cell}_ext.spice] ; set body {}
    while {[gets $ef l] >= 0} {
        if {[string match ".global*" $l] || [string match ".end" $l] || [string match "*NGSPICE*" $l]} continue
        regsub -all {w_[a-z0-9_]+#} $l Vdd l
        regsub -all { nfet } $l { CMOSN } l ; regsub -all { pfet } $l { CMOSP } l
        if {[regexp {^C\S+ (\S+) (\S+) } $l -> n1 n2]} { regsub -all {\mGnd\M} $n1 0 n1 ; regsub -all {\mGnd\M} $n2 0 n2 ; if {$n1 eq $n2} continue }      ;# drop capacitors that became self-capacitors after the well was tied to Vdd
        lappend body $l
    }
    close $ef
    set s ".subckt ${cell}_x [string tolower [join $pins { }]] Vdd\n"
    foreach l $body { regsub -all {\mGnd\M} $l 0 l ; append s "$l\n" }
    set k 0
    dict for {net labs} $bynet { for {set i 1} {$i < [llength $labs]} {incr i} { incr k ; append s "Vtie$k [string tolower [lindex $labs 0]] [string tolower [lindex $labs $i]] 0\n" } }
    append s ".ends ${cell}_x\n"
    return [list $s $pins]
}

foreach {name specproc fn} $cells { set SPECOF($name) $specproc }
set sub [open cells_lay.sub w] ; puts $sub "* generated from gen.tcl specs (integer-lambda widths, L=0.18u)"
foreach {name specproc fn} $cells { puts $sub [spice_cell $name [eval $specproc]] }
close $sub
set subx [open cells_ext.sub w]
foreach {name specproc fn} $cells { lassign [wrap_ext $name] txt pins ; puts $subx $txt }
close $subx

set report {}
proc seqcheck {name} {
    lassign [wrap_ext $name] txt ports
    set bits {1 0 0 1 1 0 1 0 1 1 0 0 0 1 0 1 1 0 1 1} ; set nb [llength $bits]
    set extra {} ; foreach p [lrange $ports 3 end] { lappend extra nc_[string tolower $p] }
    set pw "0 [expr {[lindex $bits 0]*1.8}]" ; set prev [lindex $bits 0]
    for {set k 1} {$k < $nb} {incr k} { set b [lindex $bits $k] ; if {$b != $prev} { append pw " [expr {2*$k-0.5}]n [expr {$prev*1.8}] [expr {2*$k-0.45}]n [expr {$b*1.8}]" ; set prev $b } }
    set d "* sequential check $name\n.include TSMC_180nm.txt\n.include cells_lay.sub\n.include cells_ext.sub\nVdd vdd 0 1.8\nVd d 0 pwl($pw)\nVc clk 0 pulse(0 1.8 0.5n 50p 50p 1n 2n)\n"
    append d "Xs d clk qs vdd $name\nXl d clk ql $extra vdd ${name}_x\n"
    # ports of the wrapper: d clk q extras... vdd -> rebuild the instance line with the right order
    set d [string map [list "Xl d clk ql $extra vdd ${name}_x" "Xl d clk ql [join $extra { }] vdd ${name}_x"] $d]
    append d "Cs qs 0 5f\nCl ql 0 5f\n.tran 5p [expr {2.0*$nb+1}]n 0 10p\n"
    for {set k 0} {$k < $nb} {incr k} { set t [expr {0.5+2*$k+0.9}] ; append d ".meas tran qs$k find v(qs) at=${t}n\n.meas tran ql$k find v(ql) at=${t}n\n" }
    append d ".meas tran tcqh trig v(clk) val=0.9 rise=3 targ v(ql) val=0.9 cross=3\n.meas tran tcqs trig v(clk) val=0.9 rise=3 targ v(qs) val=0.9 cross=3\n.end\n"
    set fh [open tb_${name}_seq.sp w] ; puts -nonewline $fh $d ; close $fh
    set o [ng tb_${name}_seq.sp] ; set errE 0 ; set errS 0
    for {set k 0} {$k < $nb} {incr k} {
        set exp [expr {![lindex $bits $k]}] ; foreach {tag var} {S qs L ql} {
            set v [meas_val $o $var$k] ; set bad [expr {$v eq "" || ($exp && $v < 1.2) || (!$exp && $v > 0.6)}]
            if {$bad} { if {$tag eq "S"} { incr errS } else { incr errE } } } }
    return "$name  sequential (20 cycles, Q = NOT D at the rising edge): schematic errors $errS, layout errors $errE ; ports [llength $ports]"
}
foreach {name specproc fn} $cells {
    set spec [eval $specproc] ; set pins [dict get $spec pins] ;
    if {$fn eq "SEQ"} { set r [seqcheck $name] ; puts $r ; lappend report $r ; continue }
 set ins [lrange $pins 0 end-1] ; set n [llength $ins]
    set vars {a b c d e f} ; set nv [expr {1 << $n}]
    # ---- functional deck: exhaustive vectors, 1 ns each
    set d "* functional check $name\n.include TSMC_180nm.txt\n.include cells_lay.sub\n.include cells_ext.sub\nVdd vdd 0 1.8\n"
    for {set k 0} {$k < $n} {incr k} {
        set pw "0 0" ; set last 0
        for {set v 0} {$v < $nv} {incr v} { set bit [expr {($v >> $k) & 1}] ; if {$bit != $last} { append pw " [expr {$v*1.0+0.0}]n [expr {$last*1.8}] [expr {$v*1.0+0.05}]n [expr {$bit*1.8}]" ; set last $bit } }
        append d "Vi$k i$k 0 pwl($pw)\n"
    }
    set il {} ; for {set k 0} {$k < $n} {incr k} { lappend il i$k }
    append d "Xs $il ys vdd $name\nXl $il yl vdd ${name}_x\nCs ys 0 5f\nCl yl 0 5f\n.tran 5p [expr {$nv*1.0}]n 0 10p\n"
    append d "Bchk chk 0 V = (abs(V(ys)-V(yl))>0.6 \\&\\& (time*1e9-floor(time*1e9))>0.8) ? 1 : 0\n"
    regsub -all {\\&} $d {\&} d
    append d ".meas tran nbad integ v(chk) from=0 to=[expr {$nv*1.0}]n\n"
    for {set v 0} {$v < $nv} {incr v} { append d ".meas tran vl$v find v(yl) at=[expr {$v+0.95}]n\n" }
    append d ".end\n"
    set fh [open tb_${name}_func.sp w] ; puts -nonewline $fh $d ; close $fh
    set out [ng tb_${name}_func.sp]
    set nbad [meas_val $out nbad] ; set wrong 0
    for {set v 0} {$v < $nv} {incr v} {
        for {set k 0} {$k < $n} {incr k} { set [lindex $vars $k] [expr {($v >> $k) & 1}] }
        set exp [eval $fn] ; set got [meas_val $out vl$v]
        if {$got eq "" || ($exp && $got < 1.2) || (!$exp && $got > 0.6)} { incr wrong }
    }
    # ---- delay deck: schematic and layout, 10 fF load
    lassign $DELAYSET($name) tog others
    set dl {}
    foreach kind {sch lay} {
        set dd "* delay $name $kind\n.include TSMC_180nm.txt\n.include cells_lay.sub\n.include cells_ext.sub\nVdd vdd 0 1.8\n"
        set conn {}
        for {set k 0} {$k < $n} {incr k} {
            set pn [string tolower [lindex $ins $k]] ; set nm in_$pn
            if {$pn eq $tog} { append dd "V$pn $nm 0 pulse(0 1.8 0.5n 50p 50p 1n 2n)\n" } else { append dd "V$pn $nm 0 [expr {[dict get $others $pn]*1.8}]\n" }
            lappend conn $nm
        }
        set dut $name ; if {$kind ne "sch"} { set dut ${name}_x }
        append dd "X1 $conn y vdd $dut\nCl y 0 10f\n.tran 2p 4n 0 10p\n"
        append dd ".meas tran tphl trig v(in_$tog) val=0.9 rise=1 targ v(y) val=0.9 fall=1\n.meas tran tplh trig v(in_$tog) val=0.9 fall=1 targ v(y) val=0.9 rise=1\n.end\n"
        set fh [open tb_${name}_$kind.sp w] ; puts -nonewline $fh $dd ; close $fh
        set o [ng tb_${name}_$kind.sp] ; lappend dl [meas_val $o tphl] [meas_val $o tplh]
    }
    lassign $dl hs ls hl ll
    # extracted device count / widths
    set ex [exec grep -c {^M} ${name}_ext.spice] ; set exp_n [llength [regexp -all -inline {^M[np]} [spice_cell $name $spec]]]
    set nsp [llength [regexp -all -inline -line {^M[np]} [spice_cell $name $spec]]]
    lappend report [format "%-8s devices %2d/%2d  truth-table errors %d  schematic-vs-layout mismatch windows %s | tpHL %.1f->%.1f ps (%+.1f%%)  tpLH %.1f->%.1f ps (%+.1f%%)" $name $ex $nsp $wrong $nbad [expr {$hs*1e12}] [expr {$hl*1e12}] [expr {100*($hl/$hs-1)}] [expr {$ls*1e12}] [expr {$ll*1e12}] [expr {100*($ll/$ls-1)}]]
    puts [lindex $report end] ; flush stdout
}
set fh [open cellcheck_report.txt w] ; foreach l $report { puts $fh $l } ; close $fh
