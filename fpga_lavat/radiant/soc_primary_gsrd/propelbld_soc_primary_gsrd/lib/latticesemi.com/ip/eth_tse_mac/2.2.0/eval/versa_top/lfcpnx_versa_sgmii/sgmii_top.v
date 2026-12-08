`include "apb_module.v"
`include "debounce.v"
`include "osc_ip.v"
`include "traffic_genchk.v"

module top#(
	parameter CONTINUOUS_TRAFFIC = 1,
	parameter SIM = 0
)(	
	//7 SEGMENT
	output [7:0] led,

	input sd0rxn_i,
	input sd0rxp_i,
	output sd0txn_o,
	output sd0txp_o,

	output sfp_tx_disable_o,
	//pattern gen
	input start_patgen_i,
	
	//reset
	input reset_n_i_pad,
	
	//TSE speed config
	input speed_config_0,
	input speed_config_1,
	
	//CPNX Versa on-board 125Mhz OSC
	input osc_ref_i
);

//TSE speed config, concatenation of 2 input from speed_config_0 and speed_config_1
//1G speed = 10; 100M speed = 01; 10M speed = 00
//e.g. 1G config; speed_config_0=1 AND speed_config_1=0 to get 10
//speed_config_0 is dip switch labeled SW3 on CPNX versa
//speed_config_1 is dip switch labeled SW4 on CPNX versa
reg [1:0] SPEED_MODE; 
reg patgen_start_debounce_pre;
reg patgen_start_init;
reg pause_i;
reg pause_i_d;
reg [6:0] pause_count;
reg rx_valid_dect;

wire patgen_start_debounce;

wire apb_request_o;
wire apb_done;
wire cmpfail_o;
wire patgen_done_o;

wire [10:0] apb_paddr_i;
wire apb_psel_i = apb_request_o;
wire apb_penable_i = apb_request_o;
wire apb_pwrite_i;
wire [31:0] apb_prdata_o;
wire [31:0] apb_pwdata_i;
wire apb_pready_o;
wire apb_pslverr_o;

wire axis_tx_tready_o;
wire axis_tx_tvalid_i;
wire axis_tx_tlast_i;
wire axis_tx_tkeep_i;
wire [7:0]axis_tx_tdata_i;

wire mpcs_lmmi_request_i;
wire mpcs_lmmi_wr_rnd_i;
wire [5:0] mpcs_lmmi_offset_i;
wire [7:0] mpcs_lmmi_wdata_i;
wire [7:0] mpcs_lmmi_rdata_o;
wire mpcs_lmmi_rdata_valid_o;
wire mpcs_lmmi_ready_o;

wire clk_i = osc_ref_i;
wire epcs_clkin_i = osc_ref_i;
wire debug_link_timer_short_i = SIM;
wire force_isolate_i;
wire force_loopback_i = 1'b0;
wire force_unidir_i;
wire gbe_mode_i = 1'b0;
wire ignore_pkt_i = 1'b0;

wire [15:0] mr_adv_ability_i = 16'h4001;
wire mr_an_enable_i = 1'b1;
wire mr_main_reset_i = ~reset_n_i_pad;
wire mr_restart_an_i = ~reset_n_i_pad;
wire [1:0] operational_rate_i = SPEED_MODE;

wire use_refmux_i = 1'b1; 
wire [1:0] clksel_i = 2'b11; 
wire diffioclksel_i = 1'b0; 
wire sd_pll_refclk_i = osc_ref_i; 

wire pll_0_refclk_i = 1'b0;
wire pll_1_refclk_i = 1'b0;
wire sd_ext_0_refclk_i = 1'b0;
wire sd_ext_1_refclk_i = 1'b0;
wire reset_n_i = reset_n_i_pad;
wire sdq_refclkn_q0_i = 1'b0;
wire sdq_refclkn_q1_i = 1'b0;
wire sdq_refclkp_q0_i =1'b0;
wire sdq_refclkp_q1_i = 1'b0;
wire tx_fifoctrl_i = 1'b0;
wire tx_sndpausreq_i = 1'b0;
wire [15:0]tx_sndpaustim_i = 16'h0000;

