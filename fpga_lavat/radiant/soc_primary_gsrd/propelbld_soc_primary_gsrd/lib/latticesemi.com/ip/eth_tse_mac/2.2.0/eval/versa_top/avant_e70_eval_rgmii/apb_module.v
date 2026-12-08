//------------------------------------------------------------------------------------------------------------
// Title       : apb_module.v
// Project     : Example TSEMAC+RGMII
//------------------------------------------------------------------------------------------------------------
// Description : Register configuration of TSEMAC using APB interface.
//------------------------------------------------------------------------------------------------------------

module apb_module
#(
parameter					   SPEED_MODE = "1G",
parameter					   EXTERNAL_PHY_DELAY = "1", //PHY delay is enabled by default 
parameter                      NUM_REGS = (SPEED_MODE == "1G") ? 10 : 16 , //2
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
//FMC MDIO 1G setting
if (SPEED_MODE == "1G") begin
	assign reg_addr[0] = 11'h24; //configure page to 2
	assign reg_wdat[0] = 32'h00000002; 
	assign mdio_read_w[0] = 1'b0; 
	assign reg_addr[1] = 11'h20; //configure page to 2
	assign reg_wdat[1] = 32'h00002016; // register 22
	assign mdio_read_w[1] = 1'b0; 
	
	assign reg_addr[2] = 11'h24; //write page 2, register 21
	if (EXTERNAL_PHY_DELAY == "0" || EXTERNAL_PHY_DELAY == "4") begin
		assign reg_wdat[2] = 32'h00000846; // configure 1G; with no delay
	end else if (EXTERNAL_PHY_DELAY == "1") begin
		assign reg_wdat[2] = 32'h00000876; // configure 1G; with TX & RX delay
	end else if (EXTERNAL_PHY_DELAY == "2") begin
		assign reg_wdat[2] = 32'h00000866; // configure 1G; with RX delay
	end else begin
		assign reg_wdat[2] = 32'h00000856; // configure 1G; with TX  delay
	end
	assign mdio_read_w[2] = 1'b0; 
	assign reg_addr[3] = 11'h20; //write page 2, register 21
	assign reg_wdat[3] = 32'h00002015; // register 21
	assign mdio_read_w[3] = 1'b0; 
	
	assign reg_addr[4] = 11'h24; //configure page to 0
	assign reg_wdat[4] = 32'h00000000; 
	assign mdio_read_w[4] = 1'b0; 
	assign reg_addr[5] = 11'h20; //configure page to 0
	assign reg_wdat[5] = 32'h00002016; // register 22
	assign mdio_read_w[5] = 1'b0; 
	
	//reset to start 1G AN
	assign reg_addr[6] = 11'h24; //configure page to 0
	assign reg_wdat[6] = 32'h00009140; 
	assign mdio_read_w[6] = 1'b0; 
	assign reg_addr[7] = 11'h20; //configure page to 0
	assign reg_wdat[7] = 32'h00002000; // register 0 - reset phy (software reset)
	assign mdio_read_w[7] = 1'b0; 
	
	assign reg_addr[8] = 11'h004; //Transmit and Receive Control Register
	assign reg_wdat[8] = 32'h00000003; //RX CTRL - Enable prms , discard FCS
	assign mdio_read_w[8] = 1'b0; 
	assign reg_addr[9] = 11'h000; //Set to enable Tx & Rx
	assign reg_wdat[9] = 32'h0000000D; //TX_en , RX_en , Gb_en
	assign mdio_read_w[9] = 1'b0; 
end 

