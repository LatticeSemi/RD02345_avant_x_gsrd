`ifndef __RTL_MODULE__EVAL_TOP__
`define __RTL_MODULE__EVAL_TOP__
//==========================================================================
// Module : sgmii_phy_eval
//==========================================================================
module sgmii_phy_eval

( //--begin_ports--
//----------------------------
// Inputs
//----------------------------
input                         rst_n_i,          // To u_dut of lscc_sgmii_gbe_pcs.v
input                         pll_refclk_i,    // To u_dut of lscc_sgmii_gbe_pcs.v
input                         pll_refclki_2,    // To u_dut of lscc_sgmii_gbe_pcs.v
input                         ser_rx_i,         // To u_dut of lscc_sgmii_gbe_pcs.v

input                         mdc_i,            // To u_dut of lscc_sgmii_gbe_pcs.v
input       [4:0]             port_id_i,        // To u_dut of lscc_sgmii_gbe_pcs.v

input                         lmmi_clk_i,       // To u_dut of lscc_sgmii_gbe_pcs.v
input       [5:0]             lmmi_offset_i,    // To u_dut of lscc_sgmii_gbe_pcs.v
input                         lmmi_request_i,   // To u_dut of lscc_sgmii_gbe_pcs.v
input                         lmmi_resetn_i,    // To u_dut of lscc_sgmii_gbe_pcs.v
input       [15:0]            lmmi_wdata_i,     // To u_dut of lscc_sgmii_gbe_pcs.v
input                         lmmi_wr_rdn_i,    // To u_dut of lscc_sgmii_gbe_pcs.v

input                         debug_link_timer_short_i,// To u_dut of lscc_sgmii_gbe_pcs.v
input                         force_isolate_i,  // To u_dut of lscc_sgmii_gbe_pcs.v
input                         force_loopback_i, // To u_dut of lscc_sgmii_gbe_pcs.v
input                         force_unidir_i,   // To u_dut of lscc_sgmii_gbe_pcs.v
input                         gbe_mode_i,       // To u_dut of lscc_sgmii_gbe_pcs.v
input       [15:0]            mr_adv_ability_i, // To u_dut of lscc_sgmii_gbe_pcs.v
input                         mr_an_enable_i,   // To u_dut of lscc_sgmii_gbe_pcs.v
input                         mr_main_reset_i,  // To u_dut of lscc_sgmii_gbe_pcs.v
input                         mr_restart_an_i,  // To u_dut of lscc_sgmii_gbe_pcs.v
input       [1:0]             operational_rate_i,// To u_dut of lscc_sgmii_gbe_pcs.v
input                         sgmii_mode_i,     // To u_dut of lscc_sgmii_gbe_pcs.v

input                         rx_clk_mii_i,     // To u_dut of lscc_sgmii_gbe_pcs.v
input                         rx_clock_enable_sink_i,// To u_dut of lscc_sgmii_gbe_pcs.v

input                         tx_clk_mii_i,     // To u_dut of lscc_sgmii_gbe_pcs.v
input                         tx_clock_enable_sink_i,// To u_dut of lscc_sgmii_gbe_pcs.v
input       [7:0]             tx_d_i,           // To u_dut of lscc_sgmii_gbe_pcs.v
input                         tx_en_i,          // To u_dut of lscc_sgmii_gbe_pcs.v
input                         tx_er_i,          // To u_dut of lscc_sgmii_gbe_pcs.v

input wire 					  sd0rxn_i,
input wire 					  sd0rxp_i,

inout wire                    mdio_io,          // To/From u_dut of lscc_sgmii_gbe_pcs.v

/*AUTOINPUT*/
//----------------------------
// Outputs
//----------------------------
/*AUTOOUTPUT*/

output wire                   ser_tx_o,         // From u_dut of lscc_sgmii_gbe_pcs.v

output wire                   rx_clock_enable_source_o,// From u_dut of lscc_sgmii_gbe_pcs.v
output wire [7:0]             rx_d_o,           // From u_dut of lscc_sgmii_gbe_pcs.v
output wire                   rx_dv_o,          // From u_dut of lscc_sgmii_gbe_pcs.v
output wire                   rx_er_o,          // From u_dut of lscc_sgmii_gbe_pcs.v

output wire                   tx_clock_enable_source_o,// From u_dut of lscc_sgmii_gbe_pcs.v

output wire                   int_o,            // From u_dut of lscc_sgmii_gbe_pcs.v
output wire [15:0]            lmmi_rdata_o,     // From u_dut of lscc_sgmii_gbe_pcs.v
output wire                   lmmi_rdata_valid_o,// From u_dut of lscc_sgmii_gbe_pcs.v
output wire                   lmmi_ready_o,     // From u_dut of lscc_sgmii_gbe_pcs.v

output wire                   an_link_ok_o,     // From u_dut of lscc_sgmii_gbe_pcs.v
output wire                   clk_gddr_o,       // From u_dut of lscc_sgmii_gbe_pcs.v
output wire                   col_o,            // From u_dut of lscc_sgmii_gbe_pcs.v
output wire                   crs_o,            // From u_dut of lscc_sgmii_gbe_pcs.v
output wire                   mr_an_complete_o, // From u_dut of lscc_sgmii_gbe_pcs.v
output wire [15:0]            mr_lp_adv_ability_o,// From u_dut of lscc_sgmii_gbe_pcs.v
output wire                   mr_page_rx_o,     // From u_dut of lscc_sgmii_gbe_pcs.v
output wire                   usr_clk_o, // From u_dut of lscc_sgmii_gbe_pcs.v

output wire 				  sd0txn_o,
output wire 				  sd0txp_o

); //--end_ports--
/*
wire [1:0] clksel_i =0;
wire diffioclksel_i =0;
wire pll_0_refclk_i =0;
wire pll_1_refclk_i =0;
wire sd_ext_0_refclk_i =0;
wire sd_ext_1_refclk_i =0;
wire sd_pll_refclk_i =0;
wire sdq_refclkn_q0_i =0;
wire sdq_refclkp_q0_i =0;
wire sdq_refclkn_q1_i =0;
wire sdq_refclkp_q1_i =0;
wire use_refmux_i =0;
*/

