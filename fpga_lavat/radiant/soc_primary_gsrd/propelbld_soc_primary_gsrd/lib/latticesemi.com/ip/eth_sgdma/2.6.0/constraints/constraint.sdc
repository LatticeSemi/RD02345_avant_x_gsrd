set device "LAV-AT-X70"
set device_int "ap6a400c"
set package "LFG1156"
set package_int "LFG1156"
set speed "3"
set speed_int "3"
set operation "Industrial"
set family "LAV-AT"
set architecture "ap6a00b"
set partnumber "LAV-AT-X70-3LFG1156I"
set WRAPPER_INST "sgdmac_core_inst"
set DEVICE_FAMILY "LAV-AT"
set XCLK_ENABLE "DISABLE"
set CSR_ACCESS_INTF "APB"
set AXI_DWIDTH 32
set AXI_AWIDTH 32
set AXI_ID_WIDTH 4
set TDATA_WIDTH 8
set TDEST_WIDTH 1
set TID_WIDTH 1
set FIFO_IMPLEMENTATION "EBR"
set MM2S_FIFO_DEPTH 2048
set S2MM_FIFO_DEPTH 2048
set AXIL_DWIDTH 32
set AXIL_AWIDTH 32
set APB_DWIDTH 32
set APB_AWIDTH 32
set BD_DWIDTH 32
set BD_AWIDTH 32


if { $radiant(stage) == "presyn" } {

	#Please modify the clock definitions and wild cards as you deem necessary for your system design
	#create_clock -name {axi_clk} -period 8 [get_ports clk]
	#create_clock -name {axil_clk} -period 8 [get_ports axil_clk]

	if { $CSR_ACCESS_INTF == "AXI4_LITE"} {

		if { $family == "LAV-AT" && $XCLK_ENABLE == "ENABLE"} {

			create_clock -name {axi_mm_clk} -period 4.5 [get_ports axi_mm_clk]
			create_clock -name {m_axis_clk} -period 7.2 [get_ports m_axis_clk]
			create_clock -name {s_axis_clk} -period 7.2 [get_ports s_axis_clk]
			create_clock -name {axil_clk} -period 9 [get_ports axil_clk]
			set_clock_groups -group [get_clocks axi_mm_clk] \
					-group [get_clocks m_axis_clk] \
					-group [get_clocks s_axis_clk] \
					-group [get_clocks axil_clk] \
					-asynchronous

			

		} elseif { $family != "LAV-AT" && $XCLK_ENABLE == "ENABLE"} {

			create_clock -name {axi_mm_clk} -period 9 [get_ports axi_mm_clk]
			create_clock -name {m_axis_clk} -period 7.2 [get_ports m_axis_clk]
			create_clock -name {s_axis_clk} -period 7.2 [get_ports s_axis_clk]
			create_clock -name {axil_clk} -period 9 [get_ports axil_clk]
			set_clock_groups -group [get_clocks axi_mm_clk] \
					-group [get_clocks m_axis_clk] \
					-group [get_clocks s_axis_clk] \
					-group [get_clocks axil_clk] \
					-asynchronous
			
		} else {

			create_clock -name {clk} -period 7.2 [get_ports clk]
			create_clock -name {axil_clk} -period 9 [get_ports axil_clk]
			set_clock_groups -group [get_clocks clk] \
							-group [get_clocks axil_clk] \
							-asynchronous
				
		}

	} else {

		if { $family == "LAV-AT" && $XCLK_ENABLE == "ENABLE"} {

			create_clock -name {axi_mm_clk} -period 4.5 [get_ports axi_mm_clk]
			create_clock -name {m_axis_clk} -period 7.2 [get_ports m_axis_clk]
			create_clock -name {s_axis_clk} -period 7.2 [get_ports s_axis_clk]
			create_clock -name {apb_clk} -period 9 [get_ports apb_pclk_i]
			set_clock_groups -group [get_clocks axi_mm_clk] \
					-group [get_clocks m_axis_clk] \
					-group [get_clocks s_axis_clk] \
					-group [get_clocks apb_clk] \
					-asynchronous

			

		} elseif { $family != "LAV-AT" && $XCLK_ENABLE == "ENABLE"} {

			create_clock -name {axi_mm_clk} -period 9 [get_ports axi_mm_clk]
			create_clock -name {m_axis_clk} -period 7.2 [get_ports m_axis_clk]
			create_clock -name {s_axis_clk} -period 7.2 [get_ports s_axis_clk]
			create_clock -name {apb_clk} -period 9 [get_ports apb_pclk_i]
			set_clock_groups -group [get_clocks axi_mm_clk] \
					-group [get_clocks m_axis_clk] \
					-group [get_clocks s_axis_clk] \
					-group [get_clocks apb_clk] \
					-asynchronous
			
		} else {

			create_clock -name {clk} -period 7.2 [get_ports clk]
			create_clock -name {apb_clk} -period 9 [get_ports apb_pclk_i]
			set_clock_groups -group [get_clocks clk] \
							-group [get_clocks apb_clk] \
							-asynchronous
				
		}
		
	}


} elseif { $radiant(stage) == "premap" } {

	if { $radiant(synthesis) == "lse"} {
		#set_max_delay -from [get_pins {*sgdmac_core_inst/sgdma_csr/genblk1.cc_s2mm_cfg_addr/genblk1.din*.ff_inst/Q}] -to [get_pins {*sgdmac_core_inst/sgdma_csr/genblk1.cc_s2mm_cfg_addr/genblk1.dout*.ff_inst/DF}] -datapath_only 5
		#set_max_delay -from [get_pins {*sgdmac_core_inst/sgdma_csr/genblk1.cc_mm2s_cfg_addr/genblk1.din*.ff_inst/Q}] -to [get_pins {*sgdmac_core_inst/sgdma_csr/genblk1.cc_mm2s_cfg_addr/genblk1.dout*.ff_inst/DF}] -datapath_only 5
	} else {
		#set_max_delay -from [get_pins {*sgdmac_core_inst/sgdma_csr/genblk1.cc_s2mm_cfg_addr/genblk1.din[*].ff_inst/Q}] -to [get_pins {*sgdmac_core_inst/sgdma_csr/genblk1.cc_s2mm_cfg_addr/genblk1.dout[*].ff_inst/DF}] -datapath_only 5
		#set_max_delay -from [get_pins {*sgdmac_core_inst/sgdma_csr/genblk1.cc_mm2s_cfg_addr/genblk1.din[*].ff_inst/Q}] -to [get_pins {*sgdmac_core_inst/sgdma_csr/genblk1.cc_mm2s_cfg_addr/genblk1.dout[*].ff_inst/DF}] -datapath_only 5	
	}
}