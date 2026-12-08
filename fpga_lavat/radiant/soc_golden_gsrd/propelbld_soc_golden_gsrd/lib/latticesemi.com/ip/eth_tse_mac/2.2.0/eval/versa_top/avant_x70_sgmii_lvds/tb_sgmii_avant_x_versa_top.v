`timescale 1ns/1ps
`include "sgmii_avant_x_versa_top.v"

module tb_top();
parameter CONTINUOUS_TRAFFIC = 1;
parameter SIM = 1;

wire pll_refclk;
wire mr_an_complete_o;
wire mr_page_rx_o;
wire clk_gddr_o;
wire svnseg_en_dig1;
wire svnseg_en_dig2;
wire svnseg_en_dig3;
wire svnseg_a_o;
wire svnseg_b_o;
wire svnseg_c_o;
wire svnseg_d_o;
wire svnseg_e_o;
wire svnseg_f_o;
wire svnseg_g_o;
wire ser_rx_i;
wire ser_tx_o;
wire start_patgen_i;
wire pause_gen_i;
wire reset_n_i_pad;
wire speed_config_0; 
wire speed_config_1;

wire plllock_o = u_versa_top.plllock_o;
wire apb_done = u_versa_top.apb_done;
wire usr_clk_o = u_versa_top.usr_clk_o;
wire an_link_ok_o = u_versa_top.an_link_ok_o;
wire patgen_done_o = u_versa_top.patgen_done_o;
wire cmpfail_o = u_versa_top.cmpfail_o;
wire [7:0] axis_txd_i = u_versa_top.axis_tx_tdata_i;
wire axis_tx_valid_i = u_versa_top.axis_tx_tvalid_i;
wire [7:0] axis_rxd_o = u_versa_top.axis_rx_tdata_o;
wire axis_rx_valid_o = u_versa_top.axis_rx_tvalid_o;

reg start_data_trans;
reg reset_n_i_pad_init;
reg pause;
reg speed_config_0_reg;
reg speed_config_1_reg;

