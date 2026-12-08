`include "apb_module.v"
`include "debounce.v"
`include "osc_ip.v"
`include "traffic_genchk.v"
`include "pll_fip.v"

module top #(
parameter CONTINUOUS_TRAFFIC = 1,
parameter SIM = 0
) (
input		pad_refclkn_i,
input		pad_refclkp_i,
input		pad_rxn_i,
input		pad_rxp_i,
output		pad_txn_o,
output		pad_txp_o,

//7 SEGMENT
output 		svnseg_en_dig1,
output 		svnseg_en_dig2,
output 		svnseg_en_dig3,
output 		svnseg_a_o,
output 		svnseg_b_o,
output 		svnseg_c_o,
output 		svnseg_d_o,
output 		svnseg_e_o,
output 		svnseg_f_o,
output 		svnseg_g_o,
output		dummy,

input		start_patgen_i,
input		reset_n_i_pad,
input		pause_gen_i,
input		patgen_mode_i,

//TSE speed config
input 		speed_config_0,
input 		speed_config_1
 );
//TSE speed config, concatenation of 2 input from speed_config_0 and speed_config_1, and display as integer in DIG2
//1G speed = x2x; 100M speed = x1x; 10M speed = x0x
//e.g. 1G config; speed_config_0=1 AND speed_config_1=0 to get x2x in 7-segment LED
//speed_config_0 is dip switch labeled SW3 on Avant-X versa
//speed_config_1 is dip switch labeled SW4 on Avant-X versa
reg [1:0] 		SPEED_MODE; 

//PATGEN_MODE is used for defining the packet length for traffic_genchk module. 
//FIX = 0; RANDOM = 1; INCREMENT = 2; (will start with 2'd0; and each time the button is pressed, it will increment by 1)
//FIX		= fixed size of packet length
//RANDOM	= random within the ceiling and floor value of FRAME_LEN_MIN, FRAME_LEN_MAX. 
//INCREMENT	= will increment starting from FRAME_LEN_MIN to FRAME_LEN_MAX, and will restart at FRAME_LEN_MIN.
//Both FRAME_LEN_MIN and FRAME_LEN_MAX are parameters for traffic_genchk module, user may change the value for these 2 parameters.
reg [1:0] 		PATGEN_MODE;

wire 			sysbus_clk_i;
wire 			apb_done;
wire 			pll_lock;
wire 			clk_125mhz;
wire 			cmpfail_o;
wire 			apb_request_o;
wire 			patgen_done_o;
wire 			pause_gen_o;
wire 			start_patgen_o;
wire 			patgen_mode_o;

//TSE SGMII SerDes
wire [10:0]		apb_paddr_i;
wire 			apb_psel_i = apb_request_o;
wire 			apb_penable_i = apb_request_o;
wire 			apb_pwrite_i;
wire [31:0]		apb_prdata_o;
wire [31:0]		apb_pwdata_i;
wire 			apb_pready_o;
wire 			apb_pslverr_o;
wire 			axis_tx_tready_o;
wire 			axis_tx_tvalid_i;
wire 			axis_tx_tlast_i;
wire 			axis_tx_tkeep_i = 1'b1;
wire [7:0]		axis_tx_tdata_i;

wire			mpphy_lmmi_request_i = 1'b0;
wire			mpphy_lmmi_wr_rdn_i = 1'b0;
wire [15:0]		mpphy_lmmi_offset_i = 16'h0000;
wire [15:0]		mpphy_lmmi_wdata_i = 16'h0000;
wire [15:0]		mpphy_lmmi_rdata_o;
wire			mpphy_lmmi_rdata_valid_o;
wire			mpphy_lmmi_ready_o;

wire 			clk_i = clk_125mhz;
wire 			debug_link_timer_short_i = SIM;
wire 			force_isolate_i = 1'b0;
wire 			force_loopback_i = 1'b0;
wire 			force_unidir_i = 1'b0;
wire 			gbe_mode_i = 1'b0;
wire 			ignore_pkt_i = 1'b0;
wire [15:0]		mr_adv_ability_i = 16'h4001; 
wire 			mr_an_enable_i = 1'b1;
wire 			mr_main_reset_i = ~(reset_n_i_pad & pll_lock);
wire 			mr_restart_an_i = ~(reset_n_i_pad & pll_lock);
wire [1:0]		operational_rate_i = SPEED_MODE;
wire 			reset_n_i = reset_n_i_pad & pll_lock;
wire 			tx_fifoctrl_i = 1'b0;
wire 			tx_sndpausreq_i = 1'b0;
wire [15:0]		tx_sndpaustim_i  = 16'h0000;
wire 			axis_rx_tready_i = 1'b1;
wire 			axis_rx_tvalid_o;
wire 			axis_rx_tlast_o;
wire 			axis_rx_tkeep_o;
wire [7:0]		axis_rx_tdata_o;
wire 			int_o;
wire 			an_link_ok_o;
wire 			cpu_if_gbit_en_o;
wire 			mpphy_pma_rx0_sigdet_hf_o;
wire 			mpphy_pma_rx0_sigdet_lf_o;
wire 			mpphy_rx_gclk_o;
wire [1:0]		mpphy_tx_gclk_o;
wire 			mr_an_complete_o;
wire [15:0]		mr_lp_adv_ability_o;
wire 			mr_page_rx_o;
wire 			rx_eof_o;
wire 			rx_error_o;
wire 			rx_fifo_error_o;
wire 			rx_pma_rdy_o;
wire [31:0]		rx_stat_vector_o;
wire 			rx_staten_o;
wire 			sgmii_rx_clk_en_o;
wire 			sgmii_tx_clk_en_o;
wire 			tx_an_link_ok_o;
wire 			tx_discfrm_o;
wire 			tx_macread_o;
wire 			tx_pma_rdy_o;
wire 			tx_staten_o;
wire [31:0]		tx_statvec_o;
wire 			usr_clk_o;
wire 			usr_clk_ready_o;
wire 			pcs_usr_clk_i = usr_clk_o;

//LED output
reg 			svnseg_en_dig1_reg;
reg 			svnseg_en_dig2_reg;
reg 			svnseg_en_dig3_reg;
reg 			svnseg_a_reg;
reg 			svnseg_b_reg;
reg 			svnseg_c_reg;
reg 			svnseg_d_reg;
reg 			svnseg_e_reg;
reg 			svnseg_f_reg;
reg 			svnseg_g_reg;
reg 			svnseg_spd_cfg_0_reg;
reg 			svnseg_spd_cfg_1_reg;
reg [23:0] 		svnseg_counter;
reg 			rx_valid_dect;
reg 			patgen_mode_o_d;

assign 			svnseg_en_dig1 = svnseg_en_dig1_reg;
assign 			svnseg_en_dig2 = svnseg_en_dig2_reg;
assign 			svnseg_en_dig3 = svnseg_en_dig3_reg;
assign 			svnseg_a_o = svnseg_a_reg;
assign 			svnseg_b_o = svnseg_b_reg;
assign 			svnseg_c_o = svnseg_c_reg;
assign 			svnseg_d_o = svnseg_d_reg;
assign 			svnseg_e_o = svnseg_e_reg;
assign 			svnseg_f_o = svnseg_f_reg;
assign 			svnseg_g_o = svnseg_g_reg;
assign 			dummy = 1'b1;

//To instantiate OSC using IP instead of primitive.
osc_ip u_OSC(
	.en_i(1'b1),
	.clk_sel_i(1'b1),
	.clk_out_o(sysbus_clk_i) //320Mhz
);

pll_fip u_pll_fip(
	.rstn_i(reset_n_i_pad),
	.clki_i(sysbus_clk_i),
	.clkop_o(clk_125mhz),
	.lock_o(pll_lock)
);

apb_module apb_write_tsmac_inst (
    .apb_clk_i      (clk_125mhz),
    .apb_reset_i    (reset_n_i_pad & an_link_ok_o & pll_lock),
    .apb_ready_i    (apb_pready_o),
    .apb_request_o  (apb_request_o),
    .apb_wr_rdn_o   (apb_pwrite_i),
    .apb_offset_o   (apb_paddr_i),
    .apb_wdata_o    (apb_pwdata_i),
    .done           (apb_done)
);

//debounce HW push button input
debounce # (
	.SIM(SIM)
) debounce_inst0 (
    .clk(clk_125mhz),
	.pb_in_n(pause_gen_i),
	.pb_out(pause_gen_o)
);

debounce # (
	.SIM(SIM)
) debounce_inst1 (
    .clk(clk_125mhz),
	.pb_in_n(start_patgen_i),
	.pb_out(start_patgen_o)
);

debounce # (
	.SIM(SIM)
) debounce_inst2 (
    .clk(clk_125mhz),
	.pb_in_n(patgen_mode_i),
	.pb_out(patgen_mode_o)
);

traffic_genchk #(
	.MAX_DATA_WIDTH(8),
	.FRAME_LEN_MIN(16'd66),
	.FRAME_LEN_MAX(16'd9600),
	.FRAME_LEN_INIT(16'd1500),
	.CONTINUOUS_TRAFFIC (CONTINUOUS_TRAFFIC),
	.NUM_PKT(12)
) u_traffic_genchk (
	.txclk(usr_clk_o), 
	.rxclk(usr_clk_o),
	.txclk_en((SPEED_MODE==2'b10) ? 1'b1 : sgmii_tx_clk_en_o),
	.rxclk_en((SPEED_MODE==2'b10) ? 1'b1 : sgmii_rx_clk_en_o),
	.rstn(reset_n_i_pad & an_link_ok_o), 
	.inReady(axis_tx_tready_o),
	.outData(axis_tx_tdata_i),
	.outKeep(),
	.outValid(axis_tx_tvalid_i),
	.outUser(),
	.outLast(axis_tx_tlast_i),
	.outReady(),
	.inData(axis_rx_tdata_o),
	.inKeep(1'b1),
	.inValid(axis_rx_tvalid_o),
	.inUser(1'b0),
	.inLast(axis_rx_tlast_o),
	.compareFail(cmpfail_o),
	.done(patgen_done_o),
	.inStart_patgen(start_patgen_o), 
	.pause_gen_i(~pause_gen_o),
	.frame_length_i(PATGEN_MODE)
);

`include "../../dut_inst.v"

