## Zybo Z7-10 audio codec pins

set_property -dict { PACKAGE_PIN R19 IOSTANDARD LVCMOS33 } [get_ports {ac_bclk_0}]
set_property -dict { PACKAGE_PIN R17 IOSTANDARD LVCMOS33 } [get_ports {AC_MCLK}]
set_property -dict { PACKAGE_PIN P18 IOSTANDARD LVCMOS33 } [get_ports {ac_muten_0}]
set_property -dict { PACKAGE_PIN R18 IOSTANDARD LVCMOS33 } [get_ports {ac_pbdat_0}]
set_property -dict { PACKAGE_PIN T19 IOSTANDARD LVCMOS33 } [get_ports {ac_pblrc_0}]

## Zybo audio codec I2C bus

set_property -dict { PACKAGE_PIN N18 IOSTANDARD LVCMOS33 } [get_ports {IIC_0_scl_io}]
set_property -dict { PACKAGE_PIN N17 IOSTANDARD LVCMOS33 } [get_ports {IIC_0_sda_io}]

# Intentional CDC paths between AXI and audio clock domains
set_clock_groups -asynchronous \
    -group [get_clocks clk_fpga_0] \
    -group [get_clocks clk_out1_step_sequencer_bd_clk_wiz_0_0]