wire axis_rx_tready_i = 1'b1;
wire axis_rx_tvalid_o;
wire axis_rx_tlast_o;
wire axis_rx_tkeep_o;
wire [7:0] axis_rx_tdata_o;

wire int_o;
wire an_link_ok_o;
wire cpu_if_gbit_en_o;
wire mr_an_complete_o;
wire [15:0] mr_lp_adv_ability_o;
wire mr_page_rx_o;
wire rx_eof_o;
wire rx_error_o;
wire rx_fifo_error_o;
wire [31:0] rx_stat_vector_o;
wire rx_staten_o;
wire sgmii_rx_clk_en_o;
wire sgmii_tx_clk_en_o;

wire tx_discfrm_o;
wire tx_done_o;
wire tx_macread_o;
wire tx_staten_o;
wire [31:0] tx_statvec_o;
wire usr_clk_o;

assign sfp_tx_disable_o = (1'b0);
assign led[0] = an_link_ok_o;
assign led[1] = apb_done;
assign led[2] = axis_tx_tvalid_i;
assign led[3] = rx_valid_dect;
assign led[4] = patgen_done_o;
assign led[5] = cmpfail_o;
assign led[6] = SPEED_MODE[0];
assign led[7] = SPEED_MODE[1];

apb_module apb_write_tsmac_inst (
    .apb_clk_i      (osc_ref_i),
    .apb_reset_i    (reset_n_i_pad & an_link_ok_o),
    .apb_ready_i    (apb_pready_o),
    .apb_request_o  (apb_request_o),
    .apb_wr_rdn_o   (apb_pwrite_i),
    .apb_offset_o   (apb_paddr_i),
    .apb_wdata_o    (apb_pwdata_i),
    .done           (apb_done)
);

debounce # (
	.SIM(SIM)
) debounce_patgen (
	.clk(osc_ref_i),
	.pb_in_n(start_patgen_i),
	.pb_out(patgen_start_debounce)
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
	.inStart_patgen(start_patgen_i), 
	.pause_gen_i(pause_i)
);
// =============================================================================
// Generated Ethernet IP
// =============================================================================
`include "../../dut_inst.v"

//SGMII speed change
always @(posedge osc_ref_i or negedge reset_n_i_pad) begin
	if(~reset_n_i_pad) begin
		SPEED_MODE <= 2'b10;
		rx_valid_dect <= 1'b0;
	end else begin	
		if (axis_rx_tvalid_o == 1'b1) begin
			rx_valid_dect <= 1;
		end	else if (axis_rx_tlast_o == 1'b1) begin
			rx_valid_dect <= 0;
		end	
		if (!speed_config_0 & !speed_config_1) begin
			SPEED_MODE <= 2'b00;
		end else if (!speed_config_0 & speed_config_1) begin
			SPEED_MODE <= 2'b01;
		end else if (speed_config_0 & !speed_config_1) begin
			SPEED_MODE <= 2'b10;
		end
	end
end

always @(posedge osc_ref_i or negedge reset_n_i_pad) begin
	if(~reset_n_i_pad) begin
		pause_i <= 1'b0;
		pause_i_d <= 1'b0;
		pause_count <= 1'd0;
		patgen_start_init <= 1'd0;
		patgen_start_debounce_pre <= 1'b0;
	end else if (pause_i_d == 1 & pause_count < 126) begin	
		if (patgen_start_init == 1) begin
			pause_i <= 1'b1; 
			pause_i_d <= 1'b1;
			patgen_start_debounce_pre <= patgen_start_debounce;
			pause_count <= pause_count + 1;
		end else begin
			patgen_start_debounce_pre <= patgen_start_debounce;
			patgen_start_init <= 1;
			pause_count <= 127;
		end
	end else if (patgen_start_debounce_pre != patgen_start_debounce) begin	
		pause_i_d <= 1'b1;
		patgen_start_debounce_pre <= patgen_start_debounce;
	end else begin
		pause_i <= 1'b0;
		pause_i_d <= 1'b0;
		patgen_start_debounce_pre <= patgen_start_debounce;
		pause_count <= 'd0;
	end 
end
endmodule