tech load SCN6M_DEEP.09.tech27
load toptest ; select top cell ; erase *
getcell inv_x2 child 0 0 parent 240 192
getcell nand2 child 0 0 parent 0 0
select cell
puts "SEL [what -list]"
box 0 0 0 0
puts "bb [box values]"
select top cell
puts "TOPBB [cellname list instances]"
save toptest
extract all ; ext2spice lvs ; ext2spice -o toptest.spice
quit