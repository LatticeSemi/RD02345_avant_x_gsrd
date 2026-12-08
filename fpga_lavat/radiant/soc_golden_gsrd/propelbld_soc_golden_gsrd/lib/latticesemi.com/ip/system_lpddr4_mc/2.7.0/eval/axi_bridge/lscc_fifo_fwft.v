// FIXME: Support REGMODE=reg also
module lscc_fifo_fwft #(
  parameter WIDTH = 0
)
(
  input                  clk_i    ,
  input                  rst_i    ,
  input                  rd_en_i  ,
  input                  empty_i  ,
  output                 rd_en_o  ,
  input      [WIDTH-1:0] rd_data_i,
  output     [WIDTH-1:0] rd_data_o,
  output                 empty_nxt,
  output reg             empty_o /* synthesis syn_presrve=1*/
);
   
  reg    out_valid /* synthesis syn_presrve=1*/;
  reg    out_valid_nxt;
  
  assign rd_en_o    = ~empty_i & (~out_valid | (rd_en_i & out_valid));
//  assign empty_o    = !out_valid;
  assign rd_data_o  = rd_data_i ;
  
  always@(*) begin
      if (rd_en_o)
        out_valid_nxt = 1;
      else if (rd_en_i)
        out_valid_nxt = 0;
      else 
        out_valid_nxt = out_valid;
  end
  
  assign empty_nxt = ~out_valid_nxt;

  always @(posedge clk_i or posedge rst_i) begin
    if (rst_i) begin
      out_valid  <= 1'b0;
      empty_o    <= 1'b1;
    end
    else begin
      out_valid <= out_valid_nxt;
      empty_o   <= ~out_valid_nxt;
    end 
  end
  
endmodule