assign sysbus_clk = u_versa_top.sysbus_clk_i;
assign reset_n_i_pad = reset_n_i_pad_init;
assign start_patgen_i = start_data_trans;
assign speed_config_0 = speed_config_0_reg;
assign speed_config_1 = speed_config_1_reg;
assign pause_gen_i = pause;
assign pll_refclk = 0;
//assign ser_rx_i = ser_tx_o;
GSRA GSR_INST (.GSR_N(reset_n_i_pad_init));
initial begin
	reset_n_i_pad_init = 0;
	start_data_trans = 0;
	pause = 1;
	//TSE speed config, concatenation of 2 character from speed_config_0_reg and speed_config_1_reg
	//1G speed 10; 100M speed 01; 10M speed 00
	//e.g. 1G config; speed_config_0_reg=1 AND speed_config_1_reg=0 to get 10
	//for low speed TSE, please update clock cycle accordinly, allowing longer run time for input trigger to take effect.
	speed_config_0_reg = 1;	
	speed_config_1_reg = 0;
	$display("************************************************");
	$display("Start of Simulation                             ");
	$display("************************************************");
	repeat (50) @(posedge sysbus_clk);
	reset_n_i_pad_init = 1;
	repeat (2000) @(posedge sysbus_clk);
	$display("+-----------------------------------------------");
    $display("RESET                                           ");
    $display("+-----------------------------------------------");
	 @(&plllock_o)
	repeat (200) @(posedge sysbus_clk);
	$display("+-----------------------------------------------");
    $display("PLL Lock done and waiting AL link ok            ");
    $display("+-----------------------------------------------");
	
	@(&an_link_ok_o)
	repeat (200) @(posedge sysbus_clk);
	$display("+-----------------------------------------------");
    $display("AL Link OK and start reg config                 ");
    $display("+-----------------------------------------------");

	@(&apb_done)
	repeat (200) @(posedge sysbus_clk);
	$display("+-----------------------------------------------");
    $display("APB Done and start patgen                       ");
    $display("+-----------------------------------------------");
									
	start_data_trans = 1;
	$display("+-----------------------------------------------");
    $display("Start Patgen                                    ");
    $display("+-----------------------------------------------");
    repeat (20000) @(posedge sysbus_clk);

	pause = 0; //pause traffic
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission 1st attempt           ");
    $display("+-----------------------------------------------");
	repeat (6000) @(posedge sysbus_clk);
	pause = 1; 
	repeat (20000) @(posedge sysbus_clk);
	
	pause = 0; //resume traffic
	$display("+-----------------------------------------------");
    $display("RESUME Patgen transmission 1st attempt          ");
    $display("+-----------------------------------------------");
	repeat (6000) @(posedge sysbus_clk);
	pause = 1; 
	repeat (50000) @(posedge sysbus_clk);
	
	pause = 0; //resume traffic
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission 2nd attempt           ");
    $display("+-----------------------------------------------");
	repeat (5000) @(posedge sysbus_clk);
	pause = 1; 
	repeat (50000) @(posedge sysbus_clk);
	
	pause = 0; //resume traffic
	$display("+-----------------------------------------------");
    $display("RESUME Patgen transmission 2nd attempt          ");
    $display("+-----------------------------------------------");
	repeat (5000) @(posedge sysbus_clk);
	pause = 1; 
	repeat (80000) @(posedge sysbus_clk);
	
	pause = 0; //resume traffic
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission 3rd attempt           ");
    $display("+-----------------------------------------------");
	repeat (4000) @(posedge sysbus_clk);
	pause = 1; 
	repeat (80000) @(posedge sysbus_clk);
	
	pause = 0; //resume traffic
	$display("+-----------------------------------------------");
    $display("RESUME Patgen transmission 3rd attempt          ");
    $display("+-----------------------------------------------");
	repeat (4000) @(posedge sysbus_clk);
	pause = 1; 
	repeat (100000) @(posedge sysbus_clk);
		
	pause = 0; //resume traffic
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission and END TEST          ");
    $display("+-----------------------------------------------");
	repeat (200) @(posedge sysbus_clk);
	pause = 1; 
	
		
	@(&patgen_done_o)
	repeat (6000) @(posedge sysbus_clk);
	if (cmpfail_o) begin
		$display("+-----------------------------------------------");
		$display("Compare FAIL                                    ");
		$display("+-----------------------------------------------");
	end else begin
		$display("+-----------------------------------------------");
		$display("Compare PASS                                    ");
		$display("SIMULATION PASSED                               ");
		$display("+-----------------------------------------------");
	end
	$finish(1);
end
	
sgmii_avant_x_versa_top #(
	.CONTINUOUS_TRAFFIC (CONTINUOUS_TRAFFIC),
	.SIM (SIM)
)u_versa_top(	
	.pll_refclk(pll_refclk),
	.mr_an_complete_o(mr_an_complete_o),
	.mr_page_rx_o(mr_page_rx_o),
	.clk_gddr_o(clk_gddr_o),
	.svnseg_en_dig1(svnseg_en_dig1),
	.svnseg_en_dig2(svnseg_en_dig2),
	.svnseg_en_dig3(svnseg_en_dig3),
	.svnseg_a_o(svnseg_a_o),
	.svnseg_b_o(svnseg_b_o),
	.svnseg_c_o(svnseg_c_o),
	.svnseg_d_o(svnseg_d_o),
	.svnseg_e_o(svnseg_e_o),
	.svnseg_f_o(svnseg_f_o),
	.svnseg_g_o(svnseg_g_o),
	.speed_config_0(speed_config_0),
	.speed_config_1(speed_config_1),
	.ser_rx_i(ser_rx_i),
	.ser_tx_o(ser_tx_o),
	.start_patgen_i(start_patgen_i),
	.pause_gen_i(pause_gen_i),
	.reset_n_i_pad(reset_n_i_pad)
);

endmodule
