// =============================================================================
// >>>>>>>>>>>>>>>>>>>>>>>>> COPYRIGHT NOTICE <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
// -----------------------------------------------------------------------------
//   Copyright (c) 2020 by Lattice Semiconductor Corporation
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
//                  web: http://www.latticesemi.com/244

//                  email: techsupport@latticesemi.com
//
// -----------------------------------------------------------------------------


//===============================================================================
// Filename    : measure_trn.sv
// Description : Measures the training time and capture it in reveal.
// Date Created: 
// Revision    :
// Author      :
// Lattice Semiconductor Corporation Confidential and Proprietary
//===============================================================================

module measure_trn (
  input        pclk_i    ,
  input        preset_n_i,

  input [15:0] debug_code
);

localparam        INIT_CNTR_WIDTH        = 22;
localparam        CBT_CNTR_WIDTH         = 22;
localparam        WRLVL_CNTR_WIDTH       = 16;
localparam        PHYVREF_CNTR_WIDTH     = 22;
localparam        RBL_CNTR_WIDTH         = 16;
localparam        DRAMVREF_CNTR_WIDTH    = 22;
localparam        WBL_CNTR_WIDTH         = 16;
localparam        SCL_CNTR_WIDTH         = 16;
localparam        VREF2D_CNTR_WIDTH      = 32;
localparam        BLTS_CNTR_WIDTH        = 32;
localparam        ALL_TRN_CNTR_WIDTH     = 36;

localparam [15:0] CODE_START_TRN_ENGINE  = 16'h1070;
localparam [15:0] CODE_INIT_CFC_1ST      = 16'h1071;
localparam [15:0] CODE_INIT_RST_DONE     = 16'h1072;
localparam [15:0] CODE_INIT_CKE_DONE     = 16'h1073;
localparam [15:0] CODE_INIT_ZQ_DONE      = 16'h1074;  // End of DRAM initialization
localparam [15:0] CODE_CBT_DONE          = 16'h1075;
localparam [15:0] CODE_WRLVL_DONE        = 16'h1076;
localparam [15:0] CODE_PHY_VREF_DQ_DONE  = 16'h1077;
localparam [15:0] CODE_RD_BIT_LVL_DONE   = 16'h1078;
localparam [15:0] CODE_DRAM_VREF_DQ_DONE = 16'h1079;
localparam [15:0] CODE_WR_BIT_LVL_DONE   = 16'h107A;
localparam [15:0] CODE_SCL_DONE          = 16'h107B;
localparam [15:0] CODE_BLTS_RD_DONE      = 16'h107C;
localparam [15:0] CODE_BLTS_WR_DONE      = 16'h107D;
localparam [15:0] CODE_2D_VREF_DONE      = 16'h107E;
localparam [15:0] CODE_TRN_DONE          = 16'h107F; // Training done


logic [15:0] debug_code_r     ;
logic        start_te_r       ;
logic        mem_init_done_r  ;
logic        init_rst_done_r  ;
logic        init_cke_done_r  ;
logic        cbt_done_r       ;
logic        wrlvl_done_r     ;
logic        phy_vref_done_r  ;
logic        rd_bit_lvl_done_r;
logic        dram_vref_done_r ;
logic        wr_bit_lvl_done_r;
logic        scl_done_r       ;
logic        vref_2d_done_r   ;
logic        blts_rd_done_r   ;
logic        blts_wr_done_r   ;
logic        all_trn_done_r   ;

logic  [INIT_CNTR_WIDTH    -1:0] rvl_cke_cnt_r      ;
logic  [INIT_CNTR_WIDTH    -1:0] rvl_init_cnt_r     ;
logic  [CBT_CNTR_WIDTH     -1:0] rvl_cbt_cnt_r      ;
logic  [WRLVL_CNTR_WIDTH   -1:0] rvl_wrlvl_cnt_r    ;
logic  [PHYVREF_CNTR_WIDTH -1:0] rvl_phy_vref_cnt_r ;
logic  [RBL_CNTR_WIDTH     -1:0] rvl_rdblvl_cnt_r   ;
logic  [DRAMVREF_CNTR_WIDTH-1:0] rvl_dram_vref_cnt_r;
logic  [WBL_CNTR_WIDTH     -1:0] rvl_wrblvl_cnt_r   ;
logic  [SCL_CNTR_WIDTH     -1:0] rvl_scl_cnt_r      ;
logic  [VREF2D_CNTR_WIDTH  -1:0] rvl_vref2d_cnt_r   ;
logic  [BLTS_CNTR_WIDTH    -1:0] rvl_blts_rd_cnt_r  ;
logic  [BLTS_CNTR_WIDTH    -1:0] rvl_blts_wr_cnt_r  ;
logic  [ALL_TRN_CNTR_WIDTH -1:0] rvl_all_trn_cnt_r  ;

