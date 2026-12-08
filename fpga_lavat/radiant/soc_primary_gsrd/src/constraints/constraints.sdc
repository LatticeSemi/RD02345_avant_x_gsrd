###############################################################################
## External Input Clocks
###############################################################################
create_clock -name {lpddr4_pll_refclk_i} -period 10     [get_ports {lpddr4_pll_refclk_i}]
create_clock -name {system_pll_clk_i}    -period 10     [get_ports {system_pll_clk_i}]
create_clock -name {eth_pll_clk_i}       -period 8      [get_ports {eth_pll_clk_i}]

## waveform definition is required for clock center align; default waveform is clock edge align
create_clock -name {rgmii_rxc_125m} -period 8   -waveform {2 6}   [get_ports {rgmii_rxc_i}]
create_clock -name {rgmii_rxc_25m}  -period 40  -waveform {10 30} -add [get_ports {rgmii_rxc_i}]
create_clock -name {rgmii_rxc_2p5m} -period 400 -waveform {100 300} -add [get_ports {rgmii_rxc_i}]

## Virtual Clock
create_clock -name {rgmii_rxc_pad_125m} -period 8
create_clock -name {rgmii_rxc_pad_25m}  -period 40 -add
create_clock -name {rgmii_rxc_pad_2p5m} -period 400 -add

###############################################################################
## Oscillator IP Output Clocks
###############################################################################
create_clock -name {eth_osc_mdc} -period 100 [get_pins {eth_osc_mdc_inst/lscc_osc_inst/u_OSC/CLKOUT}]

###############################################################################	
## System PLL Output clocks
###############################################################################  
create_generated_clock -name {cpu_clk} -source [get_pins {system_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKI}] -multiply_by 2 -divide_by 1  \
                                                  [get_pins {system_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKOP}]
  
create_generated_clock -name {cpu_realtime_clk} -source [get_pins {system_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKI}] -multiply_by 1024 -divide_by 6250 \
                                                        [get_pins {system_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKOS}] 
  
create_generated_clock -name {perip_clk} -source [get_pins {system_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKI}] -multiply_by 1 -divide_by 1  \
                                                 [get_pins {system_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKOS2}] 

create_generated_clock -name {axi_clk} -source [get_pins {system_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKI}] -multiply_by 2 -divide_by 1  \
                                               [get_pins {system_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKOS3}]

create_generated_clock -name {pll_testclk_o} -source [get_pins {system_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKI}] -multiply_by 4 -divide_by 5  \
                                                     [get_pins {system_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKRES}]

###############################################################################    														   
## Ethernet PLL Output Clock
###############################################################################
create_generated_clock -name {eth_clk} -source [get_pins {eth_tx_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKI}] -multiply_by 40 -divide_by 5 \
                                               [get_pins {eth_tx_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKOP}]

create_generated_clock -name {eth_clkdiv} -source [get_pins {eth_tx_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKOP}] -multiply_by 1 -divide_by 8 \
                                                  [get_pins {eclkdiv8_inst/clk_o}]

create_generated_clock -name {eth_testclk_o} -source [get_pins {eth_tx_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKI}] -multiply_by 4 -divide_by 5 \
                                                     [get_pins {eth_tx_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKRES}]

###############################################################################    										   
## RGMII PHY Output Clock
###############################################################################                                                      
create_generated_clock -name {rgmii_txc} -source [get_pins {eclkdiv8_inst/clk_o}] -multiply_by 1 -divide_by 1 \
                                                 [get_ports {rgmii_txc_o}]
														  
create_generated_clock -name {rgmii_mdc} -source [get_pins {eth_osc_mdc_inst/lscc_osc_inst/u_OSC/CLKOUT}] -multiply_by 1 -divide_by 1 \
                                                 [get_ports {rgmii_mdc_o}]

###############################################################################    														   
## OSPI Output Clock
###############################################################################
create_generated_clock -name {spi_clk} -source [get_pins {system_pll_inst/lscc_pll_inst/gen_ext_outclkdiv.u_pll/CLKOS2}] -multiply_by 1 -divide_by 1 \
                                               [get_ports {ospi_sclk_o}]

###############################################################################
## LPDDR4 IP Output Clocks
###############################################################################
create_generated_clock -name {lpddr4_sclk} -source [get_pins {system_lpddr4_mc_inst/lscc_mc_avant_inst/u_ddrphy/pll_inst/gen_ext_outclkdiv.u_pll/CLKOPHY}] -divide_by 8 \
                                                   [get_pins {system_lpddr4_mc_inst/lscc_mc_avant_inst/u_ddrphy/u_eclkdiv/ECLKDIVOUT}]

create_generated_clock -name {lpddr4_eclk} -source [get_pins {system_lpddr4_mc_inst/lscc_mc_avant_inst/u_ddrphy/pll_inst/gen_ext_outclkdiv.u_pll/CLKI}] -multiply_by 16 \
                                                   [get_pins {system_lpddr4_mc_inst/lscc_mc_avant_inst/u_ddrphy/pll_inst/gen_ext_outclkdiv.u_pll/CLKOPHY}]

create_generated_clock -name {lpddr4_testclk_o} -source [get_pins {system_lpddr4_mc_inst/lscc_mc_avant_inst/u_ddrphy/pll_inst/gen_ext_outclkdiv.u_pll/CLKI}] -multiply_by 4 -divide_by 5 \
                                                        [get_pins {system_lpddr4_mc_inst/lscc_mc_avant_inst/u_ddrphy/pll_inst/gen_ext_outclkdiv.u_pll/CLKRES}]

##################################################################################