// =============================================================================
// >>>>>>>>>>>>>>>>>>>>>>>>> COPYRIGHT NOTICE <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
// -----------------------------------------------------------------------------
//   Copyright (c) 2022 by Lattice Semiconductor Corporation
//   ALL RIGHTS RESERVED
// -----------------------------------------------------------------------------
//
//   Permission:
//
//      Lattice SG Pte. Ltd. grants permission to use this code
//      pursuant to the terms of the Lattice Reference Design License Agreement.
//
//
//   Disclaimer:
//
//      This VHDL or Verilog source code is intended as a design reference
//      which illustrates how these types of functions can be implemented.
//      It is the user's responsibility to verify their design for
//      consistency and functionality through the use of formal
//      verification methods.  Lattice provides no warranty
//      regarding the use or functionality of this code.
//
// -----------------------------------------------------------------------------
//
//                  Lattice SG Pte. Ltd.
//                  101 Thomson Road, United Square #07-02
//                  Singapore 307591
//
//
//                  TEL: 1-800-Lattice (USA and Canada)
//                       +65-6631-2000 (Singapore)
//                       +1-503-268-8001 (other locations)
//
//                  web: http://www.latticesemi.com/
//                  email: techsupport@latticesemi.com
//
// -----------------------------------------------------------------------------
//
// =============================================================================
//                         FILE DETAILS
// Project               :
// File                  : tb_top_merged.sv
// Title                 :
// Dependencies          :
// Description           : Unified testbench for SGDMAC supporting Certus Pro NX, Certus NX, and Avant device families
// =============================================================================
//                        REVISION HISTORY
// Version               : 2.3.0.
// Author(s)             :
// Mod. Date             :
// Changes Made          : Merged device-specific testbenches into unified module
//                         Added support for independent clock domains for AXI-S Transmitter and Receiver
//                         Added support for APB based interface testing on Hardware
// =============================================================================

