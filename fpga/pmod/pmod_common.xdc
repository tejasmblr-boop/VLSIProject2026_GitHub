# Pmod pin numbers from the Real Digital Boolean Board reference manual (expansion connectors figure).
# Board clock, switches, buttons and LEDs come from ../boolean_pins.xdc
create_clock -period 10.000 -name clk     [get_ports clk]
create_clock -period 10.000 -name ext_clk [get_ports ext_clk]
set_clock_groups -asynchronous -group [get_clocks clk] -group [get_clocks ext_clk]
set_false_path -from [get_ports -quiet {sw[*] btn[*] ext_cin}]
set_false_path -to   [get_ports -quiet {led[*] pm_*}]

# Pmod A : inputs
set_property -dict {PACKAGE_PIN B13 IOSTANDARD LVCMOS33 PULLDOWN true} [get_ports ext_clk]
set_property -dict {PACKAGE_PIN A13 IOSTANDARD LVCMOS33 PULLDOWN true} [get_ports ext_cin]
# B13 is not a clock-capable pin; acceptable for a slow bench clock
set_property CLOCK_DEDICATED_ROUTE FALSE [get_nets ext_clk_IBUF]
