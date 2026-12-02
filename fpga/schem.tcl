set top [lindex $argv 0]
file mkdir out/pics
read_verilog [glob rtl/cla4.v rtl/cla4_reg.v rtl/simd_add8.v rtl/add8_baseline.v rtl/simd_add8_reg.v rtl/add8_baseline_reg.v rtl/top_cla4.v rtl/top_simd8.v]
synth_design -top $top -part xc7s50csga324-1
write_schematic -format pdf -orientation landscape -force out/pics/${top}_synth_schematic.pdf
puts "SCHEM_DONE $top"
exit