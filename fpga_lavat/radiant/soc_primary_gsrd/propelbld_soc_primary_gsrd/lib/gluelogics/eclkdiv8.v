
module eclkdiv8 (
    input rstn, 
    input clk_i, 
    output clk_o) ;
    wire clk_div1 ; 
    wire eclk_sync ; 
    wire eclk_sync_div1 ; 
    ECLKSYNCA u0_ECLKSYNC (.ECLKIN(clk_i), 
                .SYNC(1'b0), 
                .RST(1'b0), 
                .ECLKOUT(eclk_sync)) ; 
    ECLKDIVA #(.ALIGN("DISABLED"),
            .CLK_DIV("4"),
            .GSR("DISABLED"),
            .PHYBY4_SEL("DISABLED"),
            .RATE("HALF")) u1_ECLKDIV (.ECLKIN(eclk_sync), 
                .ALIGNWD(1'b0), 
                .RST((~rstn)), 
                .ECLKDIVOUT(clk_div1)) ; 
    ECLKSYNCA u1_ECLKSYNC (.ECLKIN(clk_div1), 
                .SYNC(1'b0), 
                .RST(1'b0), 
                .ECLKOUT(eclk_sync_div1)) ; 
    ECLKDIVA #(.ALIGN("DISABLED"),
            .CLK_DIV("2"),
            .GSR("DISABLED"),
            .PHYBY4_SEL("DISABLED"),
            .RATE("HALF")) u2_ECLKDIV (.ECLKIN(eclk_sync_div1), 
                .ALIGNWD(1'b0), 
                .RST((~rstn)), 
                .ECLKDIVOUT(clk_o)) ; 
endmodule



