//==========================================================================
// Module : tb_apb_mst - APB Master
//==========================================================================
module tb_apb_mst
( //--begin_ports--
//--------------------------------------------------------------------------
// Inputs
//--------------------------------------------------------------------------
  input       [31:0]            apb_prdata,
  input                         apb_pready,
  input                         apb_pslverr,
//--------------------------------------------------------------------------
// Outputs
//--------------------------------------------------------------------------
  input                         apb_pclk,
  input                         apb_preset_n,
  output reg  [31:0]            apb_paddr,
  output reg                    apb_penable,
  output reg                    apb_psel,
  output reg  [31:0]            apb_pwdata,
  output reg                    apb_pwrite,
  output reg                    done
); //--end_ports--
//--------------------------------------------------------------------------
//--- Combinational Wire/Reg ---
//--------------------------------------------------------------------------

//--------------------------------------------------------------------------
//--- Registers ---
//--------------------------------------------------------------------------
reg [1:0]  trans_idle_time;
reg        trans_type;
reg [31:0] addr;
  
initial begin
  apb_paddr   = 0;
  apb_penable = 0;
  apb_psel    = 0;
  apb_pwdata  = 0;
  apb_pwrite  = 0;
  
  addr        = 'h100;

end

task m_write
(
  input  [31:0] addr,
  input  [31:0] data
);
  reg           done;
  begin
      apb_psel    <= 1'b1;
      apb_pwrite  <= 1'b1;
      apb_pwdata  <= data;
      apb_paddr   <= addr;
    @(posedge apb_pclk);
      apb_penable <= 1'b1;

    done = 0;
    while(!done) begin
      @(posedge apb_pclk);
        done = apb_pready;
    end
    apb_psel    <= 1'b0;
    apb_penable <= 1'b0;
    apb_pwrite  <= 1'b0;
  end
endtask // m_write

task m_read
(
  input  [31:0] addr,
  output [31:0] data
);
  reg           done;
  begin
      apb_psel    <= 1'b1;
      apb_pwrite  <= 1'b0;
      apb_paddr   <= addr;
    @(posedge apb_pclk);
      apb_penable <= 1'b1;

    done = 0;
    data = {32{1'bx}};
    while(!done) begin
      @(posedge apb_pclk);
        done = apb_pready;
    end
    data = apb_prdata;
    apb_psel    <= 1'b0;
    apb_penable <= 1'b0;
  end
endtask // m_read

endmodule //--tb_apb_mst--

