# Pmod B outputs, 4-bit adder
set_property -dict {PACKAGE_PIN B15 IOSTANDARD LVCMOS33} [get_ports {pm_sum[0]}]
set_property -dict {PACKAGE_PIN A15 IOSTANDARD LVCMOS33} [get_ports {pm_sum[1]}]
set_property -dict {PACKAGE_PIN B16 IOSTANDARD LVCMOS33} [get_ports {pm_sum[2]}]
set_property -dict {PACKAGE_PIN A16 IOSTANDARD LVCMOS33} [get_ports {pm_sum[3]}]
set_property -dict {PACKAGE_PIN B17 IOSTANDARD LVCMOS33} [get_ports pm_cout]
set_property -dict {PACKAGE_PIN A17 IOSTANDARD LVCMOS33} [get_ports pm_clk]
set_property -dict {PACKAGE_PIN C17 IOSTANDARD LVCMOS33} [get_ports pm_cin]
set_property -dict {PACKAGE_PIN B18 IOSTANDARD LVCMOS33} [get_ports pm_cout_comb]
