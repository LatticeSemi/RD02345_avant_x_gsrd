module traffic_genchk (
	txclk, rxclk, rstn, 
	inReady, outData, outValid, outKeep, outUser, outLast,
	outReady, inData, inValid, inKeep, inUser, inLast,
	done, compareFail, inStart_patgen, txclk_en, rxclk_en, 
	pause_gen_i, frame_length_i
	);

	parameter CONTINUOUS_TRAFFIC	= 0;				// From top level: Generate packets continously
	parameter NUM_PKT 				= 10_000; 			// From top level: Number of packets to generate when CONTINUOUS_TRAFFIC = 0
	parameter MAX_DATA_WIDTH 		= 8;				

	parameter RANDOMIZE	 			= 1; 				// 1 - Generate some junk data for user data bytes. 0 - user data bytes counting up
	
	parameter SRC_MAC_ADDR 			= 48'hFACE_FACE_FACE;
	parameter DEST_MAC_ADDR 		= 48'hDEAD_DEAD_DEAD;
	parameter MASK_DATA				= 128'hEF55_3A4C_5ECA_31A5_7B29_C6A2_E512_9966; 
		
	parameter FRAME_LEN_MIN			= 16'd128; 
	parameter FRAME_LEN_MAX			= 16'd1455; 
	parameter FRAME_LEN_INIT		= 16'd1255;
	
	input 			txclk;
	input 			rxclk;
	input 			rstn;
	input 			inReady;
	output [MAX_DATA_WIDTH-1:0]	outData; 
	output			outKeep;
	output 	reg		outValid;
	output 			outUser;
	output 			outLast;
	output 			outReady;
	input [MAX_DATA_WIDTH-1:0]	inData; 
	input			inKeep; 
	input			inValid;
	input			inUser;
	input			inLast;
	
	output reg		compareFail;
	output reg		done;

	input			inStart_patgen;
	input 			pause_gen_i;
	input 			txclk_en;
	input 			rxclk_en;
	input [1:0] 	frame_length_i;	//FIX = 0; RANDOM = 1; INCREMENT = 2; FRAME_BOUNDARY_MIN,FRAME_BOUNDARY_MAX
	
	reg 			sim_active;
	reg [7:0]		sim_count;
	reg [15:0]		pkt_cnt;
	reg [15:0]		quad_octets_cnt;
	reg [128-1:0] 	genData; 
	reg [15:0]		frame_byte_length;
	reg         	init;
	reg         	shift;
	reg 			last_bit;
	reg 			outLast_reg;
	
	reg [MAX_DATA_WIDTH-1:0]	Data;
    
	reg [15:0] 		rcvd_octet_cnt;
	reg [128-1:0] 	rcvd_data_field;
	reg        		comparePass;
	reg        		rcvd_shift;
	reg        		rcvd_last_bit;
	reg [15:0] 		rcvd_pkt_cnt;
	reg        		inValid_reg; 
    reg [15:0] 		FRAME_LEN_cnt;
    reg [15:0] 		rcvd_FRAME_LEN_cnt;
	reg		   		sim_count_rst;
	reg		   		outLast_off;
	reg		   		pause_en;
	reg        		pause_gen_d;
	reg        		pause_gen_d1;
	reg        		pulse_det;
	reg        		prev_pulse_det;
			
