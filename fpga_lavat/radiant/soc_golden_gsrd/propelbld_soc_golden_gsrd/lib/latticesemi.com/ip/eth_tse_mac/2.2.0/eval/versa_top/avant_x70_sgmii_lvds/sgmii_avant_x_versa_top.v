`include "apb_module.v"
`include "debounce.v"
`include "osc_ip.v"
`include "traffic_genchk.v"
`include "tx_pll.v"

//MAC+SGMII hardware ED, with PCS loopback
module sgmii_avant_x_versa_top # (
	parameter CONTINUOUS_TRAFFIC = 1,
	parameter SIM = 0
)(
	input pll_refclk, 
	output mr_an_complete_o,
	output mr_page_rx_o,
	output clk_gddr_o, 
	
	//7 SEGMENT
	output svnseg_en_dig1,
	output svnseg_en_dig2,
	output svnseg_en_dig3,
	output svnseg_a_o,
	output svnseg_b_o,
	output svnseg_c_o,
	output svnseg_d_o,
	output svnseg_e_o,
	output svnseg_f_o,
	output svnseg_g_o,
	output dummy,

	//SGMII serial
	input ser_rx_i,
	output ser_tx_o,

	//pattern gen
	input start_patgen_i,
	input pause_gen_i,
	
	//reset
	input reset_n_i_pad,
	
	//TSE speed config
	input speed_config_0,
	input speed_config_1
);
//TSE speed config, concatenation of 2 input from speed_config_0 and speed_config_1
//1G speed = 10; 100M speed = 01; 10M speed = 00
//e.g. 1G config; speed_config_0=1 AND speed_config_1=0 to get 10
//speed_config_0 is dip switch labeled DIP_SW_3 in Avant-X/G versa
//speed_config_1 is DIP_SWITCH labeled DIP_SW_4 in Avant-X/G versa
reg [1:0] SPEED_MODE; 

//clock definition
wire pllclk_250;
wire plllock_o;
wire usr_clk_o;
wire sysbus_clk_i;

//clk_en from TSE IP for 100M/10M
wire sgmii_tx_clk_en_o;
wire sgmii_rx_clk_en_o;

wire apb_done;
wire an_link_ok_o;
wire patgen_done_o;
wire cmpfail_o;
wire [15:0] mr_lp_adv_ability_o;
//APB interface
wire [31:0] apb_prdata_o;
wire apb_request_o;
wire apb_pwrite_i;
wire [10:0] apb_paddr_i; 
wire [31:0] apb_pwdata_i;
wire apb_pready_o;
wire apb_psel_i = apb_request_o;
wire apb_penable_i = apb_request_o;
wire apb_pslverr_o;
	
//AXI-stream
wire [7:0] axis_tx_tdata_i;
wire axis_tx_tready_o;
wire axis_tx_tvalid_i;
wire axis_tx_tlast_i;
wire axis_rx_tready_i = 1'b1;
wire [7:0] axis_rx_tdata_o;
wire axis_rx_tvalid_o;
wire axis_rx_tlast_o;
wire axis_rx_tkeep_o;

wire reset_n_i = reset_n_i_pad & plllock_o;
wire gbe_mode_i = 1'b1;
wire clk_i = pllclk_250;
wire debug_link_timer_short_i = 1'b0;
wire force_isolate_i = 1'b0;
wire force_loopback_i = 1'b1;
wire force_unidir_i = 1'b0;
wire ignore_pkt_i = 1'b0;
wire [15:0] mr_adv_ability_i = 16'h4001;
wire mr_an_enable_i = 1'b0;
wire mr_main_reset_i = ~reset_n_i_pad;
wire mr_restart_an_i = ~reset_n_i_pad;
wire [1:0] operational_rate_i = SPEED_MODE;
wire pll_refclk_i = pllclk_250;
wire tx_fifoctrl_i = 1'b0;
wire tx_sndpausreq_i = 1'b0;
wire [15:0] tx_sndpaustim_i = 16'h0000;
wire int_o;
wire cpu_if_gbit_en_o;
wire rx_eof_o;
wire rx_error_o;
wire rx_fifo_error_o;
wire [31:0] rx_stat_vector_o;
wire rx_staten_o;
wire tx_discfrm_o;
wire tx_done_o;
wire tx_macread_o;
wire tx_staten_o;
wire [31:0] tx_statvec_o;

//debounced signal from push button
wire pause_gen_o;
reg pause_i;

reg svnseg_en_dig1_reg;
reg svnseg_en_dig2_reg;
reg svnseg_en_dig3_reg;
reg svnseg_a_reg;
reg svnseg_b_reg;
reg svnseg_c_reg;
reg svnseg_d_reg;
reg svnseg_e_reg;
reg svnseg_f_reg;
reg svnseg_g_reg;
reg svnseg_spd_cfg_0_reg;
reg svnseg_spd_cfg_1_reg;
reg [23:0] svnseg_counter;
reg rx_valid_dect;

assign svnseg_en_dig1 = svnseg_en_dig1_reg;
assign svnseg_en_dig2 = svnseg_en_dig2_reg;
assign svnseg_en_dig3 = svnseg_en_dig3_reg;
assign svnseg_a_o = svnseg_a_reg;
assign svnseg_b_o = svnseg_b_reg;
assign svnseg_c_o = svnseg_c_reg;
assign svnseg_d_o = svnseg_d_reg;
assign svnseg_e_o = svnseg_e_reg;
assign svnseg_f_o = svnseg_f_reg;
assign svnseg_g_o = svnseg_g_reg;

//founcdation IP for OSC, generating 320Mhz clk
osc_ip u_OSC(
	.en_i(1'b1),
	.clk_sel_i(1'b1),
	.clk_out_o(sysbus_clk_i)
);

//founcdation IP for PLL, generating 250Mhz clk
tx_pll u_tx_pll(
	.rstn_i(reset_n_i_pad), 
	.clki_i(sysbus_clk_i), //320Mhz input 
	.lock_o(plllock_o),
	.clkop_o(pllclk_250)   //250mhz output 
);

apb_module u_apb_init (
	.apb_clk_i(pllclk_250),
	.apb_reset_i(reset_n_i_pad & plllock_o & an_link_ok_o), 
	.apb_ready_i(apb_pready_o), 
	.apb_request_o(apb_request_o),
	.apb_prdata_i(apb_prdata_o),
	.apb_wr_rdn_o(apb_pwrite_i), 
	.apb_offset_o(apb_paddr_i), 
	.apb_wdata_o(apb_pwdata_i), 
	.done(apb_done) 
); 

traffic_genchk #(
	.MAX_DATA_WIDTH(8),
	.FRAME_LEN_INIT(16'd66),
	.FRAME_LEN_MAX(16'd70),
	.CONTINUOUS_TRAFFIC (CONTINUOUS_TRAFFIC),
	.NUM_PKT(12)
) u_traffic_genchk (
	.txclk(usr_clk_o), 
	.rxclk(usr_clk_o),
	.txclk_en((SPEED_MODE==2'b10) ? 1'b1 : sgmii_tx_clk_en_o),
	.rxclk_en((SPEED_MODE==2'b10) ? 1'b1 : sgmii_rx_clk_en_o),
	.rstn(reset_n_i_pad & plllock_o & apb_done & an_link_ok_o), 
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
	.inStart_patgen(start_patgen_i), 
	.pause_gen_i(pause_i)
);

//debounce hardware push button mechanical signal
//SIM=1 will bypass this module, for simulation use only
debounce # (
	.SIM(SIM)
) debounce_inst (
    .clk(usr_clk_o),
	.pb_in_n(pause_gen_i),
	.pb_out(pause_gen_o)
);

// =============================================================================
// Generated Ethernet IP
// =============================================================================
`include "../../dut_inst.v"

