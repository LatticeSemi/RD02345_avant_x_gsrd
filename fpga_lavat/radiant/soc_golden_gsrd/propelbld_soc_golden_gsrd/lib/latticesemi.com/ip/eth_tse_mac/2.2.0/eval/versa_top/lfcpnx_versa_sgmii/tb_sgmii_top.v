`timescale 1ns/1ps
`include "sgmii_top.v"

module tb_top();
parameter CONTINUOUS_TRAFFIC = 1;
parameter SIM = 1;
localparam CLKPERIOD = 8;

wire sd0rxn_i;
wire sd0rxp_i;
wire sd0txn_o;
wire sd0txp_o;
wire start_patgen_i;
wire reset_n_i_pad;
wire speed_config_0;
wire speed_config_1;

wire an_link_ok_o = u_top.an_link_ok_o;
wire apb_done = u_top.apb_done;
wire cmpfail_o = u_top.cmpfail_o;

reg clk_125_i_reg;
reg start_patgen_i_reg;
reg reset_n_i_reg;
reg speed_config_0_reg;
reg speed_config_1_reg;

assign reset_n_i_pad = reset_n_i_reg;
assign start_patgen_i = start_patgen_i_reg;
assign speed_config_0 = speed_config_0_reg;
assign speed_config_1 = speed_config_1_reg;
assign sd0rxn_i = sd0txn_o;
assign sd0rxp_i = sd0txp_o;

GSR GSR_INST (
	.GSR_N(reset_n_i_reg),
	.CLK(clk_125_i_reg)
);
initial begin
	clk_125_i_reg = 1;
	reset_n_i_reg = 0;
	start_patgen_i_reg = 0;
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
	
	$display("+-----------------------------------------------");
    $display("Waiting AN link ok      					      ");
    $display("+-----------------------------------------------");
	
	@(&an_link_ok_o)
	$display("+-----------------------------------------------");
    $display("AN Link OK and start reg config                 ");
    $display("+-----------------------------------------------");

	@(&apb_done)
	repeat (200) @(posedge clk_125_i_reg);
	$display("+-----------------------------------------------");
    $display("APB Done and start patgen                       ");
    $display("+-----------------------------------------------");
									
	start_patgen_i_reg = 1;
	$display("+-----------------------------------------------");
    $display("Start Patgen                                    ");
    $display("+-----------------------------------------------");
    repeat (12000) @(posedge clk_125_i_reg);

	start_patgen_i_reg = 0; //pause traffic
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission 1st attempt           ");
    $display("Change SGMII Speed to 100M		              ");
    $display("+-----------------------------------------------");
	repeat (6000) @(posedge clk_125_i_reg);
	
	speed_config_0_reg = 0;	
	speed_config_1_reg = 1;
	start_patgen_i_reg = 1; 
	$display("+-----------------------------------------------");
    $display("RESUME Patgen transmission 1st attempt          ");
    $display("+-----------------------------------------------");	
	repeat (12000) @(posedge clk_125_i_reg);
	
	start_patgen_i_reg = 0; //pause traffic
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission 2nd attempt           ");
    $display("Change SGMII Speed to 10M		                  ");
    $display("+-----------------------------------------------");
	repeat (8000) @(posedge clk_125_i_reg);
	
	speed_config_0_reg = 0;	
	speed_config_1_reg = 0;
	start_patgen_i_reg = 1; 
	$display("+-----------------------------------------------");
    $display("RESUME Patgen transmission 2nd attempt          ");
    $display("+-----------------------------------------------");
	repeat (60000) @(posedge clk_125_i_reg);
	
	start_patgen_i_reg = 0; //pause traffic
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission 3rd attempt           ");
    $display("END TEST       								  ");
    $display("+-----------------------------------------------");
		
	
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

always #(CLKPERIOD/2.0000) 
	clk_125_i_reg = ~clk_125_i_reg;
	
top #(
	.CONTINUOUS_TRAFFIC (CONTINUOUS_TRAFFIC),
	.SIM (SIM)
)u_top(	
	//SGMII serial
	.sd0rxn_i(sd0rxn_i),
	.sd0rxp_i(sd0rxp_i),
	.sd0txn_o(sd0txn_o),
	.sd0txp_o(sd0txp_o),
	.osc_ref_i(clk_125_i_reg),
	//pattern gen
	.start_patgen_i(start_patgen_i),
	
	//reset
	.reset_n_i_pad(reset_n_i_pad),
	
	//TSE speed config
	.speed_config_0(speed_config_0),
	.speed_config_1(speed_config_1)
);

endmodule