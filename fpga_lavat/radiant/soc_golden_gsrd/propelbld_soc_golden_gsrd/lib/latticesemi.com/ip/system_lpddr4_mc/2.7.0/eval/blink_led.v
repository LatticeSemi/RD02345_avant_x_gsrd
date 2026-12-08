//   ==================================================================
//   >>>>>>>>>>>>>>>>>>>>>>> COPYRIGHT NOTICE <<<<<<<<<<<<<<<<<<<<<<<<<
//   ------------------------------------------------------------------
//   Copyright (c) 2014 by Lattice Semiconductor Corporation
//   ALL RIGHTS RESERVED 
//   ------------------------------------------------------------------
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
//   --------------------------------------------------------------------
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
// --------------------------------------------------------------------
//------------------------------------------------------------
// File name:  blink_led.v
//
//------------------------------------------------------------
// Description:
// Blinks an LED to show that the clock is alive
//------------------------------------------------------------



//----------------------------------------------------------------------------
//                                                                          --
//                         ENTITY DECLARATION                               --
//                                                                          --
//----------------------------------------------------------------------------
module blink_led #(
    parameter CLK_FREQ  = 32'd270000000,  // in Hz
    parameter OUT_WIDTH = 1
)(
    // inputs
    input	wire		         clk,		// 
    input	wire	             rstn,	    // asynchronous reset
    // outputs
    output	reg  [OUT_WIDTH-1:0] LED_array
);


// wires (assigns)

// regs (always)
reg	    [31:0]	clk_div;	    // enough bits for clk_freq =< 900Mhz
reg		[2:0]	count;
reg             enable;

//-------------------------------------//
//-- assign (non-process) operations --//
//-------------------------------------//


//-------------------------------------//
//---- always (process) operations ----//
//-------------------------------------//

//   (this process can be disabled if external enable is available)
//
always @ (posedge clk or negedge rstn)
	if (!rstn) begin 
        clk_div <= 0;
        enable <= 0;
	end else begin
        if (clk_div >= (CLK_FREQ/14)) begin
            clk_div <= 0;
            enable <= 1;
        end else begin                      
            clk_div <= clk_div + 1;
            enable <= 0;
        end
    end



//  sequence counter 
//
always @ (posedge clk or negedge rstn)
	if (!rstn) begin 
        count <= 0;
	end else begin
		if (enable) begin 
            if (count >= 7 )    count <= 0;
            else                count <= count + 1;
        end
    end

//  kitcar decode 
//
reg [7:0] led_array_r0;
reg [7:0] led_array_r1;

always @ (posedge clk or negedge rstn)
	if (!rstn) begin 
        LED_array    <= {OUT_WIDTH{1'b0}};
        led_array_r0 <= 8'h0;
        led_array_r1 <= 8'h0;
	end else begin
        case (count)
             0      : led_array_r0 <= 8'b10000000;
             1      : led_array_r0 <= 8'b01000000;
             2      : led_array_r0 <= 8'b00100000;
             3      : led_array_r0 <= 8'b00010000;
             4      : led_array_r0 <= 8'b00001000;
             5      : led_array_r0 <= 8'b00000100;
             6      : led_array_r0 <= 8'b00000010;
             7      : led_array_r0 <= 8'b00000001;
            default : led_array_r0 <= 0;
        endcase
        // Use double FF so it can placed in far IO
        led_array_r1 <= led_array_r0;
        LED_array    <= led_array_r1[OUT_WIDTH-1:0];
    end

endmodule
