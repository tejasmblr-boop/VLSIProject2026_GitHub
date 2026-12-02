tech load SCN6M_DEEP.09.tech27
proc R {layer x1 y1 x2 y2} { box $x1 $y1 $x2 $y2; paint $layer }
proc T {name body} { load $name; select top cell; erase *; eval $body; save $name; drc on; drc check; drc catchup; puts "DRC $name [drc listall count]"; box 0 0 0 0; for {set i 0} {$i<3} {incr i} { drc find; puts "ERRAT [box values]"; puts [drc why] }; extract all; ext2spice lvs; ext2spice -o $name.spice }
# polycontact at the foot, metal1 link down to a separate m123contact stack
T s8 { R polysilicon 0 -2 2 30; R ndiffusion -6 10 8 20; R polycontact -2 -2 2 2; R metal1 -2 -9 2 -2; R m123contact -2 -14 3 -9; box 0 -12 1 -11; label PA center metal3; R ndcontact -6 10 -2 14; box -5 11 -4 12; label DD center metal1 }
# same but a m234contact stack on top (metal2-3-4) for the later router
T s9 { R polysilicon 0 -2 2 30; R ndiffusion -6 10 8 20; R polycontact -2 -2 2 2; R metal1 -2 -9 2 -2; R m123contact -2 -14 3 -9; R m234contact -2 -14 3 -9; box 0 -12 1 -11; label PA center metal4; R ndcontact -6 10 -2 14; box -5 11 -4 12; label DD center metal1 }
# m3 wire and m4 wire connection through m4contact
T s10 { R m123contact 0 0 5 5; R metal3 0 2 3 40; R m4contact 0 38 5 43; R metal4 0 40 40 43; box 1 3 2 4; label NA center metal3; box 20 41 21 42; label NB center metal4;  R metal2 -10 2 0 5 ; R ndiffusion 10 -20 20 -10; R ndcontact 10 -20 14 -16; box 11 -19 12 -18; label ND center metal1}
quit