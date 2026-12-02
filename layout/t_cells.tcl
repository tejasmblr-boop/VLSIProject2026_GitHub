tech load SCN6M_DEEP.09.tech27
source gen.tcl
proc chk {name} { drc on; drc check; drc catchup; puts "DRC $name : [drc listall count]"; box 0 0 0 0; for {set i 0} {$i<4} {incr i} { drc find; puts "ERRAT [box values]"; puts [drc why] } }
set cells {inv_x2 {spec_inv 10 20} inv_x15 {spec_inv 8 15} nand2 {spec_nand2 15 15} nor2_t {spec_nor2 8 30} nor2_o {spec_nor2 10 40} aoi21 {spec_aoi21} oai21 {spec_oai21} aoi22 {spec_aoi22} aoi321h {spec_aoi321h} tspc {spec_tspc}}
foreach {n s} $cells { set r [build_cell $n [eval $s]]; puts "BUILT $r"; chk $n }
quit