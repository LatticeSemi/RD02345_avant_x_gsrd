`timescale 1ns/1ps
`include "sgmii_top.v"

module tb_top();
parameter CONTINUOUS_TRAFFIC = 1;
parameter SIM = 1;
localparam CLKPERIOD_156 = 6.4;
localparam CLKPERIOD_125 = 8.0;

wire pad_rxp_i;
wire pad_rxn_i;
wire pad_txp_o;
wire pad_txn_o;
wire start_patgen_i;
wire reset_n_i_pad;
wire speed_config_0;
wire speed_config_1;

wire plllock = u_top.pll_lock;
wire an_link_ok_o = u_top.an_link_ok_o;
wire apb_done = u_top.apb_done;
wire cmpfail_o = u_top.cmpfail_o;
wire cmpdone_o = u_top.patgen_done_o;

wire pad_refclkp_i;
wire pad_refclkn_i;

reg clk_125_i_reg;
reg clk_156_i_reg;
reg start_patgen_i_reg;
reg reset_n_i_reg;


reg pause_gen_i_reg;
reg patgen_mode_i_reg;
reg speed_config_0_reg;
reg speed_config_1_reg;

assign reset_n_i_pad = reset_n_i_reg;
assign start_patgen_i = start_patgen_i_reg;
assign patgen_mode_i = patgen_mode_i_reg;
assign pause_gen_i = pause_gen_i_reg;
assign speed_config_0 = speed_config_0_reg;
assign speed_config_1 = speed_config_1_reg;
assign pad_rxp_i = pad_txp_o;
assign pad_rxn_i = pad_txn_o;
assign pad_refclkp_i = clk_156_i_reg;
assign pad_refclkn_i = ~clk_156_i_reg;

GSR GSR_INST (
	.GSR_N(reset_n_i_reg),
	.CLK(clk_125_i_reg)
);
initial begin
	clk_125_i_reg = 1;
	clk_156_i_reg = 1;
	reset_n_i_reg = 0;
	start_patgen_i_reg = 0;
	pause_gen_i_reg = 1;
	patgen_mode_i_reg = 1;
	
	//TSE speed config, concatenation of 2 character from speed_config_0_reg and speed_config_1_reg
	//1G speed 10; 100M speed 01; 10M speed 00
	//e.g. 1G config; speed_config_0_reg=1 AND speed_config_1_reg=0 to get 10
	//for low speed TSE, please update clock cycle accordinly, allowing longer run time for input trigger to take effect.
	speed_config_0_reg = 1;	
	speed_config_1_reg = 0;
	$display("************************************************");
	$display("Start of Simulation                             ");
	$display("************************************************");
	repeat (20) @(posedge clk_125_i_reg);
	reset_n_i_reg = 1;
	$display("+-----------------------------------------------");
    $display("RESET                                           ");
    $display("+-----------------------------------------------");
	 @(&plllock)
	$display("+-----------------------------------------------");
    $display("PLL Lock done and waiting AL link ok            ");
    $display("+-----------------------------------------------");
	
	@(&an_link_ok_o)
	$display("+-----------------------------------------------");
    $display("AL Link OK and start reg config                 ");
    $display("+-----------------------------------------------");

	@(&apb_done)
	repeat (200) @(posedge clk_125_i_reg);
	$display("+-----------------------------------------------");
    $display("APB Done and start patgen                       ");
    $display("+-----------------------------------------------");
	
	//PATGEN_MODE is used for defining the packet length for traffic_genchk module. 
	//Go LOW and HIGH to mimic hardware push button active low operation
	//FIX = 0; RANDOM = 1; INCREMENT = 2; (will start with 2'd0; and each time the button is pressed, it will increment by 1)
	//FIX		= fixed size of packet length
	//RANDOM	= random within the ceiling and floor value of FRAME_BOUNDARY_MIN, FRAME_BOUNDARY_MAX. 
	//INCREMENT	= will increment starting from FRAME_BOUNDARY_MIN to FRAME_BOUNDARY_MAX, and will restart at FRAME_BOUNDARY_MIN.
	//Push once will increment the value of default 0 to 1, changing the packet length to RANDOM.
	patgen_mode_i_reg = 0;
	repeat (5) @(posedge clk_125_i_reg);
	patgen_mode_i_reg = 1;				
	repeat (5) @(posedge clk_125_i_reg);
	start_patgen_i_reg = 1;
	$display("+-----------------------------------------------");
    $display("Start Patgen                                    ");
    $display("+-----------------------------------------------");
    repeat (6000) @(posedge clk_125_i_reg);

	pause_gen_i_reg = 0; //pause traffic
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission 	    	          ");
    $display("+-----------------------------------------------");
	repeat (5) @(posedge clk_125_i_reg);
	pause_gen_i_reg = 1; 
	@(&cmpdone_o)
	repeat (200) @(posedge clk_125_i_reg);
	
	pause_gen_i_reg = 0; //resume traffic
	$display("+-----------------------------------------------");
    $display("RESUME Patgen transmission          			  ");
    $display("+-----------------------------------------------");
	repeat (4000) @(posedge clk_125_i_reg);
	pause_gen_i_reg = 1; 
	repeat (4000) @(posedge clk_125_i_reg);
	
	pause_gen_i_reg = 0; //pause traffic
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission and wait for END      ");
    $display("+-----------------------------------------------");
	repeat (5) @(posedge clk_125_i_reg);
	pause_gen_i_reg = 1; 
	@(&cmpdone_o)
	repeat (20) @(posedge clk_125_i_reg);
	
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

always #(CLKPERIOD_156/2.0000) 
	clk_156_i_reg = ~clk_156_i_reg;
always #(CLKPERIOD_125/2.0000) 
	clk_125_i_reg = ~clk_125_i_reg;

top #(
	.CONTINUOUS_TRAFFIC (CONTINUOUS_TRAFFIC),
	.SIM (SIM)
)u_top(	
	//SGMII serial
	.pad_refclkn_i(pad_refclkn_i),
	.pad_refclkp_i(pad_refclkp_i),
	.pad_txn_o(pad_txn_o),
	.pad_txp_o(pad_txp_o),
	.pad_rxn_i(pad_rxn_i),
	.pad_rxp_i(pad_rxp_i),

	//pattern gen
	.start_patgen_i(start_patgen_i),
	.pause_gen_i(pause_gen_i),
	//reset
	.reset_n_i_pad(reset_n_i_pad),
	//TSE speed config
	.speed_config_0(speed_config_0),
	.speed_config_1(speed_config_1),
	.patgen_mode_i(patgen_mode_i)
);

endmodule