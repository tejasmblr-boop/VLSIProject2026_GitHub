tech load SCN6M_DEEP.09.tech27
proc R {layer x1 y1 x2 y2} { box $x1 $y1 $x2 $y2; paint $layer }
proc newcell {name} { load $name; select top cell; erase * }
proc chk {name} { drc on; drc check; drc catchup; puts "TEST $name : [drc listall count]"; box 0 0 0 0; for {set i 0} {$i<3} {incr i} { drc find; set w [drc why]; if {$w!=""} {puts "   why: $w"} } }
# A poly spacing
foreach g {2 3} { newcell tA$g; R polysilicon 0 0 2 20; R polysilicon [expr 2+$g] 0 [expr 4+$g] 20; chk tA$g }
# B polycontact next to a poly line
foreach g {2 3 4} { newcell tB$g; R polysilicon 0 0 2 20; R polycontact [expr 2+$g] 8 [expr 6+$g] 12; chk tB$g }
# C poly contact on its own column then a second poly column (spacing to pad)
foreach g {2 3} { newcell tC$g; R polysilicon 0 0 2 30; R polycontact -1 10 3 14; R polysilicon [expr 3+$g] 0 [expr 5+$g] 30; chk tC$g }
# D m2: width 3, spacing 2/3 ; via pads
foreach g {2 3} { newcell tD$g; R metal2 0 0 3 20; R metal2 [expr 3+$g] 0 [expr 6+$g] 20; chk tD$g }
foreach g {2 3} { newcell tE$g; R metal3 0 0 3 20; R metal3 [expr 3+$g] 0 [expr 6+$g] 20; chk tE$g }
foreach g {2 3} { newcell tF$g; R metal4 0 0 3 20; R metal4 [expr 3+$g] 0 [expr 6+$g] 20; chk tF$g }
newcell tG; R m2contact 0 0 4 4; R m2contact 7 0 11 4; chk tG
newcell tH; R m123contact 0 0 4 4; R metal2 0 4 3 20; chk tH
newcell tI; R m234contact 0 0 4 4; chk tI
newcell tJ; R m2contact 0 0 4 4; R m3contact 0 8 4 12; R m4contact 0 16 4 20; chk tJ
# K: m1 pad via stack on top of a polycontact
newcell tK; R polysilicon 0 0 2 20; R polycontact -1 8 3 12; R m2contact -1 8 3 12; chk tK
# L: polycontact then m1 stub then m2contact beside
newcell tL; R polysilicon 0 0 2 20; R polycontact -1 8 3 12; R metal1 3 9 8 12; R m2contact 8 8 12 12; chk tL
# M: ndiffusion strip spacing, diff-to-diff 3 / 2
foreach g {2 3} { newcell tM$g; R ndiffusion 0 0 10 5; R ndiffusion 0 [expr 5+$g] 10 [expr 10+$g]; chk tM$g }
# N: poly end-cap beyond diffusion and poly to diffusion spacing
newcell tN; R ndiffusion 0 0 10 5; R polysilicon 12 0 14 5; chk tN
newcell tO; R ndiffusion 0 0 10 5; R polysilicon 3 -2 5 7; chk tO
newcell tO2; R ndiffusion 0 0 10 5; R polysilicon 3 -1 5 6; chk tO2
quit