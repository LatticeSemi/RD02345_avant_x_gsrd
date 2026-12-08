
module lscc_3digit_7seg #(parameter CYCLE_PER_DIGIT = 300000) (
    // Clock
    input clk_i, 
    // Reset
    input rst_n_i, 
    // Input
    input d1_a_i, 
    input d1_b_i, 
    input d1_c_i, 
    input d1_d_i, 
    input d1_e_i, 
    input d1_f_i, 
    input d1_g_i, 
    input d1_dp_i, 
    input d2_a_i, 
    input d2_b_i, 
    input d2_c_i, 
    input d2_d_i, 
    input d2_e_i, 
    input d2_f_i, 
    input d2_g_i, 
    input d2_dp_i, 
    input d3_a_i, 
    input d3_b_i, 
    input d3_c_i, 
    input d3_d_i, 
    input d3_e_i, 
    input d3_f_i, 
    input d3_g_i, 
    input d3_dp_i, 
    // Output
    output reg a_o, 
    output reg b_o, 
    output reg c_o, 
    output reg d_o, 
    output reg e_o, 
    output reg f_o, 
    output reg g_o, 
    output reg dp_o, 
    output reg digit_1_o, 
    output reg digit_2_o, 
    output reg digit_3_o) ;
    localparam CNT_WIDTH = $clog2(CYCLE_PER_DIGIT) ; 
    // Internal signals
    wire [2:0] a_int ; 
    wire [2:0] b_int ; 
    wire [2:0] c_int ; 
    wire [2:0] d_int ; 
    wire [2:0] e_int ; 
    wire [2:0] f_int ; 
    wire [2:0] g_int ; 
    wire [2:0] dp_int ; 
    reg [(CNT_WIDTH - 1):0] cnt ; 
    reg switch ; 
    reg [1:0] active_digit ; 
    // Remap to internal signals
    assign a_int = {d3_a_i,
                d2_a_i,
                d1_a_i} ; 
    assign b_int = {d3_b_i,
                d2_b_i,
                d1_b_i} ; 
    assign c_int = {d3_c_i,
                d2_c_i,
                d1_c_i} ; 
    assign d_int = {d3_d_i,
                d2_d_i,
                d1_d_i} ; 
    assign e_int = {d3_e_i,
                d2_e_i,
                d1_e_i} ; 
    assign f_int = {d3_f_i,
                d2_f_i,
                d1_f_i} ; 
    assign g_int = {d3_g_i,
                d2_g_i,
                d1_g_i} ; 
    assign dp_int = {d3_dp_i,
                d2_dp_i,
                d1_dp_i} ; 
    // Digit switching control logic
    always
        @(posedge clk_i or 
            negedge rst_n_i)
        begin
            if ((!rst_n_i)) 
                begin
                    cnt <=  {CNT_WIDTH{1'b0}} ;
                    switch <=  1'b1 ;
                    active_digit <=  2'b00 ;
                end
            else
                begin
                    if ((cnt > CYCLE_PER_DIGIT)) 
                        begin
                            cnt <=  7'h0 ;
                            switch <=  1'b1 ;
                        end
                    else
                        begin
                            cnt <=  (cnt + 1'b1) ;
                            switch <=  1'b0 ;
                        end
                    if (switch) 
                        begin
                            active_digit <=  ((active_digit == 2'b10) ? 2'b00 : (active_digit + 1'b1)) ;
                        end
                end
        end
    // Output
    always
        @(posedge clk_i or 
            negedge rst_n_i)
        begin
            if ((!rst_n_i)) 
                begin
                    a_o <=  1'b0 ;
                    b_o <=  1'b0 ;
                    c_o <=  1'b0 ;
                    d_o <=  1'b0 ;
                    e_o <=  1'b0 ;
                    f_o <=  1'b0 ;
                    g_o <=  1'b0 ;
                    dp_o <=  1'b0 ;
                    digit_1_o <=  1'b0 ;
                    digit_2_o <=  1'b0 ;
                    digit_3_o <=  1'b0 ;
                end
            else
                begin
                    a_o <=  ((active_digit == 2'b00) ? a_int[0] : ((active_digit == 2'b01) ? a_int[1] : a_int[2])) ;
                    b_o <=  ((active_digit == 2'b00) ? b_int[0] : ((active_digit == 2'b01) ? b_int[1] : b_int[2])) ;
                    c_o <=  ((active_digit == 2'b00) ? c_int[0] : ((active_digit == 2'b01) ? c_int[1] : c_int[2])) ;
                    d_o <=  ((active_digit == 2'b00) ? d_int[0] : ((active_digit == 2'b01) ? d_int[1] : d_int[2])) ;
                    e_o <=  ((active_digit == 2'b00) ? e_int[0] : ((active_digit == 2'b01) ? e_int[1] : e_int[2])) ;
                    f_o <=  ((active_digit == 2'b00) ? f_int[0] : ((active_digit == 2'b01) ? f_int[1] : f_int[2])) ;
                    g_o <=  ((active_digit == 2'b00) ? g_int[0] : ((active_digit == 2'b01) ? g_int[1] : g_int[2])) ;
                    dp_o <=  ((active_digit == 2'b00) ? dp_int[0] : ((active_digit == 2'b01) ? dp_int[1] : dp_int[2])) ;
                    digit_1_o <=  (active_digit == 2'b00) ;
                    digit_2_o <=  (active_digit == 2'b01) ;
                    digit_3_o <=  (active_digit == 2'b10) ;
                end
        end
endmodule



