//

`ifndef __TB_PCS__
`define __TB_PCS__

`timescale 1ns/1ps

// behavioral DSI/DSO, no delay
module tb_DSI (input in_p,  input in_n,  output out);
  assign out = in_p & ~in_n;
endmodule

module tb_DSO (input in,  input ts,  output out_p,  output out_n);
  assign out_p = ts ? 1'bz :  in;
  assign out_n = ts ? 1'bz : ~in;
endmodule
//

///////////////////////////////////////////////////////////////////////////////
// TEST top ///////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////

`include "tb_monitor.v"
`include "sgmii_phy_eval.v"
`include "tb_models.sv"
`timescale 1ns/1fs
module tb_top();

// DBG
//`define SGMII_PRE_SYNTH_SIM

`define AUTONEG_ENABLE  1'b1     // Pay attention !!!
`define MII_OP_RATE     2'b10    // 10: 1Gb, 01: 100M, 00: 10M
parameter LMMI_TOUT     = 8'h04;

`ifndef SGMII_PRE_SYNTH_SIM
  `include "../../testbench/dut_params.v"
`else
  parameter GMII_STYLE     = 0;
  parameter RX_CTC_MODE    = 0;
`endif

localparam SGMII_CREG00 = 8'h00;
localparam SGMII_CREG01 = 8'h01;
localparam SGMII_CREG04 = 8'h04;
localparam SGMII_CREG05 = 8'h05;
localparam SGMII_CREG06 = 8'h06;
localparam SGMII_CREG0F = 8'h0F;
localparam SGMII_CREG0E = 8'h0E;
localparam SGMII_INTSTA = 8'h08;
localparam SGMII_INTENA = 8'h09;
localparam SGMII_INTSET = 8'h0A;
localparam  CDR_CREG00 = 8'h10;
localparam  CDR_CREG01 = 8'h11;
localparam  CDR_CREG02 = 8'h12;
localparam  CDR_CREG03 = 8'h13;
localparam  CDR_CREG04 = 8'h14;
localparam  CDR_CREG05 = 8'h15;
localparam  CDR_CREG06 = 8'h16;
localparam  CDR_CREG07 = 8'h17;
localparam  CDR_CREG08 = 8'h18;
localparam  CDR_CREG09 = 8'h19;
localparam PCS_CREG00 = 8'h20;
localparam PCS_CREG10 = 8'h2A;
localparam PORTID_DUT = 5'h00;
localparam PORTID_TST = 5'h01;

integer       i;
wire          wire_tb_rst_n_i;
reg           clk_rx, clk_tx, clk_tx250, rst_n_i, clk_tt, clk_tx100m, tb_rst_n_i;
reg  [8*24:1] test_nm;
reg     [5:0] lmmi_offset_i;          // DUT
reg           lmmi_request_i, lmmi_wr_rdn_i, lmmi_resetn_i;
reg    [15:0] lmmi_wdata_i, data_r;
reg     [5:0] lmmi_offset_t;          // TEST
reg           lmmi_req_t, lmmi_wrn_t, lmmi_rstn_t;
reg    [15:0] lmmi_wdata_t, data_r_t;
reg           config_done;
reg    [15:0] mr_adv_ability_i;
reg     [1:0] operational_rate_i;
reg           mr_main_reset_i, mr_an_enable_i, mr_restart_an_i;
reg           force_isolate_i, force_loopback_i, force_unidir_i;
reg           gbe_mode_i, sgmii_mode_i, debug_link_timer_short_i;
reg     [7:0] drv_data;
reg           drv_en, drv_er;
wire    [7:0] mon_data;
wire          mon_dv, mon_er;
reg           clk_drvmon, clk_25, clk_2_5, clk_125, clk_156_25;
reg           GBspeed_drvmon;
reg           tests_done;
reg           mdc, mdout_tb, mdout_tb_en;
reg    [15:0] mdio_rd_err;

wire          mdc_i;
wire    [4:0] port_id_i;
wire          mdio_io, mdin_tb;
wire    [4:0] port_id_t;
wire          lmmi_clk_i, lmmi_ready_o, lmmi_rdata_valid_o, int_o;
wire   [15:0] lmmi_rdata_o;
wire          lmmi_clk_t, lmmi_ready_t, lmmi_rdata_valid_t;
wire   [15:0] lmmi_rdata_t;
wire   [15:0] lp_adv_ability, mr_lp_adv_ability_o;
wire    [7:0] rx_d_o, tx_d_i, lp_tx_d;
wire          tx_en_i, tx_er_i, rx_dv_o, rx_er_o, lp_tx_en, lp_tx_er;
wire          clk_gddr_o, ser_tx_o, ser_rx_i;
wire          TST_ser_txd_o, TST_ser_rx_i;
wire          local_sgmii_rx_p, local_sgmii_rx_n;
wire          local_sgmii_ck_p, local_sgmii_ck_n;
wire          remot_sgmii_rx_p, remot_sgmii_rx_n;
wire          remot_sgmii_ck_p, remot_sgmii_ck_n;
wire          mr_an_complete_o, mr_page_rx_o;
wire          pll_refclk_i, tx_clk_mii_i, rx_clk_mii_i;
wire          tx_clock_enable_source_o, rx_clock_enable_source_o;
wire          tx_clock_enable_sink_i, rx_clock_enable_sink_i;
wire          col_o, crs_o, an_complete, an_link_ok_o;
wire          ttx_clock_enable_source_o, trx_clock_enable_source_o;
//wire          pll_lock;
wire          pcs_usr_clk_i;
wire          usr_clk_o;
wire          cdr_refclk_i;
wire          clk_125m_pll_o;
wire          clk_125m_pll_i   ;
wire          clk_625m_90_pll_i;
wire          clk_625m_pll_i   ;
wire          pll_lock_i       ;
//mpcs signals
wire         mpcs_lmmi_request_i    ;
wire  [5:0]  mpcs_lmmi_offset_i     ;
wire  [7:0]  mpcs_lmmi_wr_rdn_i     ;
wire         mpcs_lmmi_wdata_i      ;
wire         mpcs_lmmi_ready_o      ;
wire         mpcs_lmmi_rdata_valid_o;
wire  [7:0]  mpcs_lmmi_rdata_o      ;
wire         epcs_clkin_i           ;
wire         sdq_refclkp_q0_i       ;
wire         sdq_refclkn_q0_i       ;
wire         sdq_refclkp_q1_i       ;
wire         sdq_refclkn_q1_i       ;
wire         sd0rxp_i               ;
wire         sd0rxn_i               ;
wire         sd0txp_o               ;
wire         sd0txn_o               ;
wire         use_refmux_i           ;
wire         diffioclksel_i         ;
wire  [1:0]  clksel_i               ;
wire         sd_ext_0_refclk_i      ;
wire         sd_ext_1_refclk_i      ;
wire         pll_0_refclk_i         ;
wire         pll_1_refclk_i         ;
wire         sd_pll_refclk_i        ;

wire                          mpphy_lmmi_request_i;
wire                          mpphy_lmmi_wr_rdn_i;
wire   [15:0]                 mpphy_lmmi_offset_i;
wire   [15:0]                 mpphy_lmmi_wdata_i;
wire   [15:0]                 mpphy_lmmi_rdata_o;
wire                          mpphy_lmmi_rdata_valid_o;
wire                          mpphy_lmmi_ready_o;
wire                          tx_pma_rdy_o;
wire                          rx_pma_rdy_o;
wire                          mpphy_rx_gclk_o;
wire   [1:0]                  mpphy_tx_gclk_o;
wire                          pad_refclkp_i;
wire                          pad_refclkn_i;
wire                          pad_txp_o;
wire                          pad_txn_o;
wire                          pad_rxp_i;
wire                          pad_rxn_i;
wire                          mpphy_pma_rx0_sigdet_hf_o;
wire                          mpphy_pma_rx0_sigdet_lf_o;

