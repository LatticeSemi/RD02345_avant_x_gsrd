localparam IP_OPTION = "MAC only";
localparam SINGLE_CLK_SOL = 1;
localparam INTERFACE = "APB";
localparam HALF_DUPLEX_EN = 1;
localparam AXIS_FIFO_EN = 1;
localparam STATS_CNTR = 0;
localparam STATS_WIDTH = 32;
localparam TX_STATS_CNTR = 1;
localparam RX_STATS_CNTR = 1;
localparam CLASSIC_TSMAC = 0;
localparam MII_GMII = 0;
localparam MIIM_MODULE = 1;
localparam SGMII_TSMAC = 0;
localparam GBE_MAC = 0;
localparam RGMII = 1;
localparam RMII = 0;
localparam DATA_WIDTH = 8;
localparam IF_DATA_WIDTH = 32;
localparam OFFSET_WIDTH = 11;
localparam FAMILY = "LAV-AT";
localparam GMII_STYLE = 0;
localparam RX_CTC_MODE = 0;
localparam STATIC_LO_THR = 16;
localparam STATIC_HI_THR = 32;
localparam USE_EXT_PLL = 0;
localparam USE_CDR_REFCLK_IN = 0;
localparam USE_MDIO = 0;
localparam LANE_ID = "AUTO";
localparam MPCS_INST = 0;
localparam LOOPBACK_MODE = "DISABLED";
localparam MPPHY_LANE_ID = "AUTO";
localparam MPPHY_LOOPBACK_MODE = "Disabled";
localparam PHY_RX_TERM_ACDC_L0 = "0b1";
localparam DEVICE = "LAV-AT-X70";
localparam PRIMITIVE = 0;
localparam JEDI_D6 = 0;
localparam TX_FPGA_DELAY = 0;
localparam TX_DELAY_VALUE = "127";
localparam RX_FPGA_DELAY = 1;
localparam RX_DELAY_VALUE = "150";
`define ap6a00b
`define LAV_AT
`define LAV_AT_X70
`define NON_N2_DEVICE 
`define SGMII_IP_INST_NAME u_eth_tse_mac
`define SGMII_LVDS_MODULE_NAME eth_tse_mac_ipgen_lscc_sgmii_gbe_pcs
`define SGMII_SERDES_MODULE_NAME eth_tse_mac_ipgen_lscc_mpcs_gbe
`define __PLL_125_625_MODULENAME__ eth_tse_mac_ipgen_lscc_pll_125_625s
`define TB_SGMII_LVDS_MODULE_NAME tb_ipgen_lscc_sgmii_gbe_pcs
`define TB_SGMII_SERDES_MODULE_NAME tb_ipgen_lscc_mpcs_gbe
`define SGMII_IP_MOD_NAME eth_tse_mac