//7-segment LED control for Avant X/G versa
//Status indicator, SGMII operation speed, and pattern generator frame length
always @(posedge clk_125mhz or negedge reset_n_i_pad) begin
	if(~reset_n_i_pad) begin
		SPEED_MODE <= 2'b10;
		PATGEN_MODE  <= 2'b00;
		svnseg_a_reg <= 1'b0;
		svnseg_b_reg <= 1'b0;
		svnseg_c_reg <= 1'b0;
		svnseg_d_reg <= 1'b0;
		svnseg_e_reg <= 1'b0;
		svnseg_f_reg <= 1'b0;
		svnseg_g_reg <= 1'b0;
		svnseg_spd_cfg_0_reg <= 1'b0;
		svnseg_spd_cfg_1_reg <= 1'b0;
		svnseg_en_dig1_reg <= 1'b1;
		svnseg_en_dig2_reg <= 1'b0;
		svnseg_en_dig3_reg <= 1'b0;
		svnseg_counter <= 'd0;
		rx_valid_dect <= 1'b0;
		patgen_mode_o_d <= 1'b1;
	end else begin	
		if (axis_rx_tvalid_o == 1'b1) begin
			rx_valid_dect <= 1;
		end	else if (axis_rx_tlast_o == 1'b1) begin
			rx_valid_dect <= 0;
		end	
		
		patgen_mode_o_d <= patgen_mode_o;
		if ((patgen_mode_o_d == 1'b0) & (patgen_mode_o == 1'b1)) begin
			PATGEN_MODE <= PATGEN_MODE + 1'd1;
		end 
		if (PATGEN_MODE == 2'd3) begin
			PATGEN_MODE <= 2'd0;
		end
		
		if (!speed_config_0 & !speed_config_1 & pll_lock) begin
			SPEED_MODE <= 2'b00;
			if(svnseg_counter < 'd32000 ) begin
				svnseg_counter <= svnseg_counter + 1;
				svnseg_en_dig1_reg <= 1'b0;
				svnseg_en_dig2_reg <= 1'b1;
				svnseg_en_dig3_reg <= 1'b0;
				svnseg_a_reg <= 1'b1;
				svnseg_b_reg <= 1'b1;
				svnseg_c_reg <= 1'b1;
				svnseg_d_reg <= 1'b1;
				svnseg_e_reg <= 1'b1;
				svnseg_f_reg <= 1'b1;
				svnseg_g_reg <= 1'b0;
			end else if(svnseg_counter > 'd31999 & svnseg_counter < 'd64000  ) begin
				svnseg_counter <= svnseg_counter + 1;
				svnseg_en_dig1_reg <= 1'b0;
				svnseg_en_dig2_reg <= 1'b0;
				svnseg_en_dig3_reg <= 1'b1;
				if (PATGEN_MODE == 2'd0) begin
					svnseg_a_reg <= 1'b1;
					svnseg_b_reg <= 1'b1;
					svnseg_c_reg <= 1'b1;
					svnseg_d_reg <= 1'b1;
					svnseg_e_reg <= 1'b1;
					svnseg_f_reg <= 1'b1;
					svnseg_g_reg <= 1'b0;
				end else if (PATGEN_MODE == 2'd1) begin
					svnseg_a_reg <= 1'b0;
					svnseg_b_reg <= 1'b1;
					svnseg_c_reg <= 1'b1;
					svnseg_d_reg <= 1'b0;
					svnseg_e_reg <= 1'b0;
					svnseg_f_reg <= 1'b0;
					svnseg_g_reg <= 1'b0;
				end else if (PATGEN_MODE == 2'd2) begin
					svnseg_a_reg <= 1'b1;
					svnseg_b_reg <= 1'b1;
					svnseg_c_reg <= 1'b0;
					svnseg_d_reg <= 1'b1;
					svnseg_e_reg <= 1'b1;
					svnseg_f_reg <= 1'b0;
					svnseg_g_reg <= 1'b1;
				end else begin
					svnseg_a_reg <= 1'b0;
					svnseg_b_reg <= 1'b0;
					svnseg_c_reg <= 1'b0;
					svnseg_d_reg <= 1'b0;
					svnseg_e_reg <= 1'b0;
					svnseg_f_reg <= 1'b0;
					svnseg_g_reg <= 1'b0;
				end
			end else if(svnseg_counter > 'd63999 & svnseg_counter < 'd96000)begin
				svnseg_counter <= svnseg_counter + 1;
				svnseg_en_dig1_reg <= 1'b1;
				svnseg_en_dig2_reg <= 1'b0;
				svnseg_en_dig3_reg <= 1'b0;
				svnseg_a_reg <= patgen_done_o;
				svnseg_b_reg <= reset_n_i_pad;
				svnseg_c_reg <= an_link_ok_o;
				svnseg_d_reg <= apb_done;
				svnseg_e_reg <= axis_tx_tvalid_i | patgen_done_o;
				svnseg_f_reg <= rx_valid_dect | patgen_done_o;
				svnseg_g_reg <= cmpfail_o;
			end else begin
				svnseg_counter <= 0;
			end
		end else if (!speed_config_0 & speed_config_1 & pll_lock) begin
			SPEED_MODE <= 2'b01;
			if(svnseg_counter < 'd32000 ) begin
				svnseg_counter <= svnseg_counter + 1;
				svnseg_en_dig1_reg <= 1'b0;
				svnseg_en_dig2_reg <= 1'b1;
				svnseg_en_dig3_reg <= 1'b0;
				svnseg_a_reg <= 1'b0;
				svnseg_b_reg <= 1'b1;
				svnseg_c_reg <= 1'b1;
				svnseg_d_reg <= 1'b0;
				svnseg_e_reg <= 1'b0;
				svnseg_f_reg <= 1'b0;
				svnseg_g_reg <= 1'b0;
			end else if(svnseg_counter > 'd31999 & svnseg_counter < 'd64000 ) begin
				svnseg_counter <= svnseg_counter + 1;
				svnseg_en_dig1_reg <= 1'b0;
				svnseg_en_dig2_reg <= 1'b0;
				svnseg_en_dig3_reg <= 1'b1;
				if (PATGEN_MODE == 2'd0) begin
					svnseg_a_reg <= 1'b1;
					svnseg_b_reg <= 1'b1;
					svnseg_c_reg <= 1'b1;
					svnseg_d_reg <= 1'b1;
					svnseg_e_reg <= 1'b1;
					svnseg_f_reg <= 1'b1;
					svnseg_g_reg <= 1'b0;
				end else if (PATGEN_MODE == 2'd1) begin
					svnseg_a_reg <= 1'b0;
					svnseg_b_reg <= 1'b1;
					svnseg_c_reg <= 1'b1;
					svnseg_d_reg <= 1'b0;
					svnseg_e_reg <= 1'b0;
					svnseg_f_reg <= 1'b0;
					svnseg_g_reg <= 1'b0;
				end else if (PATGEN_MODE == 2'd2) begin
					svnseg_a_reg <= 1'b1;
					svnseg_b_reg <= 1'b1;
					svnseg_c_reg <= 1'b0;
					svnseg_d_reg <= 1'b1;
					svnseg_e_reg <= 1'b1;
					svnseg_f_reg <= 1'b0;
					svnseg_g_reg <= 1'b1;
				end else begin
					svnseg_a_reg <= 1'b0;
					svnseg_b_reg <= 1'b0;
					svnseg_c_reg <= 1'b0;
					svnseg_d_reg <= 1'b0;
					svnseg_e_reg <= 1'b0;
					svnseg_f_reg <= 1'b0;
					svnseg_g_reg <= 1'b0;
				end
			end else if(svnseg_counter > 'd63999 & svnseg_counter < 'd96000)begin
				svnseg_counter <= svnseg_counter + 1;
				svnseg_en_dig1_reg <= 1'b1;
				svnseg_en_dig2_reg <= 1'b0;
				svnseg_en_dig3_reg <= 1'b0;
				svnseg_a_reg <= patgen_done_o;
				svnseg_b_reg <= reset_n_i_pad;
				svnseg_c_reg <= an_link_ok_o;
				svnseg_d_reg <= apb_done;
				svnseg_e_reg <= axis_tx_tvalid_i | patgen_done_o;
				svnseg_f_reg <= rx_valid_dect | patgen_done_o;
				svnseg_g_reg <= cmpfail_o;
			end else begin
				svnseg_counter <= 0;
			end
		end else if (speed_config_0 & !speed_config_1 & pll_lock) begin
			SPEED_MODE <= 2'b10;
			if(svnseg_counter < 'd32000) begin
				svnseg_counter <= svnseg_counter + 1;
				svnseg_en_dig1_reg <= 1'b0;
				svnseg_en_dig2_reg <= 1'b1;
				svnseg_en_dig3_reg <= 1'b0;
				svnseg_a_reg <= 1'b1;
				svnseg_b_reg <= 1'b1;
				svnseg_c_reg <= 1'b0;
				svnseg_d_reg <= 1'b1;
				svnseg_e_reg <= 1'b1;
				svnseg_f_reg <= 1'b0;
				svnseg_g_reg <= 1'b1;
			end else if(svnseg_counter > 'd31999 & svnseg_counter < 'd64000 ) begin
				svnseg_counter <= svnseg_counter + 1;
				svnseg_en_dig1_reg <= 1'b0;
				svnseg_en_dig2_reg <= 1'b0;
				svnseg_en_dig3_reg <= 1'b1;
				if (PATGEN_MODE == 2'd0) begin
					svnseg_a_reg <= 1'b1;
					svnseg_b_reg <= 1'b1;
					svnseg_c_reg <= 1'b1;
					svnseg_d_reg <= 1'b1;
					svnseg_e_reg <= 1'b1;
					svnseg_f_reg <= 1'b1;
					svnseg_g_reg <= 1'b0;
				end else if (PATGEN_MODE == 2'd1) begin
					svnseg_a_reg <= 1'b0;
					svnseg_b_reg <= 1'b1;
					svnseg_c_reg <= 1'b1;
					svnseg_d_reg <= 1'b0;
					svnseg_e_reg <= 1'b0;
					svnseg_f_reg <= 1'b0;
					svnseg_g_reg <= 1'b0;
				end else if (PATGEN_MODE == 2'd2) begin
					svnseg_a_reg <= 1'b1;
					svnseg_b_reg <= 1'b1;
					svnseg_c_reg <= 1'b0;
					svnseg_d_reg <= 1'b1;
					svnseg_e_reg <= 1'b1;
					svnseg_f_reg <= 1'b0;
					svnseg_g_reg <= 1'b1;
				end else begin
					svnseg_a_reg <= 1'b0;
					svnseg_b_reg <= 1'b0;
					svnseg_c_reg <= 1'b0;
					svnseg_d_reg <= 1'b0;
					svnseg_e_reg <= 1'b0;
					svnseg_f_reg <= 1'b0;
					svnseg_g_reg <= 1'b0;
				end
			end else if(svnseg_counter > 'd63999 & svnseg_counter < 'd96000)begin
				svnseg_counter <= svnseg_counter + 1;
				svnseg_en_dig1_reg <= 1'b1;
				svnseg_en_dig2_reg <= 1'b0;
				svnseg_en_dig3_reg <= 1'b0;
				svnseg_a_reg <= patgen_done_o;
				svnseg_b_reg <= reset_n_i_pad & pll_lock;
				svnseg_c_reg <= tx_pma_rdy_o & rx_pma_rdy_o & an_link_ok_o;
				svnseg_d_reg <= apb_done;
				svnseg_e_reg <= axis_tx_tvalid_i | patgen_done_o;
				svnseg_f_reg <= rx_valid_dect | patgen_done_o;
				svnseg_g_reg <= cmpfail_o;
			end else begin
				svnseg_counter <= 0;
			end
		end	
	end
end

endmodule