assign mpcs_lmmi_request_i = 1'b0       ;
assign mpcs_lmmi_wr_rdn_i  = 1'b0       ;
assign mpcs_lmmi_offset_i  = 6'b000000  ;
assign mpcs_lmmi_wdata_i   = 8'b00000000;
assign epcs_clkin_i        = clk_125    ;
assign sdq_refclkp_q0_i    = clk_125    ;
assign sdq_refclkn_q0_i    = ~clk_125   ;
assign sdq_refclkp_q1_i    = clk_125    ;
assign sdq_refclkn_q1_i    = ~clk_125   ;
assign sd0rxp_i            = ser_rx_i   ;
assign sd0rxn_i            = ~ser_rx_i  ;
assign pad_rxp_i           = ser_rx_i   ;
assign pad_rxn_i           = ~ser_rx_i  ;
assign use_refmux_i        =  1'b0      ;//1'b1  -- enable PCSREFMUX
assign diffioclksel_i      =  1'b0      ;//1'b0  -- use sd_ext_0_refclk_i  //1'b1  -- use sd_ext_1_refclk_i
assign clksel_i            =  2'b00     ;//2'b00 -- use pll_0_refclk_i  
                                         //2'b01 -- use pll_1_refclk_i  
                                         //2'b10 -- use output from DIFFCLKIO_CORE   
                             		     //2'b11 -- sd_pll_refclk_i 
assign sd_ext_0_refclk_i   = clk_125    ;
assign sd_ext_1_refclk_i   = clk_125    ;
assign pll_0_refclk_i      = clk_125    ;
assign pll_1_refclk_i      = clk_125    ;
assign sd_pll_refclk_i     = clk_125    ;

assign mpphy_lmmi_request_i     = 'h0;
assign mpphy_lmmi_wr_rdn_i      = 'h0;
assign mpphy_lmmi_offset_i      = 'h0;
assign mpphy_lmmi_wdata_i       = 'h0;
assign pad_refclkp_i            = clk_156_25;
assign pad_refclkn_i            = ~clk_156_25;

assign pcs_usr_clk_i            = usr_clk_o;

generate
  if(USE_EXT_PLL) begin
    reg   clk_625_00p, clk_625_90p;

    initial begin #2.0 clk_625_00p=0; forever clk_625_00p = #0.8 ~clk_625_00p; end
    initial begin #2.4 clk_625_90p=0; forever clk_625_90p = #0.8 ~clk_625_90p; end

    assign clk_125m_pll_i    = clk_125;
    assign clk_625m_90_pll_i = clk_625_90p;
    assign clk_625m_pll_i    = clk_625_00p;
    assign pll_lock_i        = 1'b1;
  end
  else begin
    assign clk_125m_pll_i    = 1'b0;
    assign clk_625m_90_pll_i = 1'b0;
    assign clk_625m_pll_i    = 1'b0;
    assign pll_lock_i        = 1'b0;
  end
endgenerate

//assign pll_lock  =  tb_top.u_TST_sgmii_gbe_pcs.tx_pll_lock;

// < DBG
initial begin clk_tt=0; forever clk_tt = #5000 ~clk_tt; end
// clocks
initial begin clk_rx=0; forever clk_rx = #4 ~clk_rx; end
initial begin clk_tx=0; forever clk_tx = #4 ~clk_tx; end
initial begin clk_tx250=0; forever clk_tx250 = #2 ~clk_tx250; end
initial begin clk_156_25=0; forever clk_156_25 = #3.2 ~clk_156_25; end
initial begin clk_tx100m=0; forever clk_tx100m = #5 ~clk_tx100m; end
initial begin mdc=0; forever mdc = #10 ~mdc; end

initial begin #2 clk_125=0; forever clk_125 = #4 ~clk_125; end
initial begin #2 clk_25=0; forever clk_25 = #20 ~clk_25; end
initial begin #2 clk_2_5=0; forever clk_2_5 = #200 ~clk_2_5; end

always @(negedge clk_tt)
  $display("SIMULATION TICK: %4d us", $stime/1000);
// DBG >

//`define SIM_CADENCE
`ifdef SIM_CADENCE
initial begin
  $shm_open("./dump.shm");
  $shm_probe(tb_top, ("ACTMF"));
end
`endif
// < GSR
reg CLK_GSR;
reg USER_GSR;

initial begin
  CLK_GSR = 0;
  USER_GSR = 1;
  forever CLK_GSR = #5 ~CLK_GSR;
end

GSR  GSR_INST(
  .CLK    (CLK_GSR)
 ,.GSR_N  (USER_GSR)
);
// GSR >

assign an_complete = an_link_ok_o;
// assign an_complete = (`AUTONEG_ENABLE == 1'b1) ? mr_an_complete_o :
//                       tb_top.u_TST_sgmii_gbe_pcs.tx_pll_lock
//                    & ~tb_top.u_TST_sgmii_gbe_pcs.link_status
//                    & ~tb_top.u_TST_sgmii_gbe_pcs.rst_pcs_rx_o;

// Bidirectional MDIO Assignments
assign mdio_io = mdout_tb_en ? mdout_tb : 1'bz; // MDIO Output
assign mdin_tb = mdio_io;                       // MDIO Input
pulldown(mdio_io);//pullup(mdio_io); Changed to pulldown
assign port_id_i = PORTID_DUT;
assign port_id_t = PORTID_TST;
assign mdc_i = mdc;

assign lmmi_clk_i   = clk_tx;
assign lmmi_clk_t   = clk_tx;
assign tx_clock_enable_sink_i = tx_clock_enable_source_o;
assign rx_clock_enable_sink_i = rx_clock_enable_source_o;

assign cdr_refclk_i = clk_125;

// choose driver and monitor clock
always @(*)
begin
  if (operational_rate_i == 2'b01)       clk_drvmon = clk_25;
  else if (operational_rate_i == 2'b00)  clk_drvmon = clk_2_5;
  else                                   clk_drvmon = clk_tx;
end


initial begin: Init
  tests_done         = 0;
  mdio_rd_err        = 0;
  mdout_tb           = 1'b1;
  mdout_tb_en        = 1'b0;
  drv_data           = 8'h55;
  drv_en             = 1'b0;
  drv_er             = 1'b0;
  config_done        = 0;
  mr_adv_ability_i   = 16'h4001; // MAC
  mr_an_enable_i     = `AUTONEG_ENABLE;
  mr_main_reset_i    = 1'b1;
  mr_restart_an_i    = 1'b0;
  force_isolate_i    = 1'b0;
  force_loopback_i   = 1'b0;
  operational_rate_i = `MII_OP_RATE;
  force_unidir_i     = 1'b0;
  lmmi_offset_i      = 0;
  lmmi_offset_t      = 0;
  lmmi_wdata_i       = 0;
  lmmi_request_i     = 0;
  lmmi_req_t         = 0;
  lmmi_wr_rdn_i      = 0;
  lmmi_wrn_t         = 0;
  lmmi_resetn_i      = 0;
  lmmi_rstn_t        = 0;
  rst_n_i            = 0;
  #50
  lmmi_resetn_i   = 1;
  lmmi_rstn_t     = 1;
  #50
  lmmi_resetn_i   = 0;
  lmmi_rstn_t     = 0;
  #50
  lmmi_resetn_i   = 1;
  lmmi_rstn_t     = 1;
  #50
  rst_n_i         = 1;  // Release reset
  mr_main_reset_i = 1'b0;
  #50

  repeat(5) $display("");
  $display("%d: SGMII, PCS, CDR power up & config begin", $stime);
  init_config();
  $display("%d: SGMII, PCS, CDR power up & config end", $stime);
  frc_loopbk_val(0, 1);  // cut SGMII loopback
  test_nm = "";
  // test 0 global reg read
  // test_nm = "test00: reg reads";
  // $display("%s",test_nm);
  // $display("%s",test_nm);
  #500
  //$display("END OF LMMI TEST");
  config_done = 1;
  $display("------------------config_done---------------");
  //#120000 $finish(1);
end

// THIS BLOCK CONTROLS TEST SCRIPT FLOW (from sgmii 4.0) /////////////////////
initial begin: Test
  tb_rst_n_i  = 1;
  config_done = 0;
/////// SET SGMII MODE  == 1GB Rate //////////////////////////////////////////
  GBspeed_drvmon = `MII_OP_RATE == 2'b10 ? 1 : 0;

  wait (config_done);
  test_nm = "test00: v4.0";

// The following lines allow short autonegotiation timer to operate
// force sgmii_node.debug_link_timer_short = 1'b1;

  #5000
  $display(" ");
  $display(" !!!!!!!!!!  Starting SGMII Tests  !!!!!!!!!!");
  $display(" ");
  $display(" ");
  $display(" ");
  $display(" ");
  $display("    MII operating @ 1Gbps in SGMII Mode");
  $display(" ");
  $display("    Device Under Test operating in SGMII MAC mode");
  $display(" ");
  @(posedge lmmi_clk_i);
// Quick Check of SGMII Management Registers
  $display(" TEST#1 of 5 : Check SGMII Management Registers before Autonegotiaion Completes ");
  if(USE_MDIO) begin
    mdio_rd (PORTID_DUT, 5'h00, 16'h0000, 16'h0000);
    mdio_rd (PORTID_DUT, 5'h01, 16'h0000, 16'h0000);
  end
  else begin
    lmmi_rd_ck (8'h00, 16'h0000, 16'h0000);
    lmmi_rd_ck (8'h01, 16'h0000, 16'h0000);
  end
  mdio_rd (PORTID_TST, 5'h00, 16'h0000, 16'h0000);
  mdio_rd (PORTID_TST, 5'h01, 16'h0000, 16'h0000);
  //lmmi_rd_ck(8'h00, {3'b0, `AUTONEG_ENABLE, 12'h140}, 16'hFFFF);
  //lmmi_rd_ck(8'h01, 16'h0108, 16'hFF0F);
  //lmmi_rd_ck_t(8'h00, {3'b0, `AUTONEG_ENABLE, 12'h140}, 16'hFFFF);
  //lmmi_rd_ck_t(8'h01, 16'h0108, 16'hFF0F);
  $display("  ");

// Wait for Auto Negotiation to Complete
  //////////////////////////////////////////////wait (an_complete); !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
  wait (an_complete);
#5000
  @(posedge lmmi_clk_i);
// Quick Check of SGMII Management Registers
  $display(" TEST#2 of 5 : Check SGMII Management Registers after Autonegotiaion Completes ");
  if(USE_MDIO) begin
    mdio_rd (PORTID_DUT, 5'h00, 16'h1140, 16'hDFBF);
    mdio_rd (PORTID_DUT, 5'h01, 16'h012C, 16'h0000);
    mdio_rd (PORTID_DUT, 5'h01, 16'h012C, 16'hFFFF);
    mdio_rd (PORTID_DUT, 5'h04, 16'h4001, 16'hFFFF);
    mdio_rd (PORTID_DUT, 5'h05, 16'hD801, 16'hFFFF);
    mdio_rd (PORTID_DUT, 5'h06, 16'h0002, 16'hFFFF);
    mdio_rd (PORTID_DUT, 5'h0F, 16'h8000, 16'hFFFF);
  end
  else begin
    lmmi_rd_ck (8'h00, 16'h1140, 16'hDFBF);
    lmmi_rd_ck (8'h01, 16'h012C, 16'h0000);
    lmmi_rd_ck (8'h01, 16'h012C, 16'hFFFF);
    lmmi_rd_ck (8'h04, 16'h4001, 16'hFFFF);
    lmmi_rd_ck (8'h05, 16'hD801, 16'hFFFF);
    lmmi_rd_ck (8'h06, 16'h0002, 16'hFFFF);
    lmmi_rd_ck (8'h0F, 16'h8000, 16'hFFFF);
  end
  //lmmi_rd_ck(8'h00, {3'b0, `AUTONEG_ENABLE, 12'h140}, 16'hFFFF);
  //lmmi_rd_ck(8'h01, 16'h012C, 16'hFF08);
  //lmmi_rd_ck(8'h04, 16'h4001, 16'hFFFF);
  //lmmi_rd_ck(8'h05, 16'hD801, 16'hFFFF);
  //lmmi_rd_ck(8'h06, 16'h0000, 16'hFFFD);
  //lmmi_rd_ck(8'h0F, 16'h8000, 16'hFFFF);
  $display("  ");

  #10000              // Wait for 10.00 microseconds

  @(posedge clk_drvmon);
// Send 4 Ethernet Frames
  $display(" TEST#3 of 5 : Send 4 ethernet frames");
  //send_local_gmii_frame (preamble size, dest addr, src addr, payload len, sequence number);
  send_mii_frame (7, 'h112233445566, 'h778899aabbcc, 70, 0);
  send_mii_frame (7, 'h112233445566, 'h778899aabbcc, 71, 1);
  send_mii_frame (7, 'h112233445566, 'h778899aabbcc, 72, 2);
  send_mii_frame (7, 'h112233445566, 'h778899aabbcc, 73, 3);
  //send_mii_frame (7, 'h112233445566, 'h778899aabbcc, 512, 0);
  //send_mii_frame (7, 'h112233445566, 'h778899aabbcc, 512, 1);
  //send_mii_frame (7, 'h112233445566, 'h778899aabbcc, 512, 2);
  //send_mii_frame (7, 'h112233445566, 'h778899aabbcc, 512, 3);

  repeat (2000) @(posedge clk_drvmon);

  $display("\n\n\n\n");
  $display(" TEST#4 of 5 : Test Loopback Function");
  frc_loopbk_val(1, 1); // set SGMII loopback
  repeat (500) @(posedge clk_drvmon);

  send_mii_frame (7, 'h112233445566, 'h778899aabbcc, 512, 4);
  repeat (500) @(posedge clk_drvmon);

  frc_loopbk_val(0, 1); // cut SGMII loopback
  repeat (500) @(posedge clk_drvmon);

  send_mii_frame (7, 'h112233445566, 'h778899aabbcc, 512, 5);
  repeat (1000) @(posedge clk_drvmon);

  $display("\n\n\n\n");
  $display(" TEST#5 of 5 : Test Isolate Function");
  frc_isolate_val(1, 1);
  //mdio_wr (5'h00, 5'h00, 16'h1540);
  //mdio_rd (5'h00, 5'h00, 16'h1540, 16'hFFFF);

  send_mii_frame (7, 'h112233445566, 'h778899aabbcc, 512, 6);
  repeat (500) @(posedge clk_drvmon);

  frc_isolate_val(0, 1);
  //mdio_wr (5'h00, 5'h00, 16'h1140);
  //mdio_rd (5'h00, 5'h00, 16'h1140, 16'hFFFF);
  repeat (500) @(posedge clk_drvmon);

  send_mii_frame (7, 'h112233445566, 'h778899aabbcc, 512, 6); // due to isolate
  repeat (1000) @(posedge clk_drvmon);
  $display("**** Expected Frame Mismatch Failure, Due to Isolate Function****");
  $display("\n\n\n\n");
  //$stop;
  tests_done = 1;
  #100
  tb_rst_n_i  = 0;
  repeat (100) @(posedge clk_drvmon);
  tb_rst_n_i  = 1;
  repeat (3000) @(posedge clk_drvmon);
  $finish(1);
end
// END OF TEST SCRIPT FLOW  (from sgmii 4.0) //////////////////////////////////


///////////////////////  DUT  /////////////////////////////////////////////////
// TST loop
assign tx_d_i        = drv_data;
assign tx_en_i       = drv_en;
assign tx_er_i       = drv_er;
assign mon_data      = rx_d_o;
assign mon_dv        = rx_dv_o;
assign mon_er        = rx_er_o;
// DUT loop
//assign tx_d_i        = rx_d_o;
//assign tx_en_i       = rx_dv_o;
//assign tx_er_i       = rx_er_o;
//assign mon_data      = lp_tx_d;
//assign mon_dv        = lp_tx_en;
//assign mon_er        = lp_tx_er;
//
assign pll_refclk_i  = (FAMILY == "LAV-AT")? clk_tx250 : clk_tx;
assign tx_clk_mii_i  = clk_tx;
assign rx_clk_mii_i  = clk_tx;
assign tx_clock_enable_sink_i = rx_clock_enable_source_o;
assign rx_clock_enable_sink_i = rx_clock_enable_source_o;

initial begin
  debug_link_timer_short_i = 1'b1;
  gbe_mode_i   = 0; // SGMII
  sgmii_mode_i = 0; // MAC
end


generate
if (IP_OPTION == "SGMII(LVDS) only") begin
    sgmii_phy_eval u_sgmii
    (/*AUTOINST*/
     // Inputs
     .rst_n_i                               (rst_n_i),
     .pll_refclk_i                          (pll_refclk_i),
     .pll_refclki_2                         (pll_refclk_i),
     .ser_rx_i                              (ser_rx_i),
     .mdc_i                                 (mdc_i),
     .port_id_i                             (port_id_i[4:0]),
     .lmmi_clk_i                            (lmmi_clk_i),
     .lmmi_offset_i                         (lmmi_offset_i[5:0]),
     .lmmi_request_i                        (lmmi_request_i),
     .lmmi_resetn_i                         (lmmi_resetn_i),
     .lmmi_wdata_i                          (lmmi_wdata_i[15:0]),
     .lmmi_wr_rdn_i                         (lmmi_wr_rdn_i),
     .debug_link_timer_short_i              (debug_link_timer_short_i),
     .force_isolate_i                       (force_isolate_i),
     .force_loopback_i                      (force_loopback_i),
     .force_unidir_i                        (force_unidir_i),
     .gbe_mode_i                            (gbe_mode_i),
     .mr_adv_ability_i                      (mr_adv_ability_i[15:0]),
     .mr_an_enable_i                        (mr_an_enable_i),
     .mr_main_reset_i                       (mr_main_reset_i),
     .mr_restart_an_i                       (mr_restart_an_i),
     .operational_rate_i                    (operational_rate_i[1:0]),
     .sgmii_mode_i                          (sgmii_mode_i),
     .rx_clk_mii_i                          (rx_clk_mii_i),
     .rx_clock_enable_sink_i                (rx_clock_enable_sink_i),
     .tx_clk_mii_i                          (tx_clk_mii_i),
     .tx_clock_enable_sink_i                (tx_clock_enable_sink_i),
     .tx_d_i                                (tx_d_i[7:0]),
     .tx_en_i                               (tx_en_i),
     .tx_er_i                               (tx_er_i),
     // Inouts
     .mdio_io                               (mdio_io),
     // Outputs
     .ser_tx_o                              (ser_tx_o),
     .rx_clock_enable_source_o              (rx_clock_enable_source_o),
     .rx_d_o                                (rx_d_o[7:0]),
     .rx_dv_o                               (rx_dv_o),
     .rx_er_o                               (rx_er_o),
     .tx_clock_enable_source_o              (tx_clock_enable_source_o),
     .int_o                                 (int_o),
     .lmmi_rdata_o                          (lmmi_rdata_o[15:0]),
     .lmmi_rdata_valid_o                    (lmmi_rdata_valid_o),
     .lmmi_ready_o                          (lmmi_ready_o),
     .an_link_ok_o                          (an_link_ok_o),
     .clk_gddr_o                            (clk_gddr_o),
     .col_o                                 (col_o),
     .crs_o                                 (crs_o),
     .mr_an_complete_o                      (mr_an_complete_o),
     .mr_lp_adv_ability_o                   (mr_lp_adv_ability_o[15:0]),
     .mr_page_rx_o                          (mr_page_rx_o),
     .usr_clk_o                             (usr_clk_o));
end
else begin // IP_OPTION == "SGMII(SerDes) only"
`include "../dut_inst.v"
end
endgenerate
//
tb_DSI  u_DUT_Rx_d (.in_p(local_sgmii_rx_p), .in_n(local_sgmii_rx_n), .out(ser_rx_i));
tb_DSO  u_DUT_Tx_d (.in((IP_OPTION == "SGMII(SerDes) only")? ((FAMILY == "LAV-AT")? pad_txp_o :sd0txp_o) : ser_tx_o),   .ts(1'b0), .out_p(remot_sgmii_rx_p), .out_n(remot_sgmii_rx_n));
tb_DSO  u_DUT_Tx_c (.in(clk_gddr_o), .ts(1'b0), .out_p(remot_sgmii_ck_p), .out_n(remot_sgmii_ck_n));

assign wire_tb_rst_n_i = rst_n_i & tb_rst_n_i;
/////////////////////// TST  ///////////////////////////
`TB_SGMII_LVDS_MODULE_NAME #(
   .FAMILY         (FAMILY),
   .GMII_STYLE     (GMII_STYLE ) // 0-Classic, 1-TSMAC
  ,.RX_CTC_MODE    (RX_CTC_MODE) // 0-Dynamic, 1-Static, 2-None
  ,.STATIC_LO_THR  (         16) // FIFO low threshold
  ,.STATIC_HI_THR  (         32) // FIFO high threshold
  ,.INITVAL_E      (1'b1       ) // use lmmi config. Config ports are disregarded
  )
  u_TST_sgmii_gbe_pcs
  (
   .mdc_i              (mdc_i    )
  ,.mdio_io            (mdio_io  )
  ,.port_id_i          (port_id_t)
  ,.lmmi_clk_i         (lmmi_clk_t        )
  ,.lmmi_resetn_i      (lmmi_rstn_t       )
  ,.lmmi_request_i     (lmmi_req_t        )
  ,.lmmi_offset_i      (lmmi_offset_t[5:0])
  ,.lmmi_wr_rdn_i      (lmmi_wrn_t        )
  ,.lmmi_wdata_i       (lmmi_wdata_t[15:0])
  ,.lmmi_ready_o       (lmmi_ready_t      )
  ,.lmmi_rdata_valid_o (lmmi_rdata_valid_t)
  ,.lmmi_rdata_o       (lmmi_rdata_t[15:0])
  // CORE PORTS
    // Control Interface
  ,.rst_n_i                   (wire_tb_rst_n_i)
  ,.gbe_mode_i                (gbe_mode_i   )
  ,.sgmii_mode_i              (~sgmii_mode_i) // PHY (1)
    // G/MII Interface
  ,.tx_clock_enable_sink_i    (ttx_clock_enable_source_o)
  ,.tx_clock_enable_source_o  (ttx_clock_enable_source_o)
  ,.rx_clock_enable_sink_i    (trx_clock_enable_source_o)
  ,.rx_clock_enable_source_o  (trx_clock_enable_source_o)
  ,.tx_clk_mii_i              (tx_clk_mii_i )
  ,.rx_clk_mii_i              (rx_clk_mii_i )
  ,.tx_d_i                    (lp_tx_d[7:0] )   // loop <==
  ,.tx_en_i                   (lp_tx_en     )   //         |
  ,.tx_er_i                   (lp_tx_er     )   //         |
  ,.rx_d_o                    (lp_tx_d[7:0] )   // loop ==>
  ,.rx_dv_o                   (lp_tx_en     )   //
  ,.rx_er_o                   (lp_tx_er     )   //
//  ,.tx_d_i                    (drv_data[7:0] )   // loop <==
//  ,.tx_en_i                   (drv_en        )   //         |
//  ,.tx_er_i                   (drv_er        )   //         |
//  ,.rx_d_o                    (lp_tx_d[7:0] )   // loop ==>
//  ,.rx_dv_o                   (lp_tx_en     )   //
//  ,.rx_er_o                   (lp_tx_er     )   //
  ,.col_o                     (  )
  ,.crs_o                     (  )
  ,.debug_link_timer_short_i  (debug_link_timer_short_i)
  ,.mr_an_complete_o          (  )  //an_complete
  // PCS PORTS
  ,.pll_refclk_i             (pll_refclk_i)
  ,.cdr_refclk_i              (cdr_refclk_i )
  ,.clk_125m_pll_o            ()
  ,.clk_gddr_o                ()
  ,.ser_tx_o                  (TST_ser_txd_o)
  ,.ser_rx_i                  (TST_ser_rx_i )
    // External PLL
  ,.clk_125m_pll_i            (clk_125m_pll_i     )   // External PLL: 125MHz input
  ,.clk_625m_pll_i            (clk_625m_pll_i     )   // External PLL: 625MHz input
  ,.clk_625m_90_pll_i         (clk_625m_90_pll_i  )   // External PLL: 625MHz input - 90 phase shift
  ,.pll_lock_i                (pll_lock_i         )   // External PLL lock
);

//
tb_DSI  u_TST_Rx_d (.in_p(remot_sgmii_rx_p), .in_n(remot_sgmii_rx_n), .out(TST_ser_rx_i));
tb_DSO  u_TST_Tx_d (.in(TST_ser_txd_o), .ts(1'b0), .out_p(local_sgmii_rx_p), .out_n(local_sgmii_rx_n));

/////////// Compare MII In/Out Ports of DUT /////////////
tb_mii_monitor  tb_mii_monitor (
   .rst_n        (rst_n_i       )
  ,.clk          (clk_drvmon    )
  ,.GBspeed      (GBspeed_drvmon)
  ,.data_in_ref  (drv_data      )
  ,.dv_in_ref    (drv_en        )
  ,.err_in_ref   (drv_er        )
  ,.data_in_dut  (mon_data      )
  ,.dv_in_dut    (mon_dv        )
  ,.err_in_dut   (mon_er        )
);

//`include "tb_mii_tasks.v"
//BEGIN//////////////// TASKS /////////////////////////////////////////////////
task lmmi_wr;
  input  [7:0] offset;
  input [15:0] data_w;
  input        disp;
begin
  wait (lmmi_ready_o);
  @(posedge lmmi_clk_i) begin
    lmmi_request_i <= 1'b1;
    lmmi_wr_rdn_i  <= 1'b1;
    lmmi_wdata_i   <= data_w;
    lmmi_offset_i  <= offset[5:0];
    if (disp)
      $display("Simtime: %d LMMI WRITE: A= %2h, D= %4h", $stime, offset, data_w);
  end
  @(posedge lmmi_clk_i)
    lmmi_request_i <= 1'b0;
end
endtask

task lmmi_rd;
  input    [7:0] offset;
  input [8*24:1] tname;
  input          disp;
  reg            got_valid;
  reg      [7:0] cnt_tout;
begin
  got_valid = 0;
  cnt_tout  = LMMI_TOUT;
  wait (lmmi_ready_o);
  @(posedge lmmi_clk_i) begin
    lmmi_request_i <= 1'b1;
    lmmi_wr_rdn_i  <= 1'b0;
    lmmi_offset_i  <= offset[5:0];
  end
  @(posedge lmmi_clk_i)
    lmmi_request_i <= 1'b0;
  @(posedge lmmi_clk_i)
    if (lmmi_rdata_valid_o) begin
      data_r    <= lmmi_rdata_o[15:0];
      got_valid <= 1'b1;
    end
  #0.01
  if (~got_valid) begin
    while (~lmmi_rdata_valid_o & (cnt_tout != 0)) begin
      @(posedge lmmi_clk_i)
        if (lmmi_rdata_valid_o) begin
          data_r    <= lmmi_rdata_o[15:0];
          got_valid <= 1'b1;
        end
        else
          cnt_tout <= cnt_tout - 8'h01;
    end
  end
  if (~got_valid) begin
    $display("Simtime: %d LMMI: !!! READ TIMEOUT !!! A= %2h Test: %0s", $stime, offset, tname);
  end
  else if (disp)
    $display("Simtime: %d LMMI READ: A= %2h, D= %4h", $stime, offset, data_r);
end
endtask

task lmmi_wr_t;
  input  [7:0] offset;
  input [15:0] data_w;
  input        disp;
begin
  wait (lmmi_ready_t);
  @(posedge lmmi_clk_t) begin
    lmmi_req_t    <= 1'b1;
    lmmi_wrn_t    <= 1'b1;
    lmmi_wdata_t  <= data_w;
    lmmi_offset_t <= offset[5:0];
    if (disp)
      $display("Simtime: %d LMMI_T WRITE: A= %2h, D= %4h", $stime, offset, data_w);
  end
  @(posedge lmmi_clk_t)
    lmmi_req_t  <= 1'b0;
end
endtask

task lmmi_rd_t;
  input    [7:0] offset;
  input [8*24:1] tname;
  input          disp;
  reg            got_valid;
  reg      [7:0] cnt_tout;
begin
  got_valid = 0;
  cnt_tout  = LMMI_TOUT;
  wait (lmmi_ready_t);
  @(posedge lmmi_clk_t) begin
    lmmi_req_t    <= 1'b1;
    lmmi_wrn_t    <= 1'b0;
    lmmi_offset_t <= offset[5:0];
  end
  @(posedge lmmi_clk_t)
    lmmi_req_t <= 1'b0;
  @(posedge lmmi_clk_t)
    if (lmmi_rdata_valid_t) begin
      data_r_t  <= lmmi_rdata_t[15:0];
      got_valid <= 1'b1;
    end
  #0.01
  if (~got_valid) begin
    while (~lmmi_rdata_valid_t & (cnt_tout != 0)) begin
      @(posedge lmmi_clk_t)
        if (lmmi_rdata_valid_t) begin
          data_r_t  <= lmmi_rdata_t[15:0];
          got_valid <= 1'b1;
        end
        else
          cnt_tout <= cnt_tout - 8'h01;
    end
  end
  if (~got_valid) begin
    $display("Simtime: %d LMMI_T: !!! READ TIMEOUT !!! A= %2h Test: %0s", $stime, offset, tname);
  end
  else if (disp)
    $display("Simtime: %d LMMI_T READ: A= %2h, D= %4h", $stime, offset, data_r_t);
end
endtask

task lmmi_rd_ck;
  input  [7:0] offset;
  input [15:0] dexp;
  input [15:0] dmask;
begin
  lmmi_rd(offset, "", 0);
  if ((dexp & dmask) != (data_r & dmask))
    $display("Simtime: %d LMMI RDCK ERROR: A= %2h, D= %4h, DExp= %4h, MSK= %4h", $stime, offset, data_r, dexp, dmask);
end
endtask

task lmmi_rd_ck_t;
  input  [7:0] offset;
  input [15:0] dexp;
  input [15:0] dmask;
begin
  lmmi_rd_t(offset, "", 0);
  if ((dexp & dmask) != (data_r_t & dmask))
    $display("Simtime: %d LMMI_T RDCK ERROR: A= %2h, D= %4h, DExp= %4h, MSK= %4h", $stime, offset, data_r_t, dexp, dmask);
end
endtask

// SGMII loopback switch
task frc_loopbk_val;
  input  val;   // bit 14
  input  disp;
begin
  $display(" INFO : SGMII : frc_loopbk_val=%h", val);
  mdio_rd (PORTID_DUT, 5'h00, 16'h0000, 16'h0000);
  mdio_wr (PORTID_DUT, 5'h00, {data_r[15], val, data_r[13:0]});
  //lmmi_rd(SGMII_CREG00, test_nm, disp);
  //lmmi_wr(SGMII_CREG00, {data_r[15], val, data_r[13:0]}, disp);
end
endtask

// SGMII isolate switch
task frc_isolate_val;
  input  val;   // bit 10
  input  disp;
begin
  $display(" INFO : SGMII : frc_isolate_val=%h", val);
  mdio_rd (PORTID_DUT, 5'h00, 16'h0000, 16'h0000);
  mdio_wr (PORTID_DUT, 5'h00, {data_r[15:11], val, data_r[9:0]});
  //lmmi_rd(SGMII_CREG00, test_nm, disp);
  //lmmi_wr(SGMII_CREG00, {data_r[15:11], val, data_r[9:0]}, disp);
end
endtask

task init_config;
begin
  $display(" INFO : SGMII : override cfg control");
  mdio_wr (PORTID_DUT, 5'h0E, 16'h0001);
  mdio_wr (PORTID_TST, 5'h0E, 16'h0001);
  $display(" INFO : SGMII : power up");
  mdio_rd (PORTID_DUT, 5'h00, 16'h0000, 16'h0000);
  mdio_rd (PORTID_TST, 5'h00, 16'h0000, 16'h0000);
  mdio_wr (PORTID_TST, 5'h00, data_r_t & 16'hF7FF);
  mdio_wr (PORTID_DUT, 5'h00, data_r   & 16'hF7FF);
  //lmmi_wr  (SGMII_CREG0E, 16'h0001, 1);
  //lmmi_wr_t(SGMII_CREG0E, 16'h0001, 1);
  //lmmi_rd  (SGMII_CREG00, test_nm, 1);
  //lmmi_rd_t(SGMII_CREG00, test_nm, 1);
  //lmmi_wr_t(SGMII_CREG00, data_r_t & 16'hF7FF, 1); // power up
  //lmmi_wr  (SGMII_CREG00, data_r   & 16'hF7FF, 1);
  #150
  // < AN bit
  $display(" INFO : SGMII : AN bit setup");
  mdio_rd (PORTID_DUT, 5'h00, 16'h0000, 16'h0000);
  mdio_rd (PORTID_TST, 5'h00, 16'h0000, 16'h0000);
  //lmmi_rd  (SGMII_CREG00, test_nm, 1);
  //lmmi_rd_t(SGMII_CREG00, test_nm, 1);
  if (`AUTONEG_ENABLE == 1'b1) begin
    mdio_wr (PORTID_TST, 5'h00, data_r_t | 16'h1000);
    mdio_wr (PORTID_DUT, 5'h00, data_r   | 16'h1000);
    //lmmi_wr_t(SGMII_CREG00, data_r_t | 16'h1000, 1);
    //lmmi_wr  (SGMII_CREG00, data_r   | 16'h1000, 1);
  end
  else begin
    mdio_wr (PORTID_TST, 5'h00, data_r_t & 16'hEFFF);
    mdio_wr (PORTID_DUT, 5'h00, data_r   & 16'hEFFF);
    //lmmi_wr_t(SGMII_CREG00, data_r_t & 16'hEFFF, 1);
    //lmmi_wr  (SGMII_CREG00, data_r   & 16'hEFFF, 1);
  end
  $display(" INFO : PCS : AN bit setup");
  lmmi_rd_t(PCS_CREG00, test_nm, 1);
  lmmi_rd  (PCS_CREG00, test_nm, 1);
  if (`AUTONEG_ENABLE == 1'b1) begin
    lmmi_wr_t(PCS_CREG00, data_r_t | 16'h1000, 1);
    lmmi_wr  (PCS_CREG00, data_r   | 16'h1000, 1);
  end
  else begin
    lmmi_wr_t(PCS_CREG00, data_r_t & 16'hEFFF, 1);
    lmmi_wr  (PCS_CREG00, data_r   & 16'hEFFF, 1);
  end
  // AN bit >
  // < op rate
  $display(" INFO : SGMII : op rate setup");
  mdio_rd (PORTID_DUT, 5'h00, 16'h0000, 16'h0000);
  mdio_rd (PORTID_TST, 5'h00, 16'h0000, 16'h0000);
  //lmmi_rd  (SGMII_CREG00, test_nm, 1);
  //lmmi_rd_t(SGMII_CREG00, test_nm, 1);
  if (`MII_OP_RATE == 2'b01) begin      // 100M
    data_r_t = data_r_t | 16'h2000;
    data_r   = data_r   | 16'h2000;
    data_r_t = data_r_t & 16'hFFBF;
    data_r   = data_r   & 16'hFFBF;
  end
  else if (`MII_OP_RATE == 2'b00) begin // 10M
    data_r_t = data_r_t & 16'hDFBF;
    data_r   = data_r   & 16'hDFBF;
  end
  mdio_wr (PORTID_TST, 5'h00, data_r_t);
  mdio_wr (PORTID_DUT, 5'h00, data_r);
  //lmmi_wr_t(SGMII_CREG00, data_r_t, 1);
  //lmmi_wr  (SGMII_CREG00, data_r,   1);
  // op rate >
  $display(" INFO : CDR init");
  lmmi_wr_t(CDR_CREG00, 8'h00, 1);
  lmmi_wr  (CDR_CREG00, 8'h00, 1);
  lmmi_wr_t(CDR_CREG01, 8'h00, 1);
  lmmi_wr  (CDR_CREG01, 8'h00, 1);
  lmmi_wr_t(CDR_CREG02, 8'h00, 1);
  lmmi_wr  (CDR_CREG02, 8'h00, 1);
  lmmi_wr_t(CDR_CREG03, 8'h11, 1);
  lmmi_wr  (CDR_CREG03, 8'h11, 1);
  lmmi_wr_t(CDR_CREG04, 8'hC0, 1);
  lmmi_wr  (CDR_CREG04, 8'hC0, 1);
  lmmi_wr_t(CDR_CREG05, 8'h00, 1);
  lmmi_wr  (CDR_CREG05, 8'h00, 1);
  lmmi_wr_t(CDR_CREG06, 8'h40, 1);
  lmmi_wr  (CDR_CREG06, 8'h40, 1);
  lmmi_wr_t(CDR_CREG07, 8'h00, 1);
  lmmi_wr  (CDR_CREG07, 8'h00, 1);
  lmmi_wr_t(CDR_CREG08, 8'h00, 1);
  lmmi_wr  (CDR_CREG08, 8'h00, 1);
  lmmi_wr_t(CDR_CREG09, 8'h00, 1);
  lmmi_wr  (CDR_CREG09, 8'h00, 1);


// see above  lmmi_rd  (CDR_CREG03, test_nm, 1);
// see above  lmmi_rd_t(CDR_CREG03, test_nm, 1);
// see above  lmmi_wr_t(CDR_CREG03, data_r_t | 16'h0001, 1); // power up
// see above  lmmi_wr  (CDR_CREG03, data_r   | 16'h0001, 1);
// see above  lmmi_rd_t(CDR_CREG04, test_nm, 1);
// see above  lmmi_rd  (CDR_CREG04, test_nm, 1);
// see above  lmmi_wr_t(CDR_CREG04, data_r_t | 16'h00C0, 1); // auto_calib_en, auto_facq_en, en_recalib
// see above  lmmi_wr  (CDR_CREG04, data_r   | 16'h00C0, 1);
// see above  lmmi_rd_t(CDR_CREG06, test_nm, 1);
// see above  lmmi_rd  (CDR_CREG06, test_nm, 1);
// see above  lmmi_wr_t(CDR_CREG06, data_r_t | 16'h0040, 1); // DNG-4036
// see above  lmmi_wr  (CDR_CREG06, data_r   | 16'h0040, 1);
//  lmmi_rd_t(PCS_CREG10, test_nm, 1);
//  lmmi_rd  (PCS_CREG10, test_nm, 1);
//  lmmi_wr_t(PCS_CREG10, data_r_t | 16'h1000, 1); // wa_mode = 1
//  lmmi_wr  (PCS_CREG10, data_r   | 16'h1000, 1);
  //lmmi_rd_t(PCS_CREG10, test_nm, 1);
  //lmmi_rd  (PCS_CREG10, test_nm, 1);
  //lmmi_wr_t(PCS_CREG10, data_r_t | 16'h8000, 1); // lsm_eca (enable cga)
  //lmmi_wr  (PCS_CREG10, data_r   | 16'h8000, 1);
end
endtask


//////////////////////////////////////////////////////////////////////////////
task send_mii_frame ;
  input [7:0]   preamble_len; // Total number of bytes
  input [47:0]  dest_add;
  input [47:0]  src_add;
  input [15:0]  payld_len;
  input [15:0]  sequence_num;

  integer    i;
  reg [31:0] j;
  reg [31:0] FCS;
begin
// Put Preamble ///////////////////
for(i = 0; i < preamble_len; i = i+1) begin
  if (GBspeed_drvmon) begin
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 8'h55;
    FCS  = #0.001 32'd0;
    @(posedge clk_drvmon);
  end
  else begin
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 8'h05;
    FCS  = #0.001 32'd0;
    @(posedge clk_drvmon);
    //drv_en = #0.001 1'b1;
    //drv_er = #0.001 1'b0;
    //drv_data  = #0.001 8'h05;
    //FCS  = #0.001 32'd0;
    @(posedge clk_drvmon);
  end
end

// Put SFD ////////////////////////
if (GBspeed_drvmon) begin
  drv_en = #0.001 1'b1;
  drv_er = #0.001 1'b0;
  drv_data  = #0.001 8'hd5;
  @(posedge clk_drvmon);
end
else begin
  drv_en = #0.001 1'b1;
  drv_er = #0.001 1'b0;
  drv_data  = #0.001 8'h05; // low nibble
  @(posedge clk_drvmon);
  drv_en = #0.001 1'b1;
  drv_er = #0.001 1'b0;
  drv_data  = #0.001 8'h0d; // high nibble
  @(posedge clk_drvmon);
end

// Put Destination Address ///////////////////////
for(i = 0; i < 6; i = i+1) begin
  drv_en = #0.001 1'b1;
  drv_er = #0.001 1'b0;
  if (GBspeed_drvmon) begin
    case (i)
      0: begin drv_data  = #0.001 dest_add[47:40]; FCS = #0.001 (FCS + dest_add[47:40]);  @(posedge clk_drvmon); end
      1: begin drv_data  = #0.001 dest_add[39:32]; FCS = #0.001 (FCS + dest_add[39:32]);  @(posedge clk_drvmon); end
      2: begin drv_data  = #0.001 dest_add[31:24]; FCS = #0.001 (FCS + dest_add[31:24]);  @(posedge clk_drvmon); end
      3: begin drv_data  = #0.001 dest_add[23:16]; FCS = #0.001 (FCS + dest_add[23:16]);  @(posedge clk_drvmon); end
      4: begin drv_data  = #0.001 dest_add[15:8];  FCS = #0.001 (FCS + dest_add[15:8]);   @(posedge clk_drvmon); end
      5: begin drv_data  = #0.001 dest_add[7:0];   FCS = #0.001 (FCS + dest_add[7:0]);    @(posedge clk_drvmon); end
    endcase
  end
  else begin
    case (i)
      0:  begin
        drv_data  = #0.001 {4'd0, dest_add[43:40]};
        @(posedge clk_drvmon);
        drv_data  = #0.001 {4'd0, dest_add[47:44]}; FCS = #0.001 (FCS + dest_add[47:40]);
        @(posedge clk_drvmon);
          end
      1:  begin
        drv_data  = #0.001 {4'd0, dest_add[35:32]};
        @(posedge clk_drvmon);
        drv_data  = #0.001 {4'd0, dest_add[39:36]}; FCS = #0.001 (FCS + dest_add[39:32]);
        @(posedge clk_drvmon);
          end
      2:  begin
        drv_data  = #0.001 {4'd0, dest_add[27:24]};
        @(posedge clk_drvmon);
        drv_data  = #0.001 {4'd0, dest_add[31:28]}; FCS = #0.001 (FCS + dest_add[31:24]);
        @(posedge clk_drvmon);
          end
      3:  begin
        drv_data  = #0.001 {4'd0, dest_add[19:16]};
        @(posedge clk_drvmon);
        drv_data  = #0.001 {4'd0, dest_add[23:20]}; FCS = #0.001 (FCS + dest_add[23:16]);
        @(posedge clk_drvmon);
          end
      4:  begin
        drv_data  = #0.001 {4'd0, dest_add[11:8]};
        @(posedge clk_drvmon);
        drv_data  = #0.001 {4'd0, dest_add[15:12]}; FCS = #0.001 (FCS + dest_add[15:8]);
        @(posedge clk_drvmon);
          end
      5: begin
        drv_data  = #0.001 {4'd0, dest_add[3:0]};
        @(posedge clk_drvmon);
        drv_data  = #0.001 {4'd0, dest_add[7:4]};   FCS = #0.001 (FCS + dest_add[7:0]);
        @(posedge clk_drvmon);
          end
    endcase
  end
end

// Put Source Address ///////////////////////
for(i = 0; i < 6; i = i+1) begin
  drv_en = #0.001 1'b1;
  drv_er = #0.001 1'b0;
  if (GBspeed_drvmon) begin
    case (i)
      0: begin drv_data  = #0.001 src_add[47:40]; FCS = #0.001 (FCS + src_add[47:40]);  @(posedge clk_drvmon); end
      1: begin drv_data  = #0.001 src_add[39:32]; FCS = #0.001 (FCS + src_add[39:32]);  @(posedge clk_drvmon); end
      2: begin drv_data  = #0.001 src_add[31:24]; FCS = #0.001 (FCS + src_add[31:24]);  @(posedge clk_drvmon); end
      3: begin drv_data  = #0.001 src_add[23:16]; FCS = #0.001 (FCS + src_add[23:16]);  @(posedge clk_drvmon); end
      4: begin drv_data  = #0.001 src_add[15:8];  FCS = #0.001 (FCS + src_add[15:8]);   @(posedge clk_drvmon); end
      5: begin drv_data  = #0.001 src_add[7:0];   FCS = #0.001 (FCS + src_add[7:0]);    @(posedge clk_drvmon); end
    endcase
  end
  else begin
    case (i)
      0:  begin
        drv_data  = #0.001 {4'd0, src_add[43:40]};
        @(posedge clk_drvmon);
        drv_data  = #0.001 {4'd0, src_add[47:44]}; FCS = #0.001 (FCS + src_add[47:40]);
        @(posedge clk_drvmon);
          end
      1:  begin
        drv_data  = #0.001 {4'd0, src_add[35:32]};
        @(posedge clk_drvmon);
        drv_data  = #0.001 {4'd0, src_add[39:36]}; FCS = #0.001 (FCS + src_add[39:32]);
        @(posedge clk_drvmon);
          end
      2:  begin
        drv_data  = #0.001 {4'd0, src_add[27:24]};
        @(posedge clk_drvmon);
        drv_data  = #0.001 {4'd0, src_add[31:28]}; FCS = #0.001 (FCS + src_add[31:24]);
        @(posedge clk_drvmon);
          end
      3:  begin
        drv_data  = #0.001 {4'd0, src_add[19:16]};
        @(posedge clk_drvmon);
        drv_data  = #0.001 {4'd0, src_add[23:20]}; FCS = #0.001 (FCS + src_add[23:16]);
        @(posedge clk_drvmon);
          end
      4:  begin
        drv_data  = #0.001 {4'd0, src_add[11:8]};
        @(posedge clk_drvmon);
        drv_data  = #0.001 {4'd0, src_add[15:12]}; FCS = #0.001 (FCS + src_add[15:8]);
        @(posedge clk_drvmon);
          end
      5: begin
        drv_data  = #0.001 {4'd0, src_add[3:0]};
        @(posedge clk_drvmon);
        drv_data  = #0.001 {4'd0, src_add[7:4]};   FCS = #0.001 (FCS + src_add[7:0]);
        @(posedge clk_drvmon);
          end
    endcase
  end
end

// Put Length ////////////////////////
  if (GBspeed_drvmon) begin
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 payld_len[15:8];
    FCS  = #0.001 FCS + payld_len[15:8];
    @(posedge clk_drvmon);
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 payld_len[7:0];
    FCS  = #0.001 FCS + payld_len[7:0];
    @(posedge clk_drvmon);
  end
  else begin
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, payld_len[11:8]};
    @(posedge clk_drvmon);
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, payld_len[15:12]};
    FCS  = #0.001 FCS + payld_len[15:8];
    @(posedge clk_drvmon);

    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, payld_len[3:0]};
    @(posedge clk_drvmon);
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, payld_len[7:4]};
    FCS  = #0.001 FCS + payld_len[7:0];
    @(posedge clk_drvmon);
  end

// Put Sequence Num (part of the payload) ////
  if (GBspeed_drvmon) begin
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 sequence_num[7:0];
    FCS  = #0.001 FCS + sequence_num[7:0];
    @(posedge clk_drvmon);
  end
  else begin
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, sequence_num[3:0]};
    @(posedge clk_drvmon);
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, sequence_num[7:4]};
    FCS  = #0.001 FCS + sequence_num[7:0];
    @(posedge clk_drvmon);
  end

// Put Payload ///////////////////////
for(j = 1; j < payld_len; j = j+1) begin
  if (GBspeed_drvmon) begin
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 j;
    FCS  = #0.001 FCS + j[7:0];
    @(posedge clk_drvmon);
  end
  else begin
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, j[3:0]}; // low nibble
    @(posedge clk_drvmon);

    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, j[7:4]}; // high nibble
    FCS  = #0.001 FCS + j[7:0];
    @(posedge clk_drvmon);
  end
end

// Put FCS ///////////////////////
  if (GBspeed_drvmon) begin
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 FCS[31:24];
    @(posedge clk_drvmon);
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 FCS[23:16];
    @(posedge clk_drvmon);
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 FCS[15:8];
    @(posedge clk_drvmon);
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 FCS[7:0];
    @(posedge clk_drvmon);
  end
  else begin
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, FCS[27:24]};
    @(posedge clk_drvmon);
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, FCS[31:28]};
    @(posedge clk_drvmon);

    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, FCS[19:16]};
    @(posedge clk_drvmon);
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, FCS[23:20]};
    @(posedge clk_drvmon);

    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, FCS[11:8]};
    @(posedge clk_drvmon);
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, FCS[15:12]};
    @(posedge clk_drvmon);

    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, FCS[3:0]};
    @(posedge clk_drvmon);
    drv_en = #0.001 1'b1;
    drv_er = #0.001 1'b0;
    drv_data  = #0.001 {4'd0, FCS[7:4]};
    @(posedge clk_drvmon);
  end

  // Put Carrier Extension ///////////////////////

  // Put Inter packet gap ///////////
  for(i = 1; i <= 12; i = i+1) begin
    drv_en = #0.001 1'b0;
    drv_er = #0.001 1'b0;
    @(posedge clk_drvmon);
  end
end
endtask

//==============================================================================
task mdio_rd;
  input  [4:0] port_id;
  input  [4:0] addr;
  input [15:0] data;
  input [15:0] mask;

  integer        i;
  integer        j;
  reg     [15:0] rd_data;
begin
  mdout_tb    = #1 1'b1;
  mdout_tb_en = #1 1'b0;
  repeat(2)  @(posedge mdc);           // IDLE
  repeat(32) @(posedge mdc) begin      // Pre
    mdout_tb    = #1 1'b1;
    mdout_tb_en = #1 1'b1;
  end
  repeat(1) @(posedge mdc) begin       // ST
    mdout_tb    = #1 1'b0;
    mdout_tb_en = #1 1'b1;
  end
  repeat(1) @(posedge mdc) begin       // ST
    mdout_tb    = #1 1'b1;
    mdout_tb_en = #1 1'b1;
  end
  repeat(1) @(posedge mdc) begin       // OP
    mdout_tb    = #1 1'b1;
    mdout_tb_en = #1 1'b1;
  end
  repeat(1) @(posedge mdc) begin       // OP
    mdout_tb    = #1 1'b0;
    mdout_tb_en = #1 1'b1;
  end
  for (i = 4; i >= 0; i = i-1) begin   // PHYAD
    @(posedge mdc);
    mdout_tb    = #1 port_id[i];
    mdout_tb_en = #1 1'b1;
  end
  for (i = 4; i >= 0; i = i-1) begin   // REGAD
    @(posedge mdc);
    mdout_tb    = #1 addr[i];
    mdout_tb_en = #1 1'b1;
  end
  repeat (1) @(posedge mdc) begin      // TA
    mdout_tb    = #1 1'b1;
    mdout_tb_en = #1 1'b0;
  end
  repeat (2) @(posedge mdc);           // TA
  for (j = 15; j >= 0; j = j-1) begin  // DATA
    @(posedge mdc) ;
    rd_data[j] = #1 mdin_tb;
  end
  if (port_id == PORTID_DUT)
    data_r = rd_data;
  else
    data_r_t = rd_data;
  repeat(1) @(posedge mdc);            // IDLE
    if ((rd_data & mask) != (data & mask)) begin
      $display ("!~!~!~!~ ERROR : Read-Write data mismatch at address %h : Expected Data : %h. Read Data : %h.", addr, data & mask, rd_data);
      mdio_rd_err = #1 (mdio_rd_err +16'b1);
    end
    else begin
      $display (" INFO : Read Check Passed at port=%h, address=%h, data=%h, mask=%h", port_id, addr, data, mask);
    end
  repeat(1) @(posedge mdc);            // IDLE
end
endtask

//==============================================================================
task mdio_wr;
  input  [4:0] port_id;
  input  [4:0] addr;
  input [15:0] data;

  integer i;
begin
   mdout_tb    = #1 1'b1;
   mdout_tb_en = #1 1'b0;
   repeat(2)  @(posedge mdc);          // IDLE
   repeat(32) @(posedge mdc) begin     // Pre
     mdout_tb    = #1 1'b1;
     mdout_tb_en = #1 1'b1;
   end
   repeat(1) @(posedge mdc) begin      // ST
     mdout_tb    = #1 1'b0;
     mdout_tb_en = #1 1'b1;
   end
   repeat(1) @(posedge mdc) begin      // ST
     mdout_tb    = #1 1'b1;
     mdout_tb_en = #1 1'b1;
   end
   repeat(1) @(posedge mdc) begin      // OP
     mdout_tb    = #1 1'b0;
     mdout_tb_en = #1 1'b1;
   end
   repeat(1) @(posedge mdc) begin      // OP
     mdout_tb    = #1 1'b1;
     mdout_tb_en = #1 1'b1;
   end
   for(i = 4; i >= 0; i = i-1) begin   // PHYAD
     @(posedge mdc);
     mdout_tb    = #1 port_id[i];
     mdout_tb_en = #1 1'b1;
   end
   for(i = 4; i >= 0; i = i-1) begin   // REGAD
     @(posedge mdc);
     mdout_tb    = #1 addr[i];
     mdout_tb_en = #1 1'b1;
   end
   repeat(1) @(posedge mdc) begin      // TA
     mdout_tb    = #1 1'b1;
     mdout_tb_en = #1 1'b1;
   end
   repeat(1) @(posedge mdc) begin      // TA
     mdout_tb    = #1 1'b0;
     mdout_tb_en = #1 1'b1;
   end
   for(i = 15; i >= 0; i = i-1) begin  // DATA
     @(posedge mdc);
     mdout_tb    = #1 data[i];
     mdout_tb_en = #1 1'b1;
   end
   repeat(1) @(posedge mdc);           // IDLE
   mdout_tb    = #1 1'b1;
   mdout_tb_en = #1 1'b0;
   repeat(2) @(posedge mdc);
   $display (" INFO : Write to port=%h, address=%h, Data=%h", port_id, addr, data);
end
endtask
//END////////////////// TASKS /////////////////////////////////////////////////

endmodule
`endif