//pause or resume transmitter continuous traffic
always @(posedge sysbus_clk_i or negedge reset_n_i_pad) begin
	if(~reset_n_i_pad) begin
		pause_i <= 1'b0;
	end else if (start_patgen_i) begin	
		pause_i <= ~pause_gen_o;
	end
end

//7-segment LED control for Avant X/G versa
always @(posedge sysbus_clk_i or negedge reset_n_i_pad) begin
	if(~reset_n_i_pad) begin
		SPEED_MODE <= 2'b10;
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
	end else begin	
		if (axis_rx_tvalid_o == 1'b1) begin
			rx_valid_dect <= 1;
		end	else if (axis_rx_tlast_o == 1'b1) begin
			rx_valid_dect <= 0;
		end	
		if (!speed_config_0 & !speed_config_1) begin
			SPEED_MODE <= 2'b00;
			if(svnseg_counter < 'd32000 & an_link_ok_o) begin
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
			end else if(svnseg_counter > 'd31999 & svnseg_counter < 'd64000  & an_link_ok_o) begin
				svnseg_counter <= svnseg_counter + 1;
				svnseg_en_dig1_reg <= 1'b0;
				svnseg_en_dig2_reg <= 1'b0;
				svnseg_en_dig3_reg <= 1'b1;
				svnseg_a_reg <= 1'b1;
				svnseg_b_reg <= 1'b1;
				svnseg_c_reg <= 1'b1;
				svnseg_d_reg <= 1'b1;
				svnseg_e_reg <= 1'b1;
				svnseg_f_reg <= 1'b1;
				svnseg_g_reg <= 1'b0;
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
		end else if (!speed_config_0 & speed_config_1) begin
			SPEED_MODE <= 2'b01;
			if(svnseg_counter < 'd32000  & an_link_ok_o) begin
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
			end else if(svnseg_counter > 'd31999 & svnseg_counter < 'd64000  & an_link_ok_o) begin
				svnseg_counter <= svnseg_counter + 1;
				svnseg_en_dig1_reg <= 1'b0;
				svnseg_en_dig2_reg <= 1'b0;
				svnseg_en_dig3_reg <= 1'b1;
				svnseg_a_reg <= 1'b0;
				svnseg_b_reg <= 1'b1;
				svnseg_c_reg <= 1'b1;
				svnseg_d_reg <= 1'b0;
				svnseg_e_reg <= 1'b0;
				svnseg_f_reg <= 1'b0;
				svnseg_g_reg <= 1'b0;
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
		end else if (speed_config_0 & !speed_config_1) begin
			SPEED_MODE <= 2'b10;
			if(svnseg_counter < 'd32000 & an_link_ok_o) begin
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
			end else if(svnseg_counter > 'd31999 & svnseg_counter < 'd64000  & an_link_ok_o) begin
				svnseg_counter <= svnseg_counter + 1;
				svnseg_en_dig1_reg <= 1'b0;
				svnseg_en_dig2_reg <= 1'b0;
				svnseg_en_dig3_reg <= 1'b1;
				svnseg_a_reg <= 1'b1;
				svnseg_b_reg <= 1'b1;
				svnseg_c_reg <= 1'b1;
				svnseg_d_reg <= 1'b1;
				svnseg_e_reg <= 1'b1;
				svnseg_f_reg <= 1'b1;
				svnseg_g_reg <= 1'b0;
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
		end
	end
end

endmodule