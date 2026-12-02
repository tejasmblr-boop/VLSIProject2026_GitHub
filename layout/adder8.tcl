# 8-bit adders for Part II: baseline (direct carry) and SIMD-reconfigurable (carry-gating NAND on the inter-block carry)
source gen.tcl
source chip.tcl
array set SPECS {
  inv_x2 {spec_inv 10 20} inv_x15 {spec_inv 8 15} nand2 {spec_nand2 15 15} nand2_g {spec_nand2 20 20} nor2_t {spec_nor2 8 30} nor2_o {spec_nor2 10 40}
  aoi21 {spec_aoi21} oai21 {spec_oai21} aoi22 {spec_aoi22} aoi321h {spec_aoi321h} tspc {spec_tspc}
}
proc xor2 {name row a b y {neg 0}} {
    inst ${name}_ia inv_x15 $row [list A $a Y ${name}.an] ; inst ${name}_ib inv_x15 $row [list A $b Y ${name}.bn]
    if {$neg} { inst ${name}_x aoi22 $row [list A $a B ${name}.bn C ${name}.an D $b Y $y] } else { inst ${name}_x aoi22 $row [list A $a B $b C ${name}.an D ${name}.bn Y $y] }
}
# 4-bit CLA core (inverted-domain operands x,y,c0 from the input registers); carries are produced in the raw polarity
proc core4 {p rp rc rs xs ys c0 ss c4n c4} {
    for {set i 0} {$i < 4} {incr i} {
        set x [lindex $xs $i] ; set y [lindex $ys $i]
        inst ${p}g$i nand2 $rp [list A $x B $y Y ${p}gn$i] ; inst ${p}t$i nor2_t $rp [list A $x B $y Y ${p}tn$i] ; xor2 ${p}p$i $rp $x $y ${p}p$i
    }
    inst ${p}cn0 inv_x2 $rc [list A $c0 Y ${p}cn0]
    inst ${p}c1  oai21 $rc [list A ${p}tn0 B ${p}cn0 C ${p}gn0 Y ${p}c1]
    inst ${p}g01 oai21 $rc [list A ${p}tn1 B ${p}gn0 C ${p}gn1 Y ${p}g01] ; inst ${p}t01 nor2_o $rc [list A ${p}tn1 B ${p}tn0 Y ${p}t01]
    inst ${p}g21 oai21 $rc [list A ${p}tn2 B ${p}gn1 C ${p}gn2 Y ${p}g21] ; inst ${p}t21 nor2_o $rc [list A ${p}tn2 B ${p}tn1 Y ${p}t21]
    inst ${p}g23 oai21 $rc [list A ${p}tn3 B ${p}gn2 C ${p}gn3 Y ${p}g23] ; inst ${p}t23 nor2_o $rc [list A ${p}tn3 B ${p}tn2 Y ${p}t23]
    inst ${p}c2n aoi21 $rc [list A ${p}t01 B $c0 C ${p}g01 Y ${p}c2n] ; inst ${p}c3n aoi21 $rc [list A ${p}t21 B ${p}c1 C ${p}g21 Y ${p}c3n]
    foreach h {a b} { inst ${p}c4n$h aoi321h $rc [list A ${p}g23 B ${p}t23 C ${p}g01 D ${p}t23 E ${p}t01 F $c0 Y $c4n] }
    inst ${p}c4 inv_x2 $rc [list A $c4n Y $c4]
    xor2 ${p}s0 $rs ${p}p0 $c0 [lindex $ss 0] ; xor2 ${p}s1 $rs ${p}p1 ${p}c1 [lindex $ss 1]
    xor2 ${p}s2 $rs ${p}p2 ${p}c2n [lindex $ss 2] 1 ; xor2 ${p}s3 $rs ${p}p3 ${p}c3n [lindex $ss 3] 1
}
proc build_adder8 {simd} {
    global INSTS ; set INSTS {}
    set xl {} ; set yl {} ; set xh {} ; set yh {}
    for {set i 0} {$i < 8} {incr i} { inst fa$i tspc 0 [list D a$i CLK clk Q x$i] ; inst fb$i tspc 1 [list D b$i CLK clk Q y$i] }
    inst fc tspc 0 {D cin CLK clk Q c0}
    if {$simd} { inst fm tspc 0 {D mode CLK clk Q modeb} }
    for {set i 0} {$i < 4} {incr i} { lappend xl x$i ; lappend yl y$i ; lappend xh x[expr {$i+4}] ; lappend yh y[expr {$i+4}] }
    core4 L_ 2 4 6 $xl $yl c0 {sl0 sl1 sl2 sl3} c4n_l c4_l
    if {$simd} {
        inst gate nand2_g 5 {A c4n_l B modeb Y c0h} ; set c0h c0h             ;# c0h = carry' OR mode in the inverted domain = gated carry
    } else { set c0h c4_l }
    core4 H_ 3 5 7 $xh $yh $c0h {sh0 sh1 sh2 sh3} c4n_h c4_h
    for {set i 0} {$i < 4} {incr i} { inst fsl$i tspc 6 [list D sl$i CLK clk Q q$i] ; inst fsh$i tspc 7 [list D sh$i CLK clk Q q[expr {$i+4}]] }
    if {$simd} { inst fcl tspc 6 {D c4_l CLK clk Q qlo} }
    inst fch tspc 7 {D c4_h CLK clk Q qc}
}