//FMC MDIO 100M and 10M setting
else begin
	assign reg_addr[0] = 11'h24; //configure page to 2
	assign reg_wdat[0] = 32'h00000002; 
	assign mdio_read_w[0] = 1'b0; 

	assign reg_addr[1] = 11'h20; //configure page to 2
	assign reg_wdat[1] = 32'h00002016; // register 22
	assign mdio_read_w[1] = 1'b0; 

	assign reg_addr[2] = 11'h24; //write page 2, register 21	
	if (SPEED_MODE == "100M") begin
		if (EXTERNAL_PHY_DELAY == "0" || EXTERNAL_PHY_DELAY == "4") begin
			assign reg_wdat[2] = 32'h00002806; //configure 100M; no delay
		end else if (EXTERNAL_PHY_DELAY == "1") begin
			assign reg_wdat[2] = 32'h00002836; //configure 100M; with TX & RX delay
		end else if (EXTERNAL_PHY_DELAY == "2") begin
			assign reg_wdat[2] = 32'h00002826; //configure 100M; with RX delay
		end else begin
			assign reg_wdat[2] = 32'h00002816; //configure 100M; with TX delay
		end
	end else begin
		if (EXTERNAL_PHY_DELAY == "0" || EXTERNAL_PHY_DELAY == "4") begin
			assign reg_wdat[2] = 32'h00000806; //configure 10M; no delay
		end else if (EXTERNAL_PHY_DELAY == "1") begin
			assign reg_wdat[2] = 32'h00000836; //configure 10M; with TX & RX delay
		end else if (EXTERNAL_PHY_DELAY == "2") begin
			assign reg_wdat[2] = 32'h00000826; //configure 10M; with RX delay
		end else begin
			assign reg_wdat[2] = 32'h00000816; //configure 10M; with TX delay
		end
	end	
	assign mdio_read_w[2] = 1'b0; 
	assign reg_addr[3] = 11'h20; //write page 2, register 21
	assign reg_wdat[3] = 32'h00002015; // register 21
	assign mdio_read_w[3] = 1'b0; 

	assign reg_addr[4] = 11'h24; //read page 2, register 21 z9999
	assign reg_wdat[4] = 32'h00000015; 
	assign mdio_read_w[4] = 1'b0; 
	assign reg_addr[5] = 11'h20; //read page 2, register 21  z9999
	assign reg_wdat[5] = 32'h00000A00;
	assign mdio_read_w[5] = 1'b1;

	assign reg_addr[6] = 11'h24; //configure page to 0
	assign reg_wdat[6] = 32'h00000000; 
	assign mdio_read_w[6] = 1'b0; 
	assign reg_addr[7] = 11'h20; //configure page to 0
	assign reg_wdat[7] = 32'h00002016; // register 22
	assign mdio_read_w[7] = 1'b0; 

	//disable 1000BaseT so that AN for only 100BaseT
	assign reg_addr[8] = 11'h24; //configure page to 0
	assign reg_wdat[8] = 32'h00000000;  //P0R9 data to all 0's
	assign mdio_read_w[8] = 1'b0; 
	assign reg_addr[9] = 11'h20; //configure page to 0
	assign reg_wdat[9] = 32'h00002009; // register 9
	assign mdio_read_w[9] = 1'b0; 
	//can read the status back for before and after

	//disable 1000BaseT and 100BaseT AN Advertisement
	assign reg_addr[10] = 11'h24; 
	assign reg_wdat[10] = (SPEED_MODE == "100M") ? 32'h00000101: 32'h00000041;  
	assign mdio_read_w[10] = 1'b0; 
	assign reg_addr[11] = 11'h20; //configure page to 0
	assign reg_wdat[11] = 32'h00002004; // register 4
	assign mdio_read_w[11] = 1'b0; 

	//reset to start 100M/10M AN
	assign reg_addr[12] = 11'h24; //configure page to 0
	assign reg_wdat[12] = (SPEED_MODE == "100M") ? 32'h0000B100 : 32'h00009100; 
	assign mdio_read_w[12] = 1'b0; 
	assign reg_addr[13] = 11'h20; //configure page to 0
	assign reg_wdat[13] = 32'h00002000; // register 0 - reset phy (software reset)
	assign mdio_read_w[13] = 1'b0; 

	// 10M_100M 
	assign reg_addr[14] = 11'h004; //Transmit and Receive Control Register
	assign reg_wdat[14] = 32'h00000003; //RX CTRL - Enable prms , discard FCS
	assign mdio_read_w[14] = 1'b0; 
	assign reg_addr[15] = 11'h000; //Set to enable Tx & Rx
	assign reg_wdat[15] = 32'h0000000C; //TX_en , RX_en
	assign mdio_read_w[15] = 1'b0; 
end


//--------------------------------------------------------------------------
//--- Registers ---
//--------------------------------------------------------------------------
reg         [2:0]             init_sm_cs;
reg         [PTRWID-1:0]      init_ptr;
reg                           init_last;
reg                           apb_busy;
reg         [6:0]             count;
reg                           cmd_fin_reg ;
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
