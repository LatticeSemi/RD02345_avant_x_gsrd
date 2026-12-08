`timescale 1ns/1ps
`include "rgmii_top.v"

module tb_top();
parameter CONTINUOUS_TRAFFIC = 1;
parameter SIM				 = 1;
localparam CLKPERIOD = 8;

wire rgmii_rxc_0;
wire rgmii_rxctl_0;
wire [3:0] rgmii_rxd_0;
wire rgmii_txc_0;
wire rgmii_txctl_0;
wire [3:0] rgmii_txd_0;
wire rgmii_mdc_0;
wire rgmii_mdio_0;
wire rgmii_rxc_1;
wire rgmii_rxctl_1;
wire [3:0] rgmii_rxd_1;
wire rgmii_txc_1;
wire rgmii_txctl_1;
wire [3:0] rgmii_txd_1;
wire rgmii_mdc_1;
wire rgmii_mdio_1;
wire [1:0] o_phy_resetn;
wire LED;
wire patgen_start;
wire clk_125_i;
wire clk_125_en_o;
wire resetn_i;
	
wire plllock = u_top.plllock_o;
wire apb_done = u_top.apb_done[0] & u_top.apb_done[1];
wire patgen_done = &u_top.patgen_done;
wire compareFail = |u_top.compareFail;

reg patgen_start_reg;
reg resetn_i_reg;
reg clk_125_i_reg;
reg pause;

assign clk_125_i = clk_125_i_reg;
assign patgen_start = patgen_start_reg;
assign pause_gen_i = pause;
assign resetn_i = resetn_i_reg;

assign rgmii_rxc_0 = rgmii_txc_1;
assign rgmii_rxctl_0 = rgmii_txctl_1;
assign rgmii_rxd_0 = rgmii_txd_1;

assign rgmii_rxc_1 = rgmii_txc_0;
assign rgmii_rxctl_1 = rgmii_txctl_0;
assign rgmii_rxd_1 = rgmii_txd_0;


initial begin
	clk_125_i_reg = 1;
	resetn_i_reg = 0;
	patgen_start_reg = 0;
	pause = 1;
	
	$display("************************************************");
	$display("Start of Simulation                             ");
	$display("************************************************");
	repeat (50) @(posedge clk_125_i_reg);
	resetn_i_reg = 1;
	$display("+-----------------------------------------------");
    $display("RESET                                           ");
    $display("+-----------------------------------------------");
	@(&plllock)
	$display("+-----------------------------------------------");
    $display("PLL Lock done and waiting AL link ok            ");
    $display("+-----------------------------------------------");
	@(&apb_done)
	repeat (50) @(posedge clk_125_i_reg);
	$display("+-----------------------------------------------");
    $display("AL Link OK and reg config done                  ");
    $display("+-----------------------------------------------");
	patgen_start_reg = 1;
	$display("+-----------------------------------------------");
    $display("Start Transmission			                  ");
    $display("+-----------------------------------------------");
	repeat (20000) @(posedge clk_125_i_reg);
	
	pause = 0; //pause traffic
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission 1st attempt           ");
    $display("+-----------------------------------------------");
	repeat (6000) @(posedge clk_125_i_reg);
	pause = 1; 
	repeat (20000) @(posedge clk_125_i_reg);
	
	pause = 0; //resume traffic
	$display("+-----------------------------------------------");
    $display("RESUME Patgen transmission 1st attempt          ");
    $display("+-----------------------------------------------");
	repeat (6000) @(posedge clk_125_i_reg);
	pause = 1; 
	repeat (50000) @(posedge clk_125_i_reg);
	
	pause = 0; //resume traffic
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission 2nd attempt           ");
    $display("+-----------------------------------------------");
	repeat (5000) @(posedge clk_125_i_reg);
	pause = 1; 
	repeat (50000) @(posedge clk_125_i_reg);
	
	pause = 0; //resume traffic
	$display("+-----------------------------------------------");
    $display("RESUME Patgen transmission 2nd attempt          ");
    $display("+-----------------------------------------------");
	repeat (5000) @(posedge clk_125_i_reg);
	pause = 1; 
	repeat (80000) @(posedge clk_125_i_reg);
	
	pause = 0; //resume traffic
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission 3rd attempt           ");
    $display("+-----------------------------------------------");
	repeat (4000) @(posedge clk_125_i_reg);
	pause = 1; 
	repeat (80000) @(posedge clk_125_i_reg);
	
	pause = 0; //resume traffic
	$display("+-----------------------------------------------");
    $display("RESUME Patgen transmission 3rd attempt          ");
    $display("+-----------------------------------------------");
	repeat (4000) @(posedge clk_125_i_reg);
	pause = 1; 
	repeat (100000) @(posedge clk_125_i_reg);
		
	pause = 0; //resume traffic
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission and END TEST          ");
    $display("+-----------------------------------------------");
	repeat (200) @(posedge clk_125_i_reg);
	pause = 1; 
	
	repeat (200) @(posedge clk_125_i_reg);
	
	//@(&patgen_done)
	repeat (400) @(posedge clk_125_i_reg);
	if (compareFail) begin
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
	.rgmii_rxc_0(rgmii_rxc_0),
	.rgmii_rxctl_0(rgmii_rxctl_0),
	.rgmii_rxd_0(rgmii_rxd_0),
	.rgmii_txc_0(rgmii_txc_0),
	.rgmii_txctl_0(rgmii_txctl_0),
	.rgmii_txd_0(rgmii_txd_0),
	.rgmii_mdc_0(rgmii_mdc_0),
	.rgmii_mdio_0(rgmii_mdio_0),
	.rgmii_rxc_1(rgmii_rxc_1),
	.rgmii_rxctl_1(rgmii_rxctl_1),
	.rgmii_rxd_1(rgmii_rxd_1),
	.rgmii_txc_1(rgmii_txc_1),
	.rgmii_txctl_1(rgmii_txctl_1),
	.rgmii_txd_1(rgmii_txd_1),
	.rgmii_mdc_1(rgmii_mdc_1),
	.rgmii_mdio_1(rgmii_mdio_1),
	.o_phy_resetn(o_phy_resetn),  
	.LED(LED),
	.patgen_start(patgen_start),
	.clk_125_i(clk_125_i),
	.clk_125_en_o(clk_125_en_o),
	.pause_gen_i(pause_gen_i),
	.resetn_i(resetn_i)
);

endmodule
