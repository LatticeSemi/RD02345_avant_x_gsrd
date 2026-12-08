`timescale 1ns/1ps
`include "rmii_top.v"

module tb_top();
localparam CLKPERIOD = 20;
parameter SIM = 1;
parameter CONTINUOUS_TRAFFIC = 1;

wire [1:0] rmii_txd;
wire rmii_txen;
wire [1:0] rmii_rxd;
wire rmii_csr_dv;
wire resetn_i;
wire compareFail;
wire patgen_done;
wire pll_lock = u_versa_top.pll_lock;
wire apb_done = u_versa_top.apb_done;

reg resetn_i_reg;
reg clk_50_i_reg;
reg patgen_start_reg;

assign patgen_start = patgen_start_reg;
assign resetn_i = resetn_i_reg;
assign rmii_rxd = rmii_txd;
assign rmii_csr_dv = rmii_txen;

initial begin
	clk_50_i_reg = 1;
	resetn_i_reg = 0;
	patgen_start_reg = 0;
	
	$display("************************************************");
	$display("Start of Simulation                             ");
	$display("************************************************");
	repeat (50) @(posedge clk_50_i_reg);
	resetn_i_reg = 1;
	repeat (10) @(posedge clk_50_i_reg);
	$display("+-----------------------------------------------");
    $display("RESET                                           ");
    $display("+-----------------------------------------------");
	@(&pll_lock)
	$display("+-----------------------------------------------");
    $display("PLL locked, waiting AL link ok				  ");
    $display("+-----------------------------------------------");
	repeat (10) @(posedge clk_50_i_reg);
	@(&apb_done)
	$display("+-----------------------------------------------");
    $display("AL Link OK and reg config done                  ");
    $display("+-----------------------------------------------");
	repeat (500) @(posedge clk_50_i_reg);
	patgen_start_reg = 1;
	$display("+-----------------------------------------------");
    $display("Start Transmission			                  ");
    $display("+-----------------------------------------------");
	repeat (6000) @(posedge clk_50_i_reg);
	patgen_start_reg = 0; 
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission 1st attempt           ");
    $display("+-----------------------------------------------");
	repeat (8000) @(posedge clk_50_i_reg);
	patgen_start_reg = 1; 
	$display("+-----------------------------------------------");
    $display("RESUME Patgen transmission 1st attempt           ");
    $display("+-----------------------------------------------");
	repeat (4200) @(posedge clk_50_i_reg);
	patgen_start_reg = 0; 
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission 2nd attempt           ");
    $display("+-----------------------------------------------");
	repeat (8200) @(posedge clk_50_i_reg);
	patgen_start_reg = 1; 
	$display("+-----------------------------------------------");
    $display("RESUME Patgen transmission 2nd attempt           ");
    $display("+-----------------------------------------------");
	repeat (4400) @(posedge clk_50_i_reg);
	
	patgen_start_reg = 0; 
	$display("+-----------------------------------------------");
    $display("PAUSE Patgen transmission 3rd attempt           ");
    $display("+-----------------------------------------------");
	repeat (8500) @(posedge clk_50_i_reg);
	patgen_start_reg = 1; 
	$display("+-----------------------------------------------");
    $display("RESUME Patgen transmission 3rd attempt          ");
    $display("+-----------------------------------------------");
	repeat (4900) @(posedge clk_50_i_reg);
	patgen_start_reg = 0; 
	repeat (400) @(posedge clk_50_i_reg);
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
	clk_50_i_reg = ~clk_50_i_reg;
	
rmii_top #(
	.CONTINUOUS_TRAFFIC (CONTINUOUS_TRAFFIC),
	.SIM (SIM)
) u_versa_top(
	.rmii_txd(rmii_txd),
	.rmii_txen(rmii_txen),
	.rmii_rxd(rmii_rxd),
	.rmii_csr_dv(rmii_csr_dv),
	.patgen_start(patgen_start),
	.resetn_i(resetn_i),
	.compareFail(compareFail),
	.patgen_done(patgen_done)
);

endmodule
