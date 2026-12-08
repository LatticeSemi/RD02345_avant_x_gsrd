//------------------------------------------------------------------------------------------------------------
// Title       : apb_module.v
// Project     : Example TSEMAC+RGMII
//------------------------------------------------------------------------------------------------------------
// Description : Register configuration of TSEMAC using APB interface.
//------------------------------------------------------------------------------------------------------------

module apb_module
#(
parameter					   SPEED_MODE = "100M",
parameter					   EXTERNAL_PHY_DELAY = "1", //PHY delay is enabled by default 
parameter                      NUM_REGS = 4, //2
parameter                      APB_ADDR_W = 11  
)
(
input                         apb_clk_i,         //125Mhz clock
input                         apb_reset_i,       //system reset
input                         apb_ready_i,       //apb ready signal from TSEMAC
input       [31:0]            apb_prdata_i,       //apb read data
output reg                    apb_request_o,     //apb request
output reg                    apb_wr_rdn_o,      //apb read/write command
output reg  [APB_ADDR_W-1:0]  apb_offset_o,      //apb offset
output reg  [31:0]            apb_wdata_o,       //apb write data
output reg                    done               //apb configuration done   
);

//--------------------------------------------------------------------------
//--- Local Parameters/Defines ---
//--------------------------------------------------------------------------
localparam                    ST_INIT_IDLE  = 3'd0,
                              ST_INIT_START = 3'd1,
                              ST_INIT_WRITE = 3'd3,
                              ST_INIT_WAIT  = 3'd2,
                              ST_INIT_READ  = 3'd4;
localparam                    PTRWID        = clog2(NUM_REGS+1);

//--------------------------------------------------------------------------
//--- Combinational Wire/Reg ---
//--------------------------------------------------------------------------
wire        [APB_ADDR_W-1:0]  reg_addr[NUM_REGS-1:0];
wire        [31:0]            reg_wdat[NUM_REGS-1:0];
wire                          mdio_read_w [NUM_REGS-1:0];
reg                           mdio_read;


//Ethernet MAC Register settings
//FMC MDIO 100M and 10M setting
// 10M_100M 

///////////////////////////////////////////
///////////////////////////////////////////
//MAC configure
assign reg_addr[0] = 11'h004; //Transmit and Receive Control Register
assign reg_wdat[0] = 32'h00000003; //RX CTRL - Enable prms , discard FCS
assign mdio_read_w[0] = 1'b0; 

assign reg_addr[1] = 11'h000; //Transmit and Receive Control Register
assign reg_wdat[1] = (SPEED_MODE == "100M") ? 32'h00000010 : 32'h00000000;  //RX CTRL - Enable prms , discard FCS
assign mdio_read_w[1] = 1'b0; 

assign reg_addr[2] = 11'h000; //Set to enable Tx & Rx
assign reg_wdat[2] = (SPEED_MODE == "100M") ? 32'h0000001C : 32'h0000000C; //TX_en , RX_en
assign mdio_read_w[2] = 1'b0; 

assign reg_addr[3] = 11'h000; //Set to enable Tx & Rx
assign reg_wdat[3] = 32'h0; //TX_en , RX_en
assign mdio_read_w[3] = 1'b1; 

//--------------------------------------------------------------------------
//--- Registers ---
//--------------------------------------------------------------------------
reg         [2:0]             init_sm_cs;
reg         [PTRWID-1:0]      init_ptr;
reg                           init_last;
reg                           apb_busy;
reg         [6:0]             count;
reg                           cmd_fin_reg ;
reg			[8:0]			  count_mdio_reg;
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
    apb_busy       <= 1'b1;
    count          <= 'd0;
    cmd_fin_reg    <= 'd0;
    mdio_read      <= 'd0;
	count_mdio_reg <= 'h0;
    // End of automatics
  end
  else begin
    count <= count + 1'b1;
    if (count >= 80) begin
      count <= count;
    end
    case(init_sm_cs)
    //Initial state
      ST_INIT_START : begin

        if (apb_busy) begin
          if (mdio_read) begin
            apb_offset_o    <= 11'h24;
          end else begin
            apb_offset_o    <= 11'h20;
          end 
          apb_wr_rdn_o    <= 1'b0;
            apb_request_o <= 1'b1;

          if(apb_ready_i && count >= 80) begin
              cmd_fin_reg <= apb_prdata_i[14];
              apb_busy <= ~ apb_prdata_i[14] ;
              count <= 'd0;
              mdio_read <= 'd0;
          end
        end else begin
          if ( mdio_read_w[init_ptr] ) begin
              init_sm_cs    <= ST_INIT_READ;
          end else begin
              init_sm_cs    <= ST_INIT_WRITE;
          end 
          apb_request_o <= 1'b1;
          apb_wr_rdn_o  <= ~mdio_read_w[init_ptr];
          mdio_read     <= mdio_read_w[init_ptr];
          apb_offset_o  <= reg_addr[init_ptr];
          apb_wdata_o   <= reg_wdat[init_ptr];
          init_ptr      <= init_ptr + 1'b1;
          init_last     <= (init_ptr == NUM_REGS-1);
          apb_busy      <= 1'b1;
		  count_mdio_reg<= count_mdio_reg + 1'b1;
        end
      end

     //Read state
      ST_INIT_READ : begin

          apb_wr_rdn_o    <= 1'b0;
          if(apb_ready_i) begin
            apb_request_o <= 1'b1;
            apb_wr_rdn_o  <= 1'b0;
            if(init_last) begin
              init_sm_cs  <= ST_INIT_WAIT;
            end
            else begin
              init_sm_cs  <= ST_INIT_START;
            end
          end
          else begin
              init_sm_cs  <= ST_INIT_READ;
          end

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

