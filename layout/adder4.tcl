# 4-bit CLA adder with input/output TSPC registers (Fig. 1(i) of the handout): netlist, placement, routing  (tclsh adder4.tcl)
source gen.tcl
source chip.tcl
array set SPECS {
  inv_x2 {spec_inv 10 20} inv_x15 {spec_inv 8 15} nand2 {spec_nand2 15 15} nor2_t {spec_nor2 8 30} nor2_o {spec_nor2 10 40}
  aoi21 {spec_aoi21} oai21 {spec_oai21} aoi22 {spec_aoi22} aoi321h {spec_aoi321h} tspc {spec_tspc}
}
proc xor2 {name row a b y {neg 0}} {
    inst ${name}_ia inv_x15 $row [list A $a Y ${name}.an] ; inst ${name}_ib inv_x15 $row [list A $b Y ${name}.bn]
    if {$neg} { inst ${name}_x aoi22 $row [list A $a B ${name}.bn C ${name}.an D $b Y $y] } else { inst ${name}_x aoi22 $row [list A $a B $b C ${name}.an D ${name}.bn Y $y] }
}
proc build_adder4 {} {
    global INSTS ; set INSTS {}
    # row 0: input registers (TSPC inverts the data)
    inst fc  tspc 0 {D cin CLK clk Q c0}
    for {set i 0} {$i < 4} {incr i} {
        inst fa$i tspc 0 [list D a$i CLK clk Q x$i] ; inst fb$i tspc 0 [list D b$i CLK clk Q y$i]
    }
    # row 1: propagate / generate / transmit
    for {set i 0} {$i < 4} {incr i} {
        inst g$i nand2 1 [list A x$i B y$i Y gn$i] ; inst t$i nor2_t 1 [list A x$i B y$i Y tn$i]
        xor2 p$i 1 x$i y$i p$i
    }
    # row 2: carry look-ahead
    inst cn0  inv_x2 2 {A c0 Y cn0}
    inst c1   oai21 2 {A tn0 B cn0 C gn0 Y c1}
    inst g01  oai21 2 {A tn1 B gn0 C gn1 Y g01}  ; inst t01 nor2_o 2 {A tn1 B tn0 Y t01}
    inst g21  oai21 2 {A tn2 B gn1 C gn2 Y g21}  ; inst t21 nor2_o 2 {A tn2 B tn1 Y t21}
    inst g23  oai21 2 {A tn3 B gn2 C gn3 Y g23}  ; inst t23 nor2_o 2 {A tn3 B tn2 Y t23}
    inst c2n  aoi21 2 {A t01 B c0 C g01 Y c2n}   ; inst c3n aoi21 2 {A t21 B c1 C g21 Y c3n}
    inst c4na aoi321h 2 {A g23 B t23 C g01 D t23 E t01 F c0 Y c4n} ; inst c4nb aoi321h 2 {A g23 B t23 C g01 D t23 E t01 F c0 Y c4n}
    inst c4   inv_x2 2 {A c4n Y c4}
    # row 3: sum bits and output registers
    xor2 s0 3 p0 c0  s0 ; inst fs0 tspc 3 {D s0 CLK clk Q q0}
    xor2 s1 3 p1 c1  s1 ; inst fs1 tspc 3 {D s1 CLK clk Q q1}
    xor2 s2 3 p2 c2n s2 1 ; inst fs2 tspc 3 {D s2 CLK clk Q q2}
    xor2 s3 3 p3 c3n s3 1 ; inst fs3 tspc 3 {D s3 CLK clk Q q3}
    inst fco tspc 3 {D c4 CLK clk Q qc}
}