logic        rvl_start_te_r       ;
logic        rvl_mem_init_done_r  ;
logic        rvl_init_rst_done_r  ;
logic        rvl_init_cke_done_r  ;
logic        rvl_cbt_done_r       ;
logic        rvl_wrlvl_done_r     ;
logic        rvl_phy_vref_done_r  ;
logic        rvl_rd_bit_lvl_done_r;
logic        rvl_dram_vref_done_r ;
logic        rvl_wr_bit_lvl_done_r;
logic        rvl_scl_done_r       ;
logic        rvl_vref_2d_done_r   ;
logic        rvl_blts_rd_done_r   ;
logic        rvl_blts_wr_done_r   ;
logic        rvl_all_trn_done_r   ;


always_ff@(posedge pclk_i or negedge preset_n_i) begin
  if (!preset_n_i) begin
    debug_code_r      <= 16'h000;
	start_te_r        <= 1'b0;
	mem_init_done_r   <= 1'b0;
    init_rst_done_r   <= 1'b0;
    init_cke_done_r   <= 1'b0;
    cbt_done_r        <= 1'b0;
    wrlvl_done_r      <= 1'b0;
    phy_vref_done_r   <= 1'b0;
    rd_bit_lvl_done_r <= 1'b0;
    dram_vref_done_r  <= 1'b0;
    wr_bit_lvl_done_r <= 1'b0;
    scl_done_r        <= 1'b0;
    vref_2d_done_r    <= 1'b0;
	blts_rd_done_r    <= 1'b0;
    blts_wr_done_r    <= 1'b0;
	all_trn_done_r    <= 1'b0;
  end
  else begin
    debug_code_r      <= debug_code;
	start_te_r        <= debug_code_r == CODE_START_TRN_ENGINE;
    init_rst_done_r   <= debug_code_r == CODE_INIT_RST_DONE;
    init_cke_done_r   <= debug_code_r == CODE_INIT_CKE_DONE;
	mem_init_done_r   <= debug_code_r == CODE_INIT_ZQ_DONE;
	cbt_done_r        <= debug_code_r == CODE_CBT_DONE;
	wrlvl_done_r      <= debug_code_r == CODE_WRLVL_DONE;
	phy_vref_done_r   <= debug_code_r == CODE_PHY_VREF_DQ_DONE;
	rd_bit_lvl_done_r <= debug_code_r == CODE_RD_BIT_LVL_DONE;
	dram_vref_done_r  <= debug_code_r == CODE_DRAM_VREF_DQ_DONE;
	wr_bit_lvl_done_r <= debug_code_r == CODE_WR_BIT_LVL_DONE;
	scl_done_r        <= debug_code_r == CODE_SCL_DONE;
	vref_2d_done_r    <= debug_code_r == CODE_2D_VREF_DONE;
	blts_rd_done_r    <= debug_code_r == CODE_BLTS_RD_DONE;
	blts_wr_done_r    <= debug_code_r == CODE_BLTS_WR_DONE;
	all_trn_done_r    <= debug_code_r == CODE_TRN_DONE;
  end
end // always_ff

always_ff@(posedge pclk_i) begin
  rvl_start_te_r        <= start_te_r       ;
  rvl_mem_init_done_r   <= mem_init_done_r  ;
  rvl_init_rst_done_r   <= init_rst_done_r  ;
  rvl_init_cke_done_r   <= init_cke_done_r  ;
  rvl_cbt_done_r        <= cbt_done_r       ;
  rvl_wrlvl_done_r      <= wrlvl_done_r     ;
  rvl_phy_vref_done_r   <= phy_vref_done_r  ;
  rvl_rd_bit_lvl_done_r <= rd_bit_lvl_done_r;
  rvl_dram_vref_done_r  <= dram_vref_done_r ;
  rvl_wr_bit_lvl_done_r <= wr_bit_lvl_done_r;
  rvl_scl_done_r        <= scl_done_r       ;
  rvl_vref_2d_done_r    <= vref_2d_done_r   ;
  rvl_blts_rd_done_r    <= blts_rd_done_r   ;
  rvl_blts_wr_done_r    <= blts_wr_done_r   ;
  rvl_all_trn_done_r    <= all_trn_done_r   ;
end

duration_counter #(
  .COUNTER_WIDTH(INIT_CNTR_WIDTH)
) u_init (
  .pclk_i    (pclk_i         ),
  .preset_n_i(preset_n_i     ),
  .start_i   (start_te_r     ),
  .stop_i    (mem_init_done_r),
  .count_o   (rvl_init_cnt_r )
);

duration_counter #(
  .COUNTER_WIDTH(INIT_CNTR_WIDTH)
) u_init_cke (
  .pclk_i    (pclk_i         ),
  .preset_n_i(preset_n_i     ),
  .start_i   (init_rst_done_r),
  .stop_i    (init_cke_done_r),
  .count_o   (rvl_cke_cnt_r  )
);


duration_counter #(
  .COUNTER_WIDTH(CBT_CNTR_WIDTH)
) u_cbt (
  .pclk_i    (pclk_i         ),
  .preset_n_i(preset_n_i     ),
  .start_i   (mem_init_done_r),
  .stop_i    (cbt_done_r     ),
  .count_o   (rvl_cbt_cnt_r  )
);

