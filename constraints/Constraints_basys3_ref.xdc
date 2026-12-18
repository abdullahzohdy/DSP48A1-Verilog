## Clock signal
set_property -dict { PACKAGE_PIN W5   IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## Switches
set_property -dict { PACKAGE_PIN V17  IOSTANDARD LVCMOS33 } [get_ports rst]
set_property -dict { PACKAGE_PIN V16  IOSTANDARD LVCMOS33 } [get_ports SS_n]
set_property -dict { PACKAGE_PIN W16  IOSTANDARD LVCMOS33 } [get_ports MOSI]

## LED
set_property -dict { PACKAGE_PIN U16  IOSTANDARD LVCMOS33 } [get_ports MISO]