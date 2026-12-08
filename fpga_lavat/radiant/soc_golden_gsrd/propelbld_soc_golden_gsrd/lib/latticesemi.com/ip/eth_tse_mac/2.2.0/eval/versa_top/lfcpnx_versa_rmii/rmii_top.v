`include "apb_module.v"
`include "debounce.v"
`include "osc_ip.v"
`include "traffic_genchk.v"
`include "tx_pll.v"

module rmii_top# (
	parameter CONTINUOUS_TRAFFIC = 1,
	parameter SIM = 0
)(
	input	resetn_i,
	output	rmii_txen,
	output	[1:0] rmii_txd,
	output	rmii_ref_clk_o,
	input	[1:0] rmii_rxd,
	input	rmii_csr_dv,
	output	[7:0] led,
	input	patgen_start,	
	output	patgen_done,
	output	compareFail
);
localparam SPEED = "100M"; //defines "100M" or "10M".

wire clk_i;
wire apb_pready_o;
wire [31:0] apb_prdata_o;
wire apb_request_o;
wire apb_pwrite_i;
wire [10:0] apb_paddr_i; 
wire [31:0] apb_pwdata_i;
wire apb_done;
wire axis_tx_tready_o;
wire axis_tx_tvalid_i;
wire axis_tx_tlast_i;
wire [7:0] axis_tx_tdata_i;
wire axis_rx_tvalid_o;
wire axis_rx_tlast_o;
wire [7:0] axis_rx_tdata_o;
wire axis_tx_tkeep_i;
wire rmii_ref_clk_i;
wire rmii_rx_crs_dv_i;
wire rmii_rx_er_i;
wire [1:0] rmii_rxd_i;
wire axis_rx_tkeep_o;
wire int_o;
wire rmii_tx_en_o;
wire [1:0] rmii_txd_o;
wire pll_clk_125;
wire pll_clk_50;
wire pll_lock;
wire clk_150;
wire apb_psel_i = apb_request_o;
wire apb_penable_i = apb_request_o;
wire apb_pslverr_o;
wire ignore_pkt_i = 1'b0;
wire reset_n_i = (resetn_i & pll_lock);
wire rmii_clk_en_o;
wire tx_fifoctrl_i = 1'b0;
wire tx_sndpausreq_i = 1'b0;
wire [15:0] tx_sndpaustim_i = 16'h0000;
wire axis_rx_tready_i = 1'b1;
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
wire patgen_start_debounce;
reg patgen_start_debounce_pre;
reg pause_i;
reg pause_i_d;
reg [3:0] pause_count;
reg rx_valid_dect;

assign led[0] = pll_lock;
assign led[1] = apb_done;
assign led[2] = axis_tx_tvalid_i;
assign led[3] = rx_valid_dect; 
assign led[4] = patgen_done;
assign led[5] = compareFail;
assign led[6] = (SPEED=="100M") ? 1'b1 : 1'b0;
assign led[7] = (SPEED=="10M") ? 1'b1 : 1'b0;
	
assign clk_i = pll_clk_50;
assign rmii_ref_clk_i = pll_clk_50;
assign rmii_ref_clk_o = pll_clk_50;

assign rmii_txd = rmii_txd_o;
assign rmii_txen = rmii_tx_en_o;
assign rmii_rxd_i = rmii_rxd;
assign rmii_rx_crs_dv_i = rmii_csr_dv;
assign rmii_rx_er_i = 1'b0;
assign axis_rx_tkeep_o = 1'b0;

always @(posedge pll_clk_50 or negedge resetn_i) begin
	if(~resetn_i) begin
		pause_i <= 1'b0;
		pause_i_d <= 1'b0;
		pause_count <= 'd0;
		patgen_start_debounce_pre <= 1'b0;
	end else if (pause_i_d == 1 & pause_count < 14) begin	
		pause_i <= 1'b1; 
		pause_i_d <= 1'b1;
		patgen_start_debounce_pre <= patgen_start_debounce;
		pause_count <= pause_count + 1;
	end else if (patgen_start_debounce_pre != patgen_start_debounce) begin	
		pause_i_d <= 1'b1;
		patgen_start_debounce_pre <= patgen_start_debounce;
	end else begin
		pause_i <= 1'b0;
		pause_i_d <= 1'b0;
		patgen_start_debounce_pre <= patgen_start_debounce;
		pause_count <= 'd0;
	end 
	
	if(~resetn_i) begin
		rx_valid_dect <= 1'b0;
	end else begin
		if (axis_rx_tvalid_o == 1'b1) begin
			rx_valid_dect <= 1;
		end	else if (axis_rx_tlast_o == 1'b1) begin
			rx_valid_dect <= 0;
		end	
	end 
end

GSR GSR_INST (
	.CLK(1'b0),
	.GSR_N(resetn_i)
); 

osc_ip u_osc_ip (
	.hf_out_en_i(1'b1),          
	.hf_clk_out_o(clk_150) 
);   

tx_pll u_tx_pll(
	.clki_i(clk_150),
	.rstn_i(resetn_i),
	.clkop_o(pll_clk_125),
	.clkos_o(pll_clk_50),
	.lock_o(pll_lock)
);

debounce # (
	.SIM(SIM)
	) debounce_inst (
	.clk(pll_clk_50),
	.pb_in_n(patgen_start),
	.pb_out(patgen_start_debounce)
);
	
apb_module u_apb_init (
	.apb_clk_i(pll_clk_50),
	.apb_reset_i(resetn_i & pll_lock),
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
	.NUM_PKT(8)
) u_traffic_genchk (
	.txclk(rmii_ref_clk_i), 
	.rxclk(rmii_ref_clk_i),
	.txclk_en(rmii_clk_en_o),
	.rxclk_en(rmii_clk_en_o),
	.rstn(resetn_i & apb_done), 
	.inReady(axis_tx_tready_o),
	.outData(axis_tx_tdata_i),
	.outKeep(axis_tx_tkeep_i),
	.outValid(axis_tx_tvalid_i),
	.outUser(),
	.outLast(axis_tx_tlast_i),
	.outReady(),
	.inData(axis_rx_tdata_o),
	.inKeep(1'b1),
	.inValid(axis_rx_tvalid_o),
	.inUser(1'b0),
	.inLast(axis_rx_tlast_o),
	.compareFail(compareFail),
	.done(patgen_done),
	.inStart_patgen(patgen_start_debounce),
	.pause_gen_i(pause_i)
);

// =============================================================================
// Generated Ethernet IP
// =============================================================================
`include "../../dut_inst.v"
endmodule