duration_counter #(
  .COUNTER_WIDTH(WRLVL_CNTR_WIDTH)
) u_wrlvl (
  .pclk_i    (pclk_i         ),
  .preset_n_i(preset_n_i     ),
  .start_i   (cbt_done_r     ),
  .stop_i    (wrlvl_done_r   ),
  .count_o   (rvl_wrlvl_cnt_r)
);

duration_counter #(
  .COUNTER_WIDTH(PHYVREF_CNTR_WIDTH)
) u_phyvref (
  .pclk_i    (pclk_i            ),
  .preset_n_i(preset_n_i        ),
  .start_i   (wrlvl_done_r      ),
  .stop_i    (phy_vref_done_r   ),
  .count_o   (rvl_phy_vref_cnt_r)
);

duration_counter #(
  .COUNTER_WIDTH(RBL_CNTR_WIDTH)
) u_rdblvl (
  .pclk_i    (pclk_i            ),
  .preset_n_i(preset_n_i        ),
  .start_i   (phy_vref_done_r   ),
  .stop_i    (rd_bit_lvl_done_r ),
  .count_o   (rvl_rdblvl_cnt_r  )
);

duration_counter #(
  .COUNTER_WIDTH(DRAMVREF_CNTR_WIDTH)
) u_dramvref (
  .pclk_i    (pclk_i             ),
  .preset_n_i(preset_n_i         ),
  .start_i   (rd_bit_lvl_done_r  ),
  .stop_i    (dram_vref_done_r   ),
  .count_o   (rvl_dram_vref_cnt_r)
);

duration_counter #(
  .COUNTER_WIDTH(WBL_CNTR_WIDTH)
) u_wrblvl (
  .pclk_i    (pclk_i           ),
  .preset_n_i(preset_n_i       ),
  .start_i   (dram_vref_done_r ),
  .stop_i    (wr_bit_lvl_done_r),
  .count_o   (rvl_wrblvl_cnt_r )
);

duration_counter #(
  .COUNTER_WIDTH(SCL_CNTR_WIDTH)
) u_scl (
  .pclk_i    (pclk_i           ),
  .preset_n_i(preset_n_i       ),
  .start_i   (wr_bit_lvl_done_r),
  .stop_i    (scl_done_r       ),
  .count_o   (rvl_scl_cnt_r    )
);

duration_counter #(
  .COUNTER_WIDTH(BLTS_CNTR_WIDTH)
) u_blts_rd (
  .pclk_i    (pclk_i           ),
  .preset_n_i(preset_n_i       ),
  .start_i   (scl_done_r   ),
  .stop_i    (blts_rd_done_r   ),
  .count_o   (rvl_blts_rd_cnt_r)
);

duration_counter #(
  .COUNTER_WIDTH(BLTS_CNTR_WIDTH)
) u_blts_wr (
  .pclk_i    (pclk_i           ),
  .preset_n_i(preset_n_i       ),
  .start_i   (blts_rd_done_r   ),
  .stop_i    (blts_wr_done_r   ),
  .count_o   (rvl_blts_wr_cnt_r)
);

duration_counter #(
  .COUNTER_WIDTH(VREF2D_CNTR_WIDTH)
) u_2dvref (
  .pclk_i    (pclk_i          ),
  .preset_n_i(preset_n_i      ),
  .start_i   (blts_wr_done_r  ),
  .stop_i    (vref_2d_done_r  ),
  .count_o   (rvl_vref2d_cnt_r)
);

duration_counter #(
  .COUNTER_WIDTH(ALL_TRN_CNTR_WIDTH)
) u_all_trn (
  .pclk_i    (pclk_i           ),
  .preset_n_i(preset_n_i       ),
  .start_i   (start_te_r       ),
  .stop_i    (all_trn_done_r   ),
  .count_o   (rvl_all_trn_cnt_r)
);

endmodule

module duration_counter #(
  parameter COUNTER_WIDTH = 32
)(
  input        pclk_i    ,
  input        preset_n_i,

  input        start_i   ,
  input        stop_i    ,
  
  output logic [COUNTER_WIDTH-1:0] count_o
);

logic [COUNTER_WIDTH-1:0] counter_r ;
logic                     count_en_r;
logic                     count_en_r2;


always_ff @(posedge pclk_i or negedge preset_n_i) begin
  if (!preset_n_i) begin
    counter_r   <= {COUNTER_WIDTH{1'b0}};
    count_o     <= {COUNTER_WIDTH{1'b0}};
	count_en_r  <= 1'b0;
	count_en_r2 <= 1'b0;
  end
  else begin
    if ((count_en_r == 1'b0) && (start_i == 1'b1))
	  count_en_r <= 1'b1;
	else if ((count_en_r == 1'b1) && (stop_i))
	  count_en_r <= 1'b0;
	count_en_r2  <= count_en_r;
	if (count_en_r) begin// count_en_r rising edge of enable
	  if (count_en_r2)
	    counter_r <= counter_r + 1;
	  else  // rising edge of count_en_r
        counter_r <= {{(COUNTER_WIDTH-2){1'b0}}, 2'b10}; // start counting from 2 due to rising edge delay
	end
    count_o   <= counter_r;  // register buffering for reveal capture
  end // else reset
end // always_ff
endmodule