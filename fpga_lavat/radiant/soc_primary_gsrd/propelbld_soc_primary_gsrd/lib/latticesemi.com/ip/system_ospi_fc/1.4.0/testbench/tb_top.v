`ifndef __RTL_MODULE__TB_TOP__
`define __RTL_MODULE__TB_TOP__
`timescale 1ns / 1ps

`ifndef MODELSIM
  `define MODELSIM
`endif
`include "tb_common.v"
// TB models
//`define USE_1GB_MEMSIZE
`include "tb_models.v"
//==========================================================================
// Module : tb_top
//==========================================================================
module tb_top #

( //--begin_param--
//----------------------------
// Parameters
//----------------------------
 parameter                      SIMULATION = 1

) //--end_param--

( //--begin_ports--

); //--end_ports--

// -----------------------------------------
// initialize TB reset and message counters
`TB_MAIN_RESET(tb_clk,tb_rst_n)
// Default TB clock - 50 MHz
`CLOCK_GENERATOR(tb_clk,20)
// message counter reporting task
`TB_REPORT_TASK
// -----------------------------------------

//--------------------------------------------------------------------------
//--- Local Parameters/Defines ---
//--------------------------------------------------------------------------
`include "dut_params.v"

`define NON_VOLATILE_WR                       1'b1
`define VOLATILE_WR                           1'b0

`define OSPI_CONFIG0_ADDR                     10'h004
`define OSPI_CONFIG1_ADDR                     10'h008
`define OSPI_SUPCMDCODE0_ADDR                 10'h00C
`define OSPI_SUPCMDCODE1_ADDR                 10'h010
`define OSPI_SUPCMDCODE2_ADDR                 10'h014
`define OSPI_SUPCMD_CFG_ADDR                  10'h018
`define OSPI_TGTMAPSIZE_ADDR                  10'h02C
`define OSPI_TGTACTUALOFST_ADDR               10'h030
`define OSPI_TOTMAPSIZE_ADDR                  10'h034
`define OSPI_TGTAXIBAR_ADDR                   10'h038
`define OSPI_INT_ENABLE_ADDR                  10'h03C
`define OSPI_INT_STATUS_ADDR                  10'h100
`define OSPI_GENCMD_PKTCNTR_ADDR              10'h104
`define OSPI_SUPCMD_PKTCNTR_ADDR              10'h108
`define OSPI_DEBUG_INFO0_ADDR                 10'h10C
`define OSPI_DEBUG_INFO1_ADDR                 10'h110
`define OSPI_TXFIFO_ADDR                      10'h200
`define OSPI_RXFIFO_ADDR                      10'h204
`define OSPI_PKTHDR0_ADDR                     10'h208
`define OSPI_PKTHDR1_ADDR                     10'h20C
`define OSPI_PKTHDR2_ADDR                     10'h210
`define OSPI_PKTHDR3_ADDR                     10'h214
`define OSPI_PKTWDAT_ADDR                     10'h218
`define OSPI_PKTRDAT_ADDR                     10'h21C
`define OSPI_START_TX_ADDR                    10'h220
`define OSPI_INT_SET_ADDR                     10'h224
`define OSPI_TEST_MODE_ADDR                   10'h228
`define OSPI_SOFT_RESET_ADDR                  10'h22C

`define AXI4_INCR                             1'b1
`define AXI4_FIXED                            1'b0

`define OSPI_CTLR_CSR_ADDR(REG_OFFSET)        (SPI_REG_BASE_ADDR+({10{1'b1}} & REG_OFFSET))
`define OSPI_TGT_MEM_ADDR(ADR_OFFSET)         (SPI_FADR_AXI_BAR+(~SPI_FADR_MAP_SIZE & ADR_OFFSET))

`define APB_RD32(ADDR,DATA)                   tb_top.u_apb_m.apb_rd(ADDR,0,0,DATA)
`define APB_WR32(ADDR,DATA)                   tb_top.u_apb_m.apb_wr(ADDR,DATA)
`define APB_RD32_MULT(ADDR,DATA,BCNT)         tb_top.u_apb_m.apb_rd_multiple(ADDR,DATA,BCNT)
`define APB_WR32_MULT(ADDR,DATA,BCNT)         tb_top.u_apb_m.apb_wr_multiple(ADDR,DATA,BCNT)

`define AXI4_C_SINGLE_RD32(ADDR,DATA)            tb_top.u_axi_m_c.reg_rd32b(ADDR,DATA)
`define AXI4_C_SINGLE_WR32(ADDR,DATA,BYTE_EN)    tb_top.u_axi_m_c.reg_wr32b(ADDR,DATA,BYTE_EN,0)
`define AXI4_D_SINGLE_RD32(ADDR,DATA)            tb_top.u_axi_m.reg_rd32b(ADDR,DATA)
`define AXI4_D_SINGLE_WR32(ADDR,DATA,BYTE_EN)    tb_top.u_axi_m.reg_wr32b(ADDR,DATA,BYTE_EN,0)
`define AXI4_D_BURST_WR32(ADDR,WDAT_ARRAY,STB_ARRAY,BCNT,ID,WAIT_RSP,RSP)  tb_top.u_axi_m.axi_wr32b_burst(ADDR,WDAT_ARRAY,STB_ARRAY,BCNT,ID,WAIT_RSP,RSP)
`define AXI4_D_BURST_RD32(ADDR,BCNT,ID,RDAT_ARRAY,RSP)                     tb_top.u_axi_m.axi_rd32b_burst(ADDR,BCNT,ID,RDAT_ARRAY,RSP)
`define AXI4_D_FIXED_WR32(ADDR,WDAT_ARRAY,STB_ARRAY,DCNT,ID,WAIT_RSP,RSP)  tb_top.u_axi_m.axi_wr32b_fixed(ADDR,WDAT_ARRAY,STB_ARRAY,DCNT,WAIT_RSP,RSP)
`define AXI4_D_FIXED_RD32(ADDR,DCNT,RDAT_ARRAY,RSP)                        tb_top.u_axi_m.axi_rd32b_fixed(ADDR,DCNT,RDAT_ARRAY,RSP)

`define AXI4_REG_RD32(ADDR,DATA)              tb_top.bus_access_csr_rd(`OSPI_CTLR_CSR_ADDR(ADDR),DATA)
`define AXI4_REG_WR32(ADDR,DATA,BYTE_EN)      tb_top.bus_access_csr_wr(`OSPI_CTLR_CSR_ADDR(ADDR),DATA,BYTE_EN)

`define AXI4_FIXED_WR32(ADDR,WDAT_ARRAY,STB_ARRAY,DCNT,ID,WAIT_RSP,RSP)  tb_top.bus_access_data_wr(`AXI4_FIXED,`OSPI_CTLR_CSR_ADDR(ADDR),WDAT_ARRAY,STB_ARRAY,DCNT,WAIT_RSP,RSP)
`define AXI4_FIXED_RD32(ADDR,DCNT,RDAT_ARRAY,RSP)                        tb_top.bus_access_data_rd(`AXI4_FIXED,`OSPI_CTLR_CSR_ADDR(ADDR),DCNT,0,RDAT_ARRAY,RSP)

`define AXI4_BURST_WR32(ADDR,WDAT_ARRAY,STB_ARRAY,BCNT,ID,WAIT_RSP,RSP)  tb_top.bus_access_data_wr(`AXI4_INCR,ADDR,WDAT_ARRAY,STB_ARRAY,BCNT,ID,WAIT_RSP,RSP)
`define AXI4_BURST_RD32(ADDR,BCNT,ID,RDAT_ARRAY,RSP)                     tb_top.bus_access_data_rd(`AXI4_INCR,ADDR,BCNT,ID,RDAT_ARRAY,RSP)

`define OSPI_TXFIFO_WR32(DATA)                tb_top.bus_access_fifo_wr(`OSPI_CTLR_CSR_ADDR(`OSPI_TXFIFO_ADDR),DATA,4'hF)
`define OSPI_RXFIFO_RD32(DATA)                tb_top.bus_access_fifo_rd(`OSPI_CTLR_CSR_ADDR(`OSPI_RXFIFO_ADDR),DATA)
`define OSPI_START_XFER                       `AXI4_REG_WR32(`OSPI_CTLR_CSR_ADDR(`OSPI_START_TX_ADDR),32'h0000_0001,4'h1)

localparam                        AXI_ID_FIXED  = (USER_IF_DUAL == 0 && USER_IF_TYPE_CTRL == 1 && AXI4_LITE_EN_ID == 0)? 1 : 0;
localparam                        AXIL_ID_FIXED = (USER_IF_TYPE_CTRL == 1)? ((AXI4_LITE_EN_ID)? 0 : 1): 0;
`ifdef ENABLE_BUS_DEBUG
localparam                        AXI_BFM_MSGS_ON = 1;
localparam                        APB_BFM_MSGS_ON = 1;
`else
localparam                        AXI_BFM_MSGS_ON = 0;
localparam                        APB_BFM_MSGS_ON = 0;
`endif

localparam                        CLKI_PERIOD = (1000.0/CLKI_FREQ);
localparam                        MIN_TGT_RST = 1+(50/CLKI_PERIOD); // minimum number of clock cycles
localparam                        X8_IO_EN    = (MAX_NUMLANE == 8)? 1 : 0;
localparam                        X4_IO_EN    = (MAX_NUMLANE == 4)? 1 : 0;
localparam                        X2_IO_EN    = (MAX_NUMLANE == 2)? 1 : 0;
localparam                        IO_WIDTH    = (MAX_NUMLANE == 8)? 8 :
                                                (MAX_NUMLANE == 4)? 4 : 2;

                                 // DW 0
localparam                        PKTDEC_SUP_FCC =  0        //  1b -       sup_flash_cmd
                                 ,PKTDEC_CMDTYPE =  1        //  1b - sup=0 cmd_type
                                 ,PKTDEC_WITHDAT =  1        //  1b - sup=1 with_payload
                                 ,PKTDEC_LANEWID =  2        //  2b - sup=0 lane_width[1:0]
                                 ,PKTDEC_USR_CMD =  2        //  5b - sup=1 user_cmd_code[4:0]
                                 ,PKTDEC_DATRATE =  4        //  1b - sup=0 data_rate
                                 ,PKTDEC_FRM_SOP =  5        //  1b - sup=0 frm_start
                                 ,PKTDEC_FRM_EOP =  6        //  1b - sup=0 frm_end
                                 ,PKTDEC_DUMMYDT =  7        //  1b - sup=0 dummy_data
                                 ,PKTDEC_EN2BFCC =  7        //  1b - sup=1 en_2byte_fcc
                                 ,PKTDEC_G_TGTCS =  8        //  5b - sup=0 tgt_cs[4:0]
                                 ,PKTDEC_NUM8SCK =  8        //  8b - sup=1 num_wait_state[7:0]
                                 ,PKTDEC_NUM1SCK = 13        //  3b - sup=0 num_wait_sck[2:0]
                                 ,PKTDEC_XFERLEN = 16        // 16b -       xfer_len[15:0]
                                 // DW 1
                                 ,PKTDEC_CAD_WID =  0        //  2b - sup=1 lane_width[3:0]
                                 ,PKTDEC_XFRRATE =  4        //  2b - sup=1 xfer_rate[2:0]
                                 ,PKTDEC_WAIT_DS =  7        //  2b - sup=1 wait_data_strobe
                                 ,PKTDEC_S_TGTCS =  8        //  5b - sup=1 tgt_cs[4:0]
                                 ,PKTDEC_FADRWID = 13        //  3b - sup=1 flash_addr_width[2:0]
                                 ,PKTDEC_CMDCODE = 16        // 16b - sup=1 flash_command_code[15:0]
                                 // DW 2
                                 ,PKTDEC_FADDR_0 = 0         // 32b - sup=1 flash_addr[31:0]/flash_addr[63:32]
                                 // DW 3
                                 ,PKTDEC_FADDR_1 = 0         // 32b - sup=1 flash_addr[31:0]
                                 ;

localparam                        GEN_SPI_CMD    = 1'b0
                                 ,SUP_FLASH_CMD  = 1'b1
                                 ,WRITE_CMD      = 1'b1
                                 ,READ_CMD       = 1'b0
                                 ,SPI_X1         = 2'd0
                                 ,SPI_X2         = 2'd1
                                 ,SPI_X4         = 2'd2
                                 ,SPI_X8         = 2'd3
                                 ,DTRATE_STR     = 1'b0
                                 ,DTRATE_DTR     = 1'b1
                                 ;

localparam                        CMDPATTERN_0 = 2'd0 // [OPCODE], [ADDRESS] , [RD DATA]
                                 ,CMDPATTERN_1 = 2'd1 // [OPCODE], [ADDRESS], [WR DATA]
                                 ,CMDPATTERN_2 = 2'd2 // [WR ENABLE], [OPCODE], [ADDRESS], [WR DATA]
                                 ,CMDPATTERN_3 = 2'd3;// [WR ENABLE], [OPCODE], [ADDRESS], [WR DATA], [CHECK STATUS]


localparam                        INT_FLASH_SIZE = 32'h003F_FFFF; // 4 MB
`ifdef USE_1GB_MEMSIZE
localparam                        FLASH_MEM_SIZE = 32'h03FF_FFFF; // 64 MB
`else
localparam                        FLASH_MEM_SIZE = 32'h007F_FFFF; // 8 MB
`endif
//--------------------------------------------------------------------------
//--- Combinational Wire/Reg ---
//--------------------------------------------------------------------------
reg                                 clk_i;
reg                                 rst_n_i;
/*AUTOREGINPUT*/

tri1                                spi_ds_io;
tri1        [IO_WIDTH-1:0]          spi_dt_io;

wire                                spi_sck_o;
wire        [MAX_NUM_TGT-1:0]       spi_cs_n_o;
wire                                spi_tgt_rst_n_o;

wire                                spi_ds_i;
wire                                spi_ds_o;
wire                                spi_ds_oe_o;

wire        [MAX_NUMLANE-1:0]       spi_dt_i;
wire        [MAX_NUMLANE-1:0]       spi_dt_o;
wire        [MAX_NUMLANE-1:0]       spi_dt_oe_o;

wire                                int_o;
wire                                ext_lmmi_clk_i;
wire                                int_osc_clk_o;

wire                                s_axi4_awvalid_i;
wire                                s_axi4_awready_o;
wire        [AXI4_TID_WIDTH-1:0]    s_axi4_awid_i;
wire        [31:0]                  s_axi4_awaddr_i;
wire        [1:0]                   s_axi4_awburst_i;
wire        [7:0]                   s_axi4_awlen_i;
wire        [2:0]                   s_axi4_awsize_i;

wire                                s_axi4_wvalid_i;
wire                                s_axi4_wready_o;
wire        [31:0]                  s_axi4_wdata_i;
wire        [3:0]                   s_axi4_wstrb_i;
wire                                s_axi4_wlast_i;

wire                                s_axi4_bvalid_o;
wire                                s_axi4_bready_i;
wire        [AXI4_TID_WIDTH-1:0]    s_axi4_bid_o;
wire        [1:0]                   s_axi4_bresp_o;
wire        [AXI4_TID_WIDTH-1:0]    s_axi4_bid_w;

wire                                s_axi4_arvalid_i;
wire                                s_axi4_arready_o;
wire        [AXI4_TID_WIDTH-1:0]    s_axi4_arid_i;
wire        [31:0]                  s_axi4_araddr_i;
wire        [1:0]                   s_axi4_arburst_i;
wire        [7:0]                   s_axi4_arlen_i;
wire        [2:0]                   s_axi4_arsize_i;

wire                                s_axi4_rvalid_o;
wire                                s_axi4_rready_i;
wire        [AXI4_TID_WIDTH-1:0]    s_axi4_rid_o;
wire        [31:0]                  s_axi4_rdata_o;
wire                                s_axi4_rlast_o;
wire        [1:0]                   s_axi4_rresp_o;
wire        [AXI4_TID_WIDTH-1:0]    s_axi4_rid_w;
wire                                s_axi4_rlast_w;

wire                                s_axi4_c_awvalid_i;
wire                                s_axi4_c_awready_o;
wire        [AXI4_TID_WIDTH-1:0]    s_axi4_c_awid_i;
wire        [31:0]                  s_axi4_c_awaddr_i;
wire        [1:0]                   s_axi4_c_awburst_i;
wire        [7:0]                   s_axi4_c_awlen_i;
wire        [2:0]                   s_axi4_c_awsize_i;

wire                                s_axi4_c_wvalid_i;
wire                                s_axi4_c_wready_o;
wire        [31:0]                  s_axi4_c_wdata_i;
wire        [3:0]                   s_axi4_c_wstrb_i;
wire                                s_axi4_c_wlast_i;

wire                                s_axi4_c_bvalid_o;
wire                                s_axi4_c_bready_i;
wire        [AXI4_TID_WIDTH-1:0]    s_axi4_c_bid_o;
wire        [1:0]                   s_axi4_c_bresp_o;
wire        [AXI4_TID_WIDTH-1:0]    s_axi4_c_bid_w;

wire                                s_axi4_c_arvalid_i;
wire                                s_axi4_c_arready_o;
wire        [AXI4_TID_WIDTH-1:0]    s_axi4_c_arid_i;
wire        [31:0]                  s_axi4_c_araddr_i;
wire        [1:0]                   s_axi4_c_arburst_i;
wire        [7:0]                   s_axi4_c_arlen_i;
wire        [2:0]                   s_axi4_c_arsize_i;

wire                                s_axi4_c_rvalid_o;
wire                                s_axi4_c_rready_i;
wire        [AXI4_TID_WIDTH-1:0]    s_axi4_c_rid_o;
wire        [31:0]                  s_axi4_c_rdata_o;
wire                                s_axi4_c_rlast_o;
wire        [1:0]                   s_axi4_c_rresp_o;
wire        [AXI4_TID_WIDTH-1:0]    s_axi4_c_rid_w;
wire                                s_axi4_c_rlast_w;

wire                                s_apb_psel_i;
wire                                s_apb_penable_i;
wire                                s_apb_pwrite_i;
wire        [31:0]                  s_apb_paddr_i;
wire        [31:0]                  s_apb_pwdata_i;

wire                                s_apb_pready_o;
wire                                s_apb_pslverr_o;
wire        [31:0]                  s_apb_prdata_o;
/*AUTOWIRE*/

reg                                 octal_flash_sck;
reg                                 octal_flash_cs_n;
reg                                 octal_flash_rst_n;
reg                                 en_octal_flash;
reg                                 quad_flash_sck;
reg                                 quad_flash_cs_n;
reg                                 quad_flash_rst_n;
reg                                 en_quad_flash;
reg                                 en_int_flash;

reg         [AXI4_TID_WIDTH-1:0]    axi4_id;
reg         [32*256-1:0]            rdat_array;
reg         [13:0]                  rdlen;
reg         [1:0]                   rdrsp;
reg         [31:0]                  raddr;

reg         [31:0]                  waddr;
reg         [32*256-1:0]            wdat_array;
reg         [ 4*256-1:0]            wstb_array;
reg         [15:0]                  wrlen;
reg         [1:0]                   wresp;

integer                             idx;
//--------------------------------------------------------------------------
//--- Registers ---
//--------------------------------------------------------------------------
reg         [31:0]                  bus_addr;
reg         [31:0]                  bus_wdat;
reg         [31:0]                  bus_rdat;


genvar i;
generate
  if(USE_IO_PRIMITIVE) begin : gen_io
    assign spi_ds_i    = spi_ds_io;
    assign spi_ds_o    = 1'b0;
    assign spi_ds_oe_o = 1'b0;

    assign spi_dt_i    = spi_dt_io;
    assign spi_dt_o    = {MAX_NUMLANE{1'b0}};
    assign spi_dt_oe_o = {MAX_NUMLANE{1'b0}};
  end // gen_io
  else begin : gen_no_io
    assign spi_ds_i  = spi_ds_io;
    assign spi_ds_io = (spi_ds_oe_o)? spi_ds_o : 1'bz;

    if(MAX_NUMLANE == 1) begin : gen_x1_only
      assign spi_dt_i     = spi_dt_io[1];
      assign spi_dt_io[0] = spi_dt_o[0];
    end // gen_x1_only
    else begin : gen_not_x1
      assign spi_dt_i     = spi_dt_io;
      for(i=0; i<MAX_NUMLANE; i=i+1) begin : gen_dt
        assign spi_dt_io[i+0] = (spi_dt_oe_o[i])? spi_dt_o[i+0] : 1'bz;
      end // gen_dt
    end // gen_not_x1
  end // gen_no_io
  if(EN_INT_OSC || !USE_CONFIG_LMMI) begin : gen_int_osc
    assign ext_lmmi_clk_i = 1'b0;
  end // gen_int_osc
  else begin : gen_ext_osc
    reg                                 sck_gen;
    `CLOCK_GENERATOR(sck_gen,(CLKI_PERIOD*SPI_SCKDIV*2))
    assign ext_lmmi_clk_i = sck_gen;
  end // gen_ext_osc
endgenerate


// ----------------------------------------
// System Clock and Reset
`CLOCK_GENERATOR(clk_i,CLKI_PERIOD)
always @* begin
  rst_n_i = tb_rst_n;
end //--always @*--
// ----------------------------------------

// Simulation timeout
initial begin
  wait(test_en);
  case(SPI_SCKDIV)
    0       : begin
      `TIMED_STOP(300000,clk_i)
    end
    default : begin
      `TIMED_STOP(((SPI_SCKDIV*100000)+300000),clk_i)
    end
  endcase
end

`include "tb_util_task.v"

//--------------------------------------------
//-- Flash Model reset and CSn --
//--------------------------------------------
always @* begin
  octal_flash_sck   = (en_octal_flash)? spi_sck_o : 1'b0;
  octal_flash_rst_n = (en_octal_flash)? tb_rst_n & spi_tgt_rst_n_o : 1'b0;
  octal_flash_cs_n  = (en_octal_flash)? spi_cs_n_o[0] : 1'b1;

  quad_flash_sck    = (en_quad_flash )? spi_sck_o : 1'b0;
  quad_flash_rst_n  = (en_quad_flash )? tb_rst_n & spi_tgt_rst_n_o : 1'b0;
  quad_flash_cs_n   = (en_quad_flash )? spi_cs_n_o[0] : 1'b1;
end //--always @*--

// ------------------------------------------------------------------------------------------------------------
// Main Test Sequence
// ------------------------------------------------------------------------------------------------------------
initial begin
  if(USE_CONFIG_LMMI) begin
    en_octal_flash = 1'b0;
    en_quad_flash  = 1'b0;
    en_int_flash   = 1'b1;
  end
  else begin
    en_octal_flash = (MAX_NUMLANE == 8)? 1'b1 : 1'b0;
    en_quad_flash  = (MAX_NUMLANE == 8)? 1'b0 : 1'b1;
    en_int_flash   = 1'b0;
  end

  bus_addr = 32'd0;
  bus_wdat = 32'd0;
  bus_rdat = 32'd0;
  axi4_id  = {AXI4_TID_WIDTH{1'b0}};

  wait(test_en);
  wait(rst_n_i == 1'b1);

  if(en_octal_flash) begin
    if(EN_FIFO) begin
      if(SPI_LSBF || (SPI_CPOL != SPI_CPHA)) begin
        spi_testmode_loopback(SPI_X8,DTRATE_DTR,250);
      end
      else begin
        test_basic_octal_0;

        test_random_octal_flash_access(5);

        if(USER_IF_TYPE_DATA == 0) begin
          test_random_direct_octal_flash_access(5);

          test_random_xip_octal_flash_access(5);
        end
      end
    end
    else begin
      spi_testmode_loopback_nofifo(SPI_X8,DTRATE_DTR,250);
    end
  end

  if(en_quad_flash) begin
    if(EN_FIFO) begin
      if(SPI_LSBF || (SPI_CPOL != SPI_CPHA)) begin
        case(MAX_NUMLANE)
          4       : spi_testmode_loopback(SPI_X4,DTRATE_STR,250);
          2       : spi_testmode_loopback(SPI_X2,DTRATE_STR,250);
          default : spi_testmode_loopback(SPI_X1,DTRATE_STR,250);
        endcase
      end
      else begin
        test_basic_quad_0;

        test_random_quad_flash_access(5);

        if(USER_IF_TYPE_DATA == 0) begin
          test_random_direct_quad_flash_access(5);

          test_random_xip_quad_flash_access(5);
        end
      end
    end
    else begin
      case(MAX_NUMLANE)
        4       : spi_testmode_loopback_nofifo(SPI_X4,DTRATE_STR,250);
        2       : spi_testmode_loopback_nofifo(SPI_X2,DTRATE_STR,250);
        default : spi_testmode_loopback_nofifo(SPI_X1,DTRATE_STR,250);
      endcase
    end
  end

  if(en_int_flash) begin
    test_basic_internal_flash;

    test_random_int_flash_access(20);
  end

  `ENDSIM(500,clk_i)
end

// ------------------------------------------------------------------------------------------------------------
task bus_access_csr_wr;
  input       [31:0]                  addr;
  input       [31:0]                  wdata;
  input       [3:0]                   wstrb;
  reg         [1:0]                   intf_type;
  begin
    // 0 - AXI4, 1 - AXI_C, 2 - APB
    intf_type = (USER_IF_DUAL         )? ((USER_IF_TYPE_CTRL > 1)? USER_IF_TYPE_CTRL : 1) :
                (USER_IF_TYPE_CTRL > 1)? USER_IF_TYPE_CTRL : 0;
    case(intf_type)
      1       : `AXI4_C_SINGLE_WR32(addr,wdata,wstrb);
      2       : `APB_WR32(`OSPI_CTLR_CSR_ADDR(addr),wdata);
      default : `AXI4_D_SINGLE_WR32(addr,wdata,wstrb);
    endcase
  end
endtask // bus_access_csr_wr

task bus_access_csr_rd;
  input       [31:0]                  addr;
  output      [31:0]                  rdata;
  reg         [1:0]                   intf_type;
  begin
    // 0 - AXI4, 1 - AXI_C, 2 - APB
    intf_type = (USER_IF_DUAL         )? ((USER_IF_TYPE_CTRL > 1)? USER_IF_TYPE_CTRL : 1) :
                (USER_IF_TYPE_CTRL > 1)? USER_IF_TYPE_CTRL : 0;
    case(intf_type)
      1       : `AXI4_C_SINGLE_RD32(addr,rdata);
      2       : `APB_RD32(`OSPI_CTLR_CSR_ADDR(addr),rdata);
      default : `AXI4_D_SINGLE_RD32(addr,rdata);
    endcase
  end
endtask // bus_access_csr_rd

task bus_access_fifo_wr;
  input       [31:0]                  addr;
  input       [31:0]                  wdata;
  input       [3:0]                   wstrb;
  reg         [1:0]                   intf_type;
  begin
    // 0 - AXI4, 1 - AXI_C, 2 - APB
    intf_type = (USER_IF_DUAL         )? ((USER_IF_FIFO_MAP)? ((USER_IF_TYPE_DATA > 1)? USER_IF_TYPE_DATA : 0) :
                                                              ((USER_IF_TYPE_CTRL > 1)? USER_IF_TYPE_CTRL : 1)) :
                (USER_IF_TYPE_CTRL > 1)? USER_IF_TYPE_CTRL : 0;
    case(intf_type)
      1       : `AXI4_C_SINGLE_WR32(addr,wdata,wstrb);
      2       : `APB_WR32(`OSPI_CTLR_CSR_ADDR(addr),wdata);
      default : `AXI4_D_SINGLE_WR32(addr,wdata,wstrb);
    endcase
  end
endtask // bus_access_fifo_wr

task bus_access_fifo_rd;
  input       [31:0]                  addr;
  output      [31:0]                  rdata;
  reg         [1:0]                   intf_type;
  begin
    // 0 - AXI4, 1 - AXI_C, 2 - APB
    intf_type = (USER_IF_DUAL         )? ((USER_IF_FIFO_MAP)? ((USER_IF_TYPE_DATA > 1)? USER_IF_TYPE_DATA : 0) :
                                                              ((USER_IF_TYPE_CTRL > 1)? USER_IF_TYPE_CTRL : 1)) :
                (USER_IF_TYPE_CTRL > 1)? USER_IF_TYPE_CTRL : 0;
    case(intf_type)
      1       : `AXI4_C_SINGLE_RD32(addr,rdata);
      2       : `APB_RD32(`OSPI_CTLR_CSR_ADDR(addr),rdata);
      default : `AXI4_D_SINGLE_RD32(addr,rdata);
    endcase
  end
endtask // bus_access_fifo_rd

task bus_access_data_wr;
  input                               incr1_fix0;
  input       [31:0]                  addr;
  input       [32*256-1:0]            wdata;
  input       [ 4*256-1:0]            wstrb;
  input       [15:0]                  reqlen;
  input       [AXI4_TID_WIDTH-1:0]    req_id;
  input                               wait_rsp;
  output      [1:0]                   resp;
  reg         [1:0]                   intf_type;
  begin
    // 0 - AXI4, 1 - AXIL, 2 - APB
    intf_type = (USER_IF_DUAL)? 0 : USER_IF_TYPE_DATA;
    case(intf_type)
      1       : begin
        `AXI4_D_SINGLE_WR32(addr,wdata,wstrb);
      end
      2       : begin
        `APB_WR32_MULT(addr,wdata,reqlen); // reqlen is bytecnt
      end
      default : begin
        if(incr1_fix0) begin
          `AXI4_D_BURST_WR32(addr,wdata,wstrb,reqlen,req_id,wait_rsp,resp); // reqlen is bytecnt
        end
        else begin
          `AXI4_D_FIXED_WR32(addr,wdata,wstrb,reqlen,req_id,wait_rsp,resp); // reqlen is dwordcnt
        end
      end
    endcase
  end
endtask // bus_access_data_wr

task bus_access_data_rd;
  input                               incr1_fix0;
  input       [31:0]                  addr;
  input       [15:0]                  reqlen;
  input       [AXI4_TID_WIDTH-1:0]    req_id;
  output      [32*256-1:0]            rdata;
  output      [1:0]                   resp;
  reg         [1:0]                   intf_type;
  begin
    // 0 - AXI4, 1 - AXIL, 2 - APB
    intf_type = (USER_IF_DUAL)? 0 : USER_IF_TYPE_DATA;
    case(intf_type)
      1       : begin
        `AXI4_D_SINGLE_RD32(addr,rdata);
      end
      2       : begin
        `APB_RD32_MULT(addr,rdata,reqlen); // reqlen is bytecnt
      end
      default : begin
        if(incr1_fix0) begin
          `AXI4_D_BURST_RD32(addr,reqlen,req_id,rdata,resp); // reqlen is bytecnt
        end
        else begin
          `AXI4_D_FIXED_RD32(addr,reqlen,rdata,resp); // reqlen is dwordcnt
        end
      end
    endcase
  end
endtask // bus_access_data_rd

// ------------------------------------------------------------------------------------------------------------
task test_basic_octal_0;
  begin
    bus_addr = 32'd0;
    bus_rdat = 32'd0;

    `AXI4_REG_RD32(bus_addr,bus_rdat); // test read IP device ID
    `N_MSG(("Register Read : bus_addr = 32'h%4h_%4h, bus_rdat= %0s ",bus_addr[31:16],bus_addr[15:0],bus_rdat))
    if(bus_rdat !== "LSCC") begin
      `E_MSG(("Failed to access the Octal SPI Controller"))
      `ENDSIM(10,clk_i)
    end

    spi_target_soft_reset(MIN_TGT_RST);

    `TIME_DELAY(20,clk_i)

    // Read ID
    gencmd_flash_rdid({SPI_X1,SPI_X1,SPI_X1},DTRATE_STR);

    if(en_octal_flash & EN_DDR_MODE) begin
      // Change IO Mode to Octal DDR
      gencmd_wr_vcr_set_octal_mode(1);

      // Read ID
      gencmd_flash_rdid({SPI_X8,SPI_X8,SPI_X8},DTRATE_DTR);
    end
  end
endtask // test_basic_octal_0

task test_basic_quad_0;
  begin
    bus_addr = 32'd0;
    bus_rdat = 32'd0;

    `AXI4_REG_RD32(bus_addr,bus_rdat); // test read IP device ID
    `N_MSG(("Register Read : bus_addr = 32'h%4h_%4h, bus_rdat= %0s ",bus_addr[31:16],bus_addr[15:0],bus_rdat))
    if(bus_rdat !== "LSCC") begin
      `E_MSG(("Failed to access the Octal SPI Controller"))
      `ENDSIM(10,clk_i)
    end

    spi_target_soft_reset(MIN_TGT_RST);

    `TIME_DELAY(20,clk_i)

    // Read ID
    gencmd_qsf_rdid;

    // Read Electronic Manufacturer ID and Device ID
    gencmd_qsf_remsid;

    if(MAX_NUMLANE == 4) begin
      // Read QPI ID
      gencmd_qsf_qpiid;
    end
  end
endtask // test_basic_quad_0

task test_random_octal_flash_access;
  input       [7:0]           num_trans;
  begin
    repeat(num_trans) begin
      random_octal_flash_access(GEN_SPI_CMD);

      if(EN_CAP_FLASH_CMD) begin
        random_octal_flash_access(SUP_FLASH_CMD);
      end
    end
  end
endtask // test_random_octal_flash_access

task test_random_quad_flash_access;
  input       [7:0]           num_trans;
  begin
    repeat(num_trans) begin
      random_quad_flash_access(GEN_SPI_CMD);

      if(EN_CAP_FLASH_CMD) begin
        random_quad_flash_access(SUP_FLASH_CMD);
      end
    end
  end
endtask // test_random_quad_flash_access

task test_random_direct_octal_flash_access;
  input       [7:0]           num_trans;
  begin
    if(SPI_MAP_FLASH) begin
      repeat(num_trans) begin
        random_direct_octal_flash_access;
      end
    end
  end
endtask // test_random_direct_octal_flash_access

task test_random_direct_quad_flash_access;
  input       [7:0]           num_trans;
  begin
    if(SPI_MAP_FLASH) begin
      repeat(num_trans) begin
        random_direct_quad_flash_access;
      end
    end
  end
endtask // test_random_direct_quad_flash_access

task test_random_xip_octal_flash_access;
  input       [7:0]           num_trans;
  begin
    if(SPI_MAP_FLASH & EN_CAP_XIP_MODE & (MAX_NUMLANE == 8)) begin
      repeat(num_trans) begin
        random_xip_octal_flash_access;
      end
    end
  end
endtask // test_random_xip_octal_flash_access

task test_random_xip_quad_flash_access;
  input       [7:0]           num_trans;
  begin
    if(SPI_MAP_FLASH & EN_CAP_XIP_MODE & (MAX_NUMLANE == 4)) begin
      repeat(num_trans) begin
        random_xip_quad_flash_access;
      end
    end
  end
endtask // test_random_xip_quad_flash_access

task test_random_int_flash_access;
  input       [7:0]           num_trans;
  begin
    if(MAX_NUMLANE == 4) begin
      gencmd_int_flash_set_qe_bit(1);
    end

    repeat(num_trans) begin
      random_int_flash_access;
    end
  end
endtask // test_random_direct_octal_flash_access

// ------------------------------------------------------------------------------------------------------------
task random_octal_flash_access;
  input                       cmd_fmt;  // 0 - generic format, 1 - supported flash command

  reg                         io_mode;  // 0 - extended SPI, 1 - Octal DDR
  reg         [1:0]           erase_op; // 0 - 4KB, 1 - 32KB, 2 - 128KB, 3 - chip/bulk
  reg         [31:0]          flash_addr;
  reg         [8:0]           xfer_size; // number of bytes
  reg         [1:0]           ext_prog_op;  // 0 - page program, 1 - octal input fast program
                                            // 2 - octal input extended fast program
  reg         [1:0]           ext_read_op;  // 0 - read, 1 - fast read, 2 - octal output fast read
                                            // 3 - octal i/o fast read

  reg         [8:0]           num_bytes;
  reg         [8:0]           num_dwords;
  reg         [31:0]          rdat,exp_data,obs_data;
  reg         [8*257-1:0]     data_w;
  reg         [8:0]           sum_adr_len;
  reg         [31:0]          compare_mask;
  begin
    io_mode     = (EN_DDR_MODE)? $random : 1'b0;
    erase_op    = $random;
    flash_addr  = $random;
    xfer_size   = $random;
    ext_prog_op = $random;
    ext_read_op = $random;

    if(MAX_NUMLANE < 8) begin
      io_mode     = 1'b0;
      ext_prog_op = 2'd0;
      ext_read_op = 2'd0;
    end

    // make sure to generate valid request
    flash_addr  = flash_addr & FLASH_MEM_SIZE;
    xfer_size   = (xfer_size > 256)? 256 :
                  (xfer_size < 1  )? 1 : xfer_size;
    sum_adr_len = flash_addr[7:0] + xfer_size;
    if(sum_adr_len > 256) begin
      xfer_size = 256 - flash_addr[7:0];
    end

    // initialize write data array
    for(idx=0; idx<256; idx=idx+1) begin
      wdat_array[idx*32+:32] = $random & {32{1'b1}};
    end

    if(io_mode) begin
      // Change default address mode to 4bytes
      gencmd_wr_vcr_set_addr_mode(1);
      // Change IO Mode to Octal DDR
      gencmd_wr_vcr_set_octal_mode(1);
    end
    else begin
      // Change default address mode to 3bytes
      gencmd_wr_vcr_set_addr_mode(0);
      // Change IO Mode to Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(cmd_fmt == GEN_SPI_CMD) begin
      if(io_mode) begin
        // Erase
        case(erase_op)
          2'd1    : gencmd_octspi_32kb_erase(flash_addr);
          2'd2    : gencmd_octspi_sector_erase(flash_addr);
          2'd3    : gencmd_octspi_bulk_erase;
          default : gencmd_octspi_4kb_erase(flash_addr);
        endcase
        // Program
        gencmd_octspi_page_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
        // Read
        gencmd_octspi_fast_read(xfer_size,flash_addr);
      end
      else begin
        // Erase
        case(erase_op)
          2'd1    : gencmd_extspi_32kb_erase(flash_addr);
          2'd2    : gencmd_extspi_sector_erase(flash_addr);
          2'd3    : gencmd_extspi_bulk_erase;
          default : gencmd_extspi_4kb_erase(flash_addr);
        endcase
        // Program
        case(ext_prog_op)
          2'd1    : gencmd_extspi_octin_fast_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
          2'd2    : gencmd_extspi_eoin_fast_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
          default : gencmd_extspi_page_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
        endcase
        // Read
        case(ext_read_op)
          2'd1    : gencmd_extspi_fast_read(xfer_size,flash_addr);
          2'd2    : gencmd_extspi_octout_fast_read(xfer_size,flash_addr);
          2'd3    : gencmd_extspi_octio_fast_read(xfer_size,flash_addr);
          default : gencmd_extspi_read(xfer_size,flash_addr);
        endcase
      end
    end // GEN_SPI_CMD
    else begin // SUP_FLASH_CMD
      if(io_mode) begin
        // Erase
        case(erase_op)
          2'd1    : supcmd_octspi_32kb_erase(flash_addr);
          2'd2    : supcmd_octspi_sector_erase(flash_addr);
          2'd3    : supcmd_octspi_bulk_erase;
          default : supcmd_octspi_4kb_erase(flash_addr);
        endcase
        // Program
        supcmd_octspi_page_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
        // Read
        supcmd_octspi_fast_read(xfer_size,flash_addr);
      end
      else begin
        // Erase
        case(erase_op)
          2'd1    : supcmd_extspi_32kb_erase(flash_addr);
          2'd2    : supcmd_extspi_sector_erase(flash_addr);
          2'd3    : supcmd_extspi_bulk_erase;
          default : supcmd_extspi_4kb_erase(flash_addr);
        endcase
        // Program
        case(ext_prog_op)
          2'd1    : supcmd_extspi_octin_fast_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
          2'd2    : supcmd_extspi_eoin_fast_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
          default : supcmd_extspi_page_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
        endcase
        // Read
        case(ext_read_op)
          2'd1    : supcmd_extspi_fast_read(xfer_size,flash_addr);
          2'd2    : supcmd_extspi_octout_fast_read(xfer_size,flash_addr);
          2'd3    : supcmd_extspi_octio_fast_read(xfer_size,flash_addr);
          default : supcmd_extspi_read(xfer_size,flash_addr);
        endcase
      end
    end // SUP_FLASH_CMD

    // Verify Data
    num_bytes  = (io_mode)? {xfer_size[8:1],1'b0} + {7'd0,xfer_size[0],1'b0} : xfer_size;
    num_dwords = (num_bytes[8:2] + {8'd0,|num_bytes[1:0]}) & 8'hFF;
    // odd address in DDR - start data with 0xFF and keep the even address
    data_w     = (io_mode & flash_addr[0])? {wdat_array[8*256-1:0],8'hFF}: wdat_array[8*257-1:0];
    `D_MSG((" --- Expected data stream = %0h",data_w))

    for(idx=0; idx<num_dwords; idx=idx+1) begin
      `OSPI_RXFIFO_RD32(rdat);

      if(idx == 0) begin
        // don't compare the excess bytes
        case(xfer_size)
          2'd1    : compare_mask = 32'hFFFF_FF00;
          2'd2    : compare_mask = 32'hFFFF_0000;
          2'd3    : compare_mask = 32'hFF00_0000;
          default : compare_mask = 32'h0000_0000;
        endcase
        // don't compare the first byte when address is odd during Octal DDR
        if(io_mode & flash_addr[0]) begin
          compare_mask = {compare_mask[31:8], 8'hFF};
        end
      end
      else if(idx == (num_dwords-1)) begin
        // don't compare the excess bytes
        case(xfer_size[1:0])
          2'd1    : compare_mask = 32'hFFFF_FF00;
          2'd2    : compare_mask = 32'hFFFF_0000;
          2'd3    : compare_mask = 32'hFF00_0000;
          default : compare_mask = 32'h0000_0000;
        endcase
      end
      else begin
        compare_mask = 32'h0000_0000;
      end

      exp_data = data_w[idx*32+:32] | compare_mask;
      obs_data = rdat               | compare_mask;

      if(obs_data !== exp_data) begin
        `E_MSG(("[DATA MISCOMPARE!] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
      end
      else begin
        `N_MSG(("[DATA MATCH] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
      end
    end
  end
endtask // random_octal_flash_access

task random_quad_flash_access;
  input                       cmd_fmt;      // 0 - generic format, 1 - supported flash command

  reg                         io_mode;      // 0 - SPI, 1 - quad
  reg                         addr_mode;    // 0 - 3bytes, 1 - 4bytes
  reg         [1:0]           erase_op;     // 0 - 4KB, 1 - 32KB, 2 - 64KB, 3 - chip/bulk
  reg         [31:0]          flash_addr;
  reg         [8:0]           xfer_size;    // number of bytes
  reg         [1:0]           ext_prog_op;  // 0 - page program, 1 - quad 1xio program, 2 - quad 4xio program
  reg                         qpi_read_op;  // 0 - 4READ, 1 - 4DTRD
  reg         [3:0]           ext_read_op;  // 0 - read, 1 - fast read,
                                            // 2 - 2xio read, 3 - 2xio fast read
                                            // 4 - 4xio read, 5 - 4xio fast read,
                                            // 6 - x1 DTR read, 7 - x2 DTR read, 8 - x4 DTR read

  reg         [5:0]           io_width;
  reg         [8:0]           num_bytes;
  reg         [8:0]           num_dwords;
  reg         [31:0]          rdat,exp_data,obs_data;
  reg         [8*257-1:0]     data_w;
  reg         [8:0]           sum_adr_len;
  reg         [31:0]          compare_mask;
  begin
    io_mode     = $random;
    addr_mode   = $random;
    erase_op    = $random;
    flash_addr  = $random;
    xfer_size   = $random;
    ext_prog_op = $random;
    ext_read_op = $random;
    qpi_read_op = $random;

    if(MAX_NUMLANE < 4) begin
      io_mode     = 1'b0;
      ext_prog_op = 2'd0;
      ext_read_op = 4'd0;
    end

    // make sure to generate valid request
    flash_addr  = flash_addr & FLASH_MEM_SIZE;
    xfer_size   = (xfer_size > 256)? 256 :
                  (xfer_size < 1  )? 1 : xfer_size;
    sum_adr_len = flash_addr[7:0] + xfer_size;
    if(sum_adr_len > 256) begin
      xfer_size = 256 - flash_addr[7:0];
    end

    // initialize write data array
    for(idx=0; idx<256; idx=idx+1) begin
      wdat_array[idx*32+:32] = $random & {32{1'b1}};
    end

    if(io_mode) begin
      // Change IO Mode to Quad
      gencmd_set_qpi_mode(1);
      io_width = {SPI_X4,SPI_X4,SPI_X4};
    end
    else begin
      // Change IO Mode to SPI
      gencmd_set_qpi_mode(0);
      io_width = {SPI_X1,SPI_X1,SPI_X1};
      if((ext_prog_op > 1) || (ext_read_op > 1)) begin
        gencmd_set_qe_bit(1,io_width);
      end
    end

    // set Address Mode
    gencmd_qsf_set_adrmode(addr_mode,io_width);

    if(cmd_fmt == GEN_SPI_CMD) begin
      if(io_mode) begin
        // Erase
        case(erase_op)
          2'd1    : gencmd_qspi_32kb_erase(flash_addr);
          2'd2    : gencmd_qspi_64kb_erase(flash_addr);
          2'd3    : gencmd_qspi_chip_erase;
          default : gencmd_qspi_4kb_erase(flash_addr);
        endcase
        // Program
        gencmd_qspi_page_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
        // Read
        //if(qpi_read_op) begin
        //  gencmd_qspi_4xdtr_read(xfer_size,flash_addr);
        //end
        //else begin
         gencmd_qspi_4xio_read(xfer_size,flash_addr);
        //end
      end
      else begin
        // Erase
        case(erase_op)
          2'd1    : gencmd_qspi_x1_32kb_erase(flash_addr);
          2'd2    : gencmd_qspi_x1_64kb_erase(flash_addr);
          2'd3    : gencmd_qspi_x1_chip_erase;
          default : gencmd_qspi_x1_4kb_erase(flash_addr);
        endcase
        // Program
        case(ext_prog_op)
          2'd2    : gencmd_qspi_ext_x4io_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
          default : gencmd_qspi_ext_x1io_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
        endcase
        // Read
        case(ext_read_op)
          4'd1    : gencmd_qspi_x1_fast_read(xfer_size,flash_addr);
          4'd2    : gencmd_qspi_x1_2xio_read(xfer_size,flash_addr);
          4'd3    : gencmd_qspi_x1_2xio_fast_read(xfer_size,flash_addr);
          4'd4    : gencmd_qspi_x1_4xio_read(xfer_size,flash_addr);
          4'd5    : gencmd_qspi_x1_4xio_fast_read(xfer_size,flash_addr);
          //4'd6    : gencmd_qspi_x1_1xdtr_read(xfer_size,flash_addr);
          //4'd7    : gencmd_qspi_x1_2xdtr_read(xfer_size,flash_addr);
          //4'd8    : gencmd_qspi_x1_4xdtr_read(xfer_size,flash_addr);
          default : gencmd_qspi_x1_read(xfer_size,flash_addr);
        endcase
      end
    end // GEN_SPI_CMD
    else begin // SUP_FLASH_CMD
      if(io_mode) begin
        // Erase
        case(erase_op)
          2'd1    : supcmd_qspi_32kb_erase(flash_addr);
          2'd2    : supcmd_qspi_64kb_erase(flash_addr);
          2'd3    : supcmd_qspi_chip_erase;
          default : supcmd_qspi_4kb_erase(flash_addr);
        endcase
        // Program
        supcmd_qspi_page_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
        // Read
        //if(qpi_read_op) begin
        //  supcmd_qspi_4xdtr_read(xfer_size,flash_addr);
        //end
        //else begin
         supcmd_qspi_4xio_read(xfer_size,flash_addr);
        //end
      end
      else begin
        // Erase
        case(erase_op)
          2'd1    : supcmd_qspi_x1_32kb_erase(flash_addr);
          2'd2    : supcmd_qspi_x1_64kb_erase(flash_addr);
          2'd3    : supcmd_qspi_x1_chip_erase;
          default : supcmd_qspi_x1_4kb_erase(flash_addr);
        endcase
        // Program
        case(ext_prog_op)
          2'd2    : supcmd_qspi_ext_x4io_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
          default : supcmd_qspi_ext_x1io_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
        endcase
        // Read
        case(ext_read_op)
          4'd1    : supcmd_qspi_x1_fast_read(xfer_size,flash_addr);
          4'd2    : supcmd_qspi_x1_2xio_read(xfer_size,flash_addr);
          4'd3    : supcmd_qspi_x1_2xio_fast_read(xfer_size,flash_addr);
          4'd4    : supcmd_qspi_x1_4xio_read(xfer_size,flash_addr);
          4'd5    : supcmd_qspi_x1_4xio_fast_read(xfer_size,flash_addr);
          //4'd6    : supcmd_qspi_x1_1xdtr_read(xfer_size,flash_addr);
          //4'd7    : supcmd_qspi_x1_2xdtr_read(xfer_size,flash_addr);
          //4'd8    : supcmd_qspi_x1_4xdtr_read(xfer_size,flash_addr);
          default : supcmd_qspi_x1_read(xfer_size,flash_addr);
        endcase
      end
    end // SUP_FLASH_CMD

    // Verify Data
    num_bytes  = xfer_size;
    num_dwords = (num_bytes[8:2] + {8'd0,|num_bytes[1:0]}) & 8'hFF;
    data_w     = wdat_array[8*257-1:0];
    `D_MSG((" --- Expected data stream = %0h",data_w))

    for(idx=0; idx<num_dwords; idx=idx+1) begin
      `OSPI_RXFIFO_RD32(rdat);

      if(idx == (num_dwords-1)) begin
        // don't compare the excess bytes
        case(xfer_size[1:0])
          2'd1    : compare_mask = 32'hFFFF_FF00;
          2'd2    : compare_mask = 32'hFFFF_0000;
          2'd3    : compare_mask = 32'hFF00_0000;
          default : compare_mask = 32'h0000_0000;
        endcase
      end
      else begin
        compare_mask = 32'h0000_0000;
      end

      exp_data = data_w[idx*32+:32] | compare_mask;
      obs_data = rdat               | compare_mask;

      if(obs_data !== exp_data) begin
        `E_MSG(("[DATA MISCOMPARE!] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
      end
      else begin
        `N_MSG(("[DATA MATCH] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
      end
    end
  end
endtask // random_quad_flash_access

task random_direct_octal_flash_access;

  reg                         io_mode;  // 0 - extended SPI, 1 - Octal DDR
  reg         [1:0]           erase_op; // 0 - 4KB, 1 - 32KB, 2 - 128KB, 3 - chip/bulk
  reg         [31:0]          flash_addr;
  reg         [8:0]           xfer_size; // number of bytes
  reg         [1:0]           ext_prog_op;  // 0 - page program, 1 - octal input fast program
                                            // 2 - octal input extended fast program
  reg         [1:0]           ext_read_op;  // 0 - read, 1 - fast read, 2 - octal output fast read
                                            // 3 - octal i/o fast read

  reg         [8:0]           num_bytes;
  reg         [8:0]           num_dwords;
  reg         [31:0]          rdat,exp_data,obs_data;
  reg         [8*259-1:0]     data_w,data_r;
  reg         [8:0]           sum_adr_len;
  reg         [31:0]          compare_mask;

  reg         [4:0]           fcc_valid;
  reg         [1:0]           act_prog_op;
  reg         [1:0]           act_read_op;

  reg         [3:0]           cfg_lane_width_r;
  reg         [2:0]           cfg_xfer_rate_r;
  reg                         cfg_wait_ds_r;
  reg         [4:0]           cfg_rdsr_dummy;
  reg         [4:0]           cfg_rdscur_dummy;
  reg         [4:0]           cfg_fast_read_dummy;
  reg                         cfg_addr_mode_r;
  begin
    io_mode     = (EN_DDR_MODE)? $random : 1'b0;
    erase_op    = $random;
    flash_addr  = $random;
    xfer_size   = $random;
    ext_prog_op = $random;
    ext_read_op = $random;

    while(ext_prog_op > 2) begin
      ext_prog_op = $random;
    end

    if(MAX_NUMLANE < 8) begin
      io_mode     = 1'b0;
      ext_prog_op = 2'd0;
      ext_read_op = 2'd0;
    end

    setup_direct_octal_flash_access(io_mode,1,ext_prog_op,ext_read_op,
                                    fcc_valid,act_prog_op,act_read_op);

    if(fcc_valid[3:0] == {4{1'b1}}) begin
      ext_prog_op = act_prog_op;
      ext_read_op = act_read_op;
    end
    else begin
      `W_MSG(("Cannot execute unsupported commands. Skipping Test..."))
      disable random_direct_octal_flash_access;
    end

    // make sure to generate valid request
    flash_addr  = flash_addr & FLASH_MEM_SIZE;
    xfer_size   = (xfer_size > 256)? 256 :
                  (xfer_size < 1  )? 1 : xfer_size;
    sum_adr_len = flash_addr[7:0] + xfer_size;
    if(sum_adr_len > 256) begin
      xfer_size = 256 - flash_addr[7:0];
    end

    num_bytes  = (io_mode)? {xfer_size[8:1],1'b0} + {7'd0,xfer_size[0],1'b0} : xfer_size;
    num_dwords = (num_bytes[8:2] + {8'd0,|num_bytes[1:0]}) & 8'hFF;

    // initialize write data array
    for(idx=0; idx<256; idx=idx+1) begin
      wdat_array[idx*32+:32] = $random & {32{1'b1}};
      wstb_array[idx*4 +: 4] = {4{1'b1}};
    end
    rdat_array = {(32*256){1'b0}};

    waddr = `OSPI_TGT_MEM_ADDR(flash_addr);
    raddr = `OSPI_TGT_MEM_ADDR(flash_addr);

    // Change default address mode to 4bytes
    gencmd_wr_vcr_set_addr_mode(1);
    if(io_mode) begin
      // Change IO Mode to Octal DDR
      gencmd_wr_vcr_set_octal_mode(1);
    end
    else begin
      // Change IO Mode to Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(EN_CAP_SET_FCC) set_octal_flash_command_config(1,io_mode,1,ext_prog_op,ext_read_op);

    if(io_mode) begin
      // Erase
      flash_erase(flash_addr,GEN_SPI_CMD,{SPI_X8,SPI_X8,SPI_X8},
                  DTRATE_DTR,erase_op,1'b1,1'b1,1'b1);

      // Direct Bus Write
      `N_MSG(("Direct Bus Write Started (io_mode=%0d)...",io_mode))
      `N_MSG(("--- Address = 32'h%4h_%4h",waddr[31:16],waddr[15:0]))
      `N_MSG(("--- N_Bytes = %0d",xfer_size))
      axi4_id = $random;
      `AXI4_BURST_WR32(waddr,wdat_array,wstb_array,xfer_size,axi4_id,0,wresp);

      wait_ip_busy_status(1'b0);
      `N_MSG(("Direct Bus Write Done."))

      // Direct Bus Read
      `N_MSG(("Direct Bus Read Started (io_mode=%0d)...",io_mode))
      `N_MSG(("--- Address = 32'h%4h_%4h",raddr[31:16],raddr[15:0]))
      `N_MSG(("--- N_Bytes = %0d",xfer_size))
      axi4_id = $random;
      `AXI4_BURST_RD32(raddr,xfer_size,axi4_id,rdat_array,rdrsp);

      wait_ip_busy_status(1'b0);
      `N_MSG(("Direct Bus Read Done."))

    end // Octal DDR
    else begin // Extended SPI
      // Erase
      flash_erase(flash_addr,GEN_SPI_CMD,{SPI_X1,SPI_X1,SPI_X1},
                  DTRATE_STR,erase_op,1'b1,1'b1,1'b1);

      // Direct Bus Write
      `N_MSG(("Direct Bus Write Started (io_mode=%0d)...",io_mode))
      `N_MSG(("--- Address = 32'h%4h_%4h",waddr[31:16],waddr[15:0]))
      `N_MSG(("--- N_Bytes = %0d",xfer_size))
      axi4_id = $random;
      `AXI4_BURST_WR32(waddr,wdat_array,wstb_array,xfer_size,axi4_id,0,wresp);

      wait_ip_busy_status(1'b0);
      `N_MSG(("Direct Bus Write Done."))

      if(EN_CAP_SET_FCC) set_octal_flash_command_config(0,0,1,ext_prog_op,ext_read_op);
      // Direct Bus Read
      `N_MSG(("Direct Bus Read Started (io_mode=%0d)...",io_mode))
      `N_MSG(("--- Address = 32'h%4h_%4h",raddr[31:16],raddr[15:0]))
      `N_MSG(("--- N_Bytes = %0d",xfer_size))
      axi4_id = $random;
      `AXI4_BURST_RD32(raddr,xfer_size,axi4_id,rdat_array,rdrsp);

      wait_ip_busy_status(1'b0);
      `N_MSG(("Direct Bus Read Done."))

    end // Extended SPI

    // Verify Data
    data_w = (flash_addr[1:0] == 2'd1)? {wdat_array[8*256-1:0],       8'hFF} :
             (flash_addr[1:0] == 2'd2)? {wdat_array[8*256-1:0],    16'hFFFF} :
             (flash_addr[1:0] == 2'd3)? {wdat_array[8*256-1:0], 24'hFF_FFFF} :
                                         wdat_array[8*256-1:0];
    data_r = (flash_addr[1:0] == 2'd1)? {rdat_array[8*256-1:0],       8'hFF} :
             (flash_addr[1:0] == 2'd2)? {rdat_array[8*256-1:0],    16'hFFFF} :
             (flash_addr[1:0] == 2'd3)? {rdat_array[8*256-1:0], 24'hFF_FFFF} :
                                         rdat_array[8*256-1:0];
    `D_MSG((" --- Expected data stream = %0h",data_w))

    for(idx=0; idx<num_dwords; idx=idx+1) begin
      rdat = data_r[idx*32+:32];

      if(idx == 0) begin
        // don't compare the excess bytes
        case(xfer_size)
          2'd1    : compare_mask = 32'hFFFF_FF00;
          2'd2    : compare_mask = 32'hFFFF_0000;
          2'd3    : compare_mask = 32'hFF00_0000;
          default : compare_mask = 32'h0000_0000;
        endcase
        // don't compare the bytes before the start
        case(flash_addr[1:0])
          2'd1    : compare_mask = {compare_mask[23:0],8'hFF};
          2'd2    : compare_mask = {compare_mask[15:0],16'hFFFF};
          2'd3    : compare_mask = {compare_mask[ 7:0],24'hFF_FFFF};
          default : compare_mask = compare_mask;
        endcase
      end
      else if(idx == (num_dwords-1)) begin
        // don't compare the excess bytes
        case(xfer_size[1:0])
          2'd1    : compare_mask = 32'hFFFF_FF00;
          2'd2    : compare_mask = 32'hFFFF_0000;
          2'd3    : compare_mask = 32'hFF00_0000;
          default : compare_mask = 32'h0000_0000;
        endcase
      end
      else begin
        compare_mask = 32'h0000_0000;
      end

      exp_data = data_w[idx*32+:32] | compare_mask;
      obs_data = rdat               | compare_mask;

      if(obs_data !== exp_data) begin
        `E_MSG(("[DATA MISCOMPARE!] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
      end
      else begin
        `N_MSG(("[DATA MATCH] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
      end
    end
  end
endtask // random_direct_octal_flash_access

task random_direct_quad_flash_access;

  reg                         io_mode;      // 0 - SPI, 1 - quad
  reg         [1:0]           erase_op;     // 0 - 4KB, 1 - 32KB, 2 - 64KB, 3 - chip/bulk
  reg         [31:0]          flash_addr;
  reg         [8:0]           xfer_size;    // number of bytes
  reg         [1:0]           ext_prog_op;  // 0 - page program, 1 - quad 1xio program, 2 - quad 4xio program
  reg         [3:0]           ext_read_op;  // 0 - read, 1 - fast read,
                                            // 2 - 2xio read, 3 - 2xio fast read
                                            // 4 - 4xio read, 5 - 4xio fast read,
                                            // 6 - x1 DTR read, 7 - x2 DTR read, 8 - x4 DTR read

  reg         [5:0]           io_width;
  reg         [8:0]           num_bytes;
  reg         [8:0]           num_dwords;
  reg         [31:0]          rdat,exp_data,obs_data;
  reg         [8*259-1:0]     data_w,data_r;
  reg         [8:0]           sum_adr_len;
  reg         [31:0]          compare_mask;

  reg         [4:0]           fcc_valid;
  reg         [1:0]           act_prog_op;
  reg         [3:0]           act_read_op;

  reg         [3:0]           cfg_lane_width_r;
  reg         [2:0]           cfg_xfer_rate_r;
  reg                         cfg_wait_ds_r;
  reg         [4:0]           cfg_rdsr_dummy;
  reg         [4:0]           cfg_rdscur_dummy;
  reg         [4:0]           cfg_fast_read_dummy;
  reg                         cfg_addr_mode_r;
  begin
    io_mode     = $random;
    erase_op    = $random;
    flash_addr  = $random;
    xfer_size   = $random;
    ext_prog_op = $random;
    ext_read_op = $random;

    while(ext_prog_op > 2) begin
      ext_prog_op = $random;
    end
    while(ext_read_op > 5) begin
      ext_read_op = $random;
    end

    if(MAX_NUMLANE < 4) begin
      io_mode     = 1'b0;
      ext_prog_op = 2'd0;
      ext_read_op = 4'd0;
    end

    setup_direct_quad_flash_access(io_mode,1,ext_prog_op,ext_read_op,
                                   fcc_valid,act_prog_op,act_read_op);

    if(fcc_valid[3:0] == {4{1'b1}}) begin
      ext_prog_op = act_prog_op;
      ext_read_op = act_read_op;
    end
    else begin
      `W_MSG(("Cannot execute unsupported commands. Skipping Test..."))
      disable random_direct_quad_flash_access;
    end

    // make sure to generate valid request
    flash_addr  = flash_addr & FLASH_MEM_SIZE;
    xfer_size   = (xfer_size > 256)? 256 :
                  (xfer_size < 1  )? 1 : xfer_size;
    sum_adr_len = flash_addr[7:0] + xfer_size;
    if(sum_adr_len > 256) begin
      xfer_size = 256 - flash_addr[7:0];
    end

    num_bytes  = xfer_size;
    num_dwords = (num_bytes[8:2] + {8'd0,|num_bytes[1:0]}) & 8'hFF;

    // initialize write data array
    for(idx=0; idx<256; idx=idx+1) begin
      wdat_array[idx*32+:32] = $random & {32{1'b1}};
      wstb_array[idx*4 +: 4] = {4{1'b1}};
    end
    rdat_array = {(32*256){1'b0}};

    waddr = `OSPI_TGT_MEM_ADDR(flash_addr);
    raddr = `OSPI_TGT_MEM_ADDR(flash_addr);

    if(io_mode) begin
      // Change IO Mode to Quad
      gencmd_set_qpi_mode(1);
      io_width = {SPI_X4,SPI_X4,SPI_X4};
    end
    else begin
      // Change IO Mode to SPI
      gencmd_set_qpi_mode(0);
      io_width = {SPI_X1,SPI_X1,SPI_X1};
      if((ext_prog_op > 1) || (ext_read_op > 1)) begin
        gencmd_set_qe_bit(1,io_width);
      end
    end

    // set Address Mode
    gencmd_qsf_set_adrmode(1,io_width);

    if(EN_CAP_SET_FCC) set_quad_flash_command_config(1,io_mode,1,ext_prog_op,ext_read_op);

    if(io_mode) begin
      // Erase
      case(erase_op)
        2'd1    : gencmd_qspi_32kb_erase(flash_addr);
        2'd2    : gencmd_qspi_64kb_erase(flash_addr);
        2'd3    : gencmd_qspi_chip_erase;
        default : gencmd_qspi_4kb_erase(flash_addr);
      endcase

      // Direct Bus Write
      `N_MSG(("Direct Bus Write Started (io_mode=%0d)...",io_mode))
      `N_MSG(("--- Address = 32'h%4h_%4h",waddr[31:16],waddr[15:0]))
      `N_MSG(("--- N_Bytes = %0d",xfer_size))
      axi4_id = $random;
      `AXI4_BURST_WR32(waddr,wdat_array,wstb_array,xfer_size,axi4_id,0,wresp);

      wait_ip_busy_status(1'b0);
      `N_MSG(("Direct Bus Write Done."))

      // Direct Bus Read
      `N_MSG(("Direct Bus Read Started (io_mode=%0d)...",io_mode))
      `N_MSG(("--- Address = 32'h%4h_%4h",raddr[31:16],raddr[15:0]))
      `N_MSG(("--- N_Bytes = %0d",xfer_size))
      axi4_id = $random;
      `AXI4_BURST_RD32(raddr,xfer_size,axi4_id,rdat_array,rdrsp);

      wait_ip_busy_status(1'b0);
      `N_MSG(("Direct Bus Read Done."))

    end // io_mode=QUAD
    else begin // io_mode=extended SPI
      // Erase
      case(erase_op)
        2'd1    : gencmd_qspi_x1_32kb_erase(flash_addr);
        2'd2    : gencmd_qspi_x1_64kb_erase(flash_addr);
        2'd3    : gencmd_qspi_x1_chip_erase;
        default : gencmd_qspi_x1_4kb_erase(flash_addr);
      endcase

      // Direct Bus Write
      `N_MSG(("Direct Bus Write Started (io_mode=%0d)...",io_mode))
      `N_MSG(("--- Address = 32'h%4h_%4h",waddr[31:16],waddr[15:0]))
      `N_MSG(("--- N_Bytes = %0d",xfer_size))
      axi4_id = $random;
      `AXI4_BURST_WR32(waddr,wdat_array,wstb_array,xfer_size,axi4_id,0,wresp);

      wait_ip_busy_status(1'b0);
      `N_MSG(("Direct Bus Write Done."))

      if(EN_CAP_SET_FCC) set_quad_flash_command_config(0,0,1,ext_prog_op,ext_read_op);
      // Direct Bus Read
      `N_MSG(("Direct Bus Read Started (io_mode=%0d)...",io_mode))
      `N_MSG(("--- Address = 32'h%4h_%4h",raddr[31:16],raddr[15:0]))
      `N_MSG(("--- N_Bytes = %0d",xfer_size))
      axi4_id = $random;
      `AXI4_BURST_RD32(raddr,xfer_size,axi4_id,rdat_array,rdrsp);

      wait_ip_busy_status(1'b0);
      `N_MSG(("Direct Bus Read Done."))

    end // io_mode=extended SPI

    // Verify Data
    data_w = (flash_addr[1:0] == 2'd1)? {wdat_array[8*256-1:0],       8'hFF} :
             (flash_addr[1:0] == 2'd2)? {wdat_array[8*256-1:0],    16'hFFFF} :
             (flash_addr[1:0] == 2'd3)? {wdat_array[8*256-1:0], 24'hFF_FFFF} :
                                         wdat_array[8*256-1:0];
    data_r = (flash_addr[1:0] == 2'd1)? {rdat_array[8*256-1:0],       8'hFF} :
             (flash_addr[1:0] == 2'd2)? {rdat_array[8*256-1:0],    16'hFFFF} :
             (flash_addr[1:0] == 2'd3)? {rdat_array[8*256-1:0], 24'hFF_FFFF} :
                                         rdat_array[8*256-1:0];
    `D_MSG((" --- Expected data stream = %0h",data_w))

    for(idx=0; idx<num_dwords; idx=idx+1) begin
      rdat = data_r[idx*32+:32];

      if(idx == 0) begin
        // don't compare the excess bytes
        case(xfer_size)
          2'd1    : compare_mask = 32'hFFFF_FF00;
          2'd2    : compare_mask = 32'hFFFF_0000;
          2'd3    : compare_mask = 32'hFF00_0000;
          default : compare_mask = 32'h0000_0000;
        endcase
        // don't compare the bytes before the start
        case(flash_addr[1:0])
          2'd1    : compare_mask = {compare_mask[23:0],8'hFF};
          2'd2    : compare_mask = {compare_mask[15:0],16'hFFFF};
          2'd3    : compare_mask = {compare_mask[ 7:0],24'hFF_FFFF};
          default : compare_mask = compare_mask;
        endcase
      end
      else if(idx == (num_dwords-1)) begin
        // don't compare the excess bytes
        case(xfer_size[1:0])
          2'd1    : compare_mask = 32'hFFFF_FF00;
          2'd2    : compare_mask = 32'hFFFF_0000;
          2'd3    : compare_mask = 32'hFF00_0000;
          default : compare_mask = 32'h0000_0000;
        endcase
      end
      else begin
        compare_mask = 32'h0000_0000;
      end

      exp_data = data_w[idx*32+:32] | compare_mask;
      obs_data = rdat               | compare_mask;

      if(obs_data !== exp_data) begin
        `E_MSG(("[DATA MISCOMPARE!] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
      end
      else begin
        `N_MSG(("[DATA MATCH] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
      end
    end // for
  end
endtask // random_direct_quad_flash_access

task random_xip_octal_flash_access;
  reg                         io_mode;  // 0 - extended SPI, 1 - Octal DDR
  reg         [31:0]          flash_addr;
  reg         [10:0]          xfer_size; // number of bytes

  reg                         addr_mode;
  reg         [1:0]           erase_op;
  reg         [1:0]           ext_prog_op;
  reg         [1:0]           ext_read_op;

  reg         [10:0]          num_bytes;
  reg         [10:0]          num_dwords;
  reg         [31:0]          rdat,exp_data,obs_data;
  reg         [64*256-1:0]    data_w1;
  reg         [32*256-1:0]    data_r,data_w;
  reg         [10:0]          sum_adr_len;
  reg         [31:0]          compare_mask;

  reg         [3:0]           cfg_lane_width_r;
  reg         [2:0]           cfg_xfer_rate_r;
  reg                         cfg_wait_ds_r;
  reg         [4:0]           cfg_rdsr_dummy;
  reg         [4:0]           cfg_rdscur_dummy;
  reg         [4:0]           cfg_fast_read_dummy;
  reg                         cfg_addr_mode_r;
  begin
    flash_addr  = $random;
    addr_mode   = $random;

    if(EN_CAP_MAP_FLASH == 0) begin
      addr_mode = 1;
    end

    erase_op    = 2'd0; // 4KB erase
    ext_prog_op = 2'd2; // octal i/o extended fast program
    ext_read_op = 2'd3; // octal i/o fast read
    if(EN_CAP_SET_FCC) begin
      io_mode     = (EN_DDR_MODE)? $random : 1'b0;
    end
    else begin
      if(FCFG_FAST_RD_DUMMY == 15) begin
        io_mode   = (EN_DDR_MODE)? $random : 1'b0;
      end
      else if(FCFG_FAST_RD_DUMMY == 7) begin
        io_mode     = 1'b0;
        ext_read_op = 2'd2; // octal output fast read
      end
      else begin
        `W_MSG(("Cannot execute unsupported commands. Skipping Test..."))
        disable random_xip_octal_flash_access;
      end
    end

    // initialize write data array
    for(idx=0; idx<256; idx=idx+1) begin
      wdat_array[idx*32+:32] = $random & {32{1'b1}};
      wstb_array[idx*4 +: 4] = {4{1'b1}};
    end
    rdat_array = {(32*256){1'b0}};

    // pick 1 KB address range
    flash_addr  = ((addr_mode)? {flash_addr[31:10],10'd0} :
                                {8'd0,flash_addr[23:10],10'd0}) & FLASH_MEM_SIZE;

    if(EN_CAP_SET_FCC) set_octal_flash_command_config(1,io_mode,addr_mode,ext_prog_op,ext_read_op);

    // Set default address mode
    gencmd_wr_vcr_set_addr_mode(addr_mode);
    if(io_mode) begin
      // Change IO Mode to Octal DDR
      gencmd_wr_vcr_set_octal_mode(1);
      // Erase
      flash_erase(flash_addr,GEN_SPI_CMD,{SPI_X8,SPI_X8,SPI_X8},
                  DTRATE_DTR,erase_op,1'b1,1'b1,1'b1);
      // Program - fill up 1KB
      gencmd_octspi_page_program(256,wdat_array[0*8*256+:8*256],flash_addr+10'd0);
      gencmd_octspi_page_program(256,wdat_array[1*8*256+:8*256],flash_addr+10'd256);
      gencmd_octspi_page_program(256,wdat_array[2*8*256+:8*256],flash_addr+10'd512);
      gencmd_octspi_page_program(256,wdat_array[3*8*256+:8*256],flash_addr+10'd768);
    end
    else begin
      // Change IO Mode to Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
      // Erase
      flash_erase(flash_addr,GEN_SPI_CMD,{SPI_X1,SPI_X1,SPI_X1},
                  DTRATE_STR,erase_op,1'b1,1'b1,1'b1);
      // Program - fill up 1KB
      case(ext_prog_op)
        2'd1    : begin
          gencmd_extspi_octin_fast_program(256,wdat_array[0*8*256+:8*256],flash_addr+10'd0);
          gencmd_extspi_octin_fast_program(256,wdat_array[1*8*256+:8*256],flash_addr+10'd256);
          gencmd_extspi_octin_fast_program(256,wdat_array[2*8*256+:8*256],flash_addr+10'd512);
          gencmd_extspi_octin_fast_program(256,wdat_array[3*8*256+:8*256],flash_addr+10'd768);
        end
        2'd2    : begin
          gencmd_extspi_eoin_fast_program(256,wdat_array[0*8*256+:8*256],flash_addr+10'd0);
          gencmd_extspi_eoin_fast_program(256,wdat_array[1*8*256+:8*256],flash_addr+10'd256);
          gencmd_extspi_eoin_fast_program(256,wdat_array[2*8*256+:8*256],flash_addr+10'd512);
          gencmd_extspi_eoin_fast_program(256,wdat_array[3*8*256+:8*256],flash_addr+10'd768);
        end
        default : begin
          gencmd_extspi_page_program(256,wdat_array[0*8*256+:8*256],flash_addr+10'd0);
          gencmd_extspi_page_program(256,wdat_array[1*8*256+:8*256],flash_addr+10'd256);
          gencmd_extspi_page_program(256,wdat_array[2*8*256+:8*256],flash_addr+10'd512);
          gencmd_extspi_page_program(256,wdat_array[3*8*256+:8*256],flash_addr+10'd768);
        end
      endcase

      if(EN_CAP_SET_FCC) set_octal_flash_command_config(0,io_mode,addr_mode,ext_prog_op,ext_read_op);
    end

    // Enable XiP
    gencmd_wr_vcr_set_xip_mode(1);

    octal_xip_activate(io_mode,addr_mode,ext_read_op);

    repeat(10) begin
      flash_addr[9:0] = $random;
      xfer_size   = $random;
      xfer_size   = (xfer_size > 1024)? 1024 :
                    (xfer_size < 1   )? 1 : xfer_size;
      sum_adr_len = flash_addr[9:0] + xfer_size;
      if(sum_adr_len > 1024) begin
        xfer_size = 1024 - flash_addr[9:0];
      end
      num_bytes  = (io_mode)? {xfer_size[10:1],1'b0} + {9'd0,xfer_size[0],1'b0} : xfer_size;
      num_dwords = (num_bytes[10:2] + {10'd0,|num_bytes[1:0]}) & 10'h3FF;

      raddr = `OSPI_TGT_MEM_ADDR(flash_addr);
      // Direct Bus Read
      `N_MSG(("XiP:Direct Bus Read Started (io_mode=%0d)...",io_mode))
      `N_MSG(("--- Address = 32'h%4h_%4h",raddr[31:16],raddr[15:0]))
      `N_MSG(("--- N_Bytes = %0d",xfer_size))
      axi4_id = $random;
      `AXI4_BURST_RD32(raddr,xfer_size,axi4_id,rdat_array,rdrsp);

      wait_ip_busy_status(1'b0);
      `N_MSG(("XiP:Direct Bus Read Done."))

      // Verify Data
      data_w1 = ({{1024{8'hFF}},wdat_array} >> {flash_addr[9:0],3'd0});
      data_w  = (flash_addr[1:0] == 2'd1)? {data_w1,       8'hFF} :
                (flash_addr[1:0] == 2'd2)? {data_w1,    16'hFFFF} :
                (flash_addr[1:0] == 2'd3)? {data_w1, 24'hFF_FFFF} :
                                            data_w1;
      data_r =  (flash_addr[1:0] == 2'd1)? {rdat_array,       8'hFF} :
                (flash_addr[1:0] == 2'd2)? {rdat_array,    16'hFFFF} :
                (flash_addr[1:0] == 2'd3)? {rdat_array, 24'hFF_FFFF} :
                                            rdat_array;
      `D_MSG((" --- Expected data stream = %0h",data_w))

      for(idx=0; idx<num_dwords; idx=idx+1) begin
        rdat = data_r[idx*32+:32];

        if(idx == 0) begin
          // don't compare the excess bytes
          case(xfer_size)
            2'd1    : compare_mask = 32'hFFFF_FF00;
            2'd2    : compare_mask = 32'hFFFF_0000;
            2'd3    : compare_mask = 32'hFF00_0000;
            default : compare_mask = 32'h0000_0000;
          endcase
          // don't compare the bytes before the start
          case(flash_addr[1:0])
            2'd1    : compare_mask = {compare_mask[23:0],8'hFF};
            2'd2    : compare_mask = {compare_mask[15:0],16'hFFFF};
            2'd3    : compare_mask = {compare_mask[ 7:0],24'hFF_FFFF};
            default : compare_mask = compare_mask;
          endcase
        end
        else if(idx == (num_dwords-1)) begin
          // don't compare the excess bytes
          case(xfer_size[1:0])
            2'd1    : compare_mask = 32'hFFFF_FF00;
            2'd2    : compare_mask = 32'hFFFF_0000;
            2'd3    : compare_mask = 32'hFF00_0000;
            default : compare_mask = 32'h0000_0000;
          endcase
        end
        else begin
          compare_mask = 32'h0000_0000;
        end

        exp_data = data_w[idx*32+:32] | compare_mask;
        obs_data = rdat               | compare_mask;

        if(obs_data !== exp_data) begin
          `E_MSG(("[DATA MISCOMPARE!] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                  idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
        end
        else begin
          `N_MSG(("[DATA MATCH] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                  idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
        end
      end // for
    end // repeat

    octal_xip_terminate(io_mode,addr_mode,ext_read_op);

    // Disable XiP
    gencmd_wr_vcr_set_xip_mode(0);

  end
endtask // random_xip_octal_flash_access

task random_xip_quad_flash_access;
  reg                         io_mode;  // 0 - extended SPI, 1 - Octal DDR
  reg         [31:0]          flash_addr;
  reg         [10:0]          xfer_size; // number of bytes

  reg                         addr_mode;
  reg         [1:0]           erase_op;
  reg         [1:0]           ext_prog_op;
  reg         [3:0]           ext_read_op;  // 0 - read, 1 - fast read,
                                            // 2 - 2xio read, 3 - 2xio fast read
                                            // 4 - 4xio read, 5 - 4xio fast read,
                                            // 6 - x1 DTR read, 7 - x2 DTR read, 8 - x4 DTR read

  reg         [10:0]          num_bytes;
  reg         [10:0]          num_dwords;
  reg         [31:0]          rdat,exp_data,obs_data;
  reg         [64*256-1:0]    data_w1;
  reg         [32*256-1:0]    data_r,data_w;
  reg         [10:0]          sum_adr_len;
  reg         [31:0]          compare_mask;

  reg         [3:0]           cfg_lane_width_r;
  reg         [2:0]           cfg_xfer_rate_r;
  reg                         cfg_wait_ds_r;
  reg         [4:0]           cfg_rdsr_dummy;
  reg         [4:0]           cfg_rdscur_dummy;
  reg         [4:0]           cfg_fast_read_dummy;
  reg                         cfg_addr_mode_r;
  reg         [1:0]           dc_cfg;
  begin
    flash_addr  = $random;
    addr_mode   = $random;
    io_mode     = $random;

    if(EN_CAP_MAP_FLASH == 0) begin
      addr_mode = 1;
    end

    erase_op    = 2'd0; // 4KB erase
    ext_prog_op = 2'd0; // page program
    ext_read_op = 4'd5; // 4xi/o fast read
    dc_cfg      = 2'd0;
    if(MAX_NUMLANE != 4) begin
      `W_MSG(("Cannot execute unsupported commands. Skipping Test..."))
      disable random_xip_quad_flash_access;
    end
    else if(EN_CAP_SET_FCC) begin
      ext_prog_op = (io_mode)? 2'd0 : 2'd2;
    end
    else begin
      // 2,4,6,8
      if((FCFG_FAST_RD_DUMMY == 2) ||
         (FCFG_FAST_RD_DUMMY == 4) ||
         (FCFG_FAST_RD_DUMMY == 6) ||
         (FCFG_FAST_RD_DUMMY == 8)) begin
         dc_cfg = (FCFG_FAST_RD_DUMMY == 2)? 2'd1 :
                  (FCFG_FAST_RD_DUMMY == 6)? 2'd2 :
                  (FCFG_FAST_RD_DUMMY == 8)? 2'd3 :
                                             2'd0;
      end
      else begin
        `W_MSG(("Cannot execute unsupported commands. Skipping Test..."))
        disable random_xip_quad_flash_access;
      end
    end

    // initialize write data array
    for(idx=0; idx<256; idx=idx+1) begin
      wdat_array[idx*32+:32] = $random & {32{1'b1}};
      wstb_array[idx*4 +: 4] = {4{1'b1}};
    end
    rdat_array = {(32*256){1'b0}};

    // pick 1 KB address range
    flash_addr  = ((addr_mode)? {flash_addr[31:10],10'd0} :
                                {8'd0,flash_addr[23:10],10'd0}) & FLASH_MEM_SIZE;

    if(EN_CAP_SET_FCC) set_quad_flash_command_config(1,io_mode,addr_mode,ext_prog_op,ext_read_op);

    if(io_mode) begin
      // Change IO Mode to Quad
      gencmd_set_qpi_mode(1);
      // set Address Mode
      gencmd_qsf_set_adrmode(addr_mode,{SPI_X4,SPI_X4,SPI_X4});
      // set dummy config
      if(dc_cfg) gencmd_set_dummy_cfg(dc_cfg,{SPI_X4,SPI_X4,SPI_X4});

      // Erase
      qsf_erase(flash_addr,GEN_SPI_CMD,{SPI_X4,SPI_X4,SPI_X4},2'd0,addr_mode,1'b1,1'b1);
      // Program - fill up 1KB
      gencmd_qspi_page_program(256,wdat_array[0*8*256+:8*256],flash_addr+10'd0);
      gencmd_qspi_page_program(256,wdat_array[1*8*256+:8*256],flash_addr+10'd256);
      gencmd_qspi_page_program(256,wdat_array[2*8*256+:8*256],flash_addr+10'd512);
      gencmd_qspi_page_program(256,wdat_array[3*8*256+:8*256],flash_addr+10'd768);
    end
    else begin
      // Change IO Mode to SPI
      gencmd_set_qpi_mode(0);
      gencmd_set_qe_bit(1,{SPI_X1,SPI_X1,SPI_X1});
      // set Address Mode
      gencmd_qsf_set_adrmode(addr_mode,{SPI_X1,SPI_X1,SPI_X1});
      // set dummy config
      if(dc_cfg) gencmd_set_dummy_cfg(dc_cfg,{SPI_X1,SPI_X1,SPI_X1});

      // Erase
      qsf_erase(flash_addr,GEN_SPI_CMD,{SPI_X1,SPI_X1,SPI_X1},2'd0,addr_mode,1'b1,1'b1);
      // Program - fill up 1KB
      case(ext_prog_op)
        2'd2    : begin
          gencmd_qspi_ext_x4io_program(256,wdat_array[0*8*256+:8*256],flash_addr+10'd0);
          gencmd_qspi_ext_x4io_program(256,wdat_array[1*8*256+:8*256],flash_addr+10'd256);
          gencmd_qspi_ext_x4io_program(256,wdat_array[2*8*256+:8*256],flash_addr+10'd512);
          gencmd_qspi_ext_x4io_program(256,wdat_array[3*8*256+:8*256],flash_addr+10'd768);
        end
        default : begin
          gencmd_qspi_ext_x1io_program(256,wdat_array[0*8*256+:8*256],flash_addr+10'd0);
          gencmd_qspi_ext_x1io_program(256,wdat_array[1*8*256+:8*256],flash_addr+10'd256);
          gencmd_qspi_ext_x1io_program(256,wdat_array[2*8*256+:8*256],flash_addr+10'd512);
          gencmd_qspi_ext_x1io_program(256,wdat_array[3*8*256+:8*256],flash_addr+10'd768);
        end
      endcase

      if(EN_CAP_SET_FCC) set_quad_flash_command_config(0,io_mode,addr_mode,ext_prog_op,ext_read_op);
    end

    // Enable XiP
    quad_xip_activate(io_mode,addr_mode);

    repeat(10) begin
      flash_addr[9:0] = $random;
      xfer_size   = $random;
      xfer_size   = (xfer_size > 1024)? 1024 :
                    (xfer_size < 1   )? 1 : xfer_size;
      sum_adr_len = flash_addr[9:0] + xfer_size;
      if(sum_adr_len > 1024) begin
        xfer_size = 1024 - flash_addr[9:0];
      end
      num_bytes  = (io_mode)? {xfer_size[10:1],1'b0} + {9'd0,xfer_size[0],1'b0} : xfer_size;
      num_dwords = (num_bytes[10:2] + {10'd0,|num_bytes[1:0]}) & 10'h3FF;

      raddr = `OSPI_TGT_MEM_ADDR(flash_addr);
      // Direct Bus Read
      `N_MSG(("XiP:Direct Bus Read Started (io_mode=%0d)...",io_mode))
      `N_MSG(("--- Address = 32'h%4h_%4h",raddr[31:16],raddr[15:0]))
      `N_MSG(("--- N_Bytes = %0d",xfer_size))
      axi4_id = $random;
      `AXI4_BURST_RD32(raddr,xfer_size,axi4_id,rdat_array,rdrsp);

      wait_ip_busy_status(1'b0);
      `N_MSG(("XiP:Direct Bus Read Done."))

      // Verify Data
      data_w1 = ({{1024{8'hFF}},wdat_array} >> {flash_addr[9:0],3'd0});
      data_w  = (flash_addr[1:0] == 2'd1)? {data_w1,       8'hFF} :
                (flash_addr[1:0] == 2'd2)? {data_w1,    16'hFFFF} :
                (flash_addr[1:0] == 2'd3)? {data_w1, 24'hFF_FFFF} :
                                            data_w1;
      data_r =  (flash_addr[1:0] == 2'd1)? {rdat_array,       8'hFF} :
                (flash_addr[1:0] == 2'd2)? {rdat_array,    16'hFFFF} :
                (flash_addr[1:0] == 2'd3)? {rdat_array, 24'hFF_FFFF} :
                                            rdat_array;
      `D_MSG((" --- Expected data stream = %0h",data_w))

      for(idx=0; idx<num_dwords; idx=idx+1) begin
        rdat = data_r[idx*32+:32];

        if(idx == 0) begin
          // don't compare the excess bytes
          case(xfer_size)
            2'd1    : compare_mask = 32'hFFFF_FF00;
            2'd2    : compare_mask = 32'hFFFF_0000;
            2'd3    : compare_mask = 32'hFF00_0000;
            default : compare_mask = 32'h0000_0000;
          endcase
          // don't compare the bytes before the start
          case(flash_addr[1:0])
            2'd1    : compare_mask = {compare_mask[23:0],8'hFF};
            2'd2    : compare_mask = {compare_mask[15:0],16'hFFFF};
            2'd3    : compare_mask = {compare_mask[ 7:0],24'hFF_FFFF};
            default : compare_mask = compare_mask;
          endcase
        end
        else if(idx == (num_dwords-1)) begin
          // don't compare the excess bytes
          case(xfer_size[1:0])
            2'd1    : compare_mask = 32'hFFFF_FF00;
            2'd2    : compare_mask = 32'hFFFF_0000;
            2'd3    : compare_mask = 32'hFF00_0000;
            default : compare_mask = 32'h0000_0000;
          endcase
        end
        else begin
          compare_mask = 32'h0000_0000;
        end

        exp_data = data_w[idx*32+:32] | compare_mask;
        obs_data = rdat               | compare_mask;

        if(obs_data !== exp_data) begin
          `E_MSG(("[DATA MISCOMPARE!] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                  idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
        end
        else begin
          `N_MSG(("[DATA MATCH] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                  idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
        end
      end // for
    end // repeat

    // Disable XiP
    quad_xip_terminate(io_mode,addr_mode);

  end
endtask // random_xip_quad_flash_access

//--------------------------------------------------------------------------
task test_basic_internal_flash;
  begin
    bus_addr = 32'd0;
    bus_rdat = 32'd0;

    `AXI4_REG_RD32(bus_addr,bus_rdat); // test read IP device ID
    `N_MSG(("Register Read : bus_addr = 32'h%4h_%4h, bus_rdat= %0s ",bus_addr[31:16],bus_addr[15:0],bus_rdat))
    if(bus_rdat !== "LSCC") begin
      `E_MSG(("Failed to access the Octal SPI Controller"))
      `ENDSIM(10,clk_i)
    end

    //spi_target_soft_reset(MIN_TGT_RST);

    `TIME_DELAY(20,clk_i)

    // Read ID
    gencmd_int_flash_rdid({SPI_X1,SPI_X1,SPI_X1},0);
    gencmd_int_flash_rdid({SPI_X1,SPI_X1,SPI_X1},1);
    gencmd_int_flash_rdid({SPI_X1,SPI_X1,SPI_X1},2);
    gencmd_int_flash_rdid({SPI_X1,SPI_X1,SPI_X1},3);

    gencmd_int_flash_set_qe_bit(1);

    gencmd_int_flash_rdid({SPI_X1,SPI_X2,SPI_X2},1);
    gencmd_int_flash_rdid({SPI_X1,SPI_X4,SPI_X4},1);

    `TIME_DELAY(1000,clk_i)
  end
endtask // test_basic_internal_flash

task random_int_flash_access;

  reg                         io_mode;      // 0 - SPI, 1 - quad
  reg                         addr_mode;    // 0 - 3bytes, 1 - 4bytes
  reg         [1:0]           erase_op;     // 0 - 4KB, 1 - 32KB, 2 - 64KB, 3 - chip/bulk
  reg         [31:0]          flash_addr;
  reg         [8:0]           xfer_size;    // number of bytes
  reg         [1:0]           ext_prog_op;  // 0 - page program (x1), 1 - quad program
  reg         [2:0]           ext_read_op;  // 0 - read, 1 - fast read,
                                            // 2 - dual read, 3 - 2xio fast read
                                            // 4 - quad read, 5 - 4xio fast read

  reg         [5:0]           io_width;
  reg         [8:0]           num_bytes;
  reg         [8:0]           num_dwords;
  reg         [31:0]          rdat,exp_data,obs_data;
  reg         [8*257-1:0]     data_w;
  reg         [8:0]           sum_adr_len;
  reg         [31:0]          compare_mask;
  begin
    io_mode     = 1'b0;
    addr_mode   = 1'b0;
    erase_op    = $random;
    flash_addr  = $random;
    xfer_size   = $random;
    ext_prog_op = $random;
    ext_read_op = $random;

    if(MAX_NUMLANE < 4) begin
      io_mode     = 1'b0;
      ext_prog_op = 2'd0;
      ext_read_op = 3'd0;
    end

    // make sure to generate valid request
    flash_addr  = flash_addr & INT_FLASH_SIZE;
    xfer_size   = (xfer_size > 256)? 256 :
                  (xfer_size < 1  )? 1 : xfer_size;
    sum_adr_len = flash_addr[7:0] + xfer_size;
    if(sum_adr_len > 256) begin
      xfer_size = 256 - flash_addr[7:0];
    end

    // initialize write data array
    for(idx=0; idx<256; idx=idx+1) begin
      wdat_array[idx*32+:32] = $random & {32{1'b1}};
    end

    // Erase
    case(erase_op)
      2'd1    : gencmd_int_flash_32kb_erase(flash_addr);
      2'd2    : gencmd_int_flash_64kb_erase(flash_addr);
      2'd3    : gencmd_int_flash_chip_erase;
      default : gencmd_int_flash_4kb_erase(flash_addr);
    endcase
    // Program
    case(ext_prog_op)
      2'd2    : gencmd_int_flash_quad_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
      default : gencmd_int_flash_x1io_program(xfer_size,wdat_array[8*256-1:0],flash_addr);
    endcase
    // Read
    case(ext_read_op)
      3'd1    : gencmd_int_flash_fast_read(xfer_size,flash_addr);
      3'd2    : gencmd_int_flash_dual_read(xfer_size,flash_addr);
      3'd3    : gencmd_int_flash_2xio_read(xfer_size,flash_addr);
      3'd4    : gencmd_int_flash_quad_read(xfer_size,flash_addr);
      3'd5,
      3'd6,
      3'd7    : gencmd_int_flash_4xio_read(xfer_size,flash_addr);
      default : gencmd_int_flash_read(xfer_size,flash_addr);
    endcase

    // Verify Data
    num_bytes  = xfer_size;
    num_dwords = (num_bytes[8:2] + {8'd0,|num_bytes[1:0]}) & 8'hFF;
    data_w     = wdat_array[8*257-1:0];
    `D_MSG((" --- Expected data stream = %0h",data_w))

    for(idx=0; idx<num_dwords; idx=idx+1) begin
      `OSPI_RXFIFO_RD32(rdat);

      if(idx == (num_dwords-1)) begin
        // don't compare the excess bytes
        case(xfer_size[1:0])
          2'd1    : compare_mask = 32'hFFFF_FF00;
          2'd2    : compare_mask = 32'hFFFF_0000;
          2'd3    : compare_mask = 32'hFF00_0000;
          default : compare_mask = 32'h0000_0000;
        endcase
      end
      else begin
        compare_mask = 32'h0000_0000;
      end

      exp_data = data_w[idx*32+:32] | compare_mask;
      obs_data = rdat               | compare_mask;

      if(obs_data !== exp_data) begin
        `E_MSG(("[DATA MISCOMPARE!] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
      end
      else begin
        `N_MSG(("[DATA MATCH] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
      end
    end
  end
endtask // random_int_flash_access

//--------------------------------------------------------------------------

//--------------------------------------------------------------------------
//--- Module Instantiation ---
//--------------------------------------------------------------------------
`ifdef ap6a00a
  GSRA GSR_INST (.GSR_N  (tb_rst_n));
`elsif ap6a00b
  GSRA GSR_INST (.GSR_N  (tb_rst_n));
`else
  GSR GSR_INST (.CLK(tb_clk), .GSR_N  (tb_rst_n));
`endif

//
//   +---------------+
//   |               |
//   |               |
//   |  TEST CODE    |                                                    +-------------+
//   |               |                                    +---RST_N------>|             |
//   |               |                                    +---SCK-------->|             |
//   +-------+-------+                                    +---CS_N------->|  OCTAL_SPI  |
//       +---+---------+                                  +---IO[7:0]---->|  FLASH MEM  |
//     +-+---+--------+|                                  +---DS--------->|             |
//   +-+-----v-------+||      +---------+                 |               +-------------+
//   |               |||      |         +-----RST_N------>|
//   |               |||      |         +-----SCK-------->|
//   | AXI_MST_MODEL +++----->|   DUT   +-----CS_N------->|
//   |               |++      |         +-----IO[7:0]---->|
//   |               ++       |         +-----DS--------->|
//   +---------------+        +---------+                 |               +-------------+
//                                                        +---RST_N------>|             |
//                                                        +---SCK-------->|             |
//                                                        +---CS_N------->|  QUAD_SPI   |
//                                                        +---IO[3:0]---->|  FLASH MEM  |
//                                                                        |             |
//                                                                        +-------------+
//


// ------------------------------
// DUT Instance
`include "dut_inst.v"
// ------------------------------
`ifdef DUT_INST_NAME
  //defparam `DUT_INST_NAME.SIMULATION = 1;
`endif

assign s_axi4_bid_w   = (USER_IF_DUAL == 1 || USER_IF_TYPE_CTRL != 1 || AXI4_LITE_EN_ID)? s_axi4_bid_o : {AXI4_TID_WIDTH{1'b0}};
assign s_axi4_rid_w   = (USER_IF_DUAL == 1 || USER_IF_TYPE_CTRL != 1 || AXI4_LITE_EN_ID)? s_axi4_rid_o : {AXI4_TID_WIDTH{1'b0}};
assign s_axi4_rlast_w = (USER_IF_DUAL == 0 && USER_IF_TYPE_CTRL == 1)? 1'b1 : s_axi4_rlast_o;
axi_mst_model #
(
 // Parameters
 .SIMULATION                            (SIMULATION),
 .AXI_BFM_MSGS_ON                       (AXI_BFM_MSGS_ON),
 .AXI_ALLOW_W_TO_RACE_AHEAD             (0),
 .AXI_DELAY_DATA                        (0),
 .AXI_ADDR_WIDTH                        (32),
 .AXI_DATA_WIDTH                        (32),
 .AXI_STRB_WIDTH                        (4),
 .AXI_ID_WIDTH                          (AXI4_TID_WIDTH),
 .AXI_LEN_WIDTH                         (8),
 .AXI_ID_FIXED                          (AXI_ID_FIXED))
u_axi_m
(
 // Inputs
 .clk                                   (clk_i),
 .rst_n                                 (rst_n_i),
 .awready                               (s_axi4_awready_o),
 .wready                                (s_axi4_wready_o),
 .bvalid                                (s_axi4_bvalid_o),
 .bid                                   (s_axi4_bid_w[AXI4_TID_WIDTH-1:0]),
 .bresp                                 (s_axi4_bresp_o[1:0]),
 .arready                               (s_axi4_arready_o),
 .rvalid                                (s_axi4_rvalid_o),
 .rid                                   (s_axi4_rid_w[AXI4_TID_WIDTH-1:0]),
 .rdata                                 (s_axi4_rdata_o[31:0]),
 .rresp                                 (s_axi4_rresp_o[1:0]),
 .rlast                                 (s_axi4_rlast_w),
 // Outputs
 .awvalid                               (s_axi4_awvalid_i),
 .awid                                  (s_axi4_awid_i[AXI4_TID_WIDTH-1:0]),
 .awaddr                                (s_axi4_awaddr_i[31:0]),
 .awlen                                 (s_axi4_awlen_i[7:0]),
 .awsize                                (s_axi4_awsize_i[2:0]),
 .awburst                               (s_axi4_awburst_i[1:0]),
 .wvalid                                (s_axi4_wvalid_i),
 .wdata                                 (s_axi4_wdata_i[31:0]),
 .wstrb                                 (s_axi4_wstrb_i[3:0]),
 .wlast                                 (s_axi4_wlast_i),
 .bready                                (s_axi4_bready_i),
 .arvalid                               (s_axi4_arvalid_i),
 .arid                                  (s_axi4_arid_i[AXI4_TID_WIDTH-1:0]),
 .araddr                                (s_axi4_araddr_i[31:0]),
 .arlen                                 (s_axi4_arlen_i[7:0]),
 .arsize                                (s_axi4_arsize_i[2:0]),
 .arburst                               (s_axi4_arburst_i[1:0]),
 .rready                                (s_axi4_rready_i)
 /*AUTOINST*/);

assign s_axi4_c_bid_w   = (USER_IF_TYPE_CTRL != 1 || AXI4_LITE_EN_ID)? s_axi4_c_bid_o : {AXI4_TID_WIDTH{1'b0}};
assign s_axi4_c_rid_w   = (USER_IF_TYPE_CTRL != 1 || AXI4_LITE_EN_ID)? s_axi4_c_rid_o : {AXI4_TID_WIDTH{1'b0}};
assign s_axi4_c_rlast_w = (USER_IF_TYPE_CTRL == 1)? 1'b1 : s_axi4_c_rlast_o;
axi_mst_model #
(
 // Parameters
 .SIMULATION                            (SIMULATION),
 .AXI_BFM_MSGS_ON                       (AXI_BFM_MSGS_ON),
 .AXI_ALLOW_W_TO_RACE_AHEAD             (0),
 .AXI_DELAY_DATA                        (0),
 .AXI_ADDR_WIDTH                        (32),
 .AXI_DATA_WIDTH                        (32),
 .AXI_STRB_WIDTH                        (4),
 .AXI_ID_WIDTH                          (AXI4_TID_WIDTH),
 .AXI_LEN_WIDTH                         (8),
 .AXI_ID_FIXED                          (AXIL_ID_FIXED))
u_axi_m_c
(
 // Inputs
 .clk                                   (clk_i),
 .rst_n                                 (rst_n_i),
 .awready                               (s_axi4_c_awready_o),
 .wready                                (s_axi4_c_wready_o),
 .bvalid                                (s_axi4_c_bvalid_o),
 .bid                                   (s_axi4_c_bid_w[AXI4_TID_WIDTH-1:0]),
 .bresp                                 (s_axi4_c_bresp_o[1:0]),
 .arready                               (s_axi4_c_arready_o),
 .rvalid                                (s_axi4_c_rvalid_o),
 .rid                                   (s_axi4_c_rid_w[AXI4_TID_WIDTH-1:0]),
 .rdata                                 (s_axi4_c_rdata_o[31:0]),
 .rresp                                 (s_axi4_c_rresp_o[1:0]),
 .rlast                                 (s_axi4_c_rlast_w),
 // Outputs
 .awvalid                               (s_axi4_c_awvalid_i),
 .awid                                  (s_axi4_c_awid_i[AXI4_TID_WIDTH-1:0]),
 .awaddr                                (s_axi4_c_awaddr_i[31:0]),
 .awlen                                 (s_axi4_c_awlen_i[7:0]),
 .awsize                                (s_axi4_c_awsize_i[2:0]),
 .awburst                               (s_axi4_c_awburst_i[1:0]),
 .wvalid                                (s_axi4_c_wvalid_i),
 .wdata                                 (s_axi4_c_wdata_i[31:0]),
 .wstrb                                 (s_axi4_c_wstrb_i[3:0]),
 .wlast                                 (s_axi4_c_wlast_i),
 .bready                                (s_axi4_c_bready_i),
 .arvalid                               (s_axi4_c_arvalid_i),
 .arid                                  (s_axi4_c_arid_i[AXI4_TID_WIDTH-1:0]),
 .araddr                                (s_axi4_c_araddr_i[31:0]),
 .arlen                                 (s_axi4_c_arlen_i[7:0]),
 .arsize                                (s_axi4_c_arsize_i[2:0]),
 .arburst                               (s_axi4_c_arburst_i[1:0]),
 .rready                                (s_axi4_c_rready_i)
 /*AUTOINST*/);

apb_mst_model #
(
 // Parameters
 .ADDR_WIDTH                            (32),
 .DATA_WIDTH                            (32),
 .APB_BFM_MSGS_ON                       (APB_BFM_MSGS_ON))
u_apb_m
(
 // Inputs
 .apb_pclk_i                            (clk_i),
 .apb_preset_n_i                        (rst_n_i),
 .apb_pready_o                          (s_apb_pready_o),
 .apb_pslverr_o                         (s_apb_pslverr_o),
 .apb_prdata_o                          (s_apb_prdata_o[31:0]),
 .int_o                                 (int_o),
 // Outputs
 .apb_psel_i                            (s_apb_psel_i),
 .apb_penable_i                         (s_apb_penable_i),
 .apb_pwrite_i                          (s_apb_pwrite_i),
 .apb_paddr_i                           (s_apb_paddr_i[31:0]),
 .apb_pwdata_i                          (s_apb_pwdata_i[31:0])
 /*AUTOINST*/);


octal_flash_model u_octal_flash_model
(
 // Inputs
 .S                                     (octal_flash_cs_n),
 .C                                     (octal_flash_sck),
 .RESETB                                (octal_flash_rst_n),
 .VCC                                   (32'd3000),
 .VPP                                   (32'd3000),
 .VSS                                   (0),
 // Inouts
 .DQS                                   (spi_ds_io),
 .DQ7                                   (spi_dt_io[(X8_IO_EN*6)+1]),
 .DQ6                                   (spi_dt_io[(X8_IO_EN*6)+0]),
 .DQ5                                   (spi_dt_io[(X8_IO_EN*4)+1]),
 .DQ4                                   (spi_dt_io[(X8_IO_EN*4)+0]),
 .DQ3                                   (spi_dt_io[((X8_IO_EN|X4_IO_EN)*2)+1]),
 .DQ2                                   (spi_dt_io[((X8_IO_EN|X4_IO_EN)*2)+0]),
 .DQ1                                   (spi_dt_io[1]),
 .DQ0                                   (spi_dt_io[0]),
 // Outputs
 .INTB                                  ()
 /*AUTOINST*/);

quad_flash_model u_quad_flash_model
(
 // Inputs
 .CS                                    (quad_flash_cs_n),
 .SCLK                                  (quad_flash_sck),
 .RESET                                 (quad_flash_rst_n),
 // Inouts
 .SI                                    (spi_dt_io[0]),
 .SO                                    (spi_dt_io[1]),
 .WP                                    (spi_dt_io[(X4_IO_EN*2)+0]),
 .SIO3                                  (spi_dt_io[(X4_IO_EN*2)+1])
 /*AUTOINST*/);


endmodule //--tb_top--
`endif // __RTL_MODULE__TB_TOP__
//--------------------------------------------------------------------------
// Local Variables:
// verilog-library-directories: ("./" "../rtl")
// verilog-library-files: ()
// End:
//--------------------------------------------------------------------------