`timescale 1ns/1ps
module tb_top #(
    parameter SIM = 1
);

    `include "dut_params.v" //DEVICE_FAMILY, CSR_ACCESS_INTF, XCLK_ENABLE and other paramters defined in this radiant generated file.
    logic    rstn_usr;
    logic    test_fail;
    logic    test_done;
    logic    data_mismatch;

    // Clock and reset signals
    logic clk_150MHz, clk_320MHz;
    logic clk_100MHz, clk_125MHz, clk_200MHz;
    logic pll_lock;
    logic pll_rstn;
    logic ref_clk;
    
    logic clk, rstn;
    logic axil_clk; 
    logic axil_rstn;
    logic m_axis_clk;
    logic m_axis_rstn;
    logic s_axis_clk;	
    logic s_axis_rstn;
    logic axi_mm_clk;
    logic axi_mm_rstn;
    logic apb_pclk_i;
    logic apb_presetn_i;

    
    GSR GSR_INST(.GSR_N(rstn_usr),.CLK(clk));

    // Device-specific clock generation
    generate
        if (DEVICE_FAMILY == "LAV-AT") begin : g_avant_clocks
            // Avant: 320MHz oscillator → PLL → 100MHz/125MHz/200MHz
            clk_osc_avant oscillator_320MHz(.en_i(1'b1), .clk_sel_i(1'b1), .clk_out_o(clk_320MHz));
            pll_avant pll_avant_inst(.rstn_i(pll_rstn), .clki_i(clk_320MHz), .lock_o(pll_lock),
                                    .clkop_o(clk_100MHz), .clkos_o(clk_125MHz), .clkos2_o(clk_200MHz));
            
            assign ref_clk = clk_320MHz;
            assign axi_mm_clk = clk_200MHz;  // High performance for Avant
            
        end else begin : g_certus_clocks  // Both Certus Pro NX and Certus NX
            // Certus: 150MHz oscillator → PLL → 100MHz/125MHz
            clk_osc oscillator_150MHz(.hf_out_en_i(1'b1), .hf_clk_out_o(clk_150MHz));
            phase_locked_loop_component pll_100MHz_and_125MHz(.clki_i(clk_150MHz), .rstn_i(pll_rstn),
                                                             .clkop_o(clk_100MHz), .clkos_o(clk_125MHz), .lock_o(pll_lock));
            
            assign ref_clk = clk_150MHz;
            assign axi_mm_clk = clk_100MHz;  // Standard performance for Certus
        end
    endgenerate

    // Common clock assignments
    assign axil_clk     = clk_100MHz;
    assign m_axis_clk   = clk_125MHz;
    assign s_axis_clk   = clk_125MHz;
    assign apb_pclk_i   = clk_100MHz;
    assign clk          = clk_125MHz;

    // Reset synchronization - PLL reset generation
    logic pll_rstn_meta;
    always @(posedge ref_clk or negedge rstn)
    begin 
        if (~rstn) 
        begin 
            pll_rstn_meta <= 1'b0;
            pll_rstn <= 1'b0;
        end 
        else 
        begin 
            pll_rstn_meta <= 1'b1;
            pll_rstn <= pll_rstn_meta;
        end 
    end    

    // Clock domain reset generation - waits for PLL lock before deasserting
    logic axil_rstn_meta;
    always @(posedge axil_clk or negedge rstn)
    begin 
        if (~rstn || ~pll_lock) 
        begin 
            axil_rstn_meta <= 1'b0;
            axil_rstn <= 1'b0;
        end 
        else 
        begin 
            axil_rstn_meta <= 1'b1;
            axil_rstn <= axil_rstn_meta;
        end 
    end    
    
    logic apb_rstn_meta;
    always @(posedge apb_pclk_i or negedge rstn)
    begin 
        if (~rstn || ~pll_lock) 
        begin 
            apb_rstn_meta <= 1'b0;
            apb_presetn_i <= 1'b0;
        end 
        else 
        begin 
            apb_rstn_meta <= 1'b1;
            apb_presetn_i <= apb_rstn_meta;
        end 
    end 
    
    logic axi_mm_rstn_meta;
    always @(posedge axi_mm_clk or negedge rstn)
    begin 
        if (~rstn || ~pll_lock) 
        begin 
            axi_mm_rstn_meta <= 1'b0;
            axi_mm_rstn <= 1'b0;
        end 
        else 
        begin 
            axi_mm_rstn_meta <= 1'b1;
            axi_mm_rstn <= axi_mm_rstn_meta;
        end 
    end
    
    logic s_axis_rstn_meta;
    always @(posedge s_axis_clk or negedge rstn)
    begin 
        if (~rstn || ~pll_lock) 
        begin 
            s_axis_rstn_meta <= 1'b0;
            s_axis_rstn <= 1'b0;
        end 
        else 
        begin 
            s_axis_rstn_meta <= 1'b1;
            s_axis_rstn <= s_axis_rstn_meta;
        end 
    end
    
    logic m_axis_rstn_meta;
    always @(posedge m_axis_clk or negedge rstn)
    begin 
        if (~rstn || ~pll_lock) 
        begin 
            m_axis_rstn_meta <= 1'b0;
            m_axis_rstn <= 1'b0;
        end 
        else 
        begin 
            m_axis_rstn_meta <= 1'b1;
            m_axis_rstn <= m_axis_rstn_meta;
        end 
    end

    // Initialize reset for simulation
    initial begin
        rstn_usr = 1'b0;
        #100ns;
        rstn_usr = 1'b1;
    end

    // Debounce module for button based reset
    debounce # (
        .SIM   (SIM)
    ) debounce_inst (
        .clk      (ref_clk),
        .pb_in_n  (rstn_usr),
        .pb_out   (rstn)
    );

    // =============================================================================
    // Local Parameter
    // =============================================================================

    localparam XFER_BUFF_SIZE   = 1024;
    localparam NUM_LOOP         = 2;        // Number of S2MM->MM2S loopback cycle

    // =============================================================================
    // To separate S2MM BD and MM2S BD addressing, This ED must always use
    // BD_S2MM_BASE = 32'h00000000 and BD_MM2S_BASE = 32'h80000000
    // =============================================================================
    localparam BD_S2MM_BASE     = 32'h00000000;
    localparam BD_MM2S_BASE     = 32'h80000000;

    // =============================================================================
    // Signal Declaration
    // =============================================================================
    //--------------------------------------------------------------------------------------
    // AXI4L Interface Signal
    //--------------------------------------------------------------------------------------
    logic [AXIL_AWIDTH-1:0]         s_axil_awaddr_i;
    logic                           s_axil_awvalid_i;
    logic                           s_axil_awready_o;
    logic [2:0]                     s_axil_awprot_i;
    logic [AXIL_DWIDTH-1:0]         s_axil_wdata_i;
    logic [AXIL_DWIDTH/8-1:0]       s_axil_wstrb_i;
    logic                           s_axil_wvalid_i;
    logic                           s_axil_wready_o;
    logic [1:0]                     s_axil_bresp_o;
    logic                           s_axil_bvalid_o;
    logic                           s_axil_bready_i;
    logic [AXIL_AWIDTH-1:0]         s_axil_araddr_i;
    logic                           s_axil_arvalid_i;
    logic                           s_axil_arready_o;
    logic [2:0]                     s_axil_arprot_i;
    logic [AXIL_DWIDTH-1:0]         s_axil_rdata_o;
    logic [1:0]                     s_axil_rresp_o;
    logic                           s_axil_rvalid_o;
    logic                           s_axil_rready_i;
    
    //--------------------------------------------------------------------------------------
    // APB Interface Signal
    //--------------------------------------------------------------------------------------
    logic [APB_DWIDTH-1:0] 			s_apb_pwdata_i;	
    logic [APB_AWIDTH-1:0] 			s_apb_paddr_i;
    logic [APB_DWIDTH/8-1:0]		s_apb_pstrb_i;
    logic 				 			s_apb_psel_i;
    logic 				 			s_apb_penable_i;
    logic 				 			s_apb_pwrite_i;
    logic [APB_DWIDTH-1:0] 			s_apb_prdata_o;
    logic 							s_apb_pready_o;
    logic 							s_apb_pslverr_o;
    
    //--------------------------------------------------------------------------------------
    // AXI4 MM Slave Interface Signal
    //--------------------------------------------------------------------------------------
    logic [AXI_ID_WIDTH-1:0]        m_axi_s2mm_awid_o;
    logic [3:0]                     m_axi_s2mm_awregion_o;
    logic [7:0]                     m_axi_s2mm_awlen_o;
    logic [2:0]                     m_axi_s2mm_awsize_o;
    logic [1:0]                     m_axi_s2mm_awburst_o;
    logic                           m_axi_s2mm_awlock_o;
    logic [3:0]                     m_axi_s2mm_awcache_o;
    logic [3:0]                     m_axi_s2mm_awqos_o;
    logic                           m_axi_s2mm_wlast_o;
    logic [AXI_ID_WIDTH-1:0]        m_axi_s2mm_bid_i;
    logic [AXI_AWIDTH-1:0]          m_axi_s2mm_awaddr_o;
    logic                           m_axi_s2mm_awvalid_o;
    logic                           m_axi_s2mm_awready_i;
    logic [2:0]                     m_axi_s2mm_awprot_o;
    logic [AXI_DWIDTH-1:0]          m_axi_s2mm_wdata_o;
    logic [AXI_DWIDTH/8-1:0]        m_axi_s2mm_wstrb_o;
    logic                           m_axi_s2mm_wvalid_o;
    logic                           m_axi_s2mm_wready_i;
    logic [1:0]                     m_axi_s2mm_bresp_i;
    logic                           m_axi_s2mm_bvalid_i;
    logic                           m_axi_s2mm_bready_o;
    logic [AXI_ID_WIDTH-1:0]        m_axi_mm2s_arid_o;
    logic [3:0]                     m_axi_mm2s_arregion_o;
    logic [7:0]                     m_axi_mm2s_arlen_o;
    logic [2:0]                     m_axi_mm2s_arsize_o;
    logic [1:0]                     m_axi_mm2s_arburst_o;
    logic                           m_axi_mm2s_arlock_o;
    logic [3:0]                     m_axi_mm2s_arcache_o;
    logic [3:0]                     m_axi_mm2s_arqos_o;
    logic [AXI_ID_WIDTH-1:0]        m_axi_mm2s_rid_i;
    logic                           m_axi_mm2s_rlast_i;
    logic [AXI_AWIDTH-1:0]          m_axi_mm2s_araddr_o;
    logic                           m_axi_mm2s_arvalid_o;
    logic                           m_axi_mm2s_arready_i;
    logic [2:0]                     m_axi_mm2s_arprot_o;
    logic [AXI_DWIDTH-1:0]          m_axi_mm2s_rdata_i;
    logic [1:0]                     m_axi_mm2s_rresp_i;
    logic                           m_axi_mm2s_rvalid_i;
    logic                           m_axi_mm2s_rready_o;
    //--------------------------------------------------------------------------------------
    // Descriptor AXI-MM Signals
    //--------------------------------------------------------------------------------------
    logic [AXI_ID_WIDTH-1:0]        m_axi_bd_arid_o;
    logic [BD_AWIDTH-1:0]           m_axi_bd_araddr_o;
    logic [3:0]                     m_axi_bd_arregion_o;
    logic [7:0]                     m_axi_bd_arlen_o;
    logic [2:0]                     m_axi_bd_arsize_o;
    logic [1:0]                     m_axi_bd_arburst_o;
    logic                           m_axi_bd_arlock_o;
    logic [3:0]                     m_axi_bd_arcache_o;
    logic [2:0]                     m_axi_bd_arprot_o;
    logic [3:0]                     m_axi_bd_arqos_o;
    logic                           m_axi_bd_arvalid_o;
    logic                           m_axi_bd_arready_i;
    logic [AXI_ID_WIDTH-1:0]        m_axi_bd_rid_i;
    logic [BD_DWIDTH-1:0]           m_axi_bd_rdata_i;
    logic [1:0]                     m_axi_bd_rresp_i;
    logic                           m_axi_bd_rlast_i;
    logic                           m_axi_bd_rvalid_i;
    logic                           m_axi_bd_rready_o;
    logic [AXI_ID_WIDTH-1:0]        m_axi_bd_awid_o;
    logic [3:0]                     m_axi_bd_awregion_o;
    logic [7:0]                     m_axi_bd_awlen_o;
    logic [2:0]                     m_axi_bd_awsize_o;
    logic [1:0]                     m_axi_bd_awburst_o;
    logic                           m_axi_bd_awlock_o;
    logic [3:0]                     m_axi_bd_awcache_o;
    logic [3:0]                     m_axi_bd_awqos_o;
    logic                           m_axi_bd_wlast_o;
    logic [AXI_ID_WIDTH-1:0]        m_axi_bd_bid_i;
    logic [BD_AWIDTH-1:0]           m_axi_bd_awaddr_o;
    logic                           m_axi_bd_awvalid_o;
    logic                           m_axi_bd_awready_i;
    logic [2:0]                     m_axi_bd_awprot_o;
    logic [BD_DWIDTH-1:0]           m_axi_bd_wdata_o;
    logic [BD_AWIDTH/8-1:0]         m_axi_bd_wstrb_o;
    logic                           m_axi_bd_wvalid_o;
    logic                           m_axi_bd_wready_i;
    logic [1:0]                     m_axi_bd_bresp_i;
    logic                           m_axi_bd_bvalid_i;
    logic                           m_axi_bd_bready_o;
    ////--------------------------------------------------------------------------------------
    //// AXI4Stream Interface Signal
    ////--------------------------------------------------------------------------------------
    logic                           rx_axis_s2mm_tvalid_i;
    logic [TDATA_WIDTH-1:0]         rx_axis_s2mm_tdata_i;
    logic [(TDATA_WIDTH/8)-1:0]     rx_axis_s2mm_tkeep_i;
    logic                           rx_axis_s2mm_tlast_i;
    logic [TID_WIDTH-1:0]           rx_axis_s2mm_tid_i;
    logic [TDEST_WIDTH-1:0]         rx_axis_s2mm_tdest_i;
    logic                           rx_axis_s2mm_tready_o;
    logic                           tx_axis_mm2s_tready_i;
    logic                           tx_axis_mm2s_tvalid_o;
    logic [TDATA_WIDTH-1:0]         tx_axis_mm2s_tdata_o;
    logic [(TDATA_WIDTH/8)-1:0]     tx_axis_mm2s_tkeep_o;
    logic                           tx_axis_mm2s_tlast_o;
    logic [TID_WIDTH-1:0]           tx_axis_mm2s_tid_o;
    logic [TDEST_WIDTH-1:0]         tx_axis_mm2s_tdest_o;
    logic                           s2mm_xfer_cmpl_irq_o;
    logic                           mm2s_xfer_cmpl_irq_o;
    
    logic 							ed_axis_tx_clk;
    logic 							ed_axis_tx_rstn;
    logic 							ed_axis_rx_clk;
    logic 							ed_axis_rx_rstn;
    logic 							ed_axi_mem_clk;
    logic 							ed_axi_mem_rstn;
    
    // Combinatorial logic to switch the clock drivers to the ED modules based on whether the XCLK_ENABLE parameter has been enabled or otherwise.
    always_comb begin
        if (XCLK_ENABLE=="ENABLE") begin
            ed_axis_tx_clk	=	m_axis_clk;
            ed_axis_tx_rstn	=	m_axis_rstn;
            ed_axis_rx_clk	=	s_axis_clk;
            ed_axis_rx_rstn	=	s_axis_rstn;
            ed_axi_mem_clk	=	axi_mm_clk;
            ed_axi_mem_rstn	=	axi_mm_rstn;
        end else begin
            ed_axis_tx_clk	=	clk;
            ed_axis_tx_rstn	=	rstn;
            ed_axis_rx_clk	=	clk;
            ed_axis_rx_rstn	=	rstn;
            ed_axi_mem_clk	=	clk;
            ed_axi_mem_rstn	=	rstn;
        end
    end
    
    // =============================================================================
    // Top level instantiations for SGMDA IP core
    // =============================================================================
    `include "dut_inst.v"

    // =============================================================================
    // SGDMA Example Design Component.
    // All sgmda_ed_* modules are designed to demonstrate SGDMA ED.
    // They are not meant for production purpose.
    // =============================================================================
    // sgdma_ed_axil_m will initiate AXI4-L cycle to configure SGDMA CSR.
    // BD Addressing are fixed as defined in localparam.
    // =============================================================================
    generate
    if (CSR_ACCESS_INTF=="APB") begin
    
        sgdma_ed_apb_m #(
            .NUM_LOOP           (NUM_LOOP),
            .ADDR_WIDTH         (AXIL_AWIDTH),
            .DATA_WIDTH         (AXIL_DWIDTH)
        ) u_sgdma_ed_apb_m (
            .pclk               (apb_pclk_i),
            .presetn            (apb_presetn_i & pll_lock),
            .m_apb_pwdata_o		(s_apb_pwdata_i),		
            .m_apb_paddr_o		(s_apb_paddr_i),
            .m_apb_pstrb_o		(s_apb_pstrb_i),
            .m_apb_psel_o		(s_apb_psel_i),
            .m_apb_penable_o	(s_apb_penable_i),
            .m_apb_pwrite_o		(s_apb_pwrite_i),		
            .m_apb_prdata_i		(s_apb_prdata_o),
            .m_apb_pready_i		(s_apb_pready_o),
            .m_apb_pslverr_i	(s_apb_pslverr_o),
            .s2mm_irq_i         (s2mm_xfer_cmpl_irq_o),
            .mm2s_irq_i         (mm2s_xfer_cmpl_irq_o)
        );
        
        assign s_axil_awaddr_i    = {AXIL_AWIDTH{1'b0}};
        assign s_axil_awvalid_i   = 1'b0;
        assign s_axil_awprot_i    = 3'b0;
        assign s_axil_wdata_i     = {AXIL_DWIDTH{1'b0}};
        assign s_axil_wstrb_i     = {(AXIL_DWIDTH/8){1'b0}};
        assign s_axil_wvalid_i    = 1'b0;
        assign s_axil_bready_i    = 1'b0;
        assign s_axil_araddr_i    = {AXIL_AWIDTH{1'b0}};
        assign s_axil_arvalid_i   = 1'b0;
        assign s_axil_arprot_i    = 3'b0;
        assign s_axil_rready_i    = 1'b0;		
        
    end else begin
    
        sgdma_ed_axil_m #(
            .NUM_LOOP           (NUM_LOOP),
            .ADDR_WIDTH         (AXIL_AWIDTH),
            .DATA_WIDTH         (AXIL_DWIDTH)
        ) u_sgdma_ed_axil_m (
            .aclk               (axil_clk),
            .aresetn            (axil_rstn & pll_lock),
            .m_axil_awaddr_o    (s_axil_awaddr_i),
            .m_axil_awvalid_o   (s_axil_awvalid_i),
            .m_axil_awready_i   (s_axil_awready_o),
            .m_axil_awprot_o    (s_axil_awprot_i),
            .m_axil_wdata_o     (s_axil_wdata_i),
            .m_axil_wstrb_o     (s_axil_wstrb_i),
            .m_axil_wvalid_o    (s_axil_wvalid_i),
            .m_axil_wready_i    (s_axil_wready_o),
            .m_axil_bresp_i     (s_axil_bresp_o),
            .m_axil_bvalid_i    (s_axil_bvalid_o),
            .m_axil_bready_o    (s_axil_bready_i),
            .m_axil_araddr_o    (s_axil_araddr_i),
            .m_axil_arvalid_o   (s_axil_arvalid_i),
            .m_axil_arready_i   (s_axil_arready_o),
            .m_axil_arprot_o    (s_axil_arprot_i),
            .m_axil_rdata_i     (s_axil_rdata_o),
            .m_axil_rresp_i     (s_axil_rresp_o),
            .m_axil_rvalid_i    (s_axil_rvalid_o),
            .m_axil_rready_o    (s_axil_rready_i),
            .s2mm_irq_i         (s2mm_xfer_cmpl_irq_o),
            .mm2s_irq_i         (mm2s_xfer_cmpl_irq_o)
        );
        
        assign s_apb_pwdata_i	={APB_DWIDTH{1'b0}};	
        assign s_apb_paddr_i	={APB_AWIDTH{1'b0}};
        assign s_apb_pstrb_i	=1'b0;
        assign s_apb_psel_i		=1'b0;
        assign s_apb_penable_i	=1'b0;
        assign s_apb_pwrite_i	=1'b0;

    end
    endgenerate

    // =============================================================================
    // sgdma_ed_axis_tx will stream #AXIS_LEN of TDATA to SGDMA.
    // AXIS_LEN must aligned to the TDATA_WIDTH.
    // Eg. if TDATA_WIDTH = 32, AXIS_LEN must be in full DW.
    // =============================================================================
    sgdma_ed_axis_tx #(
        .AXIS_LEN           (XFER_BUFF_SIZE),         //Number of bytes
        .TID_WIDTH          (TID_WIDTH),
        .TDEST_WIDTH        (TDEST_WIDTH),
        .TDATA_WIDTH        (TDATA_WIDTH)
    ) u_sgdma_ed_axis_tx ( 
        .aclk               (ed_axis_tx_clk),
        .aresetn            (ed_axis_rx_rstn),
        .m_axis_tready_i    (rx_axis_s2mm_tready_o),
        .m_axis_tvalid_o    (rx_axis_s2mm_tvalid_i),
        .m_axis_tdata_o     (rx_axis_s2mm_tdata_i),
        .m_axis_tkeep_o     (rx_axis_s2mm_tkeep_i),
        .m_axis_tlast_o     (rx_axis_s2mm_tlast_i),
        .m_axis_tid_o       (rx_axis_s2mm_tid_i),
        .m_axis_tdest_o     (rx_axis_s2mm_tdest_i)
    );

    // =============================================================================
    // sgdma_ed_axis_rx will receive TDATA from MM2S data streaming and compare
    // with MM2S TDATA.
    // compare_fail is live indication to data mismatch
    // =============================================================================
    sgdma_ed_axis_rx #(
        .NUM_LOOP           (NUM_LOOP),
        .TDATA_WIDTH        (TDATA_WIDTH),
        .FIFO_DEPTH         (XFER_BUFF_SIZE),
        .DEBUG_DATA_TRACE   (1)
    ) u_sgdma_ed_axis_rx (
        .aclk               (ed_axis_rx_clk),
        .aresetn            (ed_axis_rx_rstn),
        .axis_mm2s_tready   (tx_axis_mm2s_tready_i),
        .axis_mm2s_tvalid   (tx_axis_mm2s_tvalid_o),
        .axis_mm2s_tdata    (tx_axis_mm2s_tdata_o),
        .axis_mm2s_tkeep    (tx_axis_mm2s_tkeep_o),
        .axis_mm2s_tlast    (tx_axis_mm2s_tlast_o),
        .axis_s2mm_tvalid   (rx_axis_s2mm_tvalid_i),
        .axis_s2mm_tdata    (rx_axis_s2mm_tdata_i),
        .axis_s2mm_tkeep    (rx_axis_s2mm_tkeep_i),
        .axis_s2mm_tlast    (rx_axis_s2mm_tlast_i),
        .axis_s2mm_tready   (rx_axis_s2mm_tready_o),
        .compare_fail       (data_mismatch)
    );

    // =============================================================================
    // u_sgdma_ed_axi_mem is to act as Data Memory to store AXI-MM Data transfer.
    // =============================================================================
    sgdma_ed_axi_mem #(
        .ADDR_WIDTH         (AXI_AWIDTH),
        .DATA_WIDTH         (AXI_DWIDTH),
        .ID_WIDTH           (AXI_ID_WIDTH),
        .MEM_DEPTH          (XFER_BUFF_SIZE),
        .INIT_MODE          (0)
    ) u_sgdma_ed_axi_mem (
        .aclk               (ed_axi_mem_clk),
        .aresetn            (ed_axi_mem_rstn),
        .s_axi_awid         (m_axi_s2mm_awid_o),
        .s_axi_awaddr       (m_axi_s2mm_awaddr_o),
        .s_axi_awregion     (m_axi_s2mm_awregion_o),
        .s_axi_awlen        (m_axi_s2mm_awlen_o),
        .s_axi_awsize       (m_axi_s2mm_awsize_o),
        .s_axi_awburst      (m_axi_s2mm_awburst_o),
        .s_axi_awlock       (m_axi_s2mm_awlock_o),
        .s_axi_awcache      (m_axi_s2mm_awcache_o),
        .s_axi_awprot       (m_axi_s2mm_awprot_o),
        .s_axi_awqos        (m_axi_s2mm_awqos_o),
        .s_axi_awvalid      (m_axi_s2mm_awvalid_o),
        .s_axi_awready      (m_axi_s2mm_awready_i),
        .s_axi_wdata        (m_axi_s2mm_wdata_o),
        .s_axi_wstrb        (m_axi_s2mm_wstrb_o),
        .s_axi_wlast        (m_axi_s2mm_wlast_o),
        .s_axi_wvalid       (m_axi_s2mm_wvalid_o),
        .s_axi_wready       (m_axi_s2mm_wready_i),
        .s_axi_bid          (m_axi_s2mm_bid_i),
        .s_axi_bresp        (m_axi_s2mm_bresp_i),
        .s_axi_bvalid       (m_axi_s2mm_bvalid_i),
        .s_axi_bready       (m_axi_s2mm_bready_o),
        .s_axi_arid         (m_axi_mm2s_arid_o),
        .s_axi_araddr       (m_axi_mm2s_araddr_o),
        .s_axi_arregion     (m_axi_mm2s_arregion_o),
        .s_axi_arlen        (m_axi_mm2s_arlen_o),
        .s_axi_arsize       (m_axi_mm2s_arsize_o),
        .s_axi_arburst      (m_axi_mm2s_arburst_o),
        .s_axi_arlock       (m_axi_mm2s_arlock_o),
        .s_axi_arcache      (m_axi_mm2s_arcache_o),
        .s_axi_arprot       (m_axi_mm2s_arprot_o),
        .s_axi_arqos        (m_axi_mm2s_arqos_o),
        .s_axi_arvalid      (m_axi_mm2s_arvalid_o),
        .s_axi_arready      (m_axi_mm2s_arready_i),
        .s_axi_rid          (m_axi_mm2s_rid_i),
        .s_axi_rdata        (m_axi_mm2s_rdata_i),
        .s_axi_rresp        (m_axi_mm2s_rresp_i),
        .s_axi_rlast        (m_axi_mm2s_rlast_i),
        .s_axi_rvalid       (m_axi_mm2s_rvalid_i),
        .s_axi_rready       (m_axi_mm2s_rready_o)
    );

    // =============================================================================
    // u_sgdma_ed_axi_bd_mem is to act as BD Data Memory.
    // =============================================================================
    sgdma_ed_axi_mem #(
        .ADDR_WIDTH         (BD_AWIDTH),
        .DATA_WIDTH         (BD_DWIDTH),
        .ID_WIDTH           (AXI_ID_WIDTH),
        .MEM_DEPTH          (16),               // in Bytes. 1 BD = 16 bytes
        .INIT_MODE          (1),
        .S2MM_BASE          (BD_S2MM_BASE),
        .MM2S_BASE          (BD_MM2S_BASE),
        .BD_BUFF_SIZE       (XFER_BUFF_SIZE)    // Buffer Transfer Size in Byte
    ) u_sgdma_ed_axi_bd_mem (
        .aclk               (ed_axi_mem_clk),
        .aresetn            (ed_axi_mem_rstn),
        .s_axi_awid         (m_axi_bd_awid_o),
        .s_axi_awaddr       (m_axi_bd_awaddr_o),
        .s_axi_awregion     (m_axi_bd_awregion_o),
        .s_axi_awlen        (m_axi_bd_awlen_o),
        .s_axi_awsize       (m_axi_bd_awsize_o),
        .s_axi_awburst      (m_axi_bd_awburst_o),
        .s_axi_awlock       (m_axi_bd_awlock_o),
        .s_axi_awcache      (m_axi_bd_awcache_o),
        .s_axi_awprot       (m_axi_bd_awprot_o),
        .s_axi_awqos        (m_axi_bd_awqos_o),
        .s_axi_awvalid      (m_axi_bd_awvalid_o),
        .s_axi_awready      (m_axi_bd_awready_i),
        .s_axi_wdata        (m_axi_bd_wdata_o),
        .s_axi_wstrb        (m_axi_bd_wstrb_o),
        .s_axi_wlast        (m_axi_bd_wlast_o),
        .s_axi_wvalid       (m_axi_bd_wvalid_o),
        .s_axi_wready       (m_axi_bd_wready_i),
        .s_axi_bid          (m_axi_bd_bid_i),
        .s_axi_bresp        (m_axi_bd_bresp_i),
        .s_axi_bvalid       (m_axi_bd_bvalid_i),
        .s_axi_bready       (m_axi_bd_bready_o),
        .s_axi_arid         (m_axi_bd_arid_o),
        .s_axi_araddr       (m_axi_bd_araddr_o),
        .s_axi_arregion     (m_axi_bd_arregion_o),
        .s_axi_arlen        (m_axi_bd_arlen_o),
        .s_axi_arsize       (m_axi_bd_arsize_o),
        .s_axi_arburst      (m_axi_bd_arburst_o),
        .s_axi_arlock       (m_axi_bd_arlock_o),
        .s_axi_arcache      (m_axi_bd_arcache_o),
        .s_axi_arprot       (m_axi_bd_arprot_o),
        .s_axi_arqos        (m_axi_bd_arqos_o),
        .s_axi_arvalid      (m_axi_bd_arvalid_o),
        .s_axi_arready      (m_axi_bd_arready_i),
        .s_axi_rid          (m_axi_bd_rid_i),
        .s_axi_rdata        (m_axi_bd_rdata_i),
        .s_axi_rresp        (m_axi_bd_rresp_i),
        .s_axi_rlast        (m_axi_bd_rlast_i),
        .s_axi_rvalid       (m_axi_bd_rvalid_i),
        .s_axi_rready       (m_axi_bd_rready_o)
    );
    
    // For simulation only
    // -----------------------------------------------------------------------------------------------
    // Test Done
    // -----------------------------------------------------------------------------------------------
    logic [3:0] test_count;
    
    always_ff @ (posedge ed_axis_tx_clk or negedge ed_axis_tx_rstn)
    begin
        if (~ed_axis_tx_rstn)
        begin
            test_count <= 4'd0;
            test_done <= 1'b0;
            test_fail <= 1'b0;
        end
        else
        begin
            test_count <= (tx_axis_mm2s_tlast_o & tx_axis_mm2s_tvalid_o) ? test_count + 4'd1 : test_count;
            test_done <= (test_count == NUM_LOOP) ? 1'b1 : 1'b0;
            test_fail <= data_mismatch ? 1'b1 : test_fail;
        end
    end

    always @(data_mismatch)
    begin
        if (data_mismatch == 1'b1)
            $display("[Error] Data Mismatch at Time: %t ", $time);
    end

    always @(test_done)
    begin
        if (test_done == 1'b1)
        begin
            if (test_fail == 1'b1)
            begin
                $display("---------------------------------------");
                $display("------------- Test Failed -------------");
                $display("---------------------------------------");
            end
            else
            begin
                $display("---------------------------------------");
                $display("------------- SIMULATION PASSED -------------");
                $display("---------------------------------------");
            end
            $stop;
        end
    end

endmodule