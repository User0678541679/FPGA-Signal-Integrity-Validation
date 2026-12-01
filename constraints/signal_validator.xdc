
## System clock - 125 MHz
set_property -dict {PACKAGE_PIN K17 IOSTANDARD LVCMOS33} [get_ports sysclk]
create_clock -period 8.000 -name sys_clk -waveform {0.000 4.000} [get_ports sysclk]

## Onboard switches
set_property -dict {PACKAGE_PIN G15 IOSTANDARD LVCMOS33} [get_ports {sw[0]}]
set_property -dict {PACKAGE_PIN P15 IOSTANDARD LVCMOS33} [get_ports {sw[1]}]

## Reset button - BTN0
set_property -dict {PACKAGE_PIN K18 IOSTANDARD LVCMOS33} [get_ports reset]

## Transmitter - JE pin 1
set_property -dict {PACKAGE_PIN V12 IOSTANDARD LVCMOS33} [get_ports tx]
set_property DRIVE 8 [get_ports tx]
set_property SLEW FAST [get_ports tx]

## Receiver - JE pin 2
set_property -dict {PACKAGE_PIN W16 IOSTANDARD LVCMOS33} [get_ports rx]

## Onboard status LEDs

set_property -dict {PACKAGE_PIN M14 IOSTANDARD LVCMOS33} [get_ports {led[0]}]

set_property -dict {PACKAGE_PIN M15 IOSTANDARD LVCMOS33} [get_ports {led[1]}]

set_property -dict {PACKAGE_PIN G14 IOSTANDARD LVCMOS33} [get_ports {led[2]}]

set_property -dict {PACKAGE_PIN D18 IOSTANDARD LVCMOS33} [get_ports {led[3]}]

create_debug_core u_ila_0 ila
set_property ALL_PROBE_SAME_MU true [get_debug_cores u_ila_0]
set_property ALL_PROBE_SAME_MU_CNT 1 [get_debug_cores u_ila_0]
set_property C_ADV_TRIGGER false [get_debug_cores u_ila_0]
set_property C_DATA_DEPTH 1024 [get_debug_cores u_ila_0]
set_property C_EN_STRG_QUAL false [get_debug_cores u_ila_0]
set_property C_INPUT_PIPE_STAGES 0 [get_debug_cores u_ila_0]
set_property C_TRIGIN_EN false [get_debug_cores u_ila_0]
set_property C_TRIGOUT_EN false [get_debug_cores u_ila_0]
set_property port_width 1 [get_debug_ports u_ila_0/clk]
connect_debug_port u_ila_0/clk [get_nets [list sysclk_IBUF_BUFG]]
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe0]
set_property port_width 32 [get_debug_ports u_ila_0/probe0]
connect_debug_port u_ila_0/probe0 [get_nets [list {error_count[0]} {error_count[1]} {error_count[2]} {error_count[3]} {error_count[4]} {error_count[5]} {error_count[6]} {error_count[7]} {error_count[8]} {error_count[9]} {error_count[10]} {error_count[11]} {error_count[12]} {error_count[13]} {error_count[14]} {error_count[15]} {error_count[16]} {error_count[17]} {error_count[18]} {error_count[19]} {error_count[20]} {error_count[21]} {error_count[22]} {error_count[23]} {error_count[24]} {error_count[25]} {error_count[26]} {error_count[27]} {error_count[28]} {error_count[29]} {error_count[30]} {error_count[31]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe1]
set_property port_width 32 [get_debug_ports u_ila_0/probe1]
connect_debug_port u_ila_0/probe1 [get_nets [list {sample_count[0]} {sample_count[1]} {sample_count[2]} {sample_count[3]} {sample_count[4]} {sample_count[5]} {sample_count[6]} {sample_count[7]} {sample_count[8]} {sample_count[9]} {sample_count[10]} {sample_count[11]} {sample_count[12]} {sample_count[13]} {sample_count[14]} {sample_count[15]} {sample_count[16]} {sample_count[17]} {sample_count[18]} {sample_count[19]} {sample_count[20]} {sample_count[21]} {sample_count[22]} {sample_count[23]} {sample_count[24]} {sample_count[25]} {sample_count[26]} {sample_count[27]} {sample_count[28]} {sample_count[29]} {sample_count[30]} {sample_count[31]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe2]
set_property port_width 1 [get_debug_ports u_ila_0/probe2]
connect_debug_port u_ila_0/probe2 [get_nets [list compare_pending]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe3]
set_property port_width 1 [get_debug_ports u_ila_0/probe3]
connect_debug_port u_ila_0/probe3 [get_nets [list expected_bit]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe4]
set_property port_width 1 [get_debug_ports u_ila_0/probe4]
connect_debug_port u_ila_0/probe4 [get_nets [list rx_sync]]
set_property C_CLK_INPUT_FREQ_HZ 300000000 [get_debug_cores dbg_hub]
set_property C_ENABLE_CLK_DIVIDER false [get_debug_cores dbg_hub]
set_property C_USER_SCAN_CHAIN 1 [get_debug_cores dbg_hub]
connect_debug_port dbg_hub/clk [get_nets sysclk_IBUF_BUFG]
