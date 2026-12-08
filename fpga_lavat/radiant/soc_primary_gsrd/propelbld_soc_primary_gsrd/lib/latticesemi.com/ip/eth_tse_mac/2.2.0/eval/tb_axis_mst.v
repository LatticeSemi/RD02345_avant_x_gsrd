//==========================================================================
// Module : tb_axis_mst - AXI4-Stream Master
//==========================================================================
module tb_axis_mst #
// -----------------------------------------------------------------------------
// Module Parameters
// -----------------------------------------------------------------------------
(
parameter                         IN_DATA_WIDTH    = 64,  // 8/16/32/64/128/256/512/1024
parameter                         OUT_DATA_WIDTH   = 64,  // 8/16/32/64/128/256/512/1024
parameter                         ID_WIDTH         = 8,   // recommened max is 8 (TID)
parameter                         DEST_WIDTH       = 4,   // recommended max is 4 (TDEST)
parameter                         CNT_WIDTH        = 12,
parameter                         ADDR_WIDTH       = DEST_WIDTH + ID_WIDTH, // {TDEST, TID}
parameter                         USER_WIDTH       = 4    // integer multiple of data width
)
// -----------------------------------------------------------------------------
// Input/Output Ports
// -----------------------------------------------------------------------------
(
input                             axis_aclk_i,
input                             axis_arstn_i,

input                             axis_tready_i,

output reg                        axis_tvalid_o,
output reg                        axis_tlast_o,
output reg [ID_WIDTH-1:0]         axis_tid_o,
output reg [ADDR_WIDTH-1:0]       axis_tdest_o,
output reg [IN_DATA_WIDTH-1:0]    axis_tdata_o,
output reg [IN_DATA_WIDTH/8-1:0]  axis_tstrb_o,
output reg [IN_DATA_WIDTH/8-1:0]  axis_tkeep_o,
output reg                        axis_tuser_o,
input                             sys_ready_i,    //Subsystem is ready for transaction
output reg                        done            //Transaction is done
);

// -----------------------------------------------------------------------------
// Local Parameters
// -----------------------------------------------------------------------------
localparam                        BYTES_PER_BURST = (IN_DATA_WIDTH / 8);

// -----------------------------------------------------------------------------
// Register Declarations
// -----------------------------------------------------------------------------
reg [3:0] 		                  idle_cyc;
reg [11:0] 		                  trans_idx;
reg [CNT_WIDTH-1:0] 	          run_cnt;

// -----------------------------------------------------------------------------
// Initial Block
// -----------------------------------------------------------------------------
initial begin

  done          = 0;
  run_cnt       = 0; 
  axis_tvalid_o = 0;
  axis_tlast_o  = 0; 
  axis_tid_o    = 0;
  axis_tdest_o  = 0;
  axis_tdata_o  = 64'hdeadbeef_aaaaffff;
  axis_tstrb_o  = 0;
  axis_tkeep_o  = 0;
  axis_tuser_o  = 0;

  trans_idx = 0;
  idle_cyc  = 0;
end

// -----------------------------------------------------------------------------
// Task Definitions
// -----------------------------------------------------------------------------
task axis_trans 
(
  input                rd0_wr1
);
  reg [CNT_WIDTH-1:0]  tmp;
  reg [CNT_WIDTH-1:0]  cnt;
  
  begin
    tmp = 100;//$random;
    cnt = ((tmp % 8) == 0) ? tmp : tmp - (tmp % 8);
    task_write(cnt);
	
  end

endtask

// -----------
// LMMI Write
// -----------
task task_write
(
  input [CNT_WIDTH-1:0]  cnt
);

  reg [ADDR_WIDTH-1:0] 	 addr;
  reg [3:0] 		     idle_cyc;
  
  begin
    addr     = $random;  
    idle_cyc = 0;	
    run_cnt  = cnt;
	done     = 0;
	if(tb_top.operational_rate == 2'b10) begin
      @(posedge axis_aclk_i);
    end	
    else if (tb_top.operational_rate == 2'b01) begin   
      repeat(10) @(posedge axis_aclk_i); 	
	end
	else begin
	  repeat(100) @(posedge axis_aclk_i); 
	end
	
      
      axis_tvalid_o       <= 1;
      axis_tlast_o        <= 0; 
      axis_tid_o          <= addr[ID_WIDTH-1:0];
      axis_tdest_o        <= 0;
      axis_tdata_o[31:0]  <= $random;
	  axis_tdata_o[63:32] <= $random;
      axis_tstrb_o        <= 0;
      axis_tkeep_o        <= 8'b11111111;
      axis_tuser_o        <= 0;
	  
      @(posedge axis_aclk_i);
      while (axis_tvalid_o && !axis_tready_i) begin
	    @ (posedge axis_aclk_i);
	  end
	  
      axis_tlast_o  <= 1'b0;
	  
	  
      while (run_cnt != 0) begin
        
		axis_tvalid_o       <= 1'b1;
        run_cnt             <= run_cnt - BYTES_PER_BURST;
        axis_tdata_o[31:0]  <= $random;
	    axis_tdata_o[63:32] <= $random;  
	    
        @(posedge axis_aclk_i);
        while (axis_tvalid_o && !axis_tready_i) begin
	      @ (posedge axis_aclk_i);
	    end 
      end // while (run_cnt != 0)
	  
	 
      axis_tvalid_o <= 1'b1;  
      axis_tlast_o  <= 1'b1;
      axis_tkeep_o  <= 8'b00001111;	
	  axis_tdata_o[31:0]  <= $random;
	  axis_tdata_o[63:32] <='h0;  
	  @(posedge axis_aclk_i);
      while (axis_tvalid_o && !axis_tready_i) begin
	    @ (posedge axis_aclk_i);
	  end 
      axis_tlast_o  <= 1'b0;
	  axis_tvalid_o <= 1'b0;
	  done          <= 1'b1;
  end
  
endtask

endmodule


