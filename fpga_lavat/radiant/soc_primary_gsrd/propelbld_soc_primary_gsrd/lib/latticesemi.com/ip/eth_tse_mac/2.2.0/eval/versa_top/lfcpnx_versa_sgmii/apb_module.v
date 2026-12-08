//------------------------------------------------------------------------------------------------------------
// Description : Register configuration of TSMAC using APB interface
//------------------------------------------------------------------------------------------------------------

module apb_module
#(
parameter                      NUM_REGS = 2,
parameter                      APB_ADDR_W = 11
)
(
input                         apb_clk_i,         //125Mhz clock
input                         apb_reset_i,       //system reset
input                         apb_ready_i,       //apb ready signal from TSMAC
output reg                    apb_request_o,     //apb request
output reg                    apb_wr_rdn_o,      //apb read/write command
output reg  [APB_ADDR_W-1:0]  apb_offset_o,      //apb offset
output reg  [31:0]            apb_wdata_o,       //apb write data
output reg                    done               //apb configuration done   
);

//--------------------------------------------------------------------------
//--- Local Parameters/Defines ---
//--------------------------------------------------------------------------
localparam                    ST_INIT_IDLE  = 2'd0,
                              ST_INIT_START = 2'd1,
                              ST_INIT_WRITE = 2'd3,
                              ST_INIT_WAIT  = 2'd2;
localparam                    PTRWID        = clog2(NUM_REGS+1);


//--------------------------------------------------------------------------
//--- Combinational Wire/Reg ---
//--------------------------------------------------------------------------
wire [APB_ADDR_W-1:0]        reg_addr[NUM_REGS-1:0];
wire [31:0]                  reg_wdat[NUM_REGS-1:0];

//Ethernet 1G MAC Register settings

assign reg_addr[0] = 11'h04; //Transmit and Receive Control Register
assign reg_wdat[0] = 32'h03;//32'h01; 

assign reg_addr[1] = 11'h00; //Set to enable Tx & Rx
assign reg_wdat[1] = 32'h0D;//32'h0C;


//--------------------------------------------------------------------------
//--- Registers ---
//--------------------------------------------------------------------------
reg         [1:0]             init_sm_cs;
reg         [PTRWID-1:0]      init_ptr;
reg                           init_last;

//--------------------------------------------
//-- Sequential block --
//--------------------------------------------
always @(posedge apb_clk_i or negedge apb_reset_i) begin
  if(~apb_reset_i) begin
    init_sm_cs <= ST_INIT_IDLE;
    /*AUTORESET*/
    // Beginning of autoreset for uninitialized flops
    done           <= 1'h0;
    init_last      <= 1'h0;
    init_ptr       <= {PTRWID{1'b0}};
    apb_offset_o   <= {APB_ADDR_W{1'b0}};
    apb_request_o  <= 1'h0;
    apb_wdata_o    <= 32'h00000000;
    apb_wr_rdn_o   <= 1'h0;
    // End of automatics
  end
  else begin
    case(init_sm_cs)
    //Initial state
      ST_INIT_START : begin
        init_sm_cs    <= ST_INIT_WRITE;
        apb_request_o <= 1'b1;
        apb_wr_rdn_o  <= 1'b1;
        apb_offset_o  <= reg_addr[init_ptr];
        apb_wdata_o   <= reg_wdat[init_ptr];
        init_ptr      <= init_ptr + 1'b1;
        init_last     <= (init_ptr == NUM_REGS-1);
      end
     //Writing state
      ST_INIT_WRITE : begin
        apb_wr_rdn_o    <= 1'b1;
        if(apb_ready_i) begin
          apb_request_o <= 1'b1;
          apb_wr_rdn_o  <= 1'b1;
          if(init_last) begin
            init_sm_cs  <= ST_INIT_WAIT;
          end
          else begin
            init_sm_cs  <= ST_INIT_START;
          end
        end
        else begin
            init_sm_cs  <= ST_INIT_WRITE;
        end
      end
      //Wait till last register configuration
      ST_INIT_WAIT : begin
         init_sm_cs    <= ST_INIT_IDLE;
         done          <= init_last;
      end
      default : begin
        apb_request_o  <= 1'b0;
        apb_wr_rdn_o   <= 1'b0;
        init_ptr       <= 'h0;
        init_last      <= 1'b0;
        if(done)
          init_sm_cs   <= ST_INIT_IDLE;
        else begin
          init_sm_cs   <= ST_INIT_START;
        end
      end
    endcase
  end
end

function [31:0] clog2;
  input [31:0] value;
  reg   [31:0] num;
begin
  num = value - 1;
  for (clog2=0; num>0; clog2=clog2+1) num = num>>1;
end
endfunction

endmodule