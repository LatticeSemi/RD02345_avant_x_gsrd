module sgdma_ed_apb_m #(
    parameter NUM_LOOP      = 2,    // 1-15; 0 = forever loop
    parameter ADDR_WIDTH    = 32,
    parameter DATA_WIDTH    = 32
)(
    input  logic                        pclk,
    input  logic                        presetn,
	
	// APB Interface
	output logic [DATA_WIDTH-1:0] 		m_apb_pwdata_o,		
	output logic [ADDR_WIDTH-1:0] 		m_apb_paddr_o,
	output logic [DATA_WIDTH/8-1:0]		m_apb_pstrb_o,
	output logic 				 		m_apb_psel_o,
	output logic 				 		m_apb_penable_o,
	output logic 				 		m_apb_pwrite_o,								
	input logic [DATA_WIDTH-1:0] 		m_apb_prdata_i,
	input logic 						m_apb_pready_i,
	input logic 						m_apb_pslverr_i,
    input  logic                        s2mm_irq_i,
    input  logic                        mm2s_irq_i
);

    //------------------------------------------------------------------------------
    // Local Parameter
    //------------------------------------------------------------------------------
    // SGDMA Register Offset
    localparam  MM2S_CTRL           = 32'h00000000,
                MM2S_STS            = 32'h00000004,
                MM2S_CURDESC        = 32'h00000008,
                MM2S_MSB_CURDESC    = 32'h0000000C,
                S2MM_CTRL           = 32'h00000020,
                S2MM_STS            = 32'h00000024,
                S2MM_CURDESC        = 32'h00000028,
                S2MM_MSB_CURDESC    = 32'h0000002C;

    // SGDMA Register Offset
    localparam  S2MM_BD_BASE        = 32'h00000000;
    localparam  MM2S_BD_BASE        = 32'h80000000;

    //------------------------------------------------------------------------------
    // Signal Declaration
    //------------------------------------------------------------------------------
    logic [1:0]     apb_transaction_counter;
	logic [3:0]     counter;
    logic           init_req;
    logic           ping_pong;  // 0 = S2MM, 1 = MM2S
    logic [3:0]     cycle_cnt;
    logic           next_cycle;
 
    //------------------------------------------------------------------------------
    // Write FSM
    //------------------------------------------------------------------------------
   typedef enum logic [2:0] {   
				IDLE         = 3'd0,
				SETUP        = 3'd1,
				W_RESET      = 3'd2,
				R_STS        = 3'd3,
				W_ADDRESS    = 3'd4,
				W_START      = 3'd5 
	} statetype;

    statetype current_State, next_State;
	
	//next state assignment
	 always @(posedge pclk) begin
		if (~presetn) begin
		  current_State <= IDLE;
		end else begin
		  current_State <= next_State;
		end
	  end
    
    always_comb begin
		case (current_State)
			IDLE :
			begin
			
			next_State = IDLE;
			
				if (~presetn) begin
					next_State = IDLE;
				end else begin
					if (init_req | s2mm_irq_i | next_cycle) begin
						next_State = SETUP;
					end else begin
						next_State = IDLE;
					end 
				end
			end
			SETUP :
			begin
			
			next_State = W_START;
			
				if (~presetn) begin
					next_State = IDLE;
				end else begin
					if (apb_transaction_counter==2'b00) begin
						next_State = W_RESET;
					end else if (apb_transaction_counter==2'b01) begin
						next_State = R_STS;
					end else if (apb_transaction_counter==2'b10) begin
						next_State = W_ADDRESS;
					end else if (apb_transaction_counter==2'b11) begin
						next_State = W_START;
					end 
				end
			end
			W_RESET :
			begin
			
			next_State = W_RESET;
			
				if (~presetn) begin
					next_State = IDLE;
				end else begin
					if (m_apb_psel_o & m_apb_penable_o & m_apb_pready_i & m_apb_pwrite_o) begin
						next_State = SETUP;
					end else begin
						next_State = W_RESET;
					end 
				end
			end
			R_STS :
			begin
			
			next_State = R_STS;
			
				if (~presetn) begin
					next_State = IDLE;
				end else begin
					if (m_apb_psel_o & m_apb_penable_o & m_apb_pready_i & !(m_apb_pwrite_o)) begin
						next_State = SETUP;
					end else begin
						next_State = R_STS;
					end 
				end
			end
			W_ADDRESS :
			begin
			
			next_State = W_ADDRESS;
			
				if (~presetn) begin
					next_State = IDLE;
				end else begin
					if (m_apb_psel_o & m_apb_penable_o & m_apb_pready_i & m_apb_pwrite_o) begin
						next_State = SETUP;
					end else begin
						next_State = W_ADDRESS;
					end 
				end
			end
			W_START :
			begin
			
			next_State = W_START;
			
				if (~presetn) begin
					next_State = IDLE;
				end else begin
					if (m_apb_psel_o & m_apb_penable_o & m_apb_pready_i & m_apb_pwrite_o) begin
						next_State = IDLE;
					end else begin
						next_State = W_START;
					end 
				end
			end
			default:
			begin
			
			 next_State = IDLE;
			
			end
		endcase  
    end

	//Output assignment
	always_comb begin
		m_apb_paddr_o       	= {ADDR_WIDTH{1'b0}};
		m_apb_pwdata_o      	= {DATA_WIDTH{1'b0}};
		m_apb_pstrb_o      		= {(DATA_WIDTH/8){1'b1}};
		m_apb_pwrite_o			= 1'b0;
		m_apb_psel_o			= 1'b0;
		m_apb_penable_o			= 1'b0;
	  case(current_State) 
		IDLE:
		begin
			m_apb_paddr_o = {ADDR_WIDTH{1'b0}};
			m_apb_penable_o = 1'b0;
			m_apb_psel_o = 1'b0;
		end
		SETUP:
		begin
			m_apb_paddr_o = {ADDR_WIDTH{1'b0}};
			m_apb_penable_o = 1'b0;
			m_apb_psel_o = 1'b1;
		end
		W_RESET:
		begin
			m_apb_pwrite_o = 1'b1;
			m_apb_psel_o = 1'b1;
			m_apb_penable_o = 1'b1;
			m_apb_pwdata_o = 32'h00000002;
			m_apb_paddr_o = ping_pong ? MM2S_CTRL : S2MM_CTRL;
		end
		R_STS:
		begin
			m_apb_psel_o = 1'b1;
			m_apb_penable_o = 1'b1;
			m_apb_paddr_o = ping_pong ? S2MM_STS : MM2S_STS;
		end
		W_ADDRESS:
		begin
			m_apb_pwrite_o = 1'b1;
			m_apb_psel_o = 1'b1;
			m_apb_penable_o = 1'b1;
			m_apb_pwdata_o = 32'h00000002;
			m_apb_paddr_o = ping_pong ? MM2S_CURDESC : S2MM_CURDESC;
		end
		W_START:
		begin
			m_apb_pwrite_o = 1'b1;
			m_apb_psel_o = 1'b1;
			m_apb_penable_o = 1'b1;
			m_apb_pwdata_o = 32'h00000001;
			m_apb_paddr_o = ping_pong ? MM2S_CTRL : S2MM_CTRL;
		end
	  endcase
	end
	
	//------------------------------------------------------------------------------
    // Counter after reset
    //------------------------------------------------------------------------------
    always @ (posedge pclk or negedge presetn)
    begin
        if (~presetn)
        begin
			apb_transaction_counter <= 2'b0; //counts the total number of apb transactions.
            counter <= 4'd0;
            init_req <= 1'b0;
            ping_pong <= 1'b0;
            cycle_cnt <= 4'd1;
            next_cycle <= 1'b0;
        end
        else
        begin
			apb_transaction_counter <= (current_State==IDLE) ? 2'b0 : (m_apb_psel_o & m_apb_penable_o & m_apb_pready_i) ? apb_transaction_counter+2'd1 : apb_transaction_counter;
            counter <= (&counter) ? counter : counter + 4'd1;
            init_req <= (counter==4'hE) ? 1'b1 : 1'b0;
            ping_pong <= s2mm_irq_i ? 1'b1 : mm2s_irq_i ? 1'b0 : ping_pong;
            cycle_cnt <= ((cycle_cnt==4'd0) | (cycle_cnt==NUM_LOOP)) ? cycle_cnt : mm2s_irq_i ? (cycle_cnt + 4'd1) : cycle_cnt; 
            next_cycle <= (cycle_cnt==4'd0) ? mm2s_irq_i : (cycle_cnt==NUM_LOOP) ? 1'b0 : mm2s_irq_i;
        end
    end

endmodule