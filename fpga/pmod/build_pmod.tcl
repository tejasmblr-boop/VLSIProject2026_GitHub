# run from the fpga folder:  vivado -mode batch -source pmod/build_pmod.tcl
foreach {top key} {top_cla4_pmod cla4 top_simd8_pmod simd8} {
    set out "pmod/out/$key"; file mkdir $out
    create_project -in_memory -part xc7s50csga324-1
    read_verilog [list rtl/cla4.v rtl/cla4_reg.v rtl/simd_add8.v rtl/simd_add8_reg.v pmod/top_pmod.v]
    synth_design -top $top -part xc7s50csga324-1
    # board pins: only the lines whose port exists in this design
    set f [open boolean_pins.xdc r]; set lines [split [read $f] "\n"]; close $f
    foreach l $lines {
        if {[regexp {get_ports \{([^\}]+)\}} $l -> p]} { if {[llength [get_ports -quiet $p]] == 0} continue }
        if {[string match "set_property*" [string trim $l]]} { eval $l }
    }
    read_xdc pmod/pmod_common.xdc
    read_xdc pmod/pmod_$key.xdc
    foreach f [list pmod/pmod_common.xdc pmod/pmod_$key.xdc] { source $f }
    opt_design ; place_design ; route_design
    report_timing_summary -max_paths 3 -file $out/timing.rpt
    report_utilization -file $out/util.rpt
    report_drc -file $out/drc.rpt
    # delay from the stimulus flip-flop to the two probe pins: their difference is what the DSO should show
    set ff [get_cells -hier -filter {NAME =~ *stim_reg[9]}]
    foreach port {pm_cin pm_cout_comb} {
        set p [get_timing_paths -from $ff -to [get_ports $port] -max_paths 1]
        if {[llength $p]} { puts "PROBE $key $port datapath_ns [get_property DATAPATH_DELAY $p]"
            report_timing -from $ff -to [get_ports $port] -file $out/path_$port.rpt }
        set q [get_timing_paths -from $ff -to [get_ports $port] -max_paths 1 -delay_type min]
        if {[llength $q]} { puts "PROBE_MIN $key $port datapath_ns [get_property DATAPATH_DELAY $q]" }
    }
    foreach port [lsort [get_ports {ext_clk ext_cin pm_*}]] { puts "PINMAP $key $port [get_property PACKAGE_PIN $port]" }
    write_bitstream -force pmod/${top}.bit
    puts "BUILD_DONE $key"
    close_project
}
