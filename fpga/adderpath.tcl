set top [lindex $argv 0] ; set per 10.0
read_verilog [glob rtl/cla4.v rtl/cla4_reg.v rtl/simd_add8.v rtl/add8_baseline.v rtl/simd_add8_reg.v rtl/add8_baseline_reg.v rtl/top_cla4.v rtl/top_simd8.v]
synth_design -top $top -part xc7s50csga324-1
read_xdc boolean_pins.xdc
create_clock -period $per -name clk [get_ports clk]
set_false_path -from [get_ports -quiet {sw[*] btn[*]}]
set_false_path -to   [get_ports -quiet {led[*]}]
opt_design ; place_design ; route_design
set src [get_cells -hier -filter {NAME =~ *_q_reg* || NAME =~ *cin_q_reg*}]
set dst [get_cells -hier -filter {NAME =~ *sum_reg* || NAME =~ *cout*_reg*}]
puts "ADDERPATH src=[llength $src] dst=[llength $dst]"
report_timing -from $src -to $dst -max_paths 1 -file out/adder_path_$top.rpt
puts "ADDER_DONE $top"
exit