// 16-bit LFSR for pseudo-random generation
    reg [15:0] tx_lfsr;
	reg [15:0] tx_min_pkt_len;
	reg [15:0] tx_max_pkt_len;
	reg [15:0] tx_rand_pkt_len;
	reg [15:0] tx_inc_pkt_len;
	
    reg [15:0] rx_lfsr;
	reg [15:0] rx_min_pkt_len;
	reg [15:0] rx_max_pkt_len;
	reg [15:0] rx_rand_pkt_len;
	reg [15:0] rx_inc_pkt_len;
	
    wire tx_feedback = tx_lfsr[15] ^ tx_lfsr[13] ^ tx_lfsr[12] ^ tx_lfsr[10]; // taps for maximal length
    wire rx_feedback = rx_lfsr[15] ^ rx_lfsr[13] ^ rx_lfsr[12] ^ rx_lfsr[10]; // taps for maximal length
	wire [13:0] tx_range = tx_max_pkt_len - tx_min_pkt_len + 128;
	wire [13:0] rx_range = rx_max_pkt_len - rx_min_pkt_len + 128;
	
	always @ (posedge txclk or negedge rstn) begin
		if (~rstn) begin
	        sim_count <= 1'b0;
		end 
		else if (txclk_en) begin
			if (sim_count_rst) begin
				sim_count <= 1'b0;
			end else if (inStart_patgen) begin
				sim_count <= sim_count + 1'b1;
			end
		end
	end

	always @ (posedge txclk or negedge rstn) begin
        if (~rstn) begin
	        sim_active <= 1'b0;
			done <= 1'b0;
		end
		else if (txclk_en) begin
			if (rcvd_pkt_cnt == 16'h0 && CONTINUOUS_TRAFFIC==0) begin 
				done <= 1'b1; 
			end else if (pkt_cnt == 16'h0 && CONTINUOUS_TRAFFIC==0) begin 
				sim_active <= 1'b0; 
			end else if(sim_count_rst) begin
				sim_active <= 1'b0;
			end else if (sim_count >= 8'd5 & inStart_patgen & ~done) begin 
				sim_active <= 1'b1;
			end else if (pause_en && CONTINUOUS_TRAFFIC==1)begin
				done <=1'b1;
			end else if (CONTINUOUS_TRAFFIC==1)begin
				done <= 1'b0;
			end
		end
	end
	
	// --------------- pattern generator ---------------
	always @ (posedge txclk or negedge rstn) begin
		if (~rstn) begin
			tx_min_pkt_len <= FRAME_LEN_MIN;
			tx_max_pkt_len <= FRAME_LEN_MAX;
			tx_rand_pkt_len <= FRAME_LEN_INIT;
			tx_inc_pkt_len <= FRAME_LEN_INIT;
			tx_lfsr <= 16'hACE1;
		
			quad_octets_cnt <= 16'h0;
			init <= 1'b0;
			outValid   <= 1'b0;
			outLast_reg   <= 1'b0;
			pkt_cnt <= NUM_PKT ;
			FRAME_LEN_cnt <= FRAME_LEN_INIT; 
			frame_byte_length <= FRAME_LEN_INIT+14;  
			sim_count_rst <= 0;
			outLast_off <= 0;
			if (CONTINUOUS_TRAFFIC == 1)begin
				pause_en <= 1'b0;
				pause_gen_d <= 1'b0;
				pause_gen_d1 <= 1'b0;
				pulse_det <= 1'b0;
				prev_pulse_det <= 1'b0;
			end
		end
		else if (txclk_en) begin
			//RANDOM packget size
			// Scale LFSR output to range [64, 1500]
/*
			if (outValid & inReady & outLast) begin
				if (frame_length_i == 2'd0) begin
					FRAME_LEN_MAX  <= STATIC_FRAME_LEN_MAX;
					FRAME_LEN_INIT <= STATIC_FRAME_LEN_INIT;
					FRAME_LEN_cnt	  <= STATIC_FRAME_LEN_INIT;
					frame_byte_length <= STATIC_FRAME_LEN_INIT + 15;
				end else if (frame_length_i == 2'd1) begin
					lfsr_tx <= {lfsr_tx[14:0], feedback_tx};
					packets_leng_rand_tx <= FRAME_BOUNDARY_MIN + (lfsr_tx % (FRAME_BOUNDARY_MAX - FRAME_BOUNDARY_MIN + 1));
					FRAME_LEN_MAX  <= (packets_leng_rand_tx / 10 * 11);
					FRAME_LEN_INIT <= packets_leng_rand_tx ;
					FRAME_LEN_cnt	  <= packets_leng_rand_tx;
					frame_byte_length <= (packets_leng_rand_tx + 15);
				end else if (frame_length_i == 2'd2) begin
					if (packets_increment_len_tx == FRAME_BOUNDARY_MAX) begin
						packets_increment_len_tx <= FRAME_BOUNDARY_MIN;
					end else begin
						packets_increment_len_tx <= packets_increment_len_tx + 1;
					end
					FRAME_LEN_MAX  <= packets_increment_len_tx;
					FRAME_LEN_INIT <= packets_increment_len_tx;
					FRAME_LEN_cnt	  <= packets_increment_len_tx;
					frame_byte_length <= packets_increment_len_tx + 15;
				end 
			end
*/
			//RANDOM packget size end
			if (outLast_off) begin
				outLast_off <=0;
			end else if (outLast & FRAME_LEN_cnt <= 2) begin 
				outValid   <= 1'b0;
				outLast_reg   <= 1'b0;
				//FRAME_LEN_cnt		<= FRAME_LEN_cnt + 1;
				//frame_byte_length <= FRAME_LEN_cnt+15;
				
				sim_count_rst		<= 1; 
				init				<= 1'b0;
				outLast_off <= 1;
			end else if (sim_active & inReady & init ) begin
				quad_octets_cnt <= 16'h0;
				frame_byte_length <= FRAME_LEN_cnt+14; 
				outValid   <= 1'b0;
				outLast_reg    <= 1'b0;
				init 	   <= 1'b0;
				pkt_cnt <= pkt_cnt - 1'b1;
				if (CONTINUOUS_TRAFFIC==1) begin		
					if (prev_pulse_det) begin
						if (!pause_en) begin
							pause_en <= 1'b1;
							prev_pulse_det <= 0;
						end else begin
							pause_en <= 1'b0;
							prev_pulse_det <= 0;
						end
					end							
				end	
			end else if (sim_active & inReady & frame_byte_length <= 2 ) begin 
				if (frame_length_i == 2'd0) begin
					FRAME_LEN_cnt <= FRAME_LEN_INIT;
					frame_byte_length <= FRAME_LEN_INIT+14;  
				end else if (frame_length_i == 2'd1) begin
					FRAME_LEN_cnt <= tx_rand_pkt_len;
					frame_byte_length <= tx_rand_pkt_len+14;  
					tx_lfsr <= {tx_lfsr[14:0], tx_feedback};
					tx_rand_pkt_len <= tx_min_pkt_len + (tx_lfsr[13:0] % tx_range);
				end else if (frame_length_i == 2'd2) begin
					if (tx_inc_pkt_len == tx_max_pkt_len) begin
						tx_inc_pkt_len <= tx_min_pkt_len;
					end else begin
						tx_inc_pkt_len <= tx_inc_pkt_len + 1;
					end
					FRAME_LEN_cnt  <= tx_inc_pkt_len;
					frame_byte_length <= tx_inc_pkt_len+14;
				end
				quad_octets_cnt <= quad_octets_cnt + 1'b1;
				outValid   <= 1'b1;
				outLast_reg    <= 1'b1;
				//if(FRAME_LEN_cnt == FRAME_LEN_MAX) begin
				//	FRAME_LEN_cnt <= FRAME_LEN_INIT;
				//end else begin
				//	FRAME_LEN_cnt <= FRAME_LEN_cnt + 1;
				//end
				//frame_byte_length <= frame_byte_length - 16'd1; 
				init 	   <= 1'b1;
				if (CONTINUOUS_TRAFFIC==1) begin		
					pause_gen_d <= pause_gen_i;
					pause_gen_d1 <= pause_gen_d;
					pulse_det <= pause_gen_d && !pause_gen_d1;	
					if (pulse_det) begin
						prev_pulse_det <= 1'b1;
					end									
				end	
			end else if (sim_active & inReady & outValid) begin
				quad_octets_cnt <= quad_octets_cnt + 1'b1;
				outValid   <= 1'b1;
				outLast_reg    <= 1'b0;
				frame_byte_length <= frame_byte_length - 16'd1;
				if (CONTINUOUS_TRAFFIC==1)begin		
					pause_gen_d <= pause_gen_i;
					pause_gen_d1 <= pause_gen_d;
					pulse_det <= pause_gen_d && !pause_gen_d1;	
					if (pulse_det) begin
						prev_pulse_det <= 1'b1;
					end									
				end		
			end else if (sim_active & CONTINUOUS_TRAFFIC==1) begin	
				pause_gen_d <= pause_gen_i;
				pause_gen_d1 <= pause_gen_d;
				pulse_det <= pause_gen_d && !pause_gen_d1;
				if (pause_en) begin
					outValid <= 1'b0;
				end else begin
					outValid <= 1'b1;
				end
				if (pulse_det)begin
					prev_pulse_det<=1'b1;
				end 	
				if (prev_pulse_det) begin
					if (pause_en) begin
						pause_en <= 1'b0;
						outValid <= 1'b1;
						prev_pulse_det <= 0;
					end 
				end 	
			end else if (sim_active & CONTINUOUS_TRAFFIC==0) begin
				if(pkt_cnt == 16'h0) begin
					outValid   <= 1'b0;  
				end else begin  
					outValid   <= 1'b1;  
				end
			end else begin
				outValid   <= 1'b0;
				sim_count_rst <= 0;
			end
		end
	end
	
	always @ (posedge txclk or negedge rstn) begin
        if (~rstn) begin
			genData <= 128'hFFFF_FFFF_FFFF_FFFF_FFFF_FFFF_FFFF_FFFF; 
			shift <= 1'b0;
			last_bit <= 1'b0;
		end 
		else if (txclk_en) begin
			if (RANDOMIZE & inReady & outValid & shift) begin
				last_bit <= genData[MAX_DATA_WIDTH-1];  
				genData <= genData << 1;
				genData[0] <= last_bit;
				shift <= 0;
			end else if (RANDOMIZE & inReady & outValid ) begin
				genData <= genData ^ MASK_DATA;
				shift <= 1;
			end else if ( inReady & outValid) begin
				genData <= genData + 1'b1;
			end else begin
				genData <= genData;
			end
		end
	end

	always @ (*) begin
	  case ( quad_octets_cnt )
		16'h0000: Data = DEST_MAC_ADDR[47:40]; 
		16'h0001: Data = DEST_MAC_ADDR[39:32]; 
		16'h0002: Data = DEST_MAC_ADDR[31:24]; 
		16'h0003: Data = DEST_MAC_ADDR[23:16]; 
		16'h0004: Data = DEST_MAC_ADDR[15:8]; 
		16'h0005: Data = DEST_MAC_ADDR[7:0]; 
	    
	    16'h0006: Data = SRC_MAC_ADDR[47:40];
		16'h0007: Data = SRC_MAC_ADDR[39:32]; 
		16'h0008: Data = SRC_MAC_ADDR[31:24]; 
		16'h0009: Data = SRC_MAC_ADDR[23:16]; 
		16'h000a: Data = SRC_MAC_ADDR[15:8]; 
		16'h000b: Data = SRC_MAC_ADDR[7:0]; 

	    16'h000c: Data = FRAME_LEN_cnt[15:8];
	    16'h000d: Data = FRAME_LEN_cnt[7:0]; 
		default : Data = (genData[7:0]^genData[15:8]^genData[23:16]^genData[31:24]^genData[39:32]^genData[47:40]^genData[55:48]^genData[63:56]^genData[71:64]^genData[79:72]^genData[87:80]^genData[95:88]^genData[103:96]^genData[111:104]^genData[119:112]^genData[127:120]);
      endcase		
	end
	
	assign outData = Data;
	assign outLast = (outLast_reg | FRAME_LEN_cnt <= 2) & (inReady) & (~outLast_off); 
	assign outKeep = outValid; 
	assign outUser = 1'b0;
	assign outReady = 1'b1;

	always @(posedge rxclk or negedge rstn) begin
		if (~rstn) begin
			rcvd_octet_cnt  <= 16'd0;
			compareFail     <= 1'b0;
			rcvd_pkt_cnt    <= NUM_PKT;
			inValid_reg     <= 1'b0;
			rcvd_FRAME_LEN_cnt <= FRAME_LEN_INIT;
			
			rx_min_pkt_len <= FRAME_LEN_MIN;
			rx_max_pkt_len <= FRAME_LEN_MAX;
			rx_rand_pkt_len <= FRAME_LEN_INIT;
			rx_inc_pkt_len <= FRAME_LEN_INIT;
			rx_lfsr <= 16'hACE1;
		end
		else if (rxclk_en) begin
			if (inValid & inLast) begin
				if (frame_length_i == 2'd0) begin
					rcvd_FRAME_LEN_cnt <= FRAME_LEN_INIT;
				end else if (frame_length_i == 2'd1) begin
					rcvd_FRAME_LEN_cnt <= rx_rand_pkt_len;
					rx_lfsr <= {rx_lfsr[14:0], rx_feedback};
					rx_rand_pkt_len <= rx_min_pkt_len + (rx_lfsr[13:0] % rx_range);
				end else if (frame_length_i == 2'd2) begin
					if (rx_inc_pkt_len == rx_max_pkt_len) begin
						rx_inc_pkt_len <= rx_min_pkt_len;
					end else begin
						rx_inc_pkt_len <= rx_inc_pkt_len + 1;
					end
					rcvd_FRAME_LEN_cnt  <= rx_inc_pkt_len;
				end
			end
			rcvd_octet_cnt  <= (inLast)? 16'd0 : (inValid)? rcvd_octet_cnt + 1'b1 : rcvd_octet_cnt;
			compareFail     <= (compareFail)? 1'b1 : (~inValid_reg)? 1'b0 : ~comparePass;
			rcvd_pkt_cnt    <= (inLast&inValid)? rcvd_pkt_cnt - 1'b1 : rcvd_pkt_cnt;
			inValid_reg     <= inValid;
			//rcvd_FRAME_LEN_cnt <= (inLast&inValid)? ((rcvd_FRAME_LEN_cnt==FRAME_LEN_MAX)? FRAME_LEN_INIT:(rcvd_FRAME_LEN_cnt + 1'b1)) : rcvd_FRAME_LEN_cnt;
		end
	end

	
	always @ (posedge rxclk or negedge rstn) begin
        if (~rstn) begin
			rcvd_data_field <= 128'hFFFF_FFFF_FFFF_FFFF_FFFF_FFFF_FFFF_FFFF;
			rcvd_shift <= 1'b0;
			rcvd_last_bit <= 1'b0;
		end 
		else if (rxclk_en) begin
			if (RANDOMIZE & inValid & rcvd_shift) begin
				rcvd_last_bit <= rcvd_data_field[MAX_DATA_WIDTH-1];
				rcvd_data_field <= rcvd_data_field << 1;
				rcvd_data_field[0] <= rcvd_last_bit;
				rcvd_shift <= 0;
			end else if (RANDOMIZE & inValid ) begin
				rcvd_data_field <= rcvd_data_field ^ MASK_DATA;
				rcvd_shift <= 1;
			end else if ( inValid ) begin
				rcvd_data_field <= rcvd_data_field + 1'b1;
			end else begin
				rcvd_data_field <= rcvd_data_field;
			end
		end
	end

	always @ (posedge rxclk or negedge rstn) begin
        if (~rstn) begin
			comparePass <= 1'b1;
		end
		else if (rxclk_en) begin
			case (rcvd_octet_cnt) 
				16'h0000: comparePass <= ~|((inData) ^ (DEST_MAC_ADDR[47:40]));
				16'h0001: comparePass <= ~|((inData) ^ (DEST_MAC_ADDR[39:32]));
				16'h0002: comparePass <= ~|((inData) ^ (DEST_MAC_ADDR[31:24]));
				16'h0003: comparePass <= ~|((inData) ^ (DEST_MAC_ADDR[23:16]));
				16'h0004: comparePass <= ~|((inData) ^ (DEST_MAC_ADDR[15:8]));
				16'h0005: comparePass <= ~|((inData) ^ (DEST_MAC_ADDR[7:0]));

				16'h0006: comparePass <= ~|((inData) ^ (SRC_MAC_ADDR[47:40]));
				16'h0007: comparePass <= ~|((inData) ^ (SRC_MAC_ADDR[39:32]));
				16'h0008: comparePass <= ~|((inData) ^ (SRC_MAC_ADDR[31:24]));
				16'h0009: comparePass <= ~|((inData) ^ (SRC_MAC_ADDR[23:16]));
				16'h000a: comparePass <= ~|((inData) ^ (SRC_MAC_ADDR[15:8]));
				16'h000b: comparePass <= ~|((inData) ^ (SRC_MAC_ADDR[7:0]));
				
				16'h000c: comparePass <= ~|((inData) ^ (rcvd_FRAME_LEN_cnt[15:8]));
				16'h000d: comparePass <= ~|((inData) ^ (rcvd_FRAME_LEN_cnt[7:0]));
		
				default: begin
					comparePass <= ~|((inData) ^ (rcvd_data_field[7:0]^rcvd_data_field[15:8]^rcvd_data_field[23:16]^rcvd_data_field[31:24]^rcvd_data_field[39:32]^rcvd_data_field[47:40]^rcvd_data_field[55:48]^rcvd_data_field[63:56]^rcvd_data_field[71:64]^rcvd_data_field[79:72]^rcvd_data_field[87:80]^rcvd_data_field[95:88]^rcvd_data_field[103:96]^rcvd_data_field[111:104]^rcvd_data_field[119:112]^rcvd_data_field[127:120])); 
				end
			endcase 
		end
	end
endmodule