//--------------------------------------------------------------------------
//--- Local Parameters/Defines ---
//--------------------------------------------------------------------------
`include "../dut_params.v"

//--------------------------------------------------------------------------
//--- Combinational Wire/Reg ---
//--------------------------------------------------------------------------
wire                          cdr_refclk_i;

wire                          clk_125m_pll_2   ;
wire                          clk_125m_pll_i   ;
wire                          clk_625m_90_pll_i;
wire                          clk_625m_pll_i   ;
wire                          pll_lock_i       ;

wire                          clk_125m_pll_o;

//--------------------------------------------------------------------------
//--- Registers ---
//--------------------------------------------------------------------------

//`ifndef __PLL_125_625_MODULENAME__
//  `define __PLL_125_625_MODULENAME__ lscc_pll_125_625s
//`endif

`define __PLL_125_625_MODULENAMEA__ _ipgen_lscc_pll_125_625s_a
`define __PLL_LAVAT__ `SGMII_IP_MOD_NAME`__PLL_125_625_MODULENAMEA__

generate
  if(JEDI_D6) begin : gen_2nd_pll
    `__PLL_125_625_MODULENAME__ u_ext_pll_2 (
       .clki_i          (pll_refclki_2    )
      ,.rstn_i          (rst_n_i          )
      ,.clkop_o         (clk_125m_pll_2   )
      ,.clkos_o         ()
      ,.clkos2_o        ()
      ,.lock_o          ());
  end // gen_2nd_pll

  if(USE_EXT_PLL) begin : gen_ext_pll
    if (FAMILY == "LAV-AT") begin
      `__PLL_LAVAT__ u_ext_pll_1 (
         .refclk_in_i      (pll_refclki_i    )
        ,.rst_n_i          (rst_n_i          )
        ,.clkout_clkop_o   (clk_125m_pll_i   )
        ,.clkout_clkos_o   (clk_625m_pll_i   )
        ,.clkout_clkos2_o  (clk_625m_90_pll_i)
        ,.pll_lock_o       (pll_lock_i       ));
	end
	else begin
      `__PLL_125_625_MODULENAME__ u_ext_pll_1 (
         .clki_i          (pll_refclki_i    )
        ,.rstn_i          (rst_n_i          )
        ,.clkop_o         (clk_125m_pll_i   )
        ,.clkos_o         (clk_625m_pll_i   )
        ,.clkos2_o        (clk_625m_90_pll_i)
        ,.lock_o          (pll_lock_i       ));
    end		
  end // gen_ext_pll
  else begin : gen_int_pll
    assign clk_125m_pll_i    = 1'b0;
    assign clk_625m_90_pll_i = 1'b0;
    assign clk_625m_pll_i    = 1'b0;
    assign pll_lock_i        = 1'b0;
  end // gen_int_pll

  if(USE_CDR_REFCLK_IN) begin
    if(USE_EXT_PLL) begin
      if(JEDI_D6)
        // get from another PLL instance
        assign cdr_refclk_i = clk_125m_pll_2;
      else
        // get from external PLL instance
        assign cdr_refclk_i = clk_125m_pll_i;
    end
    else begin
      if(JEDI_D6)
        // get from another PLL instance
        assign cdr_refclk_i = clk_125m_pll_2;
      else
        // get from internal PLL instance
        assign cdr_refclk_i = clk_125m_pll_o;
    end
  end
  else begin
    // already connected inside the IP
    assign cdr_refclk_i = 1'b0;
  end
endgenerate

//--------------------------------------------------------------------------
//--- Module Instantiation ---
//--------------------------------------------------------------------------
`include "../dut_inst.v"
//lscc_sgmii_gbe_pcs u_dut
//(/*AUTOINST*/
// // Inputs
// .mdc_i                                 (mdc_i),
// .port_id_i                             (port_id_i[4:0]),
// .lmmi_clk_i                            (lmmi_clk_i),
// .lmmi_resetn_i                         (lmmi_resetn_i),
// .lmmi_request_i                        (lmmi_request_i),
// .lmmi_wr_rdn_i                         (lmmi_wr_rdn_i),
// .lmmi_offset_i                         (lmmi_offset_i[5:0]),
// .lmmi_wdata_i                          (lmmi_wdata_i[15:0]),
// .rst_n_i                               (rst_n_i),
// .gbe_mode_i                            (gbe_mode_i),
// .sgmii_mode_i                          (sgmii_mode_i),
// .debug_link_timer_short_i              (debug_link_timer_short_i),
// .mr_adv_ability_i                      (mr_adv_ability_i[15:0]),
// .mr_an_enable_i                        (mr_an_enable_i),
// .mr_main_reset_i                       (mr_main_reset_i),
// .mr_restart_an_i                       (mr_restart_an_i),
// .force_isolate_i                       (force_isolate_i),
// .force_loopback_i                      (force_loopback_i),
// .operational_rate_i                    (operational_rate_i[1:0]),
// .force_unidir_i                        (force_unidir_i),
// .tx_clk_mii_i                          (tx_clk_mii_i),
// .tx_d_i                                (tx_d_i[7:0]),
// .tx_en_i                               (tx_en_i),
// .tx_er_i                               (tx_er_i),
// .rx_clk_mii_i                          (rx_clk_mii_i),
// .tx_clock_enable_sink_i                (tx_clock_enable_sink_i),
// .rx_clock_enable_sink_i                (rx_clock_enable_sink_i),
// .cdr_refclk_i                          (cdr_refclk_i),
// .pll_refclki_i                         (pll_refclki_i),
// .ser_rx_i                              (ser_rx_i),
// .clk_125m_pll_i                        (clk_125m_pll_i),
// .clk_625m_pll_i                        (clk_625m_pll_i),
// .clk_625m_90_pll_i                     (clk_625m_90_pll_i),
// .pll_lock_i                            (pll_lock_i),
// // Inouts
// .mdio_io                               (mdio_io),
// // Outputs
// .lmmi_rdata_o                          (lmmi_rdata_o[15:0]),
// .lmmi_rdata_valid_o                    (lmmi_rdata_valid_o),
// .lmmi_ready_o                          (lmmi_ready_o),
// .int_o                                 (int_o),
// .mr_page_rx_o                          (mr_page_rx_o),
// .an_link_ok_o                          (an_link_ok_o),
// .mr_lp_adv_ability_o                   (mr_lp_adv_ability_o[15:0]),
// .mr_an_complete_o                      (mr_an_complete_o),
// .rx_d_o                                (rx_d_o[7:0]),
// .rx_dv_o                               (rx_dv_o),
// .rx_er_o                               (rx_er_o),
// .col_o                                 (col_o),
// .crs_o                                 (crs_o),
// .tx_clock_enable_source_o              (tx_clock_enable_source_o),
// .rx_clock_enable_source_o              (rx_clock_enable_source_o),
// .clk_125m_pll_o                        (clk_125m_pll_o),
// .usr_clk_o                             (usr_clk_o),
// .clk_gddr_o                            (clk_gddr_o),
// .ser_tx_o                              (ser_tx_o));


endmodule //--eval_top--
`endif // __RTL_MODULE__EVAL_TOP__
//--------------------------------------------------------------------------
// Local Variables:
// verilog-library-directories: ("../rtl")
// verilog-library-files: ()
// End:
//--------------------------------------------------------------------------
