`include "apb_module.v"
`include "debounce.v"
`include "osc_ip.v"
`include "traffic_genchk.v"
`include "tx_pll.v"

module top# (
	parameter CONTINUOUS_TRAFFIC = 1,
	parameter SIM = 0
)(
	input			rgmii_rxc_0, 
	input			rgmii_rxctl_0,
	input [3:0] 	rgmii_rxd_0,
	output			rgmii_txc_0,
	output			rgmii_txctl_0,
	output [3:0] 	rgmii_txd_0,
	output			rgmii_mdc_0,
	inout			rgmii_mdio_0,
	input			rgmii_rxc_1, 
	input			rgmii_rxctl_1,
	input [3:0] 	rgmii_rxd_1,
	output			rgmii_txc_1,
	output			rgmii_txctl_1,
	output [3:0] 	rgmii_txd_1,
	output			rgmii_mdc_1,
	inout			rgmii_mdio_1,
	output [1:0]	o_phy_resetn, 
	output [23:0]	LED,
	input			patgen_start,
	input 			pause_gen_i,
	input			clk_125_i,
	output			clk_125_en_o,
	input			resetn_i 
	);
	
	localparam RGMII_CHANNEL = 2; //Numbers of channel used
	localparam SPEED_MODE = "1G"; //RGMII speed mode: "10M"; "100M"; "1G"
	localparam CLK_ALGN = "1"; 
	//clock alignment for data sampling
	//"0"= MAC's TX & MAC's RX delay
	//"1"= PHY's TX & PHY's RX delay [recommended] 
	//"2"= MAC's TX & PHY's RX delay
	//"3"= PHY's TX & MAC's RX delay	
	// For MAC's TX delay, this example design will perform PLL phase shift 90degree for TXC. 
	// The delay performed in IP is meant for fine tuning the delay for signal integrity.
	// FPGA Delay setting in IPGUI, for 127 steps can be translated into about 1.2ns (observe from simmulation). 
	// User may use this config to further fine tune the signal.
	
	//CLK - TX
	wire pllclk_125;
	wire pllclk_125_90deg;
	wire pllclk_25;
	wire pllclk_25_90deg;
	wire pllclk_20;
	wire pllclk_20_90deg;
	wire pllclk_5;
	wire pllclk_5_90deg;
	wire pllclk_2p5;
	wire pllclk_2p5_90deg;
	wire plllock_o;
	
	wire eclkout_pllclk_20;
	wire eclkout_pllclk_5;
	wire eclkout_pllclk_20_90deg;
	wire eclkout_pllclk_5_90deg;
	reg pause_i;	
	wire pause_gen_o;
	//MDIO
	wire tse_mdc;
	wire tse_mdi_i [RGMII_CHANNEL-1:0];
	wire tse_mdo_o [RGMII_CHANNEL-1:0];
	wire tse_mdio_en_o [RGMII_CHANNEL-1:0];

	//AXI-Stream
	wire [7:0] axis_rx_tdata_o [RGMII_CHANNEL-1:0];
	wire axis_rx_tvalid_o [RGMII_CHANNEL-1:0];
	wire axis_rx_tready_i [RGMII_CHANNEL-1:0];
	wire axis_rx_tlast_o [RGMII_CHANNEL-1:0];
	wire axis_rx_tkeep_o [RGMII_CHANNEL-1:0];
	wire [7:0] axis_tx_tdata_i [RGMII_CHANNEL-1:0];
	wire axis_tx_tready_o [RGMII_CHANNEL-1:0];
	wire axis_tx_tvalid_i [RGMII_CHANNEL-1:0];
	wire axis_tx_tlast_i [RGMII_CHANNEL-1:0];

	//wire patgen_start;
	wire [RGMII_CHANNEL-1:0] patgen_done ;
	wire [RGMII_CHANNEL-1:0] compareFail ;

	//APB Host Interface
	wire apb_pready_o [RGMII_CHANNEL-1:0];
	wire [31:0] apb_prdata_o [RGMII_CHANNEL-1:0];
	wire apb_request_o [RGMII_CHANNEL-1:0];
	wire apb_pwrite_i [RGMII_CHANNEL-1:0];
	wire [10:0] apb_paddr_i [RGMII_CHANNEL-1:0]; 
	wire [31:0] apb_pwdata_i [RGMII_CHANNEL-1:0];
	wire apb_done [RGMII_CHANNEL-1:0] ;
	
	//RGMII wire	
	wire rgmii_rx_clk_i [RGMII_CHANNEL-1:0];
	wire rgmii_rx_clk_en_o [RGMII_CHANNEL-1:0];
	wire rgmii_rx_ctl_i [RGMII_CHANNEL-1:0];
	wire [3:0] rgmii_rxd_i [RGMII_CHANNEL-1:0];
	wire rgmii_tx_clk_i [RGMII_CHANNEL-1:0];
	wire rgmii_tx_clk_en_o [RGMII_CHANNEL-1:0];
	wire rgmii_tx_ctl_o [RGMII_CHANNEL-1:0];
	wire [3:0] rgmii_txd_o [RGMII_CHANNEL-1:0];
	wire [2:0] rgmii_rxc_speed_o[RGMII_CHANNEL-1:0];
	
	reg	rx_valid_dect_0;
	reg	rx_valid_dect_1;
	// PHY reset
	assign o_phy_resetn = 2'b11;
	assign clk_125_en_o = 1'b1;

	// LED
	assign LED[8] = ~plllock_o;
	assign LED[9] = ~(apb_done[0] & apb_done[1]);
	assign LED[10] = ~(axis_tx_tvalid_i[0] & axis_tx_tvalid_i[1]);
	assign LED[11] = ~(rx_valid_dect_0 & rx_valid_dect_1); 
	assign LED[12] = ~&patgen_done;
	assign LED[13] = ~|compareFail;
	assign LED[14] = ~((rgmii_rxc_speed_o[0][1] & rgmii_rxc_speed_o[1][1]) | (rgmii_rxc_speed_o[0][2] & rgmii_rxc_speed_o[1][2])); //100Mbps or 10Mbps link up
	assign LED[15] = ~(rgmii_rxc_speed_o[0][0] & rgmii_rxc_speed_o[1][0]); //1Gbps link up
	assign LED[7:0] = ~8'b00000000;
	assign LED[23:16] = ~8'b00000000;
	
	//RGMII PHY TX CLOK
	if (CLK_ALGN == "1" | CLK_ALGN == "3") begin
		assign rgmii_txc_0 = (SPEED_MODE == "1G") ? pllclk_125 : ((SPEED_MODE == "100M") ? pllclk_25 : pllclk_2p5);
		assign rgmii_txc_1 = (SPEED_MODE == "1G") ? pllclk_125 : ((SPEED_MODE == "100M") ? pllclk_25 : pllclk_2p5);
	end else begin
		assign rgmii_txc_0 = (SPEED_MODE == "1G") ? pllclk_125_90deg : ((SPEED_MODE == "100M") ? pllclk_25_90deg : pllclk_2p5_90deg);
		assign rgmii_txc_1 = (SPEED_MODE == "1G") ? pllclk_125_90deg : ((SPEED_MODE == "100M") ? pllclk_25_90deg : pllclk_2p5_90deg);
	end
	
	assign rgmii_rx_clk_i[0] = rgmii_rxc_0;
	assign rgmii_rx_ctl_i[0] = rgmii_rxctl_0;
	assign rgmii_rxd_i[0] = rgmii_rxd_0;
	assign rgmii_tx_clk_i[0] = (SPEED_MODE == "1G") ? pllclk_125 : ((SPEED_MODE == "100M") ? pllclk_25 : pllclk_2p5); 
	assign rgmii_txctl_0 = rgmii_tx_ctl_o[0];
	assign rgmii_txd_0 = rgmii_txd_o[0];
	
	assign rgmii_rx_clk_i[1] = rgmii_rxc_1;
	assign rgmii_rx_ctl_i[1] = rgmii_rxctl_1;
	assign rgmii_rxd_i[1] = rgmii_rxd_1;
	assign rgmii_tx_clk_i[1] = (SPEED_MODE == "1G") ? pllclk_125 : ((SPEED_MODE == "100M") ? pllclk_25 : pllclk_2p5); 
	assign rgmii_txctl_1 = rgmii_tx_ctl_o[1];
	assign rgmii_txd_1 = rgmii_txd_o[1];
	
	//Management interface assignment
	assign rgmii_mdc_0 = tse_mdc;
	assign rgmii_mdio_0 = tse_mdio_en_o[0] ? tse_mdo_o[0] : 1'bz; 
	assign tse_mdi_i[0] = rgmii_mdio_0; 
	assign rgmii_mdc_1 = tse_mdc;
	assign rgmii_mdio_1 = tse_mdio_en_o[1] ? tse_mdo_o[1] : 1'bz; 
	assign tse_mdi_i[1] = rgmii_mdio_1; 
	always @(posedge pllclk_125 or negedge resetn_i) begin
		if(~resetn_i) begin
			rx_valid_dect_0 <= 1'b0;
			rx_valid_dect_1 <= 1'b0;
		end else begin	
			if (axis_rx_tvalid_o[0] == 1'b1) begin
				rx_valid_dect_0 <= 1;
			end	else if (axis_rx_tlast_o[0] == 1'b1) begin
				rx_valid_dect_0 <= 0;
			end	
			if (axis_rx_tvalid_o[1] == 1'b1) begin
				rx_valid_dect_1 <= 1;
			end	else if (axis_rx_tlast_o[1] == 1'b1) begin
				rx_valid_dect_1 <= 0;
			end	
		end
	end
	GSR GSR_INST (
		.CLK(1'b0),
		.GSR_N(resetn_i)
	); 
	osc_ip u_osc_ip (
		.hf_out_en_i(1'b1),          
		.hf_clk_out_o(tse_mdc)  // 5Mhz
	);  
	
	tx_pll u_tx_pll(.rstn_i(resetn_i), 
		.clki_i(clk_125_i), 
		.lock_o(plllock_o),
		.clkop_o(pllclk_125), 		//125Mhz
		.clkos_o(pllclk_125_90deg),	//125Mhz+90degree
		.clkos2_o(pllclk_25),		//25Mhz
		.clkos3_o(pllclk_25_90deg),	//25Mhz+90degree
		.clkos4_o(pllclk_20),		//20Mhz
		.clkos5_o(pllclk_20_90deg)	//20Mhz+90degree
	);
	
	debounce # (
		.SIM(SIM)
	) debounce_pause (
		.clk(pllclk_125),
		.pb_in_n(pause_gen_i),
		.pb_out(pause_gen_o)
	);
	
	debounce # (
		.SIM(SIM)
	) debounce_patgen (
		.clk(pllclk_125),
		.pb_in_n(patgen_start),
		.pb_out(patgen_start_o)
	);
	//10M speed only - TX 2.5Mhz clock
	if (SPEED_MODE == "10M" ) begin
		ECLKSYNC u1_ECLKSYNC (
		  .ECLKIN(pllclk_20),
		  .ECLKOUT(eclkout_pllclk_20),
		  .STOP(1'b0)
		) ;
		ECLKDIV#(
		  .ECLK_DIV ("4"), 
		  .GSR ("DISABLED")
		) u1_ECLKDIV (
		  .ECLKIN (eclkout_pllclk_20), 
		  .DIVRST (~resetn_i),
		  .SLIP (1'b0),
		  .DIVOUT (pllclk_5) 
		);
		
		ECLKSYNC u2_ECLKSYNC (
		  .ECLKIN(pllclk_5),
		  .ECLKOUT(eclkout_pllclk_5),
		  .STOP(1'b0)
		) ;
		ECLKDIV#(
		  .ECLK_DIV ("2"), 
		  .GSR ("DISABLED")
		) u2_ECLKDIV (
		  .ECLKIN (eclkout_pllclk_5), 
		  .DIVRST (~resetn_i),
		  .SLIP (1'b0),
		  .DIVOUT (pllclk_2p5)
		);
		if (CLK_ALGN == "0" |  CLK_ALGN == "2") begin
			ECLKSYNC u1_ECLKSYNC (
			  .ECLKIN(pllclk_20_90deg),
			  .ECLKOUT(eclkout_pllclk_20_90deg),
			  .STOP(1'b0)
			) ;
			ECLKDIV#(
			  .ECLK_DIV ("4"), 
			  .GSR ("DISABLED")
			) u1_ECLKDIV (
			  .ECLKIN (eclkout_pllclk_20_90deg), 
			  .DIVRST (~resetn_i),
			  .SLIP (1'b0),
			  .DIVOUT (pllclk_5_90deg) 
			);
			
			ECLKSYNC u2_ECLKSYNC (
			  .ECLKIN(pllclk_5_90deg),
			  .ECLKOUT(eclkout_pllclk_5_90deg),
			  .STOP(1'b0)
			) ;
			ECLKDIV#(
			  .ECLK_DIV ("2"), 
			  .GSR ("DISABLED")
			) u2_ECLKDIV (
			  .ECLKIN (eclkout_pllclk_5_90deg), 
			  .DIVRST (~resetn_i),
			  .SLIP (1'b0),
			  .DIVOUT (pllclk_2p5_90deg)
			);
		end
	end
	
	genvar i;
	generate for (i = 0 ; i < RGMII_CHANNEL ; i = i+1 ) 
		begin : inst
		apb_module #(.SPEED_MODE(SPEED_MODE),.EXTERNAL_PHY_DELAY(CLK_ALGN)) u_apb_init (
			  .apb_clk_i(pllclk_125) 
			 ,.apb_reset_i(resetn_i & plllock_o) 
			 ,.apb_ready_i(apb_pready_o[i]) 
			 ,.apb_request_o(apb_request_o[i])
			 ,.apb_prdata_i(apb_prdata_o[i])
			 ,.apb_wr_rdn_o(apb_pwrite_i[i])
			 ,.apb_offset_o(apb_paddr_i[i])
			 ,.apb_wdata_o(apb_pwdata_i[i]) 
			 ,.done(apb_done[i])
		 ); 
		 
		dut_inst_wrap u_tsemac (
			.reset_n_i(resetn_i & plllock_o),
			.clk_i(pllclk_125),
			.rgmii_rxc_speed_o(rgmii_rxc_speed_o[i]),
			//APB host interface
			.apb_paddr_i(apb_paddr_i[i]),
			.apb_psel_i(apb_request_o[i]),
			.apb_penable_i(apb_request_o[i]),
			.apb_pwrite_i(apb_pwrite_i[i]),
			.apb_prdata_o(apb_prdata_o[i]),
			.apb_pwdata_i(apb_pwdata_i[i]),
			.apb_pready_o(apb_pready_o[i]),
			.apb_pslverr_o(),			
			//AXI4 TX interface
			.axis_tx_tready_o(axis_tx_tready_o[i]),
			.axis_tx_tvalid_i(axis_tx_tvalid_i[i]),
			.axis_tx_tlast_i(axis_tx_tlast_i[i]),
			.axis_tx_tkeep_i(),
			.axis_tx_tdata_i(axis_tx_tdata_i[i]),
			//AXI4 RX interface
			.axis_rx_tready_i(1'b1),
			.axis_rx_tvalid_o(axis_rx_tvalid_o[i]),
			.axis_rx_tlast_o(axis_rx_tlast_o[i]),
			.axis_rx_tkeep_o(),
			.axis_rx_tdata_o(axis_rx_tdata_o[i]),
			//RGMII interface
			.rgmii_rx_clk_i(rgmii_rx_clk_i[i]),
			.rgmii_rx_clk_en_o(rgmii_rx_clk_en_o[i]),
			.rgmii_rx_ctl_i(rgmii_rx_ctl_i[i]),
			.rgmii_rxd_i(rgmii_rxd_i[i]),
			.rgmii_tx_clk_i(rgmii_tx_clk_i[i]),
			.rgmii_tx_clk_en_o(rgmii_tx_clk_en_o[i]),
			.rgmii_tx_ctl_o(rgmii_tx_ctl_o[i]),
			.rgmii_txd_o(rgmii_txd_o[i]),
			//Management interface
			.mdc_i(tse_mdc),
			.mdi_i(tse_mdi_i[i]),
			.mdo_o(tse_mdo_o[i]),
			.mdio_en_o(tse_mdio_en_o[i]),
			
			.col_i(1'b0),
			.crs_i(1'b0),
			.ignore_pkt_i(1'b0),
			.tx_fifoctrl_i(1'b0),
			.tx_sndpausreq_i(1'b0),
			.tx_sndpaustim_i(16'h0000),
			.int_o(),
			.cpu_if_gbit_en_o(),
			.rx_eof_o(),
			.rx_error_o(),
			.rx_fifo_error_o(),
			.rx_stat_vector_o(),
			.rx_staten_o(),
			.tx_discfrm_o(),
			.tx_done_o(),
			.tx_macread_o(),
			.tx_staten_o(),
			.tx_statvec_o()
		);

		traffic_genchk #(
			.MAX_DATA_WIDTH(8),
			.FRAME_LEN_INIT(16'd66),
			.FRAME_LEN_MAX(16'd70),
			.CONTINUOUS_TRAFFIC (CONTINUOUS_TRAFFIC),
			.NUM_PKT(8)
		) u_traffic_genchk (
			.txclk(rgmii_tx_clk_i[i]), 
			.rxclk(rgmii_rx_clk_i[i]),
			.txclk_en((SPEED_MODE=="1G") ? 1'b1 : rgmii_tx_clk_en_o[i]),
			.rxclk_en((SPEED_MODE=="1G") ? 1'b1 : rgmii_rx_clk_en_o[i]),
			.rstn(resetn_i & plllock_o & (apb_done[0] & apb_done[1]) ), 
			.inReady(axis_tx_tready_o[i]),
			.outData(axis_tx_tdata_i[i]),
			.outKeep(),
			.outValid(axis_tx_tvalid_i[i]),
			.outUser(),
			.outLast(axis_tx_tlast_i[i]),
			.outReady(),
			.inData(axis_rx_tdata_o[i]),
			.inKeep(1'b1),
			.inValid(axis_rx_tvalid_o[i]),
			.inUser(1'b0),
			.inLast(axis_rx_tlast_o[i]),
			.compareFail(compareFail[i]),
			.done(patgen_done[i]),
			.inStart_patgen(patgen_start_o),
			.pause_gen_i(~pause_gen_o)
		);
		end 
	endgenerate
endmodule

module dut_inst_wrap(
	apb_paddr_i,
	apb_psel_i,
	apb_penable_i,
	apb_pwrite_i,
	apb_prdata_o,
	apb_pwdata_i,
	apb_pready_o,
	apb_pslverr_o,
	axis_tx_tready_o,
	axis_tx_tvalid_i,
	axis_tx_tlast_i,
	axis_tx_tkeep_i,
	axis_tx_tdata_i,
	mdc_i,
	clk_i,
	col_i,
	crs_i,
	ignore_pkt_i,
	mdi_i,
	reset_n_i,
	rgmii_rx_clk_i,
	rgmii_rx_ctl_i,
	rgmii_rxd_i,
	rgmii_tx_clk_i,
	tx_fifoctrl_i,
	tx_sndpausreq_i,
	tx_sndpaustim_i,
	axis_rx_tready_i,
	axis_rx_tvalid_o,
	axis_rx_tlast_o,
	axis_rx_tkeep_o,
	axis_rx_tdata_o,
	int_o,
	cpu_if_gbit_en_o,
	mdio_en_o,
	mdo_o,
	rgmii_rx_clk_en_o,
	rgmii_tx_clk_en_o,
	rgmii_tx_ctl_o,
	rgmii_txd_o,
	rx_eof_o,
	rx_error_o,
	rx_fifo_error_o,
	rx_stat_vector_o,
	rx_staten_o,
	tx_discfrm_o,
	tx_done_o,
	tx_macread_o,
	tx_staten_o,
	tx_statvec_o,
	rgmii_rxc_speed_o);
	
	input [10:0] apb_paddr_i;
	input apb_psel_i;
	input apb_penable_i;
	input apb_pwrite_i;
	output [31:0] apb_prdata_o;
	input [31:0] apb_pwdata_i;
	output apb_pready_o;
	output apb_pslverr_o;
	output axis_tx_tready_o;
	input axis_tx_tvalid_i;
	input axis_tx_tlast_i;
	input axis_tx_tkeep_i;
	input [7:0] axis_tx_tdata_i;
	input mdc_i;
	input clk_i;
	input col_i;
	input crs_i;
	input ignore_pkt_i;
	input mdi_i;
	input reset_n_i;
	input rgmii_rx_clk_i;
	input rgmii_rx_ctl_i;
	input [3:0] rgmii_rxd_i;
	input rgmii_tx_clk_i;
	input tx_fifoctrl_i;
	input tx_sndpausreq_i;
	input [15:0] tx_sndpaustim_i;
	input axis_rx_tready_i;
	output axis_rx_tvalid_o;
	output axis_rx_tlast_o;
	output axis_rx_tkeep_o;
	output [7:0] axis_rx_tdata_o;
	output int_o;
	output cpu_if_gbit_en_o;
	output mdio_en_o;
	output mdo_o;
	output rgmii_rx_clk_en_o;
	output rgmii_tx_clk_en_o;
	output rgmii_tx_ctl_o;
	output [3:0] rgmii_txd_o;
	output rx_eof_o;
	output rx_error_o;
	output rx_fifo_error_o;
	output [31:0] rx_stat_vector_o;
	output rx_staten_o;
	output tx_discfrm_o;
	output tx_done_o;
	output tx_macread_o;
	output tx_staten_o;
	output [31:0] tx_statvec_o;
	output [2:0] rgmii_rxc_speed_o;
	// =============================================================================
	// Generated Ethernet IP
	// =============================================================================
	`include "../../dut_inst.v"
	
endmodule

