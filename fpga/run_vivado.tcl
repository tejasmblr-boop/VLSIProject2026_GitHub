# batch flow:  vivado -mode batch -source run_vivado.tcl -tclargs <top> <clock period ns>
set top [lindex $argv 0] ; set per [lindex $argv 1]
set out "out/${top}_${per}"; file mkdir $out
read_verilog [glob rtl/cla4.v rtl/cla4_reg.v rtl/simd_add8.v rtl/add8_baseline.v rtl/simd_add8_reg.v rtl/add8_baseline_reg.v rtl/top_cla4.v rtl/top_simd8.v]
synth_design -top $top -part xc7s50csga324-1
read_xdc boolean_pins.xdc
create_clock -period $per -name clk [get_ports clk]
# only the register-to-register paths are of interest (switches/buttons/LEDs are asynchronous to the clock)
set_false_path -from [get_ports -quiet {sw[*] btn[*]}]
set_false_path -to   [get_ports -quiet {led[*]}]
report_utilization -file $out/synth_utilization.rpt
write_verilog -force -mode funcsim $out/${top}_synth_funcsim.v
opt_design ; place_design ; route_design
report_utilization -file $out/impl_utilization.rpt
report_timing_summary -max_paths 5 -file $out/impl_timing.rpt
report_timing -from [all_registers] -to [all_registers] -max_paths 3 -sort_by slack -file $out/impl_paths.rpt
report_power -file $out/impl_power.rpt
report_drc -file $out/drc.rpt
write_verilog -force -mode timesim -sdf_anno true $out/${top}_impl_timesim.v
write_sdf -force $out/${top}_impl.sdf
write_bitstream -force $out/${top}.bit
puts "VIVADO_DONE $top $per"
exit
