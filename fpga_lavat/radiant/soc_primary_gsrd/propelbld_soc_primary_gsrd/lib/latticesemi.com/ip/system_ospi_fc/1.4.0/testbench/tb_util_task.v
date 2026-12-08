`ifndef __TB_UTIL_TASK__
`define __TB_UTIL_TASK__

localparam                    FLASH_IO_MODE_EXTSPI       = 8'hFF;
localparam                    FLASH_IO_MODE_OCTSPI       = 8'hE7;
localparam                    FLASH_IO_MODE_EXTSPI_NODQS = 8'hDF;
localparam                    FLASH_IO_MODE_OCTSPI_NODQS = 8'hC7;

reg           [7:0]           __X8FLASH_CFG_IO_MODE;
reg           [7:0]           __X8FLASH_CFG_ADR_MODE;
reg           [7:0]           __X8FLASH_CFG_XIP_MODE;
reg           [7:0]           __X8FLASH_CFG_DUMMY_C;

wire                          __X4FLASH_CFG_QUAD_EN;
reg                           __X4FLASH_STS_QUAD_EN;
reg                           __X4FLASH_REG_QUAD_EN;
reg                           __X4FLASH_CFG_ADR_MODE;
reg           [1:0]           __X4FLASH_CFG_DUMMY_C;

initial begin
  force __X8FLASH_CFG_IO_MODE  = u_octal_flash_model.vcr_u.vcr[`IO_MODE_DEFINITIONS];
  force __X8FLASH_CFG_ADR_MODE = u_octal_flash_model.vcr_u.vcr[`BEYOND_128Mb_ADDRESS_CONFIG];
  force __X8FLASH_CFG_XIP_MODE = u_octal_flash_model.vcr_u.vcr[`XIP_CONFIGURATION];
  force __X8FLASH_CFG_DUMMY_C  = u_octal_flash_model.vcr_u.vcr[`ARRAY_READ_DUMMY_CYCLE];

  force __X4FLASH_REG_QUAD_EN  = u_quad_flash_model.ENQUAD;
  force __X4FLASH_STS_QUAD_EN  = u_quad_flash_model.Status_Reg[6];
  force __X4FLASH_CFG_DUMMY_C  = u_quad_flash_model.CR[7:6];
  force __X4FLASH_CFG_ADR_MODE = u_quad_flash_model.CR[5];
end

assign __X4FLASH_CFG_QUAD_EN = __X4FLASH_REG_QUAD_EN;

// ------------------------------------------------------------------------------------------------------------
function [3:0] encode_spi_io_width;
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  begin
                                  // CMD,    ADDR,   DATA
    encode_spi_io_width = (io_width == {SPI_X1, SPI_X1, SPI_X1})? 4'h0 :
                          (io_width == {SPI_X2, SPI_X2, SPI_X2})? 4'h1 :
                          (io_width == {SPI_X4, SPI_X4, SPI_X4})? 4'h2 :
                          (io_width == {SPI_X8, SPI_X8, SPI_X8})? 4'h3 :
                          (io_width == {SPI_X1, SPI_X1, SPI_X2})? 4'h4 :
                          (io_width == {SPI_X1, SPI_X2, SPI_X2})? 4'h5 :
                          (io_width == {SPI_X1, SPI_X1, SPI_X4})? 4'h8 :
                          (io_width == {SPI_X1, SPI_X4, SPI_X4})? 4'h9 :
                          (io_width == {SPI_X1, SPI_X1, SPI_X8})? 4'hC :
                          (io_width == {SPI_X1, SPI_X8, SPI_X8})? 4'hD :
                                                                  4'h0;
  end
endfunction // encode_spi_io_width

function [9*8:1] str_decode_io_width;
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg     [9*8-1:0]           str_decode;
  integer                     idx;
  begin
    str_decode = {(9*8){1'b0}};
    for(idx=0; idx<3; idx=idx+1) begin
      case(io_width[idx*2+:2])
        2'd1    : str_decode[idx*3*8+:3*8] = "X2 ";
        2'd2    : str_decode[idx*3*8+:3*8] = "X4 ";
        2'd3    : str_decode[idx*3*8+:3*8] = "X8 ";
        default : str_decode[idx*3*8+:3*8] = "X1 ";
      endcase
    end
    str_decode_io_width = str_decode;
  end
endfunction // str_decode_io_width

function [3*8:1] str_decode_io_rate;
  input                       io_rate;
  begin
    str_decode_io_rate = (io_rate)? "DTR" : "STR";
  end
endfunction // str_decode_io_rate

function [7*8:1] str_decode_addr_mode;
  input                       addr_mode;
  begin
    str_decode_addr_mode = (addr_mode)? "4 BYTES" : "3 BYTES";
  end
endfunction // str_decode_addr_mode

function [21*8:1] str_decode_reg_type;
  input   [2:0]               reg_type;
  begin
    str_decode_reg_type = (reg_type == 0)? "Volatile" :
                          (reg_type == 1)? "Non-Volatile" :
                          (reg_type == 2)? "Status" :
                          (reg_type == 3)? "Protection Management" :
                          (reg_type == 4)? "General Purpose" :
                                           "Unknown Register Type" ;
  end
endfunction // str_decode_reg_type

function [18*8:1] str_decode_qsf_reg;
  input   [2:0]               reg_type;
  begin
    str_decode_qsf_reg = (reg_type == 1)? "Configuration" :
                         (reg_type == 2)? "Extended Address" :
                         (reg_type == 3)? "Lock" :
                         (reg_type == 4)? "Dynamic Protection" :
                                          "Status";
  end
endfunction // str_decode_qsf_reg

function [20*8:1] str_decode_erase_type;
  input   [1:0]               erase_type;
  begin
    case(erase_type)
      2'd1    : str_decode_erase_type = "32KB Subsector Erase";
      2'd2    : str_decode_erase_type = "Sector Erase (128KB)";
      2'd3    : str_decode_erase_type = "Bulk/Chip Erase     ";
      default : str_decode_erase_type = " 4KB Subsector Erase";
    endcase
  end
endfunction // str_decode_erase_type

function [20*8:1] str_decode_qsf_erase;
  input   [1:0]               erase_type;
  begin
    case(erase_type)
      2'd1    : str_decode_qsf_erase = "32KB Block Erase";
      2'd2    : str_decode_qsf_erase = "64KB Block Erase";
      2'd3    : str_decode_qsf_erase = "Chip Erase";
      default : str_decode_qsf_erase = "4KB Sector Erase";
    endcase
  end
endfunction // str_decode_qsf_erase

function [33*8:1] str_decode_prog_type;
  input   [1:0]               prog_type;
  begin
    case(prog_type)
      2'd1    : str_decode_prog_type = "Octal Input Fast Program         ";
      2'd2    : str_decode_prog_type = "Extended Octal Input Fast Program";
      default : str_decode_prog_type = "Page Program                     ";
    endcase
  end
endfunction // str_decode_prog_type

function [22*8:1] str_decode_qsf_prog;
  input   [1:0]               prog_type;
  begin
    case(prog_type)
      2'd1    : str_decode_qsf_prog = "Quad Page Program";
      2'd2    : str_decode_qsf_prog = "Page Program (4B)";
      2'd3    : str_decode_qsf_prog = "Quad Page Program (4B)";
      default : str_decode_qsf_prog = "Page Program";
    endcase
  end
endfunction // str_decode_qsf_prog

function [26*8:1] str_decode_read_type;
  input   [2:0]               read_type;
  begin
    case(read_type)
      3'd1    : str_decode_read_type = "Fast Read                 ";
      3'd2    : str_decode_read_type = "Octal Output Fast Read    ";
      3'd3    : str_decode_read_type = "Octal I/O Fast Read       ";
      3'd4    : str_decode_read_type = "DDR Octal Output Fast Read";
      3'd5    : str_decode_read_type = "DDR Octal I/O Fast Read   ";
      default : str_decode_read_type = "Read                      ";
    endcase
  end
endfunction // str_decode_read_type

function [16*8:1] str_decode_qsf_read;
  input   [3:0]               read_type;
  begin
    case(read_type)
      4'd1    : str_decode_qsf_read = "Fast Read";
      4'd2    : str_decode_qsf_read = "2X IO Read";
      4'd3    : str_decode_qsf_read = "Dual Output Read";
      4'd4    : str_decode_qsf_read = "Quad Read";
      4'd5    : str_decode_qsf_read = "Fast DTR Read";
      4'd6    : str_decode_qsf_read = "2X IO DTR Read";
      4'd7    : str_decode_qsf_read = "4X IO Read";
      4'd8    : str_decode_qsf_read = "4X IO DTR Read";
      default : str_decode_qsf_read = "Read";
    endcase
  end
endfunction // str_decode_qsf_read

function [23*8:1] str_decode_pkt_format;
  input                       pkt_fmt;
  begin
    str_decode_pkt_format = (pkt_fmt)? "Supported Flash Command" : "Generic SPI Command";
  end
endfunction // str_decode_pkt_format

// ------------------------------------------------------------------------------------------------------------
task wait_ip_busy_status;
  input                       wait_value; // wait until this value is read
  reg                         spi_busy;
  reg                         spi_has_started;
  reg                         wait_done;
  reg     [31:0]              rdat;
  begin
    rdat            = 32'd0;
    spi_busy        = ~wait_value;
    spi_has_started = 1'b0;
    wait_done       = 1'b0;
    `N_MSG(("Polling Register spi_busy Started..."))
    while(!wait_done) begin
      `AXI4_REG_RD32(`OSPI_DEBUG_INFO0_ADDR,rdat); // read debug info 0 register
      spi_busy        = rdat[0];
      spi_has_started = rdat[3] | spi_has_started;
      wait_done       = spi_has_started & (spi_busy == wait_value);
      `D_MSG(("Polling Register spi_busy=%0b... (spi_has_started=%0b)",spi_busy,spi_has_started))
      if(!wait_done) `TIME_DELAY(20,clk_i)
    end
    `N_MSG(("Polling Register spi_busy Done. (value=%0b)",spi_busy))
  end
endtask // wait_ip_busy_status

// ------------------------------------------------------------------------------------------------------------
task setup_direct_octal_flash_access;
  input                       io_mode;      // 0 - extended SPI 1 - Octal DDR
  input                       addr_mode;    // 0 - 3bytes 1 - 4 bytes
  input   [1:0]               ext_prog_op;  // 0 - page program, 1 - octal input fast program
                                            // 2 - octal input extended fast program
  input   [1:0]               ext_read_op;  // 0 - read, 1 - fast read, 2 - octal output fast read
                                            // 3 - octal i/o fast read

  output  [4:0]               fcc_valid;      // indicate if FCC are supported or not
  output  [1:0]               act_prog_op;    // actual command code
  output  [1:0]               act_read_op;    // actual command code

  reg     [31:0]              wdat;
  reg     [31:0]              rdat;
  reg     [15:0]              fcc_wren;
  reg     [15:0]              fcc_rdsr;
  reg     [15:0]              fcc_rdscur;
  reg     [15:0]              fcc_prog;
  reg     [15:0]              fcc_fastrd;
  integer                     idx;
  begin
    fcc_valid = {5{1'b1}}; // assume valid by default

    if(EN_CAP_SET_FCC) begin // check programmable FCC
      `N_MSG(("Checking Programmable Flash command code..."))
      // read the registers
      `AXI4_REG_RD32(`OSPI_SUPCMDCODE0_ADDR,rdat);
      fcc_wren    = rdat[15:0];
      `AXI4_REG_RD32(`OSPI_SUPCMDCODE1_ADDR,rdat);
      fcc_rdsr    = rdat[15:0];
      fcc_rdscur  = rdat[31:16];
      `AXI4_REG_RD32(`OSPI_SUPCMDCODE2_ADDR,rdat);
      fcc_prog    = rdat[15:0];
      fcc_fastrd  = rdat[31:16];

      act_prog_op = ext_prog_op;
      act_read_op = ext_read_op;
    end
    else begin // check GUI parameters
      `N_MSG(("Checking Non-Programmable Flash command code..."))
      fcc_wren  [ 7:0] = FLASHCMD_WREN0;
      fcc_wren  [15:8] = FLASHCMD_WREN0;
      fcc_rdsr  [ 7:0] = FLASHCMD_RDSR0;
      fcc_rdsr  [15:8] = FLASHCMD_RDSR1;
      fcc_rdscur[ 7:0] = FLASHCMD_RDSCUR0;
      fcc_rdscur[15:8] = FLASHCMD_RDSCUR1;
      fcc_prog  [ 7:0] = FLASHCMD_PROG0;
      fcc_prog  [15:8] = FLASHCMD_PROG1;
      fcc_fastrd[ 7:0] = FLASHCMD_READ0;
      fcc_fastrd[15:8] = FLASHCMD_READ1;

      act_prog_op = (fcc_prog[7:0] == 8'h02)? 2'd0 :
                    (fcc_prog[7:0] == 8'h82)? 2'd1 :
                    (fcc_prog[7:0] == 8'hC2)? 2'd2 :
                    (fcc_prog[7:0] == 8'h12)? 2'd0 :
                    (fcc_prog[7:0] == 8'h84)? 2'd1 :
                    (fcc_prog[7:0] == 8'h8E)? 2'd2 :
                                              2'd0 ;

      act_read_op = (fcc_fastrd[7:0] == 8'h0B)? 2'd1 :
                    (fcc_fastrd[7:0] == 8'h8B)? 2'd2 :
                    (fcc_fastrd[7:0] == 8'hCB)? 2'd3 :
                    (fcc_fastrd[7:0] == 8'h0C)? 2'd1 :
                    (fcc_fastrd[7:0] == 8'h7C)? 2'd2 :
                    (fcc_fastrd[7:0] == 8'hCC)? 2'd3 :
                    (fcc_fastrd[7:0] == 8'h03)? 2'd0 :
                    (fcc_fastrd[7:0] == 8'h13)? 2'd0 :
                                                2'd1 ;
    end
    `N_MSG(("--- Write Enable             : %4h",fcc_wren))
    `N_MSG(("--- Read Status Register     : %4h",fcc_rdsr))
    `N_MSG(("--- Read Flag Status Register: %4h",fcc_rdscur))
    `N_MSG(("--- Page Program             : %4h",fcc_prog))
    `N_MSG(("--- Fast Read                : %4h",fcc_fastrd))

    fcc_valid[0] = (fcc_wren  [7:0] == 8'h06);
    fcc_valid[1] = (fcc_rdsr  [7:0] == 8'h05);
    fcc_valid[2] = (fcc_prog  [7:0] == 8'h02) |
                   (fcc_prog  [7:0] == 8'h82) |
                   (fcc_prog  [7:0] == 8'hC2) |
                   (fcc_prog  [7:0] == 8'h12) |
                   (fcc_prog  [7:0] == 8'h84) |
                   (fcc_prog  [7:0] == 8'h8E);
    fcc_valid[3] = (fcc_fastrd[7:0] == 8'h0B) |
                   (fcc_fastrd[7:0] == 8'h8B) |
                   (fcc_fastrd[7:0] == 8'hCB) |
                   (fcc_fastrd[7:0] == 8'h9D) |
                   (fcc_fastrd[7:0] == 8'hFD) |
                   (fcc_fastrd[7:0] == 8'h0C) |
                   (fcc_fastrd[7:0] == 8'h7C) |
                   (fcc_fastrd[7:0] == 8'hCC) |
                   (fcc_fastrd[7:0] == 8'h03) |
                   (fcc_fastrd[7:0] == 8'h13);
    fcc_valid[4] = (fcc_rdscur[7:0] == 8'h70);

    for(idx=0; idx<5; idx=idx+1) begin
      if(EN_CAP_SET_FCC | (fcc_valid == {5{1'b1}})) begin
        case(idx)
          0       : begin
            if(~fcc_valid[idx]) begin
              fcc_wren  = {2{8'h06}};
              wdat      = {16'd0,fcc_wren};
              `AXI4_REG_WR32(`OSPI_SUPCMDCODE0_ADDR,wdat,4'hF);
              `N_MSG(("Reprogramming Flash command code for Write Enable: %4h",fcc_wren))
              fcc_valid[0] = 1'b1;
            end
          end
          1       : begin
            if(~fcc_valid[idx]) begin
              fcc_rdsr  = {2{8'h05}};
              wdat      = {fcc_rdscur,fcc_rdsr};
              `AXI4_REG_WR32(`OSPI_SUPCMDCODE1_ADDR,wdat,4'hF);
              `N_MSG(("Reprogramming Flash command code for Read Status Register: %4h",fcc_rdsr))
              fcc_valid[1] = 1'b1;
            end
          end
          2       : begin
            fcc_prog  = (io_mode         )? {2{8'h02}} :
                        (ext_prog_op == 1)? ((addr_mode)? {2{8'h84}} : {2{8'h82}}) :
                        (ext_prog_op == 2)? ((addr_mode)? {2{8'h8E}} : {2{8'hC2}}) :
                                            ((addr_mode)? {2{8'h12}} : {2{8'h02}}) ;
            wdat      = {fcc_fastrd,fcc_prog};
            `AXI4_REG_WR32(`OSPI_SUPCMDCODE2_ADDR,wdat,4'hF);
            `N_MSG(("Reprogramming Flash command code for Page Program: %4h",fcc_prog))
            fcc_valid[2] = 1'b1;
          end
          3       : begin
            fcc_fastrd  = (io_mode         )? {2{8'h0B}} :
                          (ext_read_op == 1)? ((addr_mode)? {2{8'h0C}} : {2{8'h0B}}) :
                          (ext_read_op == 2)? ((addr_mode)? {2{8'h7C}} : {2{8'h8B}}) :
                          (ext_read_op == 3)? ((addr_mode)? {2{8'hCC}} : {2{8'hCB}}) :
                                              ((addr_mode)? {2{8'h03}} : {2{8'h13}}) ;
            wdat        = {fcc_fastrd,fcc_prog};
            `AXI4_REG_WR32(`OSPI_SUPCMDCODE2_ADDR,wdat,4'hF);
            `N_MSG(("Reprogramming Flash command code for Fast Read: %4h",fcc_fastrd))
            fcc_valid[3] = 1'b1;
          end
          4       : begin
            if(~fcc_valid[idx]) begin
              fcc_rdscur  = {2{8'h70}};
              wdat        = {fcc_rdscur,fcc_rdsr};
              `AXI4_REG_WR32(`OSPI_SUPCMDCODE1_ADDR,wdat,4'hF);
              `N_MSG(("Reprogramming Flash command code for Read Flag Status Register: %4h",fcc_rdscur))
              fcc_valid[4] = 1'b1;
            end
          end
          default : `E_MSG(("index out of bounds"))
        endcase
      end
      else begin
        if(~fcc_valid[idx]) begin
          case(idx)
            0       : `N_MSG(("Unsupported Flash command code for Write Enable: %4h",fcc_wren))
            1       : `N_MSG(("Unsupported Flash command code for Read Status Register: %4h",fcc_rdsr))
            2       : `N_MSG(("Unsupported Flash command code for Page Program: %4h",fcc_prog))
            3       : `N_MSG(("Unsupported Flash command code for Fast Read: %4h",fcc_fastrd))
            4       : `N_MSG(("Unsupported Flash command code for Read Flag Status Register: %4h",fcc_rdscur))
            default : `E_MSG(("index out of bounds"))
          endcase
        end
      end
    end // for
  end
endtask // setup_direct_octal_flash_access

// ------------------------------------------------------------------------------------------------------------
task set_octal_flash_command_config;
  input                       wr1_rd0;
  input                       io_mode;      // 0 - extended SPI 1 - Octal DDR
  input                       addr_mode;    // 0 - 3bytes 1 - 4 bytes
  input   [1:0]               ext_prog_op;  // 0 - page program, 1 - octal input fast program
                                            // 2 - octal input extended fast program
  input   [1:0]               ext_read_op;  // 0 - read, 1 - fast read, 2 - octal output fast read
                                            // 3 - octal i/o fast read

  reg     [31:0]              wdat;
  reg     [3:0]               lane_width_r;
  reg     [2:0]               xfer_rate_r;
  reg                         wait_ds_r;
  reg     [4:0]               rdsr_dummy;
  reg     [4:0]               rdscur_dummy;
  reg     [4:0]               fast_read_dummy;
  reg                         addr_mode_r;
  reg                         en_sr_addr;
  reg                         en_2byte_fcc;
  begin
    en_sr_addr   = 1'b0;
    en_2byte_fcc = io_mode;
    if(io_mode) begin // Octal DDR
      lane_width_r    = encode_spi_io_width({SPI_X8,SPI_X8,SPI_X8});
      xfer_rate_r     = {3{DTRATE_DTR}};
      // wait for data strobe during read
      wait_ds_r       = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI)? 1 : 0;
      // dummy cycles are not needed during read, wait for data strobe instead
      rdsr_dummy      = (wait_ds_r)? 5'd0 : 5'd8;
      rdscur_dummy    = (wait_ds_r)? 5'd0 : 5'd8;
      fast_read_dummy = (wait_ds_r)? 5'd0 : 5'd16;
      addr_mode_r     = 1'b1;   // address is always 4 bytes in DDR
    end // Octal DDR
    else begin // extended SPI
      if(wr1_rd0) begin // program
        case(ext_prog_op)
          2'd1    : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X1,SPI_X8});
          2'd2    : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X8,SPI_X8});
          default : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X1,SPI_X1});
        endcase
      end // program
      else begin // read
        case(ext_read_op)
          2'd1    : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X1,SPI_X1});
          2'd2    : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X1,SPI_X8});
          2'd3    : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X8,SPI_X8});
          default : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X1,SPI_X1});
        endcase
      end // read
      xfer_rate_r     = {3{DTRATE_STR}};
      wait_ds_r       = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;
      rdsr_dummy      = 5'd0;
      rdscur_dummy    = 5'd0;
      fast_read_dummy = (ext_read_op == 2'd1)? 5'd8  :
                        (ext_read_op == 2'd2)? 5'd8  :
                        (ext_read_op == 2'd3)? 5'd16 :
                                               5'd0;
      addr_mode_r     = addr_mode;
    end // extended SPI

    wdat        = 32'd0;
    wdat[ 3: 0] = lane_width_r;
    wdat[ 6: 4] = xfer_rate_r;
    wdat[    7] = wait_ds_r;
    wdat[12: 8] = rdsr_dummy;
    wdat[20:16] = rdscur_dummy;
    wdat[28:24] = fast_read_dummy;
    wdat[   29] = en_sr_addr;
    wdat[   30] = en_2byte_fcc;
    wdat[   31] = addr_mode_r;
    `AXI4_REG_WR32(`OSPI_SUPCMD_CFG_ADDR,wdat,4'hF);
    `N_MSG(("Reprogramming Supported Command Configuration Register Settings..."))
    `N_MSG(("--- lane_width_r     = 4'h%0h",lane_width_r))
    `N_MSG(("--- xfer_rate_r      = 3'h%0h",xfer_rate_r))
    `N_MSG(("--- wait_ds_r        = %0d",wait_ds_r))
    `N_MSG(("--- rdsr_dummy       = %0d",rdsr_dummy))
    `N_MSG(("--- rdscur_dummy     = %0d",rdscur_dummy))
    `N_MSG(("--- fast_read_dummy  = %0d",fast_read_dummy))
    `N_MSG(("--- en_sr_addr       = %0d",en_sr_addr))
    `N_MSG(("--- en_2byte_fcc     = %0d",en_2byte_fcc))
    `N_MSG(("--- addr_mode_r      = %0d",addr_mode_r))
    `TIME_DELAY(10,clk_i)
  end
endtask // set_octal_flash_command_config

// ------------------------------------------------------------------------------------------------------------
task setup_direct_quad_flash_access;
  input                       io_mode;      // 0 - extended SPI 1 - Octal DDR
  input                       addr_mode;    // 0 - 3bytes 1 - 4 bytes
  input   [1:0]               ext_prog_op;  // 0 - page program, 1 - octal input fast program
                                            // 2 - octal input extended fast program
  input   [3:0]               ext_read_op;  // 0 - read, 1 - fast read,
                                            // 2 - 2xio read, 3 - 2xio fast read
                                            // 4 - 4xio read, 5 - 4xio fast read,
                                            // 6 - x1 DTR read, 7 - x2 DTR read, 8 - x4 DTR read

  output  [4:0]               fcc_valid;      // indicate if FCC are supported or not
  output  [1:0]               act_prog_op;    // actual command code
  output  [3:0]               act_read_op;    // actual command code

  reg     [31:0]              wdat;
  reg     [31:0]              rdat;
  reg     [15:0]              fcc_wren;
  reg     [15:0]              fcc_rdsr;
  reg     [15:0]              fcc_rdscur;
  reg     [15:0]              fcc_prog;
  reg     [15:0]              fcc_fastrd;
  integer                     idx;
  begin
    fcc_valid   = {5{1'b1}}; // assume valid by default

    if(EN_CAP_SET_FCC) begin // check programmable FCC
      `N_MSG(("Checking Programmable Flash command code..."))
      // read the registers
      `AXI4_REG_RD32(`OSPI_SUPCMDCODE0_ADDR,rdat);
      fcc_wren    = rdat[15:0];
      `AXI4_REG_RD32(`OSPI_SUPCMDCODE1_ADDR,rdat);
      fcc_rdsr    = rdat[15:0];
      fcc_rdscur  = rdat[31:16];
      `AXI4_REG_RD32(`OSPI_SUPCMDCODE2_ADDR,rdat);
      fcc_prog    = rdat[15:0];
      fcc_fastrd  = rdat[31:16];

      act_prog_op = ext_prog_op;
      act_read_op = ext_read_op;
    end
    else begin // check GUI parameters
      `N_MSG(("Checking Non-Programmable Flash command code..."))
      fcc_wren  [ 7:0] = FLASHCMD_WREN0;
      fcc_wren  [15:8] = FLASHCMD_WREN0;
      fcc_rdsr  [ 7:0] = FLASHCMD_RDSR0;
      fcc_rdsr  [15:8] = FLASHCMD_RDSR1;
      fcc_rdscur[ 7:0] = FLASHCMD_RDSCUR0;
      fcc_rdscur[15:8] = FLASHCMD_RDSCUR1;
      fcc_prog  [ 7:0] = FLASHCMD_PROG0;
      fcc_prog  [15:8] = FLASHCMD_PROG1;
      fcc_fastrd[ 7:0] = FLASHCMD_READ0;
      fcc_fastrd[15:8] = FLASHCMD_READ1;

      act_prog_op = (fcc_prog[7:0] == 8'h02)? 2'd0 :
                    (fcc_prog[7:0] == 8'h12)? 2'd0 :
                    (fcc_prog[7:0] == 8'h38)? 2'd2 :
                    (fcc_prog[7:0] == 8'h3E)? 2'd2 :
                                              2'd0 ;

      act_read_op = (fcc_fastrd[7:0] == 8'h0B)? 4'd1 :
                    (fcc_fastrd[7:0] == 8'h0C)? 4'd1 :
                    (fcc_fastrd[7:0] == 8'h3B)? 4'd2 :
                    (fcc_fastrd[7:0] == 8'h3C)? 4'd2 :
                    (fcc_fastrd[7:0] == 8'hBB)? 4'd3 :
                    (fcc_fastrd[7:0] == 8'hBC)? 4'd3 :
                    (fcc_fastrd[7:0] == 8'h6B)? 4'd4 :
                    (fcc_fastrd[7:0] == 8'h6C)? 4'd4 :
                    (fcc_fastrd[7:0] == 8'hEB)? 4'd5 :
                    (fcc_fastrd[7:0] == 8'hEC)? 4'd5 :
                    (fcc_fastrd[7:0] == 8'h0D)? 4'd6 :
                    (fcc_fastrd[7:0] == 8'h0E)? 4'd6 :
                    (fcc_fastrd[7:0] == 8'hBD)? 4'd7 :
                    (fcc_fastrd[7:0] == 8'hBE)? 4'd7 :
                    (fcc_fastrd[7:0] == 8'hED)? 4'd8 :
                    (fcc_fastrd[7:0] == 8'hEE)? 4'd8 :
                    (fcc_fastrd[7:0] == 8'h03)? 4'd0 :
                    (fcc_fastrd[7:0] == 8'h13)? 4'd0 :
                                                4'd1 ;
    end
    `N_MSG(("--- Write Enable             : %4h",fcc_wren))
    `N_MSG(("--- Read Status Register     : %4h",fcc_rdsr))
    `N_MSG(("--- Read Flag Status Register: %4h",fcc_rdscur))
    `N_MSG(("--- Page Program             : %4h",fcc_prog))
    `N_MSG(("--- Fast Read                : %4h",fcc_fastrd))

    fcc_valid[0] = (fcc_wren[7:0] == 8'h06);
    fcc_valid[1] = (fcc_rdsr[7:0] == 8'h05);

    fcc_valid[2] = ((fcc_prog[7:0] == 8'h02)           ) |
                   ((fcc_prog[7:0] == 8'h12)           ) |
                   ((fcc_prog[7:0] == 8'h38) & ~io_mode) |
                   ((fcc_prog[7:0] == 8'h3E) & ~io_mode);

    fcc_valid[3] = ((fcc_fastrd[7:0] == 8'h0B) & ~io_mode) |
                   ((fcc_fastrd[7:0] == 8'h0C) & ~io_mode) |
                   ((fcc_fastrd[7:0] == 8'h3B) & ~io_mode) |
                   ((fcc_fastrd[7:0] == 8'h3C) & ~io_mode) |
                   ((fcc_fastrd[7:0] == 8'hBB) & ~io_mode) |
                   ((fcc_fastrd[7:0] == 8'hBC) & ~io_mode) |
                   ((fcc_fastrd[7:0] == 8'h6B) & ~io_mode) |
                   ((fcc_fastrd[7:0] == 8'h6C) & ~io_mode) |
                   ((fcc_fastrd[7:0] == 8'hEB)           ) |
                   ((fcc_fastrd[7:0] == 8'hEC)           ) |
                   ((fcc_fastrd[7:0] == 8'h0D) & ~io_mode) |
                   ((fcc_fastrd[7:0] == 8'h0E) & ~io_mode) |
                   ((fcc_fastrd[7:0] == 8'hBD) & ~io_mode) |
                   ((fcc_fastrd[7:0] == 8'hBE) & ~io_mode) |
                   ((fcc_fastrd[7:0] == 8'hED)           ) |
                   ((fcc_fastrd[7:0] == 8'hEE)           ) |
                   ((fcc_fastrd[7:0] == 8'h03) & ~io_mode) |
                   ((fcc_fastrd[7:0] == 8'h13) & ~io_mode);

    fcc_valid[4] = (fcc_rdscur[7:0] == 8'h2B);

    for(idx=0; idx<5; idx=idx+1) begin
      if(EN_CAP_SET_FCC | (fcc_valid == {5{1'b1}})) begin
        case(idx)
          0       : begin
            if(~fcc_valid[idx]) begin
              fcc_wren  = {2{8'h06}};
              wdat      = {16'd0,fcc_wren};
              `AXI4_REG_WR32(`OSPI_SUPCMDCODE0_ADDR,wdat,4'hF);
              `N_MSG(("Reprogramming Flash command code for Write Enable: %4h",fcc_wren))
              fcc_valid[0] = 1'b1;
            end
          end
          1       : begin
            if(~fcc_valid[idx]) begin
              fcc_rdsr  = {2{8'h05}};
              wdat      = {fcc_rdscur,fcc_rdsr};
              `AXI4_REG_WR32(`OSPI_SUPCMDCODE1_ADDR,wdat,4'hF);
              `N_MSG(("Reprogramming Flash command code for Read Status Register: %4h",fcc_rdsr))
              fcc_valid[1] = 1'b1;
            end
          end
          2       : begin
            fcc_prog  = (io_mode         )? ((addr_mode)? {2{8'h12}} : {2{8'h02}}) :
                        (ext_prog_op == 2)? ((addr_mode)? {2{8'h3E}} : {2{8'h38}}) :
                                            ((addr_mode)? {2{8'h12}} : {2{8'h02}}) ;
            wdat      = {fcc_fastrd,fcc_prog};
            `AXI4_REG_WR32(`OSPI_SUPCMDCODE2_ADDR,wdat,4'hF);
            `N_MSG(("Reprogramming Flash command code for Page Program: %4h",fcc_prog))
            fcc_valid[2] = 1'b1;
          end
          3       : begin
            fcc_fastrd  = (io_mode         )? ((addr_mode)? {2{8'hEC}} : {2{8'hEB}}) :
                          (act_read_op == 0)? ((addr_mode)? {2{8'h13}} : {2{8'h03}}) :
                          (act_read_op == 2)? ((addr_mode)? {2{8'h3C}} : {2{8'h3B}}) :
                          (act_read_op == 3)? ((addr_mode)? {2{8'hBC}} : {2{8'hBB}}) :
                          (act_read_op == 4)? ((addr_mode)? {2{8'h6C}} : {2{8'h6B}}) :
                          (act_read_op == 5)? ((addr_mode)? {2{8'hEC}} : {2{8'hEB}}) :
                          (act_read_op == 6)? ((addr_mode)? {2{8'h0E}} : {2{8'h0D}}) :
                          (act_read_op == 7)? ((addr_mode)? {2{8'hBE}} : {2{8'hBD}}) :
                          (act_read_op == 8)? ((addr_mode)? {2{8'hEE}} : {2{8'hED}}) :
                                              ((addr_mode)? {2{8'h0C}} : {2{8'h0B}}) ;
            wdat        = {fcc_fastrd,fcc_prog};
            `AXI4_REG_WR32(`OSPI_SUPCMDCODE2_ADDR,wdat,4'hF);
            `N_MSG(("Reprogramming Flash command code for Fast Read: %4h",fcc_fastrd))
            fcc_valid[3] = 1'b1;
          end
          4       : begin
            if(~fcc_valid[idx]) begin
              fcc_rdscur  = {2{8'h2B}};
              wdat        = {fcc_rdscur,fcc_rdsr};
              `AXI4_REG_WR32(`OSPI_SUPCMDCODE1_ADDR,wdat,4'hF);
              `N_MSG(("Reprogramming Flash command code for Read Flag Status Register: %4h",fcc_rdscur))
              fcc_valid[4] = 1'b1;
            end
          end
          default : `E_MSG(("index out of bounds"))
        endcase
      end
      else begin
        if(~fcc_valid[idx]) begin
          case(idx)
            0       : `N_MSG(("Unsupported Flash command code for Write Enable: %4h",fcc_wren))
            1       : `N_MSG(("Unsupported Flash command code for Read Status Register: %4h",fcc_rdsr))
            2       : `N_MSG(("Unsupported Flash command code for Page Program: %4h",fcc_prog))
            3       : `N_MSG(("Unsupported Flash command code for Fast Read: %4h",fcc_fastrd))
            4       : `N_MSG(("Unsupported Flash command code for Read Security Register: %4h",fcc_rdscur))
            default : `E_MSG(("index out of bounds"))
          endcase
        end
      end
    end // for
  end
endtask // setup_direct_quad_flash_access

// ------------------------------------------------------------------------------------------------------------
task set_quad_flash_command_config;
  input                       wr1_rd0;
  input                       io_mode;      // 0 - SPI mode, 1 - QPI mode
  input                       addr_mode;    // 0 - 3bytes 1 - 4 bytes
  input   [1:0]               ext_prog_op;  // 0 - page program, 1 - quad 1xio program, 2 - quad 4xio program
  input   [3:0]               ext_read_op;  // 0 - read, 1 - fast read,
                                            // 2 - 2xio read, 3 - 2xio fast read
                                            // 4 - 4xio read, 5 - 4xio fast read,
                                            // 6 - x1 DTR read, 7 - x2 DTR read, 8 - x4 DTR read

  reg     [1:0]               dc_cfg;       // dummy config
  reg     [31:0]              wdat;
  reg     [3:0]               lane_width_r;
  reg     [2:0]               xfer_rate_r;
  reg                         wait_ds_r;
  reg     [4:0]               rdsr_dummy;
  reg     [4:0]               rdscur_dummy;
  reg     [4:0]               fast_read_dummy;
  reg                         addr_mode_r;
  begin
    dc_cfg = __X4FLASH_CFG_DUMMY_C;

    if(io_mode) begin // QPI
      lane_width_r    = encode_spi_io_width({SPI_X4,SPI_X4,SPI_X4});
      xfer_rate_r     = {3{DTRATE_STR}};
      wait_ds_r       = 1'b0;
      addr_mode_r     = addr_mode;
      rdsr_dummy      = 5'd0;
      rdscur_dummy    = 5'd0;
      fast_read_dummy = (dc_cfg == 2'd1)? 5'd4  :
                        (dc_cfg == 2'd2)? 5'd7  :
                        (dc_cfg == 2'd3)? 5'd10 :
                                          5'd6  ;
    end // QPI
    else begin // extended SPI
      if(wr1_rd0) begin // program
        case(ext_prog_op)
          2'd2    : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X4,SPI_X4});
          default : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X1,SPI_X1});
        endcase
      end // program
      else begin // read
        case(ext_read_op)
          4'd1    : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X1,SPI_X1});
          4'd2    : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X1,SPI_X2});
          4'd3    : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X2,SPI_X2});
          4'd4    : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X1,SPI_X4});
          4'd5    : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X4,SPI_X4});
          4'd6    : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X1,SPI_X1});
          4'd7    : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X2,SPI_X2});
          4'd8    : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X4,SPI_X4});
          default : lane_width_r = encode_spi_io_width({SPI_X1,SPI_X1,SPI_X1});
        endcase
      end // read
      xfer_rate_r     = {3{DTRATE_STR}};
      wait_ds_r       = 1'b0;
      addr_mode_r     = addr_mode;
      rdsr_dummy      = 5'd0;
      rdscur_dummy    = 5'd0;
      case(dc_cfg)
        2'd1    : begin
          fast_read_dummy = (ext_read_op == 4'd8)? 8'd4  : // 4DTRD
                            (ext_read_op == 4'd7)? 8'd6  : // 2DTRD
                            (ext_read_op == 4'd6)? 8'd6  : // FASTDTRD
                            (ext_read_op == 4'd5)? 8'd4  : // 4READ
                            (ext_read_op == 4'd4)? 8'd6  : // QREAD
                            (ext_read_op == 4'd3)? 8'd6  : // 2READ
                            (ext_read_op == 4'd2)? 8'd6  : // DREAD
                            (ext_read_op == 4'd1)? 8'd6  : // FASTREAD
                                                   8'd0  ; // READ
        end
        2'd2    : begin
          fast_read_dummy = (ext_read_op == 4'd8)? 8'd8  : // 4DTRD
                            (ext_read_op == 4'd7)? 8'd8  : // 2DTRD
                            (ext_read_op == 4'd6)? 8'd8  : // FASTDTRD
                            (ext_read_op == 4'd5)? 8'd8  : // 4READ
                            (ext_read_op == 4'd4)? 8'd8  : // QREAD
                            (ext_read_op == 4'd3)? 8'd8  : // 2READ
                            (ext_read_op == 4'd2)? 8'd8  : // DREAD
                            (ext_read_op == 4'd1)? 8'd8  : // FASTREAD
                                                   8'd0  ; // READ
        end
        2'd3    : begin
          fast_read_dummy = (ext_read_op == 4'd8)? 8'd10 : // 4DTRD
                            (ext_read_op == 4'd7)? 8'd10 : // 2DTRD
                            (ext_read_op == 4'd6)? 8'd10 : // FASTDTRD
                            (ext_read_op == 4'd5)? 8'd10 : // 4READ
                            (ext_read_op == 4'd4)? 8'd10 : // QREAD
                            (ext_read_op == 4'd3)? 8'd10 : // 2READ
                            (ext_read_op == 4'd2)? 8'd10 : // DREAD
                            (ext_read_op == 4'd1)? 8'd10 : // FASTREAD
                                                   8'd0  ; // READ
        end
        default : begin
          fast_read_dummy = (ext_read_op == 4'd8)? 8'd6  : // 4DTRD
                            (ext_read_op == 4'd7)? 8'd6  : // 2DTRD
                            (ext_read_op == 4'd6)? 8'd6  : // FASTDTRD
                            (ext_read_op == 4'd5)? 8'd6  : // 4READ
                            (ext_read_op == 4'd4)? 8'd8  : // QREAD
                            (ext_read_op == 4'd3)? 8'd4  : // 2READ
                            (ext_read_op == 4'd2)? 8'd8  : // DREAD
                            (ext_read_op == 4'd1)? 8'd8  : // FASTREAD
                                                   8'd0  ; // READ
        end
      endcase
    end // extended SPI

    wdat        = 32'd0;
    wdat[ 3: 0] = lane_width_r;
    wdat[ 6: 4] = xfer_rate_r;
    wdat[    7] = wait_ds_r;
    wdat[12: 8] = rdsr_dummy;
    wdat[20:16] = rdscur_dummy;
    wdat[28:24] = fast_read_dummy;
    wdat[   31] = addr_mode_r;
    `AXI4_REG_WR32(`OSPI_SUPCMD_CFG_ADDR,wdat,4'hF);
    `N_MSG(("Reprogramming Supported Command Configuration Register Settings..."))
    `N_MSG(("--- lane_width_r     = 4'h%0h",lane_width_r))
    `N_MSG(("--- xfer_rate_r      = 3'h%0h",xfer_rate_r))
    `N_MSG(("--- wait_ds_r        = %0d",wait_ds_r))
    `N_MSG(("--- rdsr_dummy       = %0d",rdsr_dummy))
    `N_MSG(("--- rdscur_dummy     = %0d",rdscur_dummy))
    `N_MSG(("--- fast_read_dummy  = %0d",fast_read_dummy))
    `N_MSG(("--- addr_mode_r      = %0d",addr_mode_r))
    `TIME_DELAY(10,clk_i)
  end
endtask // set_quad_flash_command_config

// ------------------------------------------------------------------------------------------------------------
task set_spi_clock_freq;
  input   [7:0]               sck_freq;

  reg     [31:0]              rdat;
  reg     [4:0]               sck_rate;
  reg     [4:0]               new_rate;
  reg                         spi_busy;
  real                        new_sck_freq;
  begin
    if(sck_freq > CLKI_FREQ) begin
      `N_MSG(("Cannot set SCK frequency to %0d",sck_freq))
    end
    else begin
      `N_MSG(("SCK Frequency change started..."))
      // read configuration 0 register
      `AXI4_REG_RD32(`OSPI_CONFIG0_ADDR,rdat);
      sck_rate = rdat[12:8];
      new_rate = (sck_freq >= CLKI_FREQ)? 5'd0 : (CLKI_FREQ / sck_freq / 2);
      new_sck_freq = (new_rate == 0)? CLKI_FREQ : (CLKI_FREQ / new_rate / 2.0);

      if(new_rate != sck_rate) begin
        // in case there is ongoing SPI transaction, wait until it is done
        `AXI4_REG_RD32(`OSPI_DEBUG_INFO0_ADDR,rdat); // read debug info 0 register
        spi_busy = rdat[0];
        if(spi_busy) wait_ip_busy_status(1'b0);
        // reprogram new rate
        rdat[12:8] = new_rate;
        `AXI4_REG_WR32(`OSPI_CONFIG0_ADDR,rdat,4'hF);
        `TIME_DELAY(10,clk_i)
      end
      `N_MSG(("SCK Pulse width change: previous value = %0d, new value = %0d",sck_rate,new_rate))
      `N_MSG(("SCK New Frequency = %0f",new_sck_freq))
      `N_MSG(("SCK Frequency change Done."))
    end
  end
endtask // set_spi_clock_freq

// ------------------------------------------------------------------------------------------------------------
task spi_testmode_loopback;
  input   [1:0]               io_width; // 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input                       io_rate;  // 0 - STR, 1 - DTR
  input   [8:0]               traffic_length; // number of DWORDs, 0 - max

  reg     [31:0]              rdat;
  reg     [31:0]              wdat;
  reg     [31:0]              exp_data, obs_data;
  reg                         save_en_octal;
  reg                         save_en_quad;
  reg     [8:0]               wr_idx, rd_idx;
  begin
    $display("\n\n");
    `N_MSG(("SPI Loopback Test Mode Started..."))
    save_en_octal         = tb_top.en_octal_flash;
    save_en_quad          = tb_top.en_quad_flash;
    tb_top.en_octal_flash = 1'b0;
    tb_top.en_quad_flash  = 1'b0;

    if(io_width == SPI_X1) force tb_top.spi_dt_i = tb_top.spi_dt_o;

    `AXI4_REG_WR32(`OSPI_TEST_MODE_ADDR,32'd1,4'hF); // enable loopback mode

    rdat = 32'd0;
      // read-modify-write
    `AXI4_REG_RD32(`OSPI_CONFIG0_ADDR,rdat); // read IP register: config0
    `AXI4_REG_WR32(`OSPI_CONFIG0_ADDR,(rdat | {{11{1'b0}},1'b1,{20{1'b0}}}),4'hF); // enable auto clear reset
    `AXI4_REG_WR32(`OSPI_SOFT_RESET_ADDR,{27'd0,1'b1,2'b11,1'b0,1'b1},4'hF); // toggle reset - ip core, rx/tx fifo, target
    `TIME_DELAY(10,clk_i)

    wdat = 32'd0;
    // Generate traffic
    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width;
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = {(traffic_length+4),2'd0};
    `OSPI_TXFIFO_WR32(wdat);

    // Start transfer
    `OSPI_START_XFER;

    wr_idx = 0;
    rd_idx = 0;
    fork
      begin
        `OSPI_TXFIFO_WR32(32'hAAAA_AAAA);
        for(wr_idx=0; wr_idx<traffic_length; wr_idx=wr_idx+1) begin
          wdat = $random;
          wdat_array[wr_idx*32+:32] = wdat;
          `OSPI_TXFIFO_WR32(wdat); // requires blocking Tx FIFO
        end // for
        // End of traffic
        `OSPI_TXFIFO_WR32(32'hAAAA_AAAA);
        `OSPI_TXFIFO_WR32(32'hAAAA_AAAA);
        `OSPI_TXFIFO_WR32(32'hAAAA_AAAA);
      end

      begin
        wait_ip_busy_status(1'b0);
        `AXI4_FIXED_RD32(`OSPI_RXFIFO_ADDR,(traffic_length+4),rdat_array,rdrsp);  // requires blocking Rx FIFO if not waiting for end of transfer
        begin : loop_block
          for(wr_idx=1; wr_idx<16; wr_idx=wr_idx+1) begin
            if(!((rdat_array[15:0] == 16'hAAAA) && (rdat_array[23:16] != 8'hAA))) begin
              rdat_array = rdat_array >> 8;
            end
            else begin
              rdat_array = rdat_array >> 16;
              disable loop_block;
            end
          end
        end // loop_block

        for(rd_idx=0; rd_idx<traffic_length; rd_idx=rd_idx+1) begin
          exp_data = wdat_array[rd_idx*32+:32];
          obs_data = rdat_array[rd_idx*32+:32];
          if(obs_data !== exp_data) begin
            `E_MSG(("[DATA MISCOMPARE!] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                    rd_idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
          end
          else begin
            `N_MSG(("[DATA MATCH] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                    rd_idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
          end
        end // for
      end
    join

    `TIME_DELAY(10,clk_i)
    `AXI4_REG_WR32(`OSPI_TEST_MODE_ADDR,32'd0,4'hF); // disable loopback mode
    `AXI4_REG_WR32(`OSPI_SOFT_RESET_ADDR,{27'd0,1'b1,2'b11,1'b0,1'b1},4'hF); // toggle reset - ip core, rx/tx fifo, target
    `TIME_DELAY(10,clk_i)
    tb_top.en_octal_flash = save_en_octal;
    tb_top.en_quad_flash  = save_en_quad;

    if(io_width == SPI_X1) release tb_top.spi_dt_i;

    `TIME_DELAY(10,clk_i)
    `N_MSG(("SPI Loopback Test Mode Done."))
  end
endtask // spi_testmode_loopback

// ------------------------------------------------------------------------------------------------------------
task spi_target_soft_reset;
  input   [7:0]               min_tgt_rst;
  reg     [31:0]              rdat;
  begin
    $display("\n\n");
    `N_MSG(("Flash HW Pin Reset Started..."))

    rdat     = 32'd0;
      // read-modify-write
    `AXI4_REG_RD32(`OSPI_CONFIG0_ADDR,rdat); // read IP register: config0
    `AXI4_REG_WR32(`OSPI_CONFIG0_ADDR,(rdat & {{11{1'b1}},1'b0,{20{1'b1}}}),4'hF); // disable auto clear reset

    `AXI4_REG_WR32(`OSPI_SOFT_RESET_ADDR,{27'd0,1'b1,4'd0},4'hF); // assert - target device reset
    `TIME_DELAY(min_tgt_rst,clk_i)
    `AXI4_REG_WR32(`OSPI_SOFT_RESET_ADDR,{27'd0,1'b0,4'd0},4'hF); // deassert - target device reset
    `TIME_DELAY(20,clk_i)

    `N_MSG(("Flash HW Pin Reset Done."))
  end
endtask // spi_target_soft_reset

// ------------------------------------------------------------------------------------------------------------
task gencmd_flash_soft_reset;
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input                       io_rate;  // 0 - STR, 1 - DTR
  reg     [31:0]              wdat;
  reg     [31:0]              rdat;
  begin
    wdat                      = 32'd0;
    rdat                      = 32'd0;

    $display("\n\n");
    `N_MSG(("Flash Software Reset Started..."))

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    // Command Code - Reset Enable
    `OSPI_TXFIFO_WR32({4{`CMD_RSTEN}});

    // Start transfer
    `OSPI_START_XFER;

    wait_ip_busy_status(1'b0);

    `OSPI_TXFIFO_WR32(wdat); // same header
    // Command Code - Reset Memory
    `OSPI_TXFIFO_WR32({4{`CMD_RSTMEM}});

    // Start transfer
    `OSPI_START_XFER;

    wait_ip_busy_status(1'b0);

    `TIME_DELAY(10,clk_i)
    `N_MSG(("Flash Software Reset Done."))
  end
endtask // gencmd_flash_soft_reset

// ------------------------------------------------------------------------------------------------------------
task gencmd_flash_set_adrmode;
  input                       adr_mode; // 0 - 24b (3byte), 1 - 32b (4byte)
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input                       io_rate;  // 0 - STR, 1 - DTR
  reg     [7:0]               cmd_code;
  reg     [31:0]              wdat;
  begin
    if(adr_mode) begin
      $display("\n\n");
      `N_MSG(("Change Flash Address Mode (4byte) Started..."))
    end
    else begin
      $display("\n\n");
      `N_MSG(("Change Flash Address Mode (3byte) Started..."))
    end

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    // Command Code - Write Enable
    `OSPI_TXFIFO_WR32({4{`CMD_WREN}});

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    // Command Code
    cmd_code                  = (adr_mode)? `CMD_EN4BYTE : `CMD_EX4BYTE;
    `OSPI_TXFIFO_WR32({4{cmd_code}});

    // Start transfer
    `OSPI_START_XFER;

    wait_ip_busy_status(1'b0);

    if(adr_mode)
      `N_MSG(("Change Flash Address Mode (4byte) Done."))
    else
      `N_MSG(("Change Flash Address Mode (3byte) Done."))
  end
endtask // gencmd_flash_set_adrmode

// ------------------------------------------------------------------------------------------------------------
task gencmd_flash_rdsr;
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input                       io_rate;  // 0 - STR, 1 - DTR
  reg     [31:0]              wdat;
  reg                         use_data_stb;
  reg     [7:0]               dummy_cycle;
  begin
    wdat                      = 32'd0;

    $display("\n\n");
    `N_MSG(("Flash Read Status Register Command Started..."))

    use_data_stb              = (io_rate)? (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI) : 1'b0;
    dummy_cycle               = (io_rate)? 8'd8 : 8'd0;

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b0;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    `OSPI_TXFIFO_WR32({4{`CMD_RDSR}}); // Read Status command code

    if(~use_data_stb & (dummy_cycle > 8'd0)) begin
      // need to provide the required dummy cycle
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = 2'd0;
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b1;
      wdat[PKTDEC_XFERLEN+:16]  = dummy_cycle[7:3]; // multiple of 8
      `OSPI_TXFIFO_WR32(wdat);
    end

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = READ_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b0;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = io_rate; // wait until DS asserts before reading in DTR
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("Flash Read Status Register Command Sent."))

    wait_ip_busy_status(1'b0);

    `N_MSG(("Flash Read Status Register Command Done."))
  end
endtask // gencmd_flash_rdsr

// ------------------------------------------------------------------------------------------------------------
task gencmd_flash_rdfsr;
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input                       io_rate;  // 0 - STR, 1 - DTR
  reg     [31:0]              wdat;
  reg                         use_data_stb;
  reg     [7:0]               dummy_cycle;
  begin
    wdat                      = 32'd0;

    $display("\n\n");
    `N_MSG(("Flash Read Status Flag Command Started..."))

    use_data_stb              = (io_rate)? (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI) : 1'b0;
    dummy_cycle               = (io_rate)? 8'd8 : 8'd0;

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b0;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    `OSPI_TXFIFO_WR32({4{`CMD_RDFSR}}); // Read Flag Status command code

    if(~use_data_stb & (dummy_cycle > 8'd0)) begin
      // need to provide the required dummy cycle
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = 2'd0;
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b1;
      wdat[PKTDEC_XFERLEN+:16]  = dummy_cycle[7:3]; // multiple of 8
      `OSPI_TXFIFO_WR32(wdat);
    end

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = READ_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b0;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = io_rate; // wait until DS asserts before reading in DTR
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("Flash Read Status Flag Command Sent."))

    wait_ip_busy_status(1'b0);

    `N_MSG(("Flash Read Status Flag Command Done."))
  end
endtask // gencmd_flash_rdfsr

// ------------------------------------------------------------------------------------------------------------
task gencmd_flash_rdid;
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input                       io_rate;  // 0 - STR, 1 - DTR

  reg     [31:0]              wdat;
  reg     [31:0]              rdat;
  reg     [31:0]              exp_id[4:0];
  reg                         use_data_stb;
  reg     [7:0]               dummy_cycle;
  integer                     i;
  begin
    $display("\n\n");
    `N_MSG(("Flash Read ID Command Started..."))

    use_data_stb              = (io_rate)? (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI) : 1'b0;
    dummy_cycle               = (io_rate)? 8'd8 : 8'd0;

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b0;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    `OSPI_TXFIFO_WR32({4{`CMD_RDID}}); // Read ID command code

    if(~use_data_stb & (dummy_cycle > 8'd0)) begin
      // need to provide the required dummy cycle
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = 2'd0;
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b1;
      wdat[PKTDEC_XFERLEN+:16]  = dummy_cycle[7:3]; // multiple of 8
      `OSPI_TXFIFO_WR32(wdat);
    end

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = READ_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b0;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = use_data_stb; // wait until DS asserts before reading in DTR
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = 16'd20;
    `OSPI_TXFIFO_WR32(wdat);
    // Start transfer
    `OSPI_START_XFER;

    wait_ip_busy_status(1'b0);

    // Verify Flash ID
    exp_id[0] = 32'h101B_5A2C;
    exp_id[1] = 32'h9876_5432;
    exp_id[2] = 32'h1FFE_DCBA;
    exp_id[3] = 32'h9876_5432;
    exp_id[4] = 32'h10FE_DCBA;
    rdat      = 32'd0;
    for(i=0; i<5; i=i+1) begin
      `OSPI_RXFIFO_RD32(rdat);
      if(rdat !== exp_id[i]) begin
        `E_MSG(("Flash Read ID [%0d] data mismatch! Exp = 32'h%4h_%4h, Obs = 32'h%4h_%4h",
                i, exp_id[i][31:16], exp_id[i][15:0], rdat[31:16],rdat[15:0]))
        `ENDSIM(20,clk_i)
      end
      else begin
        `N_MSG(("Read ID [%0d] data received (good): 32'h%4h_%4h", i, rdat[31:16],rdat[15:0]))
      end
    end

    `N_MSG(("Flash Read ID Command Done."))
  end
endtask // gencmd_flash_rdid

// ------------------------------------------------------------------------------------------------------------
task flash_read_sfdp;
  input   [11:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // start address

  input                       pkt_fmt;  // 0 - generic, 1 - supported flash command
  input                       io_rate;  // 0 - STR, 1 - DTR

  input                       chk_ip_status;   // wait for the command to finish

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg     [31:0]              wdat;
  reg     [31:0]              addr_w;
  reg     [31:0]              adr_byte_swap;
  reg     [7:0]               cmd_code;
  reg     [15:0]              num_bytes;
  reg     [7:0]               dummy_cycle;
  begin
    wdat                      = 32'd0;
    io_width                  = (io_rate)? {SPI_X8,SPI_X8,SPI_X8} : {SPI_X1,SPI_X1,SPI_X1};
    num_bytes                 = (io_rate)? {nbyt[11:1],1'b0} + {10'd0,nbyt[0],1'b0} : nbyt;
    addr_w                    = (io_rate)? {addr[31:1],1'b0} : addr; // in Octal DDR, address must be even
    adr_byte_swap             = (io_rate)? {addr_w[7:0],addr_w[15:8],addr_w[23:16],addr_w[31:24]} :
                                           {8'd0,       addr_w[7: 0],addr_w[15: 8],addr_w[23:16]};
    cmd_code                  = `CMD_RDSFDP;
    // dummy cycle
    dummy_cycle               = (io_rate)? 8'd0 : 8'd8;

    $display("\n\n");
    `N_MSG(("Read Serial Flash Discovery Parameter (SFDP) Command Started..."))

    if(pkt_fmt == GEN_SPI_CMD) begin
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Read SFDP
      `OSPI_TXFIFO_WR32({4{cmd_code}});

      wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd4 : 16'd3;
      `OSPI_TXFIFO_WR32(wdat);
      // Address
      `OSPI_TXFIFO_WR32(adr_byte_swap);

      if(~io_rate) begin
        // need to provide the required dummy cycle
        wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
        wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
        wdat[PKTDEC_LANEWID+:2]   = 2'd0;
        wdat[PKTDEC_DATRATE]      = 1'b0;
        wdat[PKTDEC_FRM_SOP]      = 1'b0;
        wdat[PKTDEC_FRM_EOP]      = 1'b0;
        wdat[PKTDEC_DUMMYDT]      = 1'b1;
        wdat[PKTDEC_XFERLEN+:16]  = dummy_cycle[7:3]; // multiple of 8
        `OSPI_TXFIFO_WR32(wdat);
      end

      // Data
      wdat[PKTDEC_CMDTYPE]      = READ_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_DUMMYDT]      = io_rate; // wait until DS asserts before reading in DTR
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

    end // generic command
    else begin // supported flash command
      wdat[PKTDEC_SUP_FCC]      = 1'b1;
      wdat[PKTDEC_WITHDAT]      = 1'b0;
      wdat[PKTDEC_USR_CMD+:5]   = {1'b1,2'd0,CMDPATTERN_0};
      wdat[PKTDEC_EN2BFCC]      = io_rate;    // 2byte cmd if DTR
      wdat[PKTDEC_NUM8SCK+:8]   = dummy_cycle;
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

      wdat[PKTDEC_CAD_WID+:4]   = encode_spi_io_width(io_width);
      wdat[PKTDEC_XFRRATE+:3]   = {3{io_rate}};
      wdat[PKTDEC_WAIT_DS]      = io_rate; // for DTR wait data strobe
      wdat[PKTDEC_S_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_FADRWID+:3]   = (io_rate)? 3'd3 : 3'd2;  // 32b if octal
      wdat[PKTDEC_CMDCODE+:16]  = {4{cmd_code}};
      `OSPI_TXFIFO_WR32(wdat);

      // Address
      wdat[PKTDEC_FADDR_0+:32]  = adr_byte_swap;
      `OSPI_TXFIFO_WR32(wdat);

    end // supported flash command

    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("Read Serial Flash Discovery Parameter (SFDP) Command Sent."))

    if(chk_ip_status) begin
      wait_ip_busy_status(1'b0);
    end

    `N_MSG(("Read Serial Flash Discovery Parameter (SFDP) Command Done."))
  end
endtask // gencmd_read_sfdp

// ------------------------------------------------------------------------------------------------------------
task flash_rd_reg;
  input   [31:0]              addr;     // register address
  input                       pkt_fmt;  // 0 - generic, 1 - supported flash command
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input                       io_rate;  // 0 - STR, 1 - DTR
  input   [2:0]               reg_typ;  // 0 - volatile, 1 - non-volatile, 3 - protection management, 4 - general purpose
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes
  input                       use_data_stb;  // option to use data strobe or wait for number of dummy cycles

  reg     [31:0]              wdat;
  reg     [31:0]              adr_byte_swap;
  reg                         cmd_done;
  reg     [31:0]              rdat;
  reg     [7:0]               cmd_code;
  reg     [7:0]               dummy_cycle;
  reg     [15:0]              num_bytes;
  begin
    wdat                      = 32'd0;
    rdat                      = 32'd0;
    num_bytes                 = (reg_typ == 3'd4)? 64 : 1;
    adr_byte_swap             = (adr_mode | io_rate)? {addr[7:0],addr[15:8],addr[23:16],addr[31:24]} :
                                                      {8'd0,     addr[7: 0],addr[15: 8],addr[23:16]};

    cmd_code                  = (reg_typ == 3'd4)? `CMD_RDPMR :
                                (reg_typ == 3'd2)? `CMD_RDGPRR :
                                (reg_typ == 3'd1)? `CMD_RDNVCR :
                                                   `CMD_RDVCR;
    // dummy cycle
    dummy_cycle               = (use_data_stb   )? 8'd0 :
                                (reg_typ == 3'd4)? 8'd0 : 8'd8;

    $display("\n\n");
    `N_MSG(("Flash Register Read Command Started..."))
    `N_MSG(("\t---- Register Address: 32'h%4h_%4h ",addr[31:16],addr[15:0]))
    `N_MSG(("\t---- Register Type   : %0s ",str_decode_reg_type(reg_typ)))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- IO Rate         : %0s ",str_decode_io_rate(io_rate)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))
    `N_MSG(("\t---- Packet Format   : %0s ",str_decode_pkt_format(pkt_fmt)))


    if(pkt_fmt == GEN_SPI_CMD) begin
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code
      `OSPI_TXFIFO_WR32({4{cmd_code}});

      if(reg_typ[2:1] == 0) begin // address needed if volatile/non-volatile registers
        wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
        wdat[PKTDEC_FRM_SOP]      = 1'b0;
        wdat[PKTDEC_FRM_EOP]      = 1'b0;
        wdat[PKTDEC_XFERLEN+:16]  = (adr_mode | io_rate)? 16'd4 : 16'd3;
        `OSPI_TXFIFO_WR32(wdat);
        // Address
        `OSPI_TXFIFO_WR32(adr_byte_swap);
      end

      if(~use_data_stb & (dummy_cycle > 8'd0)) begin
        // need to provide the required dummy cycle
        wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
        wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
        wdat[PKTDEC_LANEWID+:2]   = 2'd0;
        wdat[PKTDEC_DATRATE]      = 1'b0;
        wdat[PKTDEC_FRM_SOP]      = 1'b0;
        wdat[PKTDEC_FRM_EOP]      = 1'b0;
        wdat[PKTDEC_DUMMYDT]      = 1'b1;
        wdat[PKTDEC_XFERLEN+:16]  = dummy_cycle[7:3]; // multiple of 8
        `OSPI_TXFIFO_WR32(wdat);
      end

      // Data
      wdat[PKTDEC_CMDTYPE]      = READ_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_DUMMYDT]      = use_data_stb; // wait until DS asserts before reading in DTR
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

    end // generic command
    else begin // supported flash command
      wdat[PKTDEC_SUP_FCC]      = 1'b1;
      wdat[PKTDEC_WITHDAT]      = 1'b0;
      wdat[PKTDEC_USR_CMD+:5]   = {1'b0,2'd0,CMDPATTERN_0};
      wdat[PKTDEC_EN2BFCC]      = io_rate;    // 2byte cmd if DTR
      wdat[PKTDEC_NUM8SCK+:8]   = dummy_cycle;
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

      wdat[PKTDEC_CAD_WID+:4]   = encode_spi_io_width(io_width);
      wdat[PKTDEC_XFRRATE+:3]   = {3{io_rate}};
      wdat[PKTDEC_WAIT_DS]      = use_data_stb; // for DTR wait data strobe
      wdat[PKTDEC_S_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_FADRWID+:3]   = (adr_mode | io_rate)? 3'd3 : 3'd2;  // 32b if octal
      wdat[PKTDEC_CMDCODE+:16]  = {4{cmd_code}};
      `OSPI_TXFIFO_WR32(wdat);

      // Address
      wdat[PKTDEC_FADDR_0+:32]  = adr_byte_swap;
      `OSPI_TXFIFO_WR32(wdat);
    end // supported flash command

    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("Flash Register Read Command Sent."))

    wait_ip_busy_status(1'b0);

    `N_MSG(("Flash Register Read Command Done."))
  end
endtask // flash_rd_reg

// ------------------------------------------------------------------------------------------------------------
task gencmd_rd_vcr_io_mode;

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg     [1:0]               reg_typ;  // 0 - volatile, 1 - non-volatile, 2 - status, 3 - protection management
  reg                         adr_mode; // 0 - 3 bytes, 1 - 4 bytes
  reg                         use_data_stb;
  begin
    // 0xFF extended SPI
    // 0xDF extended SPI w/o DQS
    // 0xE7 Octal DDR
    // 0xC7 Octal DDR w/o DQS
    io_width = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? {SPI_X8,SPI_X8,SPI_X8} :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? {SPI_X8,SPI_X8,SPI_X8} :
                                                                      {SPI_X1,SPI_X1,SPI_X1};
    io_rate  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? 1'b1 :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? 1'b1 : 1'b0;

    reg_typ       = 2'd0; // volatile
    adr_mode      = io_rate | (__X8FLASH_CFG_ADR_MODE == 8'hFE); // 32b if DTR or based on the current address mode setting
    use_data_stb  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                     __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    //           addr, pkt_fmt,     io_width, io_rate, reg_typ, adr_mode, use_data_stb
    flash_rd_reg(8'd0, GEN_SPI_CMD, io_width, io_rate, reg_typ, adr_mode, use_data_stb);
  end
endtask // gencmd_rd_vcr_io_mode

// ------------------------------------------------------------------------------------------------------------
task gencmd_rd_nvcr_io_mode;

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg     [1:0]               reg_typ;  // 0 - volatile, 1 - non-volatile, 2 - status, 3 - protection management
  reg                         adr_mode; // 0 - 3 bytes, 1 - 4 bytes
  reg                         use_data_stb;
  begin
    // 0xFF extended SPI
    // 0xDF extended SPI w/o DQS
    // 0xE7 Octal DDR
    // 0xC7 Octal DDR w/o DQS
    io_width = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? {SPI_X8,SPI_X8,SPI_X8} :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? {SPI_X8,SPI_X8,SPI_X8} :
                                                                      {SPI_X1,SPI_X1,SPI_X1};
    io_rate  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? 1'b1 :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? 1'b1 : 1'b0;

    reg_typ       = 2'd1; // volatile
    adr_mode      = io_rate | (__X8FLASH_CFG_ADR_MODE == 8'hFE); // 32b if DTR or based on the current address mode setting
    use_data_stb  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                     __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    //           addr, pkt_fmt,     io_width, io_rate, reg_typ, adr_mode, use_data_stb
    flash_rd_reg(8'd0, GEN_SPI_CMD, io_width, io_rate, reg_typ, adr_mode, use_data_stb);
  end
endtask // gencmd_rd_nvcr_io_mode

// ------------------------------------------------------------------------------------------------------------
task flash_wr_reg;
  input   [7:0]               reg_val;  // register value to write
  input   [31:0]              addr;     // register address
  input                       pkt_fmt;  // 0 - generic, 1 - supported flash command
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input                       io_rate;  // 0 - STR, 1 - DTR
  input   [1:0]               reg_typ;  // 0 - volatile, 1 - non-volatile, 2 - status, 3 - protection management
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes

  reg     [31:0]              wdat;
  reg     [31:0]              adr_byte_swap;
  reg                         cmd_done;
  reg     [31:0]              rdat;
  reg     [7:0]               cmd_code;
  begin
    wdat                      = 32'd0;
    rdat                      = 32'd0;
    adr_byte_swap             = (adr_mode | io_rate)? {addr[7:0],addr[15:8],addr[23:16],addr[31:24]} :
                                                      {8'd0,     addr[7: 0],addr[15: 8],addr[23:16]};

    cmd_code                  = (reg_typ == 2'd0)? `CMD_WRVCR :
                                (reg_typ == 2'd1)? `CMD_WRNVCR :
                                (reg_typ == 2'd2)? `CMD_WRSR :
                                                   `CMD_PPMR;

    $display("\n\n");
    `N_MSG(("Flash Register Write Command Started..."))
    `N_MSG(("\t---- Register Address: 32'h%4h_%4h ",addr[31:16],addr[15:0]))
    `N_MSG(("\t---- Register Data   : 8'h%2h ",reg_val))
    `N_MSG(("\t---- Register Type   : %0s ",str_decode_reg_type(reg_typ)))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- IO Rate         : %0s ",str_decode_io_rate(io_rate)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))
    `N_MSG(("\t---- Packet Format   : %0s ",str_decode_pkt_format(pkt_fmt)))


    if(pkt_fmt == GEN_SPI_CMD) begin
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Write Enable
      `OSPI_TXFIFO_WR32({4{`CMD_WREN}});

      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code
      `OSPI_TXFIFO_WR32({4{cmd_code}});

      if(~reg_typ[1]) begin // address needed if volatile/non-volatile registers
        wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
        wdat[PKTDEC_FRM_SOP]      = 1'b0;
        wdat[PKTDEC_FRM_EOP]      = 1'b0;
        wdat[PKTDEC_XFERLEN+:16]  = (adr_mode | io_rate)? 16'd4 : 16'd3;
        `OSPI_TXFIFO_WR32(wdat);
        // Address
        `OSPI_TXFIFO_WR32(adr_byte_swap);
      end

      wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Data
      `OSPI_TXFIFO_WR32({4{reg_val}});

    end // generic command
    else begin // supported flash command
      wdat[PKTDEC_SUP_FCC]     = 1'b1;
      wdat[PKTDEC_WITHDAT]     = 1'b1;
      wdat[PKTDEC_USR_CMD+:5]  = {1'b1,2'd0,((reg_typ == 2'd1)? CMDPATTERN_3 : CMDPATTERN_2)};
      wdat[PKTDEC_EN2BFCC]     = io_rate;    // 2byte cmd if DTR
      wdat[PKTDEC_NUM8SCK+:8]  = 8'd0;
      wdat[PKTDEC_XFERLEN+:16] = 16'd1;
      `OSPI_TXFIFO_WR32(wdat);

      wdat[PKTDEC_CAD_WID+:4]  = encode_spi_io_width(io_width);
      wdat[PKTDEC_XFRRATE+:3]  = {3{io_rate}};
      wdat[PKTDEC_WAIT_DS]     = io_rate; // for DTR wait data strobe
      wdat[PKTDEC_S_TGTCS+:5]  = 5'd0;
      wdat[PKTDEC_FADRWID+:3]  = (reg_typ[1])? 3'd0 : // address needed if volatile/non-volatile registers
                                 (adr_mode | io_rate)? 3'd3 : 3'd2;  // 32b if octal
      wdat[PKTDEC_CMDCODE+:16] = {4{cmd_code}};
      `OSPI_TXFIFO_WR32(wdat);

      if(~reg_typ[1]) begin // address needed if volatile/non-volatile registers
        // Address
        wdat[PKTDEC_FADDR_0+:32] = adr_byte_swap;
        `OSPI_TXFIFO_WR32(wdat);
      end

      // Data
      wdat                     = {4{reg_val}};
      `OSPI_TXFIFO_WR32(wdat);
    end // supported flash command

    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("Flash Register Write Command Sent."))

    wait_ip_busy_status(1'b0);

    if(pkt_fmt == GEN_SPI_CMD) begin
      // Check Status if Non-volatile register
      cmd_done = (reg_typ == 2'd1)? 1'b0 : 1'b1;
      while(!cmd_done) begin
        // Read Status Register
        gencmd_flash_rdsr({3{io_width[5:4]}},io_rate);
        `OSPI_RXFIFO_RD32(rdat);
        cmd_done = ~rdat[0];
      end
    end

    `N_MSG(("Flash Register Write Command Done."))

    if(reg_typ == 2'd1) begin
      // For Non-volatile register: Reset the flash to apply the change
      gencmd_flash_soft_reset(io_width,io_rate); // flash software reset
      //spi_target_soft_reset(MIN_TGT_RST);   // flash reset pin
    end
  end
endtask // flash_wr_reg

// ------------------------------------------------------------------------------------------------------------
task gencmd_wr_nvcr_set_octal_mode;
  input                       octal_mode; // 0 - Extended SPI, 1 - Octal DDR w/ DQS

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg     [1:0]               reg_typ;  // 0 - volatile, 1 - non-volatile, 2 - status, 3 - protection management
  reg                         adr_mode; // 0 - 3 bytes, 1 - 4 bytes
  reg     [7:0]               code_io_mode;
  begin
    // 0xFF extended SPI
    // 0xDF extended SPI w/o DQS
    // 0xE7 Octal DDR
    // 0xC7 Octal DDR w/o DQS
    io_width = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? {SPI_X8,SPI_X8,SPI_X8} :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? {SPI_X8,SPI_X8,SPI_X8} :
                                                                      {SPI_X1,SPI_X1,SPI_X1};
    io_rate  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? 1'b1 :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? 1'b1 : 1'b0;

    reg_typ       = 2'd1; // non-volatile
    adr_mode      = io_rate | (__X8FLASH_CFG_ADR_MODE == 8'hFE); // 32b if DTR or based on the current address mode setting
    code_io_mode  = (SPI_USE_DS)? ((octal_mode)? FLASH_IO_MODE_OCTSPI : FLASH_IO_MODE_EXTSPI) :
                                  ((octal_mode)? FLASH_IO_MODE_OCTSPI_NODQS : FLASH_IO_MODE_EXTSPI_NODQS);

    //           reg_val,      addr, pkt_fmt,     io_width, io_rate, reg_typ, adr_mode
    flash_wr_reg(code_io_mode, 8'd0, GEN_SPI_CMD, io_width, io_rate, reg_typ, adr_mode);
  end
endtask // gencmd_wr_nvcr_set_octal_mode

// ------------------------------------------------------------------------------------------------------------
task gencmd_wr_vcr_set_octal_mode;
  input                       octal_mode; // 0 - Extended SPI, 1 - Octal DDR w/ DQS

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg     [1:0]               reg_typ;  // 0 - volatile, 1 - non-volatile, 2 - status, 3 - protection management
  reg                         adr_mode; // 0 - 3 bytes, 1 - 4 bytes
  reg     [7:0]               code_io_mode;
  begin
    // 0xFF extended SPI
    // 0xDF extended SPI w/o DQS
    // 0xE7 Octal DDR
    // 0xC7 Octal DDR w/o DQS
    io_width = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? {SPI_X8,SPI_X8,SPI_X8} :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? {SPI_X8,SPI_X8,SPI_X8} :
                                                                      {SPI_X1,SPI_X1,SPI_X1};
    io_rate  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? 1'b1 :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? 1'b1 : 1'b0;

    reg_typ       = 2'd0; // volatile
    adr_mode      = io_rate | (__X8FLASH_CFG_ADR_MODE == 8'hFE); // 32b if DTR or based on the current address mode setting
    code_io_mode  = (SPI_USE_DS)? ((octal_mode)? FLASH_IO_MODE_OCTSPI : FLASH_IO_MODE_EXTSPI) :
                                  ((octal_mode)? FLASH_IO_MODE_OCTSPI_NODQS : FLASH_IO_MODE_EXTSPI_NODQS);

    //           reg_val,      addr, pkt_fmt,     io_width, io_rate, reg_typ, adr_mode
    flash_wr_reg(code_io_mode, 8'd0, GEN_SPI_CMD, io_width, io_rate, reg_typ, adr_mode);
  end
endtask // gencmd_wr_vcr_set_octal_mode

// ------------------------------------------------------------------------------------------------------------
task supcmd_wr_nvcr_set_octal_mode;
  input                       octal_mode; // 0 - Extended SPI, 1 - Octal DDR w/ DQS

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg     [1:0]               reg_typ;  // 0 - volatile, 1 - non-volatile, 2 - status, 3 - protection management
  reg                         adr_mode; // 0 - 3 bytes, 1 - 4 bytes
  reg     [7:0]               code_io_mode;
  begin
    // 0xFF extended SPI
    // 0xDF extended SPI w/o DQS
    // 0xE7 Octal DDR
    // 0xC7 Octal DDR w/o DQS
    io_width = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? {SPI_X8,SPI_X8,SPI_X8} :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? {SPI_X8,SPI_X8,SPI_X8} :
                                                                      {SPI_X1,SPI_X1,SPI_X1};
    io_rate  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? 1'b1 :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? 1'b1 : 1'b0;

    reg_typ       = 2'd1; // non-volatile
    adr_mode      = io_rate | (__X8FLASH_CFG_ADR_MODE == 8'hFE); // 32b if DTR or based on the current address mode setting
    code_io_mode  = (SPI_USE_DS)? ((octal_mode)? FLASH_IO_MODE_OCTSPI : FLASH_IO_MODE_EXTSPI) :
                                  ((octal_mode)? FLASH_IO_MODE_OCTSPI_NODQS : FLASH_IO_MODE_EXTSPI_NODQS);

    //           reg_val,      addr, pkt_fmt,       io_width, io_rate, reg_typ, adr_mode
    flash_wr_reg(code_io_mode, 8'd0, SUP_FLASH_CMD, io_width, io_rate, reg_typ, adr_mode);
  end
endtask // supcmd_wr_nvcr_set_octal_mode

// ------------------------------------------------------------------------------------------------------------
task supcmd_wr_vcr_set_octal_mode;
  input                       octal_mode; // 0 - Extended SPI, 1 - Octal DDR w/ DQS

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg     [1:0]               reg_typ;  // 0 - volatile, 1 - non-volatile, 2 - status, 3 - protection management
  reg                         adr_mode; // 0 - 3 bytes, 1 - 4 bytes
  reg     [7:0]               code_io_mode;
  begin
    // 0xFF extended SPI
    // 0xDF extended SPI w/o DQS
    // 0xE7 Octal DDR
    // 0xC7 Octal DDR w/o DQS
    io_width = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? {SPI_X8,SPI_X8,SPI_X8} :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? {SPI_X8,SPI_X8,SPI_X8} :
                                                                      {SPI_X1,SPI_X1,SPI_X1};
    io_rate  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? 1'b1 :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? 1'b1 : 1'b0;

    reg_typ       = 2'd0; // volatile
    adr_mode      = io_rate | (__X8FLASH_CFG_ADR_MODE == 8'hFE); // 32b if DTR or based on the current address mode setting
    code_io_mode  = (SPI_USE_DS)? ((octal_mode)? FLASH_IO_MODE_OCTSPI : FLASH_IO_MODE_EXTSPI) :
                                  ((octal_mode)? FLASH_IO_MODE_OCTSPI_NODQS : FLASH_IO_MODE_EXTSPI_NODQS);

    //           reg_val,      addr, pkt_fmt,       io_width, io_rate, reg_typ, adr_mode
    flash_wr_reg(code_io_mode, 8'd0, SUP_FLASH_CMD, io_width, io_rate, reg_typ, adr_mode);
  end
endtask // supcmd_wr_vcr_set_octal_mode

// ------------------------------------------------------------------------------------------------------------
task gencmd_wr_nvcr_set_addr_mode;
  input                       set_addr; // 0 - 3bytes, 1 - 4bytes

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg     [1:0]               reg_typ;  // 0 - volatile, 1 - non-volatile, 2 - status, 3 - protection management
  reg                         adr_mode; // 0 - 3 bytes, 1 - 4 bytes
  reg     [7:0]               code_adr_mode;
  begin
    // 0xFF extended SPI
    // 0xDF extended SPI w/o DQS
    // 0xE7 Octal DDR
    // 0xC7 Octal DDR w/o DQS
    io_width = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? {SPI_X8,SPI_X8,SPI_X8} :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? {SPI_X8,SPI_X8,SPI_X8} :
                                                                      {SPI_X1,SPI_X1,SPI_X1};
    io_rate  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? 1'b1 :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? 1'b1 : 1'b0;

    reg_typ       = 2'd1; // non-volatile
    adr_mode      = io_rate | (__X8FLASH_CFG_ADR_MODE == 8'hFE); // 32b if DTR or based on the current address mode setting
    code_adr_mode = (set_addr)? 8'hFE : 8'hFF;

    //           reg_val,      addr, pkt_fmt,     io_width, io_rate, reg_typ, adr_mode
    flash_wr_reg(code_adr_mode, 8'd5, GEN_SPI_CMD, io_width, io_rate, reg_typ, adr_mode);
  end
endtask // gencmd_wr_nvcr_set_addr_mode

// ------------------------------------------------------------------------------------------------------------
task gencmd_wr_vcr_set_addr_mode;
  input                       set_addr; // 0 - 3bytes, 1 - 4bytes

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg     [1:0]               reg_typ;  // 0 - volatile, 1 - non-volatile, 2 - status, 3 - protection management
  reg                         adr_mode; // 0 - 3 bytes, 1 - 4 bytes
  reg     [7:0]               code_adr_mode;
  begin
    // 0xFF extended SPI
    // 0xDF extended SPI w/o DQS
    // 0xE7 Octal DDR
    // 0xC7 Octal DDR w/o DQS
    io_width = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? {SPI_X8,SPI_X8,SPI_X8} :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? {SPI_X8,SPI_X8,SPI_X8} :
                                                                      {SPI_X1,SPI_X1,SPI_X1};
    io_rate  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? 1'b1 :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? 1'b1 : 1'b0;

    reg_typ       = 2'd0; // volatile
    adr_mode      = io_rate | (__X8FLASH_CFG_ADR_MODE == 8'hFE); // 32b if DTR or based on the current address mode setting
    code_adr_mode = (set_addr)? 8'hFE : 8'hFF;

    //           reg_val,      addr, pkt_fmt,     io_width, io_rate, reg_typ, adr_mode
    flash_wr_reg(code_adr_mode, 8'd5, GEN_SPI_CMD, io_width, io_rate, reg_typ, adr_mode);
  end
endtask // gencmd_wr_vcr_set_addr_mode

// ------------------------------------------------------------------------------------------------------------
task gencmd_wr_nvcr_set_xip_mode;
  input                       set_xip; // 0 - disable xip, 1 - enable xip

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg     [1:0]               reg_typ;  // 0 - volatile, 1 - non-volatile, 2 - status, 3 - protection management
  reg                         adr_mode; // 0 - 3 bytes, 1 - 4 bytes
  reg     [7:0]               code_xip_mode;
  begin
    // 0xFF extended SPI
    // 0xDF extended SPI w/o DQS
    // 0xE7 Octal DDR
    // 0xC7 Octal DDR w/o DQS
    io_width = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? {SPI_X8,SPI_X8,SPI_X8} :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? {SPI_X8,SPI_X8,SPI_X8} :
                                                                      {SPI_X1,SPI_X1,SPI_X1};
    io_rate  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? 1'b1 :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? 1'b1 : 1'b0;

    reg_typ       = 2'd1; // non-volatile
    adr_mode      = io_rate | (__X8FLASH_CFG_ADR_MODE == 8'hFE); // 32b if DTR or based on the current address mode setting
    code_xip_mode = (set_xip)? 8'hFE : 8'hFF;

    //           reg_val,      addr, pkt_fmt,     io_width, io_rate, reg_typ, adr_mode
    flash_wr_reg(code_xip_mode, 8'd6, GEN_SPI_CMD, io_width, io_rate, reg_typ, adr_mode);
  end
endtask // gencmd_wr_nvcr_set_xip_mode

// ------------------------------------------------------------------------------------------------------------
task gencmd_wr_vcr_set_xip_mode;
  input                       set_xip; // 0 - disable xip, 1 - enable xip

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg     [1:0]               reg_typ;  // 0 - volatile, 1 - non-volatile, 2 - status, 3 - protection management
  reg                         adr_mode; // 0 - 3 bytes, 1 - 4 bytes
  reg     [7:0]               code_xip_mode;
  begin
    // 0xFF extended SPI
    // 0xDF extended SPI w/o DQS
    // 0xE7 Octal DDR
    // 0xC7 Octal DDR w/o DQS
    io_width = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? {SPI_X8,SPI_X8,SPI_X8} :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? {SPI_X8,SPI_X8,SPI_X8} :
                                                                      {SPI_X1,SPI_X1,SPI_X1};
    io_rate  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI      )? 1'b1 :
               (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI_NODQS)? 1'b1 : 1'b0;

    reg_typ       = 2'd0; // volatile
    adr_mode      = io_rate | (__X8FLASH_CFG_ADR_MODE == 8'hFE); // 32b if DTR or based on the current address mode setting
    code_xip_mode = (set_xip)? 8'hFE : 8'hFF;

    //           reg_val,      addr, pkt_fmt,     io_width, io_rate, reg_typ, adr_mode
    flash_wr_reg(code_xip_mode, 8'd6, GEN_SPI_CMD, io_width, io_rate, reg_typ, adr_mode);
  end
endtask // gencmd_wr_vcr_set_xip_mode

// ------------------------------------------------------------------------------------------------------------
task octal_xip_activate;
  input                       io_mode;  // 0 - extended SPI, 1 - Octal DDR
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes
  input   [2:0]               frd_typ;  // flash read type:
                                        // 0 - Read, 1 - Fast Read, 2 - octal output Fast Read,
                                        // 3 - octal I/O Fast Read, 4 - ddr octal output Fast Read,
                                        // 5 - ddr octal I/O Fast Read


  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;  // 0 - STR, 1 - DTR
  reg                         use_data_stb;    // option to use data strobe or wait for number of dummy cycles
  reg     [31:0]              wdat;
  reg     [31:0]              rdat;
  reg     [7:0]               cmd_code;
  reg                         io_rate_addr;
  reg                         io_rate_data;
  reg     [7:0]               dummy_cycle;
  begin

    wdat                      = 32'd0;
    io_width                  = (io_mode        )? {SPI_X8,SPI_X8,SPI_X8} :
                                (frd_typ == 3'd2)? {SPI_X1,SPI_X1,SPI_X8} :
                                (frd_typ == 3'd3)? {SPI_X1,SPI_X8,SPI_X8} :
                                (frd_typ == 3'd4)? {SPI_X1,SPI_X1,SPI_X8} :
                                (frd_typ == 3'd5)? {SPI_X1,SPI_X8,SPI_X8} :
                                                   {SPI_X1,SPI_X1,SPI_X1} ;
    io_rate                   = (io_mode)? DTRATE_DTR : DTRATE_STR;
    use_data_stb              = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                                 __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    io_rate_addr              = (io_rate)? 1'b1 : (frd_typ == 3'd4) | (frd_typ == 3'd5);
    io_rate_data              = (io_rate)? 1'b1 : (frd_typ == 3'd4) | (frd_typ == 3'd5);

    cmd_code                  = (frd_typ == 3'd2)? ((adr_mode)? `CMD_8OFR4BYTE      : `CMD_8OFR     ) :
                                (frd_typ == 3'd3)? ((adr_mode)? `CMD_8IOFR4BYTE     : `CMD_8IOFR    ) :
                                (frd_typ == 3'd4)? ((adr_mode)? `CMD_8OFRDTR        : `CMD_8OFRDTR  ) :
                                (frd_typ == 3'd5)? ((adr_mode)? `CMD_8IOFRDTR       : `CMD_8IOFRDTR ) :
                                                   ((adr_mode)? `CMD_FAST_READ4BYTE : `CMD_FAST_READ) ;

    // dummy cycle
    dummy_cycle               = (use_data_stb   )? 8'd0 :
                                (frd_typ == 3'd5)? 8'd16 - 8'd1:
                                (frd_typ == 3'd4)? 8'd8  - 8'd1:
                                (frd_typ == 3'd3)? 8'd16 - 8'd1:
                                (frd_typ == 3'd2)? 8'd8  - 8'd1:
                                                   8'd8  - 8'd8;

    $display("\n\n");
    `N_MSG(("Activate XiP Started..."))
    `N_MSG(("\t---- Flash Read Type : %0s ",str_decode_read_type(frd_typ)))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- IO Rate         : %0s ",str_decode_io_rate(io_rate)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))
    `N_MSG(("\t---- Dummy Cycle     : %0d ",dummy_cycle))
    `N_MSG(("\t---- Use Data Strobe : %0d ",use_data_stb))

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b0;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    // Command Code - Flash Read
    `OSPI_TXFIFO_WR32({4{cmd_code}});

    wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
    wdat[PKTDEC_DATRATE]      = io_rate_addr;
    wdat[PKTDEC_FRM_SOP]      = 1'b0;
    wdat[PKTDEC_FRM_EOP]      = 1'b0;
    wdat[PKTDEC_XFERLEN+:16]  = (adr_mode | io_rate_addr)? ((io_rate_addr)? 16'd6 : 16'd5) : 16'd4;
    `OSPI_TXFIFO_WR32(wdat);
    // Address
    if(adr_mode | io_rate_addr) begin
      `OSPI_TXFIFO_WR32(32'h0000_0000);
      `OSPI_TXFIFO_WR32(32'h0000_0000);
    end
    else begin
      `OSPI_TXFIFO_WR32(32'h0000_0000);
    end

    if(~use_data_stb & (dummy_cycle[7:3] > 8'd0)) begin
      // need to provide the required dummy cycle
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = 2'd0;
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b1;
      wdat[PKTDEC_XFERLEN+:16]  = dummy_cycle[7:3]; // multiple of 8
      `OSPI_TXFIFO_WR32(wdat);
    end

    // Data
    wdat[PKTDEC_CMDTYPE]      = READ_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
    wdat[PKTDEC_DATRATE]      = io_rate_data;
    wdat[PKTDEC_FRM_SOP]      = 1'b0;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = use_data_stb; // wait until DS asserts before reading in DTR
    wdat[PKTDEC_NUM1SCK+:3]   = (use_data_stb)? 3'd0 : dummy_cycle[2:0];
    wdat[PKTDEC_XFERLEN+:16]  = (io_rate_data)? 16'd2 : 16'd1;
    `OSPI_TXFIFO_WR32(wdat);

    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("Activate XiP Sent."))

    wait_ip_busy_status(1'b0);
    `OSPI_RXFIFO_RD32(rdat);

    `AXI4_REG_WR32(`OSPI_START_TX_ADDR,32'h0000_0003,4'h1);
    `AXI4_REG_RD32(`OSPI_SUPCMD_CFG_ADDR,rdat);
    rdat[7]     = use_data_stb;
    rdat[28:24] = dummy_cycle[4:0];
    `AXI4_REG_WR32(`OSPI_SUPCMD_CFG_ADDR,rdat,4'hF);

    `N_MSG(("Activate XiP Done."))
  end
endtask // octal_xip_activate

// ------------------------------------------------------------------------------------------------------------
task octal_xip_terminate;
  input                       io_mode;  // 0 - extended SPI, 1 - Octal DDR
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes
  input   [2:0]               frd_typ;  // flash read type:
                                        // 0 - Read, 1 - Fast Read, 2 - octal output Fast Read,
                                        // 3 - octal I/O Fast Read, 4 - ddr octal output Fast Read,
                                        // 5 - ddr octal I/O Fast Read


  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;  // 0 - STR, 1 - DTR
  reg                         use_data_stb;    // option to use data strobe or wait for number of dummy cycles
  reg     [31:0]              wdat;
  reg     [31:0]              rdat;
  reg     [7:0]               cmd_code;
  reg                         io_rate_addr;
  reg                         io_rate_data;
  reg     [7:0]               dummy_cycle;
  begin

    wdat                      = 32'd0;
    io_width                  = (io_mode        )? {SPI_X8,SPI_X8,SPI_X8} :
                                (frd_typ == 3'd2)? {SPI_X1,SPI_X1,SPI_X8} :
                                (frd_typ == 3'd3)? {SPI_X1,SPI_X8,SPI_X8} :
                                (frd_typ == 3'd4)? {SPI_X1,SPI_X1,SPI_X8} :
                                (frd_typ == 3'd5)? {SPI_X1,SPI_X8,SPI_X8} :
                                                   {SPI_X1,SPI_X1,SPI_X1} ;
    io_rate                   = (io_mode)? DTRATE_DTR : DTRATE_STR;
    use_data_stb              = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                                 __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    io_rate_addr              = (io_rate)? 1'b1 : (frd_typ == 3'd4) | (frd_typ == 3'd5);
    io_rate_data              = (io_rate)? 1'b1 : (frd_typ == 3'd4) | (frd_typ == 3'd5);

    cmd_code                  = (frd_typ == 3'd2)? ((adr_mode)? `CMD_8OFR4BYTE      : `CMD_8OFR     ) :
                                (frd_typ == 3'd3)? ((adr_mode)? `CMD_8IOFR4BYTE     : `CMD_8IOFR    ) :
                                (frd_typ == 3'd4)? ((adr_mode)? `CMD_8OFRDTR        : `CMD_8OFRDTR  ) :
                                (frd_typ == 3'd5)? ((adr_mode)? `CMD_8IOFRDTR       : `CMD_8IOFRDTR ) :
                                                   ((adr_mode)? `CMD_FAST_READ4BYTE : `CMD_FAST_READ) ;

    // dummy cycle
    dummy_cycle               = (use_data_stb   )? 8'd0 :
                                (frd_typ == 3'd5)? 8'd16 - 8'd1:
                                (frd_typ == 3'd4)? 8'd8  - 8'd1:
                                (frd_typ == 3'd3)? 8'd16 - 8'd1:
                                (frd_typ == 3'd2)? 8'd8  - 8'd1:
                                                   8'd8  - 8'd8;

    $display("\n\n");
    `N_MSG(("Terminate XiP Started..."))
    `N_MSG(("\t---- Flash Read Type : %0s ",str_decode_read_type(frd_typ)))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- IO Rate         : %0s ",str_decode_io_rate(io_rate)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
    wdat[PKTDEC_DATRATE]      = io_rate_addr;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b0;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = (adr_mode | io_rate_addr)? ((io_rate_addr)? 16'd6 : 16'd5) : 16'd4;
    `OSPI_TXFIFO_WR32(wdat);
    // Address
    if(adr_mode | io_rate_addr) begin
      `OSPI_TXFIFO_WR32(32'h0000_0000);
      if(io_width[3:2] == SPI_X1) begin
        `OSPI_TXFIFO_WR32(32'h0000_00FF);
      end
      else begin
        `OSPI_TXFIFO_WR32(32'h0000_00FF);
      end
    end
    else begin
      `OSPI_TXFIFO_WR32(32'hFF00_0000);
    end

    if(~use_data_stb & (dummy_cycle[7:3] > 8'd0)) begin
      // need to provide the required dummy cycle
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = 2'd0;
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b1;
      wdat[PKTDEC_XFERLEN+:16]  = dummy_cycle[7:3]; // multiple of 8
      `OSPI_TXFIFO_WR32(wdat);
    end

    // Data
    wdat[PKTDEC_CMDTYPE]      = READ_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
    wdat[PKTDEC_DATRATE]      = io_rate_data;
    wdat[PKTDEC_FRM_SOP]      = 1'b0;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = use_data_stb; // wait until DS asserts before reading in DTR
    wdat[PKTDEC_NUM1SCK+:3]   = (use_data_stb)? 3'd0 : dummy_cycle[2:0];
    wdat[PKTDEC_XFERLEN+:16]  = (io_rate_data)? 16'd2 : 16'd1;
    `OSPI_TXFIFO_WR32(wdat);

    // Start transfer
    //`OSPI_START_XFER;
    `AXI4_REG_WR32(`OSPI_START_TX_ADDR,32'h0000_0003,4'h1);

    `N_MSG(("Terminate XiP Sent."))

    wait_ip_busy_status(1'b0);
    `OSPI_RXFIFO_RD32(rdat);

    `AXI4_REG_WR32(`OSPI_START_TX_ADDR,32'h0000_0001,4'h1);

    `N_MSG(("Terminate XiP Done."))
  end
endtask // octal_xip_terminate

// ------------------------------------------------------------------------------------------------------------
task quad_xip_activate;
  input                       io_mode;  // 0 - extended SPI, 1 - Quad SPI
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes

  reg     [3:0]               frd_typ;  // flash read type:
                                        // 0 - Read, 1 - Fast Read, 2 - 2READ, 3 - DREAD, 4 - QREAD
                                        // 5 - FASTDTRD, 6 - 2DTRD, 7 - 4READ, 8 - 4DTRD
  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;  // 0 - STR, 1 - DTR
  reg     [31:0]              wdat;
  reg     [31:0]              rdat;
  reg     [7:0]               cmd_code;
  reg     [7:0]               dummy_cycle;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin

    wdat                      = 32'd0;
    io_width                  = (io_mode)? {SPI_X4,SPI_X4,SPI_X4} :
                                           {SPI_X1,SPI_X4,SPI_X4} ;
    io_rate                   = DTRATE_STR;
    frd_typ                   = (io_rate)? 4'd8 : 4'd7;

    cmd_code                  = (frd_typ == 4'd7)? ((adr_mode)? `QSF_READ4X4B       : `QSF_READ4X     ) :
                                (frd_typ == 4'd8)? ((adr_mode)? `QSF_DDRREAD4X4B    : `QSF_DDRREAD4X  ) :
                                                   ((adr_mode)? `QSF_READ4X4B       : `QSF_READ4X     ) ;

    // dummy cycle
    dc_cfg                    = __X4FLASH_CFG_DUMMY_C;
    dummy_cycle               = (dc_cfg == 2'd1)? 8'd4  - 8'd2:
                                (dc_cfg == 2'd2)? 8'd8  - 8'd2:
                                (dc_cfg == 2'd3)? 8'd10 - 8'd2:
                                                  8'd6  - 8'd2;

    $display("\n\n");
    `N_MSG(("Activate XiP Started..."))
    `N_MSG(("\t---- Flash Read Type : %0s ",str_decode_qsf_read(frd_typ)))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- IO Rate         : %0s ",str_decode_io_rate(io_rate)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))
    `N_MSG(("\t---- Dummy Cycle     : %0d ",dummy_cycle))

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = 1'b0;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b0;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    // Command Code - Flash Read
    `OSPI_TXFIFO_WR32({4{cmd_code}});

    wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b0;
    wdat[PKTDEC_FRM_EOP]      = 1'b0;
    wdat[PKTDEC_XFERLEN+:16]  = (adr_mode)? 16'd5 : 16'd4;
    `OSPI_TXFIFO_WR32(wdat);
    // Address
    if(adr_mode) begin
      `OSPI_TXFIFO_WR32(32'h0000_0000);
      `OSPI_TXFIFO_WR32(32'h0000_00F0);
    end
    else begin
      `OSPI_TXFIFO_WR32(32'hF000_0000);
    end

    if(dummy_cycle[7:3] > 8'd0) begin
      // need to provide the required dummy cycle
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = 2'd0;
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b1;
      wdat[PKTDEC_XFERLEN+:16]  = dummy_cycle[7:3]; // multiple of 8
      `OSPI_TXFIFO_WR32(wdat);
    end

    // Data
    wdat[PKTDEC_CMDTYPE]      = READ_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b0;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_NUM1SCK+:3]   = dummy_cycle[2:0];
    wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
    `OSPI_TXFIFO_WR32(wdat);

    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("Activate XiP Sent."))

    wait_ip_busy_status(1'b0);
    `OSPI_RXFIFO_RD32(rdat);

    `AXI4_REG_WR32(`OSPI_START_TX_ADDR,32'h0000_0003,4'h1);
    `AXI4_REG_RD32(`OSPI_SUPCMD_CFG_ADDR,rdat);
    rdat[28:24] = dummy_cycle[4:0];
    `AXI4_REG_WR32(`OSPI_SUPCMD_CFG_ADDR,rdat,4'hF);

    `N_MSG(("Activate XiP Done."))
  end
endtask // quad_xip_activate

// ------------------------------------------------------------------------------------------------------------
task quad_xip_terminate;
  input                       io_mode;  // 0 - extended SPI, 1 - Quad SPI
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes

  reg     [3:0]               frd_typ;  // flash read type:
                                        // 0 - Read, 1 - Fast Read, 2 - 2READ, 3 - DREAD, 4 - QREAD
                                        // 5 - FASTDTRD, 6 - 2DTRD, 7 - 4READ, 8 - 4DTRD
  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;  // 0 - STR, 1 - DTR
  reg     [31:0]              wdat;
  reg     [31:0]              rdat;
  reg     [7:0]               cmd_code;
  reg     [7:0]               dummy_cycle;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin

    wdat                      = 32'd0;
    io_width                  = (io_mode)? {SPI_X4,SPI_X4,SPI_X4} :
                                           {SPI_X1,SPI_X4,SPI_X4} ;
    io_rate                   = DTRATE_STR;
    frd_typ                   = (io_rate)? 4'd8 : 4'd7;

    cmd_code                  = (frd_typ == 4'd7)? ((adr_mode)? `QSF_READ4X4B       : `QSF_READ4X     ) :
                                (frd_typ == 4'd8)? ((adr_mode)? `QSF_DDRREAD4X4B    : `QSF_DDRREAD4X  ) :
                                                   ((adr_mode)? `QSF_READ4X4B       : `QSF_READ4X     ) ;

    // dummy cycle
    dc_cfg                    = __X4FLASH_CFG_DUMMY_C;
    dummy_cycle               = (dc_cfg == 2'd1)? 8'd4  - 8'd2:
                                (dc_cfg == 2'd2)? 8'd8  - 8'd2:
                                (dc_cfg == 2'd3)? 8'd10 - 8'd2:
                                                  8'd6  - 8'd2;

    $display("\n\n");
    `N_MSG(("Terminate XiP Started..."))
    `N_MSG(("\t---- Flash Read Type : %0s ",str_decode_qsf_read(frd_typ)))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- IO Rate         : %0s ",str_decode_io_rate(io_rate)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b0;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = (adr_mode)? 16'd5 : 16'd4;
    `OSPI_TXFIFO_WR32(wdat);
    // Address
    if(adr_mode) begin
      `OSPI_TXFIFO_WR32(32'h0000_0000);
      `OSPI_TXFIFO_WR32(32'h0000_0000);
    end
    else begin
      `OSPI_TXFIFO_WR32(32'h0000_0000);
    end

    if(dummy_cycle[7:3] > 8'd0) begin
      // need to provide the required dummy cycle
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = 2'd0;
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b1;
      wdat[PKTDEC_XFERLEN+:16]  = dummy_cycle[7:3]; // multiple of 8
      `OSPI_TXFIFO_WR32(wdat);
    end

    // Data
    wdat[PKTDEC_CMDTYPE]      = READ_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b0;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_NUM1SCK+:3]   = dummy_cycle[2:0];
    wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
    `OSPI_TXFIFO_WR32(wdat);

    // Start transfer
    //`OSPI_START_XFER;
    `AXI4_REG_WR32(`OSPI_START_TX_ADDR,32'h0000_0003,4'h1);

    `N_MSG(("Terminate XiP Sent."))

    wait_ip_busy_status(1'b0);
    `OSPI_RXFIFO_RD32(rdat);

    `AXI4_REG_WR32(`OSPI_START_TX_ADDR,32'h0000_0001,4'h1);

    `N_MSG(("Terminate XiP Done."))
  end
endtask // quad_xip_terminate

// ------------------------------------------------------------------------------------------------------------
task flash_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address
  input                       pkt_fmt;  // 0 - generic, 1 - supported flash command
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input                       io_rate;  // 0 - STR, 1 - DTR
  input   [1:0]               fpp_typ;  // flash program type:
                                        // 0 - Page Program, 1 - Octal input fast program,
                                        // 2 - extended octal input fast program
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes

  input                       early_start;  // start the transaction immediately, otherwise start only after writing all payload
  input                       chk_ip_status;   // wait for the command to finish
  input                       chk_flash_status;  // read the flash status register

  reg     [31:0]              wdat;
  reg     [31:0]              addr_w;
  reg     [31:0]              adr_byte_swap;
  reg                         cmd_done;
  reg     [31:0]              rdat;
  reg     [7:0]               cmd_code;
  reg     [8:0]               num_bytes;
  reg     [7:0]               num_dwords;
  reg     [8*257-1:0]         data_w;
  integer                     idx;
  begin
    wdat                      = 32'd0;
    rdat                      = 32'd0;
    num_bytes                 = (io_rate)? {nbyt[8:1],1'b0} + {7'd0,nbyt[0],1'b0} : nbyt;
    num_dwords                = (num_bytes[8:2] + {8'd0,|num_bytes[1:0]}) & 8'hFF;

    data_w                    = (io_rate & addr[0])? {data,8'hFF}: data; // odd address in DDR - start data with 0xFF and keep the even address
    addr_w                    = (io_rate)? {addr[31:1],1'b0} : addr; // in Octal DDR, address must be even
    adr_byte_swap             = (adr_mode | io_rate)? {addr_w[7:0],addr_w[15:8],addr_w[23:16],addr_w[31:24]} :
                                                      {8'd0,       addr_w[7: 0],addr_w[15: 8],addr_w[23:16]};

    cmd_code                  = (fpp_typ == 2'd0)? ((adr_mode)? `CMD_PP4BYTE    : `CMD_PP   ) :
                                (fpp_typ == 2'd1)? ((adr_mode)? `CMD_8IFP4BYTE  : `CMD_8IFP ) :
                                (fpp_typ == 2'd2)? ((adr_mode)? `CMD_8IEFP4BYTE : `CMD_8IEFP) :
                                                   ((adr_mode)? `CMD_PP4BYTE    : `CMD_PP   ) ;


    $display("\n\n");
    `N_MSG(("Flash Program Command Started..."))
    `N_MSG(("\t---- Program Type    : %0s ",str_decode_prog_type(fpp_typ)))
    `N_MSG(("\t---- Number of Bytes : %0d ",nbyt))
    `N_MSG(("\t---- Starting Address: 32'h%4h_%4h ",addr[31:16],addr[15:0]))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- IO Rate         : %0s ",str_decode_io_rate(io_rate)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))
    `N_MSG(("\t---- Packet Format   : %0s ",str_decode_pkt_format(pkt_fmt)))

    if(pkt_fmt == GEN_SPI_CMD) begin
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Write Enable
      `OSPI_TXFIFO_WR32({4{`CMD_WREN}});

      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Page Program
      `OSPI_TXFIFO_WR32({4{cmd_code}});

      wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_XFERLEN+:16]  = (adr_mode | io_rate)? 16'd4 : 16'd3;
      `OSPI_TXFIFO_WR32(wdat);
      // Address
      `OSPI_TXFIFO_WR32(adr_byte_swap);

      wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

    end // generic command
    else begin // supported flash command
      wdat[PKTDEC_SUP_FCC]      = 1'b1;
      wdat[PKTDEC_WITHDAT]      = 1'b1;
      wdat[PKTDEC_USR_CMD+:5]   = {1'b1,2'd0,CMDPATTERN_3};
      wdat[PKTDEC_EN2BFCC]      = io_rate;    // 2byte cmd if DTR
      wdat[PKTDEC_NUM8SCK+:8]   = 8'd0;
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

      wdat[PKTDEC_CAD_WID+:4]   = encode_spi_io_width(io_width);
      wdat[PKTDEC_XFRRATE+:3]   = {3{io_rate}};
      wdat[PKTDEC_WAIT_DS]      = io_rate; // for DTR wait data strobe
      wdat[PKTDEC_S_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_FADRWID+:3]   = (adr_mode | io_rate)? 3'd3 : 3'd2;  // 32b if octal
      wdat[PKTDEC_CMDCODE+:16]  = {4{cmd_code}};
      `OSPI_TXFIFO_WR32(wdat);

      // Address
      wdat[PKTDEC_FADDR_0+:32]  = adr_byte_swap;
      `OSPI_TXFIFO_WR32(wdat);

    end // supported flash command

    if(early_start) begin
      // Start transfer
      `OSPI_START_XFER;
    end

    // Data : iterate on payload
    for(idx=0; idx<num_dwords; idx=idx+1) begin
      wdat                      = data_w[idx*32+:32];
      `N_MSG(("\t---- Flash Program Data: [DWORD %0d] 32'h%4h_%4h",idx,wdat[31:16],wdat[15:0]))
      `OSPI_TXFIFO_WR32(wdat);
    end

    if(~early_start) begin
      // Start transfer
      `OSPI_START_XFER;
    end

    `N_MSG(("Flash Program Command Sent."))

    if(chk_ip_status | chk_flash_status) begin
      wait_ip_busy_status(1'b0);
    end

    if(chk_flash_status) begin
      // Check Status of flash command
      cmd_done = 1'b0;
      while(!cmd_done) begin
        // Read Status Register
        gencmd_flash_rdsr({3{io_width[5:4]}},io_rate);
        `OSPI_RXFIFO_RD32(rdat);
        cmd_done = ~rdat[0];
      end
    end

    `N_MSG(("Flash Program Command Done."))
  end
endtask // flash_program

// ------------------------------------------------------------------------------------------------------------
task gencmd_octspi_page_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X8,SPI_X8,SPI_X8};
    io_rate   = 1'b1;
    adr_mode  = 1'b1;
    fpp_typ   = 2'd0; // page program

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_OCTSPI) begin
      // currently not enabled for Octal SPI
      gencmd_wr_vcr_set_octal_mode(1);
    end

    // No need to configure in octal - address supported in octal is 4bytes
    //if(__X8FLASH_CFG_ADR_MODE != 8'hFE) begin
    //  // currently not in 4byte address mode
    //  gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    //end

    flash_program(nbyt,data,addr,GEN_SPI_CMD,io_width,io_rate,fpp_typ,adr_mode,1'b1,1'b1,1'b1);
  end
endtask // gencmd_octspi_page_program

// ------------------------------------------------------------------------------------------------------------
task gencmd_extspi_page_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24];
    fpp_typ   = 2'd0; // page program

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_program(nbyt,data,addr,GEN_SPI_CMD,io_width,io_rate,fpp_typ,adr_mode,1'b1,1'b1,1'b1);
  end
endtask // gencmd_extspi_page_program

// ------------------------------------------------------------------------------------------------------------
task gencmd_extspi_octin_fast_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X8};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24];
    fpp_typ   = 2'd1; // octal input fast program

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_program(nbyt,data,addr,GEN_SPI_CMD,io_width,io_rate,fpp_typ,adr_mode,1'b1,1'b1,1'b1);
  end
endtask // gencmd_extspi_octin_fast_program

// ------------------------------------------------------------------------------------------------------------
task gencmd_extspi_eoin_fast_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X1,SPI_X8,SPI_X8};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24];
    fpp_typ   = 2'd2; // extended octal input fast program

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_program(nbyt,data,addr,GEN_SPI_CMD,io_width,io_rate,fpp_typ,adr_mode,1'b1,1'b1,1'b1);
  end
endtask // gencmd_extspi_eoin_fast_program

// ------------------------------------------------------------------------------------------------------------
task supcmd_octspi_page_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X8,SPI_X8,SPI_X8};
    io_rate   = 1'b1;
    adr_mode  = 1'b1;
    fpp_typ   = 2'd0; // page program

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_OCTSPI) begin
      // currently not enabled for Octal SPI
      gencmd_wr_vcr_set_octal_mode(1);
    end

    // No need to configure in octal - address supported in octal is 4bytes
    //if(__X8FLASH_CFG_ADR_MODE != 8'hFE) begin
    //  // currently not in 4byte address mode
    //  gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    //end

    flash_program(nbyt,data,addr,SUP_FLASH_CMD,io_width,io_rate,fpp_typ,adr_mode,1'b1,1'b1,1'b0);
  end
endtask // supcmd_octspi_page_program

// ------------------------------------------------------------------------------------------------------------
task supcmd_extspi_page_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24];
    fpp_typ   = 2'd0; // page program

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_program(nbyt,data,addr,SUP_FLASH_CMD,io_width,io_rate,fpp_typ,adr_mode,1'b1,1'b1,1'b0);
  end
endtask // supcmd_extspi_page_program

// ------------------------------------------------------------------------------------------------------------
task supcmd_extspi_octin_fast_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X8};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24];
    fpp_typ   = 2'd1; // octal input fast program

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_program(nbyt,data,addr,SUP_FLASH_CMD,io_width,io_rate,fpp_typ,adr_mode,1'b1,1'b1,1'b0);
  end
endtask // supcmd_extspi_octin_fast_program

// ------------------------------------------------------------------------------------------------------------
task supcmd_extspi_eoin_fast_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X1,SPI_X8,SPI_X8};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24];
    fpp_typ   = 2'd2; // extended octal input fast program

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_program(nbyt,data,addr,SUP_FLASH_CMD,io_width,io_rate,fpp_typ,adr_mode,1'b1,1'b1,1'b0);
  end
endtask // supcmd_extspi_eoin_fast_program

// ------------------------------------------------------------------------------------------------------------
task flash_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  input                       pkt_fmt;  // 0 - generic, 1 - supported flash command
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input                       io_rate;  // 0 - STR, 1 - DTR
  input   [2:0]               frd_typ;  // flash read type:
                                        // 0 - Read, 1 - Fast Read, 2 - octal output Fast Read,
                                        // 3 - octal I/O Fast Read, 4 - ddr octal output Fast Read,
                                        // 5 - ddr octal I/O Fast Read
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes

  input                       use_data_stb;    // option to use data strobe or wait for number of dummy cycles
  input                       chk_ip_status;   // wait for the command to finish

  reg     [31:0]              wdat;
  reg     [31:0]              addr_w;
  reg     [31:0]              adr_byte_swap;
  reg     [7:0]               cmd_code;
  reg     [15:0]              num_bytes;
  reg                         io_rate_addr;
  reg                         io_rate_data;
  reg     [7:0]               dummy_cycle;
  begin
    wdat                      = 32'd0;
    io_rate_addr              = (io_rate)? 1'b1 : (frd_typ == 3'd4) | (frd_typ == 3'd5);
    io_rate_data              = (io_rate)? 1'b1 : (frd_typ == 3'd4) | (frd_typ == 3'd5);
    num_bytes                 = (io_rate_data)? {nbyt[16:1],1'b0} + {15'd0,nbyt[0],1'b0} : nbyt;
    addr_w                    = (io_rate_addr)? {addr[31:1],1'b0} : addr; // in Octal DDR, address must be even
    adr_byte_swap             = (adr_mode | io_rate_addr)? {addr_w[7:0],addr_w[15:8],addr_w[23:16],addr_w[31:24]} :
                                                           {8'd0,       addr_w[7: 0],addr_w[15: 8],addr_w[23:16]};

    cmd_code                  = (frd_typ == 3'd0)? ((adr_mode)? `CMD_READ4BYTE      : `CMD_READ     ) :
                                (frd_typ == 3'd1)? ((adr_mode)? `CMD_FAST_READ4BYTE : `CMD_FAST_READ) :
                                (frd_typ == 3'd2)? ((adr_mode)? `CMD_8OFR4BYTE      : `CMD_8OFR     ) :
                                (frd_typ == 3'd3)? ((adr_mode)? `CMD_8IOFR4BYTE     : `CMD_8IOFR    ) :
                                (frd_typ == 3'd4)? ((adr_mode)? `CMD_8OFRDTR        : `CMD_8OFRDTR  ) :
                                (frd_typ == 3'd5)? ((adr_mode)? `CMD_8IOFRDTR       : `CMD_8IOFRDTR ) :
                                                   ((adr_mode)? `CMD_READ4BYTE      : `CMD_READ     ) ;

    // dummy cycle
    dummy_cycle               = (use_data_stb   )? 8'd0 :
                                (frd_typ == 3'd5)? ((io_rate)? 8'd16 : 8'd16) :
                                (frd_typ == 3'd4)? ((io_rate)? 8'd16 : 8'd8 ) :
                                (frd_typ == 3'd3)? ((io_rate)? 8'd16 : 8'd16) :
                                (frd_typ == 3'd2)? ((io_rate)? 8'd16 : 8'd8 ) :
                                (frd_typ == 3'd1)? ((io_rate)? 8'd16 : 8'd8 ) : 8'd0;

    $display("\n\n");
    `N_MSG(("Flash Read Command Started..."))
    `N_MSG(("\t---- Flash Read Type : %0s ",str_decode_read_type(frd_typ)))
    `N_MSG(("\t---- Number of Bytes : %0d ",nbyt))
    `N_MSG(("\t---- Starting Address: 32'h%4h_%4h ",addr[31:16],addr[15:0]))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- IO Rate         : %0s ",str_decode_io_rate(io_rate)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))
    `N_MSG(("\t---- Dummy Cycle     : %0d ",dummy_cycle))
    `N_MSG(("\t---- Use Data Strobe : %0d ",use_data_stb))
    `N_MSG(("\t---- Packet Format   : %0s ",str_decode_pkt_format(pkt_fmt)))

    if(pkt_fmt == GEN_SPI_CMD) begin
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Flash Read
      `OSPI_TXFIFO_WR32({4{cmd_code}});

      wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
      wdat[PKTDEC_DATRATE]      = io_rate_addr;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_XFERLEN+:16]  = (adr_mode | io_rate_addr)? 16'd4 : 16'd3;
      `OSPI_TXFIFO_WR32(wdat);
      // Address
      `OSPI_TXFIFO_WR32(adr_byte_swap);

      if(~use_data_stb & (dummy_cycle > 8'd0)) begin
        // need to provide the required dummy cycle
        wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
        wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
        wdat[PKTDEC_LANEWID+:2]   = 2'd0;
        wdat[PKTDEC_DATRATE]      = 1'b0;
        wdat[PKTDEC_FRM_SOP]      = 1'b0;
        wdat[PKTDEC_FRM_EOP]      = 1'b0;
        wdat[PKTDEC_DUMMYDT]      = 1'b1;
        wdat[PKTDEC_XFERLEN+:16]  = dummy_cycle[7:3]; // multiple of 8
        `OSPI_TXFIFO_WR32(wdat);
      end

      // Data
      wdat[PKTDEC_CMDTYPE]      = READ_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
      wdat[PKTDEC_DATRATE]      = io_rate_data;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_DUMMYDT]      = use_data_stb; // wait until DS asserts before reading in DTR
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

    end // generic command
    else begin // supported flash command
      wdat[PKTDEC_SUP_FCC]      = 1'b1;
      wdat[PKTDEC_WITHDAT]      = 1'b0;
      wdat[PKTDEC_USR_CMD+:5]   = {1'b0,2'd0,CMDPATTERN_0};
      wdat[PKTDEC_EN2BFCC]      = io_rate;    // 2byte cmd if DTR
      wdat[PKTDEC_NUM8SCK+:8]   = dummy_cycle;
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

      wdat[PKTDEC_CAD_WID+:4]   = encode_spi_io_width(io_width);
      wdat[PKTDEC_XFRRATE+:3]   = {io_rate,io_rate_addr,io_rate_data};
      wdat[PKTDEC_WAIT_DS]      = use_data_stb; // for DTR wait data strobe
      wdat[PKTDEC_S_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_FADRWID+:3]   = (adr_mode | io_rate)? 3'd3 : 3'd2;  // 32b if octal
      wdat[PKTDEC_CMDCODE+:16]  = {4{cmd_code}};
      `OSPI_TXFIFO_WR32(wdat);

      // Address
      wdat[PKTDEC_FADDR_0+:32]  = adr_byte_swap;
      `OSPI_TXFIFO_WR32(wdat);

    end // supported flash command

    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("Flash Read Command Sent."))

    if(chk_ip_status) begin
      wait_ip_busy_status(1'b0);
    end

    `N_MSG(("Flash Read Command Done."))
  end
endtask // flash_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_octspi_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [2:0]               frd_typ;
  reg                         use_data_stb;
  begin
    io_width      = {SPI_X8,SPI_X8,SPI_X8};
    io_rate       = 1'b1;
    adr_mode      = 1'b1;
    frd_typ       = 3'd1; // fast read - can be 1,2,3,4,or 5, same behavior
    use_data_stb  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                     __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_OCTSPI) begin
      // currently not enabled for Octal SPI
      gencmd_wr_vcr_set_octal_mode(1);
    end

    // No need to configure in octal - address supported in octal is 4bytes
    //if(__X8FLASH_CFG_ADR_MODE != 8'hFE) begin
    //  // currently not in 4byte address mode
    //  gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    //end

    flash_read(nbyt,addr,GEN_SPI_CMD,io_width,io_rate,frd_typ,adr_mode,use_data_stb,1'b1);
  end
endtask // gencmd_octspi_fast_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_extspi_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [2:0]               frd_typ;
  reg                         use_data_stb;
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X1};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24];
    frd_typ       = 3'd0; // read
    use_data_stb  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                     __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_read(nbyt,addr,GEN_SPI_CMD,io_width,io_rate,frd_typ,adr_mode,use_data_stb,1'b1);
  end
endtask // gencmd_extspi_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_extspi_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [2:0]               frd_typ;
  reg                         use_data_stb;
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X1};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24];
    frd_typ       = 3'd1; // fast read
    use_data_stb  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                     __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_read(nbyt,addr,GEN_SPI_CMD,io_width,io_rate,frd_typ,adr_mode,use_data_stb,1'b1);
  end
endtask // gencmd_extspi_fast_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_extspi_octout_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [2:0]               frd_typ;
  reg                         use_data_stb;
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X8};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24];
    frd_typ       = 3'd2; // octal output fast read
    use_data_stb  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                     __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_read(nbyt,addr,GEN_SPI_CMD,io_width,io_rate,frd_typ,adr_mode,use_data_stb,1'b1);
  end
endtask // gencmd_extspi_octout_fast_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_extspi_octio_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [2:0]               frd_typ;
  reg                         use_data_stb;
  begin
    io_width      = {SPI_X1,SPI_X8,SPI_X8};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24];
    frd_typ       = 3'd3; // octal IO fast read
    use_data_stb  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                     __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_read(nbyt,addr,GEN_SPI_CMD,io_width,io_rate,frd_typ,adr_mode,use_data_stb,1'b1);
  end
endtask // gencmd_extspi_octio_fast_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_extspi_ddr_octout_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [2:0]               frd_typ;
  reg                         use_data_stb;
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X8};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24];
    frd_typ       = 3'd4; // ddr octal output fast read
    use_data_stb  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                     __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_read(nbyt,addr,GEN_SPI_CMD,io_width,io_rate,frd_typ,adr_mode,use_data_stb,1'b1);
  end
endtask // gencmd_extspi_ddr_octout_fast_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_extspi_ddr_octio_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [2:0]               frd_typ;
  reg                         use_data_stb;
  begin
    io_width      = {SPI_X1,SPI_X8,SPI_X8};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24];
    frd_typ       = 3'd5; // ddr octal io fast read
    use_data_stb  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                     __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_read(nbyt,addr,GEN_SPI_CMD,io_width,io_rate,frd_typ,adr_mode,use_data_stb,1'b1);
  end
endtask // gencmd_extspi_ddr_octio_fast_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_octspi_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [2:0]               frd_typ;
  reg                         use_data_stb;
  begin
    io_width      = {SPI_X8,SPI_X8,SPI_X8};
    io_rate       = 1'b1;
    adr_mode      = 1'b1;
    frd_typ       = 3'd1; // fast read - can be 1,2,3,4,or 5, same behavior
    use_data_stb  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                     __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_OCTSPI) begin
      // currently not enabled for Octal SPI
      gencmd_wr_vcr_set_octal_mode(1);
    end

    // No need to configure in octal - address supported in octal is 4bytes
    //if(__X8FLASH_CFG_ADR_MODE != 8'hFE) begin
    //  // currently not in 4byte address mode
    //  gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    //end

    flash_read(nbyt,addr,SUP_FLASH_CMD,io_width,io_rate,frd_typ,adr_mode,use_data_stb,1'b1);
  end
endtask // supcmd_octspi_fast_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_extspi_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [2:0]               frd_typ;
  reg                         use_data_stb;
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X1};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24];
    frd_typ       = 3'd0; // read
    use_data_stb  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                     __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_read(nbyt,addr,SUP_FLASH_CMD,io_width,io_rate,frd_typ,adr_mode,use_data_stb,1'b1);
  end
endtask // supcmd_extspi_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_extspi_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [2:0]               frd_typ;
  reg                         use_data_stb;
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X1};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24];
    frd_typ       = 3'd1; // fast read
    use_data_stb  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                     __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_read(nbyt,addr,SUP_FLASH_CMD,io_width,io_rate,frd_typ,adr_mode,use_data_stb,1'b1);
  end
endtask // supcmd_extspi_fast_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_extspi_octout_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [2:0]               frd_typ;
  reg                         use_data_stb;
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X8};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24];
    frd_typ       = 3'd2; // octal output fast read
    use_data_stb  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                     __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_read(nbyt,addr,SUP_FLASH_CMD,io_width,io_rate,frd_typ,adr_mode,use_data_stb,1'b1);
  end
endtask // supcmd_extspi_octout_fast_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_extspi_octio_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [2:0]               frd_typ;
  reg                         use_data_stb;
  begin
    io_width      = {SPI_X1,SPI_X8,SPI_X8};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24];
    frd_typ       = 3'd3; // octal IO fast read
    use_data_stb  = (__X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_OCTSPI ||
                     __X8FLASH_CFG_IO_MODE == FLASH_IO_MODE_EXTSPI)? 1 : 0;

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_read(nbyt,addr,SUP_FLASH_CMD,io_width,io_rate,frd_typ,adr_mode,use_data_stb,1'b1);
  end
endtask // supcmd_extspi_octio_fast_read

// ------------------------------------------------------------------------------------------------------------
task flash_erase;
  input   [31:0]              addr;     // flash address
  input                       pkt_fmt;  // 0 - generic, 1 - supported flash command
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input                       io_rate;  // 0 - STR, 1 - DTR
  input   [1:0]               fer_typ;  // flash erase type:
                                        // 0 - 4KB subsector erase, 1 - 32KB subsector erase,
                                        // 2 - sector erase (128KB), 3 - bulk/chip erase
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes

  input                       chk_ip_status;   // wait for the command to finish
  input                       chk_flash_status;  // read the flash status register

  reg     [31:0]              wdat;
  reg     [31:0]              addr_w;
  reg     [31:0]              adr_byte_swap;
  reg                         cmd_done;
  reg     [31:0]              rdat;
  reg     [7:0]               cmd_code;
  integer                     idx;
  begin
    wdat                      = 32'd0;
    rdat                      = 32'd0;

    addr_w                    = addr;
    adr_byte_swap             = (adr_mode | io_rate)? {addr_w[7:0],addr_w[15:8],addr_w[23:16],addr_w[31:24]} :
                                                      {8'd0,       addr_w[7: 0],addr_w[15: 8],addr_w[23:16]};

    cmd_code                  = (fer_typ == 2'd0)? ((adr_mode)? `CMD_SSE4BYTE     : `CMD_SSE    ) :
                                (fer_typ == 2'd1)? ((adr_mode)? `CMD_SSE32K4BYTE  : `CMD_SSE32K ) :
                                (fer_typ == 2'd2)? ((adr_mode)? `CMD_SE4BYTE      : `CMD_SE     ) :
                                                   ((adr_mode)? `CMD_BE2          : `CMD_BE     ) ;


    $display("\n\n");
    `N_MSG(("Flash Erase Command Started..."))
    `N_MSG(("\t---- Flash Erase Type: %0s ",str_decode_erase_type(fer_typ)))
    `N_MSG(("\t---- Starting Address: 32'h%4h_%4h ",addr[31:16],addr[15:0]))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- IO Rate         : %0s ",str_decode_io_rate(io_rate)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))
    `N_MSG(("\t---- Packet Format   : %0s ",str_decode_pkt_format(pkt_fmt)))

    if(pkt_fmt == GEN_SPI_CMD) begin
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Write Enable
      `OSPI_TXFIFO_WR32({4{`CMD_WREN}});

      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = (fer_typ == 2'd3)? 1'b1 : 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = (io_rate)? 16'd2 : 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Erase
      `OSPI_TXFIFO_WR32({4{cmd_code}});

      if(fer_typ != 2'd3) begin // not bulk erase
        wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
        wdat[PKTDEC_FRM_SOP]      = 1'b0;
        wdat[PKTDEC_FRM_EOP]      = 1'b1;
        wdat[PKTDEC_XFERLEN+:16]  = (adr_mode | io_rate)? 16'd4 : 16'd3;
        `OSPI_TXFIFO_WR32(wdat);
        // Address
        `OSPI_TXFIFO_WR32(adr_byte_swap);
      end

    end // generic command
    else begin // supported flash command
      wdat[PKTDEC_SUP_FCC]      = 1'b1;
      wdat[PKTDEC_WITHDAT]      = 1'b0;
      wdat[PKTDEC_USR_CMD+:5]   = {1'b1,2'd0,CMDPATTERN_3};
      wdat[PKTDEC_EN2BFCC]      = io_rate;    // 2byte cmd if DTR
      wdat[PKTDEC_NUM8SCK+:8]   = 8'd0;
      wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
      `OSPI_TXFIFO_WR32(wdat);

      wdat[PKTDEC_CAD_WID+:4]   = encode_spi_io_width(io_width);
      wdat[PKTDEC_XFRRATE+:3]   = {3{io_rate}};
      wdat[PKTDEC_WAIT_DS]      = io_rate;
      wdat[PKTDEC_S_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_FADRWID+:3]   = (fer_typ == 2'd3   )? 3'd0 :
                                  (adr_mode | io_rate)? 3'd3 : 3'd2;  // 32b if octal
      wdat[PKTDEC_CMDCODE+:16]  = {4{cmd_code}};
      `OSPI_TXFIFO_WR32(wdat);

      if(fer_typ != 2'd3) begin // not bulk erase
        // Address
        wdat[PKTDEC_FADDR_0+:32]  = adr_byte_swap;
        `OSPI_TXFIFO_WR32(wdat);
      end

    end // supported flash command

    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("Flash Erase Command Sent."))

    if(chk_ip_status | chk_flash_status) begin
      wait_ip_busy_status(1'b0);
    end

    if(chk_flash_status) begin
      // Check Status of flash command
      cmd_done = 1'b0;
      while(!cmd_done) begin
        // Read Status Register
        gencmd_flash_rdsr({3{io_width[5:4]}},io_rate);
        `OSPI_RXFIFO_RD32(rdat);
        cmd_done = ~rdat[0];
      end
    end

    `N_MSG(("Flash Erase Command Done."))
  end
endtask // flash_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_octspi_4kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X8,SPI_X8,SPI_X8};
    io_rate   = 1'b1;
    adr_mode  = 1'b1;
    fer_typ   = 2'd0; // 4KB subsector erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_OCTSPI) begin
      // currently not enabled for Octal SPI
      gencmd_wr_vcr_set_octal_mode(1);
    end

    // No need to configure in octal - address supported in octal is 4bytes
    //if(__X8FLASH_CFG_ADR_MODE != 8'hFE) begin
    //  // currently not in 4byte address mode
    //  gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    //end

    flash_erase(addr,GEN_SPI_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_octspi_4kb_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_extspi_4kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24];
    fer_typ   = 2'd0; // 4KB subsector erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_erase(addr,GEN_SPI_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_extspi_4kb_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_octspi_32kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X8,SPI_X8,SPI_X8};
    io_rate   = 1'b1;
    adr_mode  = 1'b1;
    fer_typ   = 2'd1; // 32KB subsector erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_OCTSPI) begin
      // currently not enabled for Octal SPI
      gencmd_wr_vcr_set_octal_mode(1);
    end

    // No need to configure in octal - address supported in octal is 4bytes
    //if(__X8FLASH_CFG_ADR_MODE != 8'hFE) begin
    //  // currently not in 4byte address mode
    //  gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    //end

    flash_erase(addr,GEN_SPI_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_octspi_32kb_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_extspi_32kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24];
    fer_typ   = 2'd1; // 32KB subsector erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_erase(addr,GEN_SPI_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_extspi_32kb_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_octspi_sector_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X8,SPI_X8,SPI_X8};
    io_rate   = 1'b1;
    adr_mode  = 1'b1;
    fer_typ   = 2'd2; // sector erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_OCTSPI) begin
      // currently not enabled for Octal SPI
      gencmd_wr_vcr_set_octal_mode(1);
    end

    // No need to configure in octal - address supported in octal is 4bytes
    //if(__X8FLASH_CFG_ADR_MODE != 8'hFE) begin
    //  // currently not in 4byte address mode
    //  gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    //end

    flash_erase(addr,GEN_SPI_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_octspi_sector_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_extspi_sector_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24];
    fer_typ   = 2'd2; // sector erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_erase(addr,GEN_SPI_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_extspi_sector_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_octspi_bulk_erase;
  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X8,SPI_X8,SPI_X8};
    io_rate   = 1'b1;
    adr_mode  = 1'b1;
    fer_typ   = 2'd3; // bulk erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_OCTSPI) begin
      // currently not enabled for Octal SPI
      gencmd_wr_vcr_set_octal_mode(1);
    end

    flash_erase(32'd0,GEN_SPI_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_octspi_bulk_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_extspi_bulk_erase;
  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = 1'b0;
    fer_typ   = 2'd3; // bulk erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    flash_erase(32'd0,GEN_SPI_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_extspi_bulk_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_octspi_4kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X8,SPI_X8,SPI_X8};
    io_rate   = 1'b1;
    adr_mode  = 1'b1;
    fer_typ   = 2'd0; // 4KB subsector erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_OCTSPI) begin
      // currently not enabled for Octal SPI
      gencmd_wr_vcr_set_octal_mode(1);
    end

    // No need to configure in octal - address supported in octal is 4bytes
    //if(__X8FLASH_CFG_ADR_MODE != 8'hFE) begin
    //  // currently not in 4byte address mode
    //  gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    //end

    flash_erase(addr,SUP_FLASH_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_octspi_4kb_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_extspi_4kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24];
    fer_typ   = 2'd0; // 4KB subsector erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_erase(addr,SUP_FLASH_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_extspi_4kb_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_octspi_32kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X8,SPI_X8,SPI_X8};
    io_rate   = 1'b1;
    adr_mode  = 1'b1;
    fer_typ   = 2'd1; // 32KB subsector erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_OCTSPI) begin
      // currently not enabled for Octal SPI
      gencmd_wr_vcr_set_octal_mode(1);
    end

    // No need to configure in octal - address supported in octal is 4bytes
    //if(__X8FLASH_CFG_ADR_MODE != 8'hFE) begin
    //  // currently not in 4byte address mode
    //  gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    //end

    flash_erase(addr,SUP_FLASH_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_octspi_32kb_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_extspi_32kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24];
    fer_typ   = 2'd1; // 32KB subsector erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_erase(addr,SUP_FLASH_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_extspi_32kb_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_octspi_sector_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X8,SPI_X8,SPI_X8};
    io_rate   = 1'b1;
    adr_mode  = 1'b1;
    fer_typ   = 2'd2; // sector erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_OCTSPI) begin
      // currently not enabled for Octal SPI
      gencmd_wr_vcr_set_octal_mode(1);
    end

    // No need to configure in octal - address supported in octal is 4bytes
    //if(__X8FLASH_CFG_ADR_MODE != 8'hFE) begin
    //  // currently not in 4byte address mode
    //  gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    //end

    flash_erase(addr,SUP_FLASH_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_octspi_sector_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_extspi_sector_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24];
    fer_typ   = 2'd2; // sector erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    if(adr_mode ^ (__X8FLASH_CFG_ADR_MODE == 8'hFE)) begin
      // currently not in proper address mode
      gencmd_flash_set_adrmode(adr_mode,io_width,io_rate);
    end

    flash_erase(addr,SUP_FLASH_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_extspi_sector_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_octspi_bulk_erase;
  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X8,SPI_X8,SPI_X8};
    io_rate   = 1'b1;
    adr_mode  = 1'b1;
    fer_typ   = 2'd3; // bulk erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_OCTSPI) begin
      // currently not enabled for Octal SPI
      gencmd_wr_vcr_set_octal_mode(1);
    end

    flash_erase(32'd0,SUP_FLASH_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_octspi_bulk_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_extspi_bulk_erase;
  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = 1'b0;
    fer_typ   = 2'd3; // bulk erase

    if(__X8FLASH_CFG_IO_MODE != FLASH_IO_MODE_EXTSPI) begin
      // currently not enabled for Extended SPI
      gencmd_wr_vcr_set_octal_mode(0);
    end

    flash_erase(32'd0,SUP_FLASH_CMD,io_width,io_rate,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_extspi_bulk_erase




// ------------------------------------------------------------------------------------------------------------
// ------------------------------------------------------------------------------------------------------------




// ------------------------------------------------------------------------------------------------------------
task gencmd_qsf_soft_reset;
  input   [5:4]               io_width; // 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;  // 0 - STR, 1 - DTR
  reg     [31:0]              wdat;
  reg     [31:0]              rdat;
  begin
    wdat                      = 32'd0;
    rdat                      = 32'd0;
    io_rate                   = DTRATE_STR;

    $display("\n\n");
    `N_MSG(("QSFlash Software Reset Started..."))

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    // Command Code - Reset Enable
    `OSPI_TXFIFO_WR32({4{`QSF_RSTEN}});

    // Start transfer
    `OSPI_START_XFER;

    wait_ip_busy_status(1'b0);

    `OSPI_TXFIFO_WR32(wdat); // same header
    // Command Code - Reset Memory
    `OSPI_TXFIFO_WR32({4{`QSF_RST}});

    // Start transfer
    `OSPI_START_XFER;

    wait_ip_busy_status(1'b0);

    `TIME_DELAY(10,clk_i)
    `N_MSG(("QSFlash Software Reset Done."))
  end
endtask // gencmd_qsf_soft_reset

// ------------------------------------------------------------------------------------------------------------
task gencmd_set_qpi_mode;
  input                       en_qpi; // 0 - SPI mode, 1 - QPI mode
  reg     [7:0]               code_io_mode;
  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg     [6*8:1]             str_cmd;
  reg     [31:0]              wdat;
  begin

    str_cmd                   = (en_qpi)? "Enable" : "Reset";
    $display("\n\n");
    `N_MSG(("QSFlash %0s QPI Command Started...",str_cmd))

    code_io_mode              = (en_qpi)? `QSF_EQIO : `QSF_RSTQIO;
    io_rate                   = DTRATE_STR;
    io_width                  = (__X4FLASH_CFG_QUAD_EN)? {SPI_X4,SPI_X4,SPI_X4} :
                                                         {SPI_X1,SPI_X1,SPI_X1};

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    `OSPI_TXFIFO_WR32({4{code_io_mode}}); // Enable/Reset QPI command code

    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("QSFlash %0s QPI Command Sent.",str_cmd))

    wait_ip_busy_status(1'b0);

    `N_MSG(("QSFlash %0s QPI Command Done.",str_cmd))

  end
endtask // gencmd_set_qpi_mode

task gencmd_qsf_set_adrmode;
  input                       adr_mode; // 0 - 24b (3byte), 1 - 32b (4byte)
  input   [5:0]               io_width; // 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;  // 0 - STR, 1 - DTR
  reg     [7:0]               cmd_code;
  reg     [31:0]              wdat;
  begin

    io_rate                   = DTRATE_STR;
    cmd_code                  = (adr_mode)? `QSF_EN4B : `QSF_EX4B;

    if(adr_mode) begin
      $display("\n\n");
      `N_MSG(("Change QSFlash Address Mode (4byte) Started..."))
    end
    else begin
      $display("\n\n");
      `N_MSG(("Change QSFlash Address Mode (3byte) Started..."))
    end

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    // Command Code
    `OSPI_TXFIFO_WR32({4{cmd_code}});

    // Start transfer
    `OSPI_START_XFER;

    wait_ip_busy_status(1'b0);

    if(adr_mode)
      `N_MSG(("Change QSFlash Address Mode (4byte) Done."))
    else
      `N_MSG(("Change QSFlash Address Mode (3byte) Done."))
  end
endtask // gencmd_qsf_set_adrmode

// ------------------------------------------------------------------------------------------------------------
task qsf_read_id;
  input   [1:0]               id_type;  // 0 - RDID (SPI), 1 - REMS ID (SPI), 2 - RDID (QPI)

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;  // 0 - STR, 1 - DTR
  reg     [31:0]              wdat;
  reg     [31:0]              rdat;
  reg     [31:0]              exp_id;
  reg     [31:0]              obs_id;
  reg     [31:0]              cmd_code;
  reg     [31:0]              cmpr_mask;
  reg     [7*8:1]             str_cmd;
  begin
    io_width                  = (id_type == 2)? {SPI_X4,SPI_X4,SPI_X4} : {SPI_X1,SPI_X1,SPI_X1};
    io_rate                   = DTRATE_STR;

    str_cmd                   = (id_type == 1)? "EMS ID" :
                                (id_type == 2)? "QPI ID" :
                                                "ID" ;

    cmd_code                  = (id_type == 1)? {24'd0 ,`QSF_REMS} :
                                (id_type == 2)? {4{`QSF_QPIID}} :
                                                {4{`QSF_RDID }} ;

    $display("\n\n");
    `N_MSG(("QSFlash Read %0s Command Started...",str_cmd))

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b0;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = (id_type == 1)? 16'd4 : 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    `OSPI_TXFIFO_WR32(cmd_code); // Read ID command code

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = READ_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b0;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = (id_type == 1)? 16'd2 : 16'd3;
    `OSPI_TXFIFO_WR32(wdat);
    // Start transfer
    `OSPI_START_XFER;

    wait_ip_busy_status(1'b0);

    // Verify Flash ID
    exp_id    = (id_type == 1)? 32'hFFFF_19C2 : 32'hFF1A_20C2;
    rdat      = 32'd0;
    cmpr_mask = (id_type == 1)? 32'hFFFF_0000 : 32'hFF00_0000;
    `OSPI_RXFIFO_RD32(rdat);
    obs_id    = rdat | cmpr_mask; // compare valid bytes only
    if(obs_id !== exp_id) begin
      `E_MSG(("QSFlash Read %0s data mismatch! Exp = 32'h%4h_%4h, Obs = 32'h%4h_%4h",
              str_cmd, exp_id[31:16], exp_id[15:0], obs_id[31:16],obs_id[15:0]))
      `ENDSIM(20,clk_i)
    end
    else begin
      `N_MSG(("QSFlash Read %0s data received (good): 32'h%4h_%4h",str_cmd, obs_id[31:16],obs_id[15:0]))
    end

    `N_MSG(("QSFlash Read %0s Command Done.",str_cmd))
  end
endtask // qsf_read_id

// ------------------------------------------------------------------------------------------------------------
task gencmd_qsf_rdcr;
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg     [31:0]              wdat;
  begin
    wdat                      = 32'd0;

    $display("\n\n");
    `N_MSG(("QSFlash Read Configuration Register Command Started..."))

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = 1'b0;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b0;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    `OSPI_TXFIFO_WR32({4{`QSF_RDCR}}); // Read Configuration command code

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = READ_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
    wdat[PKTDEC_DATRATE]      = 1'b0;
    wdat[PKTDEC_FRM_SOP]      = 1'b0;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("QSFlash Read Configuration Register Command Sent."))

    wait_ip_busy_status(1'b0);

    `N_MSG(("QSFlash Read Configuration Register Command Done."))
  end
endtask // gencmd_qsf_rdcr

// ------------------------------------------------------------------------------------------------------------
task gencmd_qsf_rdid;
  reg     [1:0]               id_type;  // 0 - RDID (SPI), 1 - REMS ID (SPI), 2 - RDID (QPI)
  begin
    id_type = 2'd0;
    qsf_read_id(id_type);
  end
endtask // gencmd_qsf_rdid

// ------------------------------------------------------------------------------------------------------------
task gencmd_qsf_remsid;
  reg     [1:0]               id_type;  // 0 - RDID (SPI), 1 - REMS ID (SPI), 2 - RDID (QPI)
  begin
    id_type = 2'd1;
    qsf_read_id(id_type);
  end
endtask // gencmd_qsf_remsid

// ------------------------------------------------------------------------------------------------------------
task gencmd_qsf_qpiid;
  reg     [1:0]               id_type;  // 0 - RDID (SPI), 1 - REMS ID (SPI), 2 - RDID (QPI)
  begin
    id_type = 2'd2;
    // If id_type=2, check if QPI is enabled, if not then change to QPI first
    if(__X4FLASH_CFG_QUAD_EN !== 1) begin
      gencmd_set_qpi_mode(1);
    end

    qsf_read_id(id_type);
  end
endtask // gencmd_qsf_qpiid

// ------------------------------------------------------------------------------------------------------------
task gencmd_qsf_rdsr;
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;  // 0 - STR, 1 - DTR
  begin
    io_rate                   = DTRATE_STR;

    // octal and quad flash is using same command code
    gencmd_flash_rdsr(io_width,io_rate);
  end
endtask // gencmd_qsf_rdsr

// ------------------------------------------------------------------------------------------------------------
task gencmd_qsf_rdscur;
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;  // 0 - STR, 1 - DTR
  reg     [31:0]              wdat;
  begin
    wdat                      = 32'd0;
    io_rate                   = DTRATE_STR;

    $display("\n\n");
    `N_MSG(("QSFlash Read Security Register Command Started..."))

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b0;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    `OSPI_TXFIFO_WR32({4{`QSF_RDSCUR}}); // Read Security register command code

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = READ_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b0;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("QSFlash Read Security Register Command Sent."))

    wait_ip_busy_status(1'b0);

    `N_MSG(("QSFlash Read Security Register Command Done."))
  end
endtask // gencmd_qsf_rdscur

// ------------------------------------------------------------------------------------------------------------
task qsf_wr_reg;
  input   [15:0]              reg_val;  // register value to write
  input   [31:0]              addr;     // register address
  input                       pkt_fmt;  // 0 - generic, 1 - supported flash command
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input   [2:0]               reg_typ;  // 0 - status, 1 - configuration, 2 - extended address,
                                        // 3 - lock, 4 - DPB
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes

  reg                         io_rate;  // 0 - STR, 1 - DTR
  reg     [31:0]              wdat;
  reg     [31:0]              adr_byte_swap;
  reg                         cmd_done;
  reg     [31:0]              rdat;
  reg     [7:0]               cmd_code;
  reg     [1:0]               data_size;  // 1 or 2 bytes
  begin
    wdat                      = 32'd0;
    rdat                      = 32'd0;
    io_rate                   = DTRATE_STR;
    adr_byte_swap             = (adr_mode)? {addr[7:0],addr[15:8],addr[23:16],addr[31:24]} :
                                            {8'd0,     addr[7: 0],addr[15: 8],addr[23:16]};

    cmd_code                  = (reg_typ == 3'd1)? `QSF_WRSR  :
                                (reg_typ == 3'd2)? `QSF_WREAR :
                                (reg_typ == 3'd3)? `QSF_WRLR  :
                                (reg_typ == 3'd4)? `QSF_WRDPB :
                                                   `QSF_WRSR  ;

    data_size                 = (reg_typ == 3'd1)? 2'd2 :
                                (reg_typ == 3'd3)? 2'd2 :
                                                   2'd1 ;

    $display("\n\n");
    `N_MSG(("QSFlash Register Write Command Started..."))
    `N_MSG(("\t---- Register Address: 32'h%4h_%4h ",addr[31:16],addr[15:0]))
    `N_MSG(("\t---- Register Data   : 16'h%4h ",reg_val))
    `N_MSG(("\t---- Register Type   : %0s ",str_decode_qsf_reg(reg_typ)))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- IO Rate         : %0s ",str_decode_io_rate(io_rate)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))
    `N_MSG(("\t---- Packet Format   : %0s ",str_decode_pkt_format(pkt_fmt)))


    if(pkt_fmt == GEN_SPI_CMD) begin
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Write Enable
      `OSPI_TXFIFO_WR32({4{`QSF_WREN}});

      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code
      `OSPI_TXFIFO_WR32({4{cmd_code}});

      if(reg_typ == 3'd4) begin // address needed if WRDPB
        wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
        wdat[PKTDEC_FRM_SOP]      = 1'b0;
        wdat[PKTDEC_FRM_EOP]      = 1'b0;
        wdat[PKTDEC_XFERLEN+:16]  = 16'd4;
        `OSPI_TXFIFO_WR32(wdat);
        // Address
        `OSPI_TXFIFO_WR32(adr_byte_swap);
      end

      wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_XFERLEN+:16]  = data_size;
      `OSPI_TXFIFO_WR32(wdat);
      // Data
      `OSPI_TXFIFO_WR32({2{reg_val}});

    end // generic command
    else begin // supported flash command
      wdat[PKTDEC_SUP_FCC]     = 1'b1;
      wdat[PKTDEC_WITHDAT]     = 1'b1;
      wdat[PKTDEC_USR_CMD+:5]  = {1'b1,2'd0,CMDPATTERN_3};
      wdat[PKTDEC_EN2BFCC]     = 1'b0;
      wdat[PKTDEC_NUM8SCK+:8]  = 8'd0;
      wdat[PKTDEC_XFERLEN+:16] = data_size;
      `OSPI_TXFIFO_WR32(wdat);

      wdat[PKTDEC_CAD_WID+:4]  = encode_spi_io_width(io_width);
      wdat[PKTDEC_XFRRATE+:3]  = {3{io_rate}};
      wdat[PKTDEC_WAIT_DS]     = 1'b0;
      wdat[PKTDEC_S_TGTCS+:5]  = 5'd0;
      wdat[PKTDEC_FADRWID+:3]  = (reg_typ == 3'd4)? 3'd3 : 3'd0; // address needed if WRDPB
      wdat[PKTDEC_CMDCODE+:16] = {4{cmd_code}};
      `OSPI_TXFIFO_WR32(wdat);

      if(reg_typ == 3'd4) begin // address needed if WRDPB
        // Address
        wdat[PKTDEC_FADDR_0+:32] = adr_byte_swap;
        `OSPI_TXFIFO_WR32(wdat);
      end

      // Data
      wdat                     = {2{reg_val}};
      `OSPI_TXFIFO_WR32(wdat);
    end // supported flash command

    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("QSFlash Register Write Command Sent."))

    wait_ip_busy_status(1'b0);

    if(pkt_fmt == GEN_SPI_CMD) begin
      cmd_done = 1'b0;
      while(!cmd_done) begin
        // Read Status Register
        gencmd_qsf_rdsr({3{io_width[5:4]}});
        `OSPI_RXFIFO_RD32(rdat);
        cmd_done = ~rdat[0];
      end
    end

    `N_MSG(("QSFlash Register Write Command Done."))

  end
endtask // qsf_wr_reg

// ------------------------------------------------------------------------------------------------------------
task gencmd_set_qe_bit;
  input                       qe_bit; // 0 - disable quad mode, 1 - enable quad mode
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8

  reg     [7:0]               rdat;
  reg                         adr_mode;
  reg     [2:0]               reg_typ;  // 0 - status, 1 - configuration, 2 - extended address,
                                        // 3 - lock, 4 - DPB
  begin
    gencmd_qsf_rdsr(io_width);
    `OSPI_RXFIFO_RD32(rdat);

    rdat[6]   = qe_bit;
    reg_typ   = 3'd0;
    adr_mode  = 1'b0;

    qsf_wr_reg(rdat,32'd0,GEN_SPI_CMD,io_width,reg_typ,adr_mode);
  end
endtask // gencmd_set_qe_bit

// ------------------------------------------------------------------------------------------------------------
task gencmd_set_dummy_cfg;
  input   [1:0]               dc_cfg;
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8

  reg     [7:0]               stat_reg;
  reg     [7:0]               cfg_reg;
  reg                         adr_mode;
  reg     [2:0]               reg_typ;  // 0 - status, 1 - configuration, 2 - extended address,
                                        // 3 - lock, 4 - DPB
  begin
    gencmd_qsf_rdsr(io_width);
    gencmd_qsf_rdcr(io_width);
    `OSPI_RXFIFO_RD32(stat_reg);
    `OSPI_RXFIFO_RD32(cfg_reg);

    cfg_reg[7:6]  = dc_cfg;
    reg_typ       = 3'd1; // configuration
    adr_mode      = 1'b0;
    qsf_wr_reg({cfg_reg,stat_reg},32'd0,GEN_SPI_CMD,io_width,reg_typ,adr_mode);
  end
endtask // gencmd_set_dummy_cfg

// ------------------------------------------------------------------------------------------------------------
task qsf_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address
  input                       pkt_fmt;  // 0 - generic, 1 - supported flash command
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input   [1:0]               fpp_typ;  // flash program type:
                                        // 0 - Page Program, 1 - 4xIO Program  (SPI mode only),
                                        // 2 - 32b Addr Page Program, 3 - 32b Addr 4xIO Program (SPI mode only)
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes

  input                       early_start;  // start the transaction immediately, otherwise start only after writing all payload
  input                       chk_ip_status;   // wait for the command to finish
  input                       chk_flash_status;  // read the flash status register

  reg                         io_rate;  // 0 - STR, 1 - DTR
  reg     [31:0]              wdat;
  reg     [31:0]              adr_byte_swap;
  reg                         cmd_done;
  reg     [31:0]              rdat;
  reg     [7:0]               cmd_code;
  reg     [8:0]               num_bytes;
  reg     [7:0]               num_dwords;
  integer                     idx;
  begin
    wdat                      = 32'd0;
    rdat                      = 32'd0;
    io_rate                   = DTRATE_STR;
    num_bytes                 = nbyt;
    num_dwords                = (num_bytes[8:2] + {8'd0,|num_bytes[1:0]}) & 8'hFF;

    adr_byte_swap             = (adr_mode)? {addr[7:0],addr[15:8],addr[23:16],addr[31:24]} :
                                            {8'd0,     addr[7: 0],addr[15: 8],addr[23:16]};
// PP, 4PP, PP4B, 4PP4B
    cmd_code                  = (fpp_typ == 2'd0)? ((adr_mode)? `QSF_PP        : `QSF_PP        ) :
                                (fpp_typ == 2'd1)? ((adr_mode)? `QSF_FIOPGM0   : `QSF_FIOPGM0   ) :
                                (fpp_typ == 2'd2)? ((adr_mode)? `QSF_PP4B      : `QSF_PP4B      ) :
                                                   ((adr_mode)? `QSF_FIOPGM04B : `QSF_FIOPGM04B ) ;


    $display("\n\n");
    `N_MSG(("QSFlash Program Command Started..."))
    `N_MSG(("\t---- Program Type    : %0s ",str_decode_qsf_prog(fpp_typ)))
    `N_MSG(("\t---- Number of Bytes : %0d ",nbyt))
    `N_MSG(("\t---- Starting Address: 32'h%4h_%4h ",addr[31:16],addr[15:0]))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- IO Rate         : %0s ",str_decode_io_rate(io_rate)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))
    `N_MSG(("\t---- Packet Format   : %0s ",str_decode_pkt_format(pkt_fmt)))

    if(pkt_fmt == GEN_SPI_CMD) begin
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Write Enable
      `OSPI_TXFIFO_WR32({4{`QSF_WREN}});

      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Page Program
      `OSPI_TXFIFO_WR32({4{cmd_code}});

      wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_XFERLEN+:16]  = (adr_mode)? 16'd4 : 16'd3;
      `OSPI_TXFIFO_WR32(wdat);
      // Address
      `OSPI_TXFIFO_WR32(adr_byte_swap);

      wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

    end // generic command
    else begin // supported flash command
      wdat[PKTDEC_SUP_FCC]      = 1'b1;
      wdat[PKTDEC_WITHDAT]      = 1'b1;
      wdat[PKTDEC_USR_CMD+:5]   = {1'b1,2'd0,CMDPATTERN_3};
      wdat[PKTDEC_EN2BFCC]      = 1'b0;
      wdat[PKTDEC_NUM8SCK+:8]   = 8'd0;
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

      wdat[PKTDEC_CAD_WID+:4]   = encode_spi_io_width(io_width);
      wdat[PKTDEC_XFRRATE+:3]   = {3{io_rate}};
      wdat[PKTDEC_WAIT_DS]      = 1'b0;
      wdat[PKTDEC_S_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_FADRWID+:3]   = (adr_mode)? 3'd3 : 3'd2;
      wdat[PKTDEC_CMDCODE+:16]  = {4{cmd_code}};
      `OSPI_TXFIFO_WR32(wdat);

      // Address
      wdat[PKTDEC_FADDR_0+:32]  = adr_byte_swap;
      `OSPI_TXFIFO_WR32(wdat);

    end // supported flash command

    if(early_start) begin
      // Start transfer
      `OSPI_START_XFER;
    end

    // Data : iterate on payload
    for(idx=0; idx<num_dwords; idx=idx+1) begin
      wdat                      = data[idx*32+:32];
      `N_MSG(("\t---- QSFlash Program Data: [DWORD %0d] 32'h%4h_%4h",idx,wdat[31:16],wdat[15:0]))
      `OSPI_TXFIFO_WR32(wdat);
    end

    if(~early_start) begin
      // Start transfer
      `OSPI_START_XFER;
    end

    `N_MSG(("QSFlash Program Command Sent."))

    if(chk_ip_status | chk_flash_status) begin
      wait_ip_busy_status(1'b0);
    end

    if(chk_flash_status) begin
      // Check Status of flash command
      cmd_done = 1'b0;
      while(!cmd_done) begin
        // Read Status Register
        gencmd_qsf_rdsr({3{io_width[5:4]}});
        `OSPI_RXFIFO_RD32(rdat);
        cmd_done = ~rdat[0];
      end
    end

    `N_MSG(("QSFlash Program Command Done."))
  end
endtask // qsf_program

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_page_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X4,SPI_X4,SPI_X4};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fpp_typ   = (adr_mode)? 2'd2 : 2'd0; // page program

    if(__X4FLASH_CFG_QUAD_EN == 0) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(1);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_program(nbyt,data,addr,GEN_SPI_CMD,io_width,fpp_typ,adr_mode,1'b1,1'b1,1'b1);
  end
endtask // gencmd_qspi_page_program

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_page_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X4,SPI_X4,SPI_X4};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fpp_typ   = (adr_mode)? 2'd2 : 2'd0; // page program

    if(__X4FLASH_CFG_QUAD_EN == 0) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(1);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_program(nbyt,data,addr,SUP_FLASH_CMD,io_width,fpp_typ,adr_mode,1'b1,1'b1,1'b0);
  end
endtask // supcmd_qspi_page_program

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_ext_x4io_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X1,SPI_X4,SPI_X4};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fpp_typ   = (adr_mode)? 2'd3 : 2'd1; // quad IO program

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_program(nbyt,data,addr,GEN_SPI_CMD,io_width,fpp_typ,adr_mode,1'b1,1'b1,1'b1);
  end
endtask // gencmd_qspi_ext_x4io_program

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_ext_x4io_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X1,SPI_X4,SPI_X4};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fpp_typ   = (adr_mode)? 2'd3 : 2'd1; // quad IO program

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_program(nbyt,data,addr,SUP_FLASH_CMD,io_width,fpp_typ,adr_mode,1'b1,1'b1,1'b0);
  end
endtask // supcmd_qspi_ext_x4io_program

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_ext_x1io_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fpp_typ   = (adr_mode)? 2'd2 : 2'd0; // page program

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_program(nbyt,data,addr,GEN_SPI_CMD,io_width,fpp_typ,adr_mode,1'b1,1'b1,1'b1);
  end
endtask // gencmd_qspi_ext_x1io_program

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_ext_x1io_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fpp_typ   = (adr_mode)? 2'd2 : 2'd0; // page program

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_program(nbyt,data,addr,SUP_FLASH_CMD,io_width,fpp_typ,adr_mode,1'b1,1'b1,1'b0);
  end
endtask // supcmd_qspi_ext_x1io_program

// ------------------------------------------------------------------------------------------------------------
task qsf_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  input                       pkt_fmt;  // 0 - generic, 1 - supported flash command
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input   [3:0]               frd_typ;  // flash read type:
                                        // 0 - Read, 1 - Fast Read, 2 - 2READ, 3 - DREAD, 4 - QREAD
                                        // 5 - FASTDTRD, 6 - 2DTRD, 7 - 4READ, 8 - 4DTRD
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes
  input   [1:0]               dc_cfg;   // dummy cycle config

  input                       chk_ip_status;   // wait for the command to finish

  reg                         io_rate;  // 0 - STR, 1 - DTR
  reg     [31:0]              wdat;
  reg     [31:0]              adr_byte_swap;
  reg     [7:0]               cmd_code;
  reg     [15:0]              num_bytes;
  reg                         io_rate_addr;
  reg                         io_rate_data;
  reg     [7:0]               dummy_cycle;
  begin
    wdat                      = 32'd0;
    io_rate                   = DTRATE_STR;
    io_rate_addr              = (io_rate)? 1'b1 : (frd_typ == 4'd5) | (frd_typ == 4'd6) | (frd_typ == 4'd8);
    io_rate_data              = (io_rate)? 1'b1 : (frd_typ == 4'd5) | (frd_typ == 4'd6) | (frd_typ == 4'd8);
    num_bytes                 = nbyt;
    adr_byte_swap             = (adr_mode)? {addr[7:0],addr[15:8],addr[23:16],addr[31:24]} :
                                            {8'd0,     addr[7: 0],addr[15: 8],addr[23:16]};

    // READ, FASTREAD, 2READ, DREAD, QREAD, FASTDTRD, 2DTRD, 4READ, 4DTRD
    cmd_code                  = (frd_typ == 4'd0)? ((adr_mode)? `QSF_READ4B         : `QSF_READ1X     ) :
                                (frd_typ == 4'd1)? ((adr_mode)? `QSF_FASTREAD4B     : `QSF_FASTREAD1X ) :
                                (frd_typ == 4'd2)? ((adr_mode)? `QSF_READ2X4B       : `QSF_READ2X     ) :
                                (frd_typ == 4'd3)? ((adr_mode)? `QSF_DREAD4B        : `QSF_DREAD      ) :
                                (frd_typ == 4'd4)? ((adr_mode)? `QSF_QREAD4B        : `QSF_QREAD      ) :
                                (frd_typ == 4'd5)? ((adr_mode)? `QSF_DDRREAD1X4B    : `QSF_DDRREAD1X  ) :
                                (frd_typ == 4'd6)? ((adr_mode)? `QSF_DDRREAD2X4B    : `QSF_DDRREAD2X  ) :
                                (frd_typ == 4'd7)? ((adr_mode)? `QSF_READ4X4B       : `QSF_READ4X     ) :
                                (frd_typ == 4'd8)? ((adr_mode)? `QSF_DDRREAD4X4B    : `QSF_DDRREAD4X  ) :
                                                   ((adr_mode)? `QSF_READ4B         : `QSF_READ1X     ) ;

    case(dc_cfg)
      2'd1    : begin
        dummy_cycle           = (frd_typ == 4'd8)? 8'd4  : // 4DTRD
                                (frd_typ == 4'd7)? 8'd4  : // 4READ
                                (frd_typ == 4'd6)? 8'd6  : // 2DTRD
                                (frd_typ == 4'd5)? 8'd6  : // FASTDTRD
                                (frd_typ == 4'd4)? 8'd6  : // QREAD
                                (frd_typ == 4'd3)? 8'd6  : // DREAD
                                (frd_typ == 4'd2)? 8'd6  : // 2READ
                                (frd_typ == 4'd1)? 8'd6  : // FASTREAD
                                                   8'd0  ; // READ
      end
      2'd2    : begin
        dummy_cycle           = (frd_typ == 4'd8)? 8'd8  : // 4DTRD
                                (frd_typ == 4'd7)? 8'd8  : // 4READ
                                (frd_typ == 4'd6)? 8'd8  : // 2DTRD
                                (frd_typ == 4'd5)? 8'd8  : // FASTDTRD
                                (frd_typ == 4'd4)? 8'd8  : // QREAD
                                (frd_typ == 4'd3)? 8'd8  : // DREAD
                                (frd_typ == 4'd2)? 8'd8  : // 2READ
                                (frd_typ == 4'd1)? 8'd8  : // FASTREAD
                                                   8'd0  ; // READ
      end
      2'd3    : begin
        dummy_cycle           = (frd_typ == 4'd8)? 8'd10 : // 4DTRD
                                (frd_typ == 4'd7)? 8'd10 : // 4READ
                                (frd_typ == 4'd6)? 8'd10 : // 2DTRD
                                (frd_typ == 4'd5)? 8'd10 : // FASTDTRD
                                (frd_typ == 4'd4)? 8'd10 : // QREAD
                                (frd_typ == 4'd3)? 8'd10 : // DREAD
                                (frd_typ == 4'd2)? 8'd10 : // 2READ
                                (frd_typ == 4'd1)? 8'd10 : // FASTREAD
                                                   8'd0  ; // READ
      end
      default : begin
        dummy_cycle           = (frd_typ == 4'd8)? 8'd6  : // 4DTRD
                                (frd_typ == 4'd7)? 8'd6  : // 4READ
                                (frd_typ == 4'd6)? 8'd6  : // 2DTRD
                                (frd_typ == 4'd5)? 8'd6  : // FASTDTRD
                                (frd_typ == 4'd4)? 8'd8  : // QREAD
                                (frd_typ == 4'd3)? 8'd8  : // DREAD
                                (frd_typ == 4'd2)? 8'd4  : // 2READ
                                (frd_typ == 4'd1)? 8'd8  : // FASTREAD
                                                   8'd0  ; // READ
      end
    endcase

    $display("\n\n");
    `N_MSG(("QSFlash Read Command Started..."))
    `N_MSG(("\t---- Flash Read Type : %0s ",str_decode_qsf_read(frd_typ)))
    `N_MSG(("\t---- Number of Bytes : %0d ",nbyt))
    `N_MSG(("\t---- Starting Address: 32'h%4h_%4h ",addr[31:16],addr[15:0]))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- IO Rate         : %0s ",str_decode_io_rate(io_rate)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))
    `N_MSG(("\t---- Dummy Cycle     : %0d ",dummy_cycle))
    `N_MSG(("\t---- Packet Format   : %0s ",str_decode_pkt_format(pkt_fmt)))

    if(pkt_fmt == GEN_SPI_CMD) begin
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Flash Read
      `OSPI_TXFIFO_WR32({4{cmd_code}});

      wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
      wdat[PKTDEC_DATRATE]      = io_rate_addr;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_XFERLEN+:16]  = (adr_mode)? 16'd4 : 16'd3;
      `OSPI_TXFIFO_WR32(wdat);
      // Address
      `OSPI_TXFIFO_WR32(adr_byte_swap);

      if(dummy_cycle >= 8'd8) begin
        // need to provide the required dummy cycle
        wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
        wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
        wdat[PKTDEC_LANEWID+:2]   = 2'd0;
        wdat[PKTDEC_DATRATE]      = 1'b0;
        wdat[PKTDEC_FRM_SOP]      = 1'b0;
        wdat[PKTDEC_FRM_EOP]      = 1'b0;
        wdat[PKTDEC_DUMMYDT]      = 1'b1;
        wdat[PKTDEC_XFERLEN+:16]  = dummy_cycle[7:3]; // multiple of 8
        `OSPI_TXFIFO_WR32(wdat);
      end

      // Data
      wdat[PKTDEC_CMDTYPE]      = READ_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
      wdat[PKTDEC_DATRATE]      = io_rate_data;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_NUM1SCK+:3]   = dummy_cycle[2:0];
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

    end // generic command
    else begin // supported flash command
      wdat[PKTDEC_SUP_FCC]      = 1'b1;
      wdat[PKTDEC_WITHDAT]      = 1'b0;
      wdat[PKTDEC_USR_CMD+:5]   = {1'b0,2'd0,CMDPATTERN_0};
      wdat[PKTDEC_EN2BFCC]      = 1'b0;
      wdat[PKTDEC_NUM8SCK+:8]   = dummy_cycle;
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

      wdat[PKTDEC_CAD_WID+:4]   = encode_spi_io_width(io_width);
      wdat[PKTDEC_XFRRATE+:3]   = {io_rate,io_rate_addr,io_rate_data};
      wdat[PKTDEC_WAIT_DS]      = 1'b0;
      wdat[PKTDEC_S_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_FADRWID+:3]   = (adr_mode)? 3'd3 : 3'd2;
      wdat[PKTDEC_CMDCODE+:16]  = {4{cmd_code}};
      `OSPI_TXFIFO_WR32(wdat);

      // Address
      wdat[PKTDEC_FADDR_0+:32]  = adr_byte_swap;
      `OSPI_TXFIFO_WR32(wdat);

    end // supported flash command

    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("QSFlash Read Command Sent."))

    if(chk_ip_status) begin
      wait_ip_busy_status(1'b0);
    end

    `N_MSG(("QSFlash Read Command Done."))
  end
endtask // qsf_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_4xio_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X4,SPI_X4,SPI_X4};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd7; // 4READ
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN == 0) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(1);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_qspi_4xio_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_4xio_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X4,SPI_X4,SPI_X4};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd7; // 4READ
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN == 0) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(1);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,SUP_FLASH_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // supcmd_qspi_4xio_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_x1_4xio_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X4,SPI_X4};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd7; // 4READ
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_qspi_x1_4xio_fast_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_x1_4xio_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X4,SPI_X4};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd7; // 4READ
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,SUP_FLASH_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // supcmd_qspi_x1_4xio_fast_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_4xdtr_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X4,SPI_X4,SPI_X4};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd8; // 4DTRD
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN == 0) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(1);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_qspi_4xdtr_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_4xdtr_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X4,SPI_X4,SPI_X4};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd8; // 4DTRD
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN == 0) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(1);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,SUP_FLASH_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // supcmd_qspi_4xdtr_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_x1_4xdtr_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X4,SPI_X4};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd8; // 4DTRD
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_qspi_x1_4xdtr_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_x1_4xdtr_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X4,SPI_X4};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd8; // 4DTRD
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,SUP_FLASH_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // supcmd_qspi_x1_4xdtr_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_x1_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X1};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd0; // READ
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_qspi_x1_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_x1_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X1};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd0; // READ
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,SUP_FLASH_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // supcmd_qspi_x1_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_x1_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X1};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd1; // READ
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_qspi_x1_fast_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_x1_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X1};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd1; // READ
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,SUP_FLASH_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // supcmd_qspi_x1_fast_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_x1_2xio_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X2,SPI_X2};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd2; // 2READ
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_qspi_x1_2xio_fast_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_x1_2xio_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X2,SPI_X2};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd2; // 2READ
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,SUP_FLASH_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // supcmd_qspi_x1_2xio_fast_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_x1_2xio_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X2};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd3; // DREAD
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_qspi_x1_2xio_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_x1_2xio_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X2};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd3; // DREAD
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,SUP_FLASH_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // supcmd_qspi_x1_2xio_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_x1_4xio_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X4};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd4; // QREAD
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_qspi_x1_4xio_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_x1_4xio_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X4};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd4; // QREAD
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,SUP_FLASH_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // supcmd_qspi_x1_4xio_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_x1_1xdtr_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X1};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd5; // FASTDTRD
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_qspi_x1_1xdtr_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_x1_1xdtr_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X1};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd5; // FASTDTRD
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,SUP_FLASH_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // supcmd_qspi_x1_1xdtr_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_x1_2xdtr_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X2,SPI_X2};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd6; // 2DTRD
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_qspi_x1_2xdtr_read

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_x1_2xdtr_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X2,SPI_X2};
    io_rate       = 1'b0;
    adr_mode      = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    frd_typ       = 4'd6; // 2DTRD
    dc_cfg        = 2'd0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_read(nbyt,addr,SUP_FLASH_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // supcmd_qspi_x1_2xdtr_read

// ------------------------------------------------------------------------------------------------------------
task qsf_erase;
  input   [31:0]              addr;     // flash address
  input                       pkt_fmt;  // 0 - generic, 1 - supported flash command
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input   [1:0]               fer_typ;  // flash erase type:
                                        // 0 - 4KB sector erase, 1 - 32KB block erase,
                                        // 2 - 64KB block erase, 3 - chip erase
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes

  input                       chk_ip_status;   // wait for the command to finish
  input                       chk_flash_status;  // read the flash status register

  reg                         io_rate;  // 0 - STR, 1 - DTR
  reg     [31:0]              wdat;
  reg     [31:0]              adr_byte_swap;
  reg                         cmd_done;
  reg     [31:0]              rdat;
  reg     [7:0]               cmd_code;
  integer                     idx;
  begin
    wdat                      = 32'd0;
    rdat                      = 32'd0;
    io_rate                   = DTRATE_STR;

    adr_byte_swap             = (adr_mode)? {addr[7:0],addr[15:8],addr[23:16],addr[31:24]} :
                                            {8'd0,     addr[7: 0],addr[15: 8],addr[23:16]};

    cmd_code                  = (fer_typ == 2'd0)? ((adr_mode)? `QSF_SE4B    : `QSF_SE    ) :
                                (fer_typ == 2'd1)? ((adr_mode)? `QSF_BE32K4B : `QSF_BE32K ) :
                                (fer_typ == 2'd2)? ((adr_mode)? `QSF_BE4B    : `QSF_BE    ) :
                                                   ((adr_mode)? `QSF_CE2     : `QSF_CE1   ) ;


    $display("\n\n");
    `N_MSG(("QSFlash Erase Command Started..."))
    `N_MSG(("\t---- Flash Erase Type: %0s ",str_decode_qsf_erase(fer_typ)))
    `N_MSG(("\t---- Starting Address: 32'h%4h_%4h ",addr[31:16],addr[15:0]))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- IO Rate         : %0s ",str_decode_io_rate(io_rate)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))
    `N_MSG(("\t---- Packet Format   : %0s ",str_decode_pkt_format(pkt_fmt)))

    if(pkt_fmt == GEN_SPI_CMD) begin
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Write Enable
      `OSPI_TXFIFO_WR32({4{`QSF_WREN}});

      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = io_rate;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = (fer_typ == 2'd3)? 1'b1 : 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Erase
      `OSPI_TXFIFO_WR32({4{cmd_code}});

      if(fer_typ != 2'd3) begin // not chip erase
        wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
        wdat[PKTDEC_FRM_SOP]      = 1'b0;
        wdat[PKTDEC_FRM_EOP]      = 1'b1;
        wdat[PKTDEC_XFERLEN+:16]  = (adr_mode)? 16'd4 : 16'd3;
        `OSPI_TXFIFO_WR32(wdat);
        // Address
        `OSPI_TXFIFO_WR32(adr_byte_swap);
      end

    end // generic command
    else begin // supported flash command
      wdat[PKTDEC_SUP_FCC]      = 1'b1;
      wdat[PKTDEC_WITHDAT]      = 1'b0;
      wdat[PKTDEC_USR_CMD+:5]   = {1'b1,2'd0,CMDPATTERN_3};
      wdat[PKTDEC_EN2BFCC]      = 1'b0;
      wdat[PKTDEC_NUM8SCK+:8]   = 8'd0;
      wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
      `OSPI_TXFIFO_WR32(wdat);

      wdat[PKTDEC_CAD_WID+:4]   = encode_spi_io_width(io_width);
      wdat[PKTDEC_XFRRATE+:3]   = {3{io_rate}};
      wdat[PKTDEC_WAIT_DS]      = 1'b0;
      wdat[PKTDEC_S_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_FADRWID+:3]   = (fer_typ == 2'd3)? 3'd0 :
                                  (adr_mode       )? 3'd3 : 3'd2;
      wdat[PKTDEC_CMDCODE+:16]  = {4{cmd_code}};
      `OSPI_TXFIFO_WR32(wdat);

      if(fer_typ != 2'd3) begin // not chip erase
        // Address
        wdat[PKTDEC_FADDR_0+:32]  = adr_byte_swap;
        `OSPI_TXFIFO_WR32(wdat);
      end

    end // supported flash command

    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("QSFlash Erase Command Sent."))

    if(chk_ip_status | chk_flash_status) begin
      wait_ip_busy_status(1'b0);
    end

    if(chk_flash_status) begin
      // Check Status of flash command
      cmd_done = 1'b0;
      while(!cmd_done) begin
        // Read Status Register
        gencmd_qsf_rdsr({3{io_width[5:4]}});
        `OSPI_RXFIFO_RD32(rdat);
        cmd_done = ~rdat[0];
      end
    end

    `N_MSG(("QSFlash Erase Command Done."))
  end
endtask // qsf_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_4kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X4,SPI_X4,SPI_X4};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fer_typ   = 2'd0; // 4KB sector erase

    if(__X4FLASH_CFG_QUAD_EN == 0) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(1);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_erase(addr,GEN_SPI_CMD,io_width,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_qspi_4kb_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_4kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X4,SPI_X4,SPI_X4};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fer_typ   = 2'd0; // 4KB sector erase

    if(__X4FLASH_CFG_QUAD_EN == 0) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(1);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_erase(addr,SUP_FLASH_CMD,io_width,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_qspi_4kb_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_32kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X4,SPI_X4,SPI_X4};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fer_typ   = 2'd1; // 32KB block erase

    if(__X4FLASH_CFG_QUAD_EN == 0) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(1);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_erase(addr,GEN_SPI_CMD,io_width,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_qspi_32kb_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_32kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X4,SPI_X4,SPI_X4};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fer_typ   = 2'd1; // 32KB block erase

    if(__X4FLASH_CFG_QUAD_EN == 0) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(1);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_erase(addr,SUP_FLASH_CMD,io_width,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_qspi_32kb_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_64kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X4,SPI_X4,SPI_X4};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fer_typ   = 2'd2; // 64KB block erase

    if(__X4FLASH_CFG_QUAD_EN == 0) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(1);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_erase(addr,GEN_SPI_CMD,io_width,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_qspi_64kb_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_64kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X4,SPI_X4,SPI_X4};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fer_typ   = 2'd2; // 64KB block erase

    if(__X4FLASH_CFG_QUAD_EN == 0) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(1);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_erase(addr,SUP_FLASH_CMD,io_width,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_qspi_64kb_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_chip_erase;
  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X4,SPI_X4,SPI_X4};
    io_rate   = 1'b0;
    fer_typ   = 2'd3; // chip erase
    adr_mode  = 1'b0;

    if(__X4FLASH_CFG_QUAD_EN == 0) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(1);
    end

    qsf_erase(32'd0,GEN_SPI_CMD,io_width,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_qspi_chip_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_chip_erase;
  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X4,SPI_X4,SPI_X4};
    io_rate   = 1'b0;
    fer_typ   = 2'd3; // chip erase
    adr_mode  = 1'b0;

    if(__X4FLASH_CFG_QUAD_EN == 0) begin
      // currently not enabled for Quad SPI
      gencmd_set_qpi_mode(1);
    end

    qsf_erase(32'd0,SUP_FLASH_CMD,io_width,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_qspi_chip_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_x1_4kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fer_typ   = 2'd0; // 4KB sector erase

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_erase(addr,GEN_SPI_CMD,io_width,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_qspi_x1_4kb_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_x1_4kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fer_typ   = 2'd0; // 4KB sector erase

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_erase(addr,SUP_FLASH_CMD,io_width,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_qspi_x1_4kb_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_x1_32kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fer_typ   = 2'd1; // 32KB block erase

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_erase(addr,GEN_SPI_CMD,io_width,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_qspi_x1_32kb_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_x1_32kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fer_typ   = 2'd1; // 32KB block erase

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_erase(addr,SUP_FLASH_CMD,io_width,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_qspi_x1_32kb_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_x1_64kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fer_typ   = 2'd2; // 64KB block erase

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_erase(addr,GEN_SPI_CMD,io_width,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_qspi_x1_64kb_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_x1_64kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = |addr[31:24] | __X4FLASH_CFG_ADR_MODE;
    fer_typ   = 2'd2; // 64KB block erase

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    if(adr_mode && !__X4FLASH_CFG_ADR_MODE) begin
      // currently not in proper address mode
      gencmd_qsf_set_adrmode(adr_mode,io_width);
    end

    qsf_erase(addr,SUP_FLASH_CMD,io_width,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_qspi_x1_64kb_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_qspi_x1_chip_erase;
  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    fer_typ   = 2'd3; // chip erase
    adr_mode  = 1'b0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    qsf_erase(32'd0,GEN_SPI_CMD,io_width,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_qspi_x1_chip_erase

// ------------------------------------------------------------------------------------------------------------
task supcmd_qspi_x1_chip_erase;
  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    fer_typ   = 2'd3; // chip erase
    adr_mode  = 1'b0;

    if(__X4FLASH_CFG_QUAD_EN) begin
      // currently not in SPI mode
      gencmd_set_qpi_mode(0);
    end

    qsf_erase(32'd0,SUP_FLASH_CMD,io_width,fer_typ,adr_mode,1'b1,1'b0);
  end
endtask // supcmd_qspi_x1_chip_erase


// ------------------------------------------------------------------------------------------------------------
task gen_espi_packet;
  input   [272*8-1:0]         hdr_payload;    // header + data payload + CRC
  input   [8:0]               cmd_datbytes;   // total number of command data bytes
  input   [8:0]               rsp_datbytes;   // total number of response data bytes
  input   [1:0]               io_width;       // 0 - X1, 1 - X2, 2 - X4

  reg     [31:0]              wdat;
  reg     [8:0]               num_bytes;
  reg     [7:0]               num_dwords;
  integer                     idx;
  begin
    num_bytes   = cmd_datbytes;
    num_dwords  = (num_bytes[8:2] + {8'd0,|num_bytes[1:0]}) & 8'hFF;

    // Generate traffic
    // eSPI Command
    wdat                      = 32'd0;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = (io_width == 0)? SPI_X1 :
                                (io_width == 1)? SPI_X2 : SPI_X4;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd1;                   // means insert CRC at the end of packet
    wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
    `OSPI_TXFIFO_WR32(wdat);

    // Start transfer
    `OSPI_START_XFER;

    // Header + Payload
    for(idx=0; idx<num_dwords; idx=idx+1) begin
      wdat = hdr_payload[idx*32+:32];
      if(idx == (num_dwords-1)) begin
        // the last byte is allocated for CRC, the rest are don't care
        case(num_bytes[1:0])
          2'd1    : wdat[31: 0] = 32'hFFFF_FFFF ; // byte 0 is CRC
          2'd2    : wdat[31: 8] = 24'hFF_FFFF   ; // byte 1 is CRC
          2'd3    : wdat[31:16] = 16'hFFFF      ; // byte 2 is CRC
          default : wdat[31:24] = 8'hFF         ; // byte 3 is CRC
        endcase
      end
      `OSPI_TXFIFO_WR32(wdat);
    end

    // eSPI Response
    wdat                      = 32'd0;
    wdat[PKTDEC_CMDTYPE]      = READ_CMD;
    wdat[PKTDEC_LANEWID+:2]   = (io_width == 0)? SPI_X1 :
                                (io_width == 1)? SPI_X2 : SPI_X4;
    wdat[PKTDEC_FRM_SOP]      = 1'b0;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd2;             // 2 dummy cycle for TAR
    wdat[PKTDEC_XFERLEN+:16]  = rsp_datbytes;
    `OSPI_TXFIFO_WR32(wdat);

    wait_ip_busy_status(0);
  end
endtask // gen_espi_packet

// ------------------------------------------------------------------------------------------------------------
task get_espi_rsp;
  input   [8:0]               rsp_datbytes;   // total number of response data bytes
  output  [272*8-1:0]         espi_rsp_data;
  reg     [1:0]               rdrsp;
  reg     [7:0]               num_dwords;
  begin
    num_dwords  = (rsp_datbytes[8:2] + {8'd0,|rsp_datbytes[1:0]}) & 8'hFF;
    `AXI4_FIXED_RD32(`OSPI_RXFIFO_ADDR,num_dwords,espi_rsp_data,rdrsp);
  end
endtask // get_espi_rsp

// ------------------------------------------------------------------------------------------------------------



// ------------------------------------------------------------------------------------------------------------
// ------------------------------------------------------------------------------------------------------------




// ------------------------------------------------------------------------------------------------------------
task nofifo_wr_to_data_reg;
  input   [31:0]              data;

  reg     [31:0]              rdat;
  reg                         wdata_not_empty;
  begin
    wdata_not_empty = 1'b1;
    while(wdata_not_empty) begin
      `AXI4_REG_RD32(`OSPI_DEBUG_INFO0_ADDR,rdat);
      wdata_not_empty = rdat[2];
    end
    `AXI4_REG_WR32(`OSPI_PKTWDAT_ADDR,data,4'hF);
    `AXI4_REG_RD32(`OSPI_DEBUG_INFO0_ADDR,rdat);
  end
endtask // nofifo_wr_to_data_reg

// ------------------------------------------------------------------------------------------------------------
task nofifo_get_rdata_reg;
  output  [31:0]              rdat;

  reg     [31:0]              int_stat;
  reg                         rdat_avail;
  begin
    rdat_avail = 1'b0;
    int_stat   = 32'd0;
    while(!rdat_avail) begin
      `AXI4_REG_RD32(`OSPI_INT_STATUS_ADDR,int_stat);
      rdat_avail = int_stat[5];
    end
    `AXI4_REG_RD32(`OSPI_PKTRDAT_ADDR,rdat);
    // clear interrupt status
    int_stat    = 32'd0;
    int_stat[5] = 1'b1;
    `AXI4_REG_WR32(`OSPI_INT_STATUS_ADDR,int_stat,4'hF);
  end
endtask // nofifo_get_rdata_reg

// ------------------------------------------------------------------------------------------------------------
task spi_testmode_loopback_nofifo;
  input   [1:0]               io_width; // 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input                       io_rate;  // 0 - STR, 1 - DTR
  input   [8:0]               traffic_length; // number of DWORDs, 0 - max

  reg     [31:0]              rdat;
  reg     [31:0]              wdat;
  reg     [31:0]              exp_data, obs_data;
  reg                         save_en_octal;
  reg                         save_en_quad;
  reg     [8:0]               wr_idx, rd_idx;
  begin
    $display("\n\n");
    `N_MSG(("SPI Loopback Test Mode Started..."))
    save_en_octal         = tb_top.en_octal_flash;
    save_en_quad          = tb_top.en_quad_flash;
    tb_top.en_octal_flash = 1'b0;
    tb_top.en_quad_flash  = 1'b0;

    if(io_width == SPI_X1) force tb_top.spi_dt_i = tb_top.spi_dt_o;

    `AXI4_REG_WR32(`OSPI_TEST_MODE_ADDR,32'd1,4'hF); // enable loopback mode

    rdat = 32'd0;
      // read-modify-write
    `AXI4_REG_RD32(`OSPI_CONFIG0_ADDR,rdat); // read IP register: config0
    `AXI4_REG_WR32(`OSPI_CONFIG0_ADDR,(rdat | {{11{1'b0}},1'b1,{20{1'b0}}}),4'hF); // enable auto clear reset
    `AXI4_REG_WR32(`OSPI_SOFT_RESET_ADDR,{27'd0,1'b1,2'b11,1'b0,1'b1},4'hF); // toggle reset - ip core, rx/tx fifo, target
    `TIME_DELAY(10,clk_i)

    wdat = 32'd0;
    // Generate traffic
    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width;
    wdat[PKTDEC_DATRATE]      = io_rate;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = {(traffic_length+4),2'd0};

    `AXI4_REG_WR32(`OSPI_PKTHDR0_ADDR,wdat,4'hF);

    // Start transfer
    `OSPI_START_XFER;

    wr_idx = 0;
    rd_idx = 0;
    nofifo_wr_to_data_reg(32'hAAAA_AAAA);
    nofifo_get_rdata_reg(rdat);
    rdat_array[0*32+:32] = rdat;
    for(wr_idx=0; wr_idx<traffic_length; wr_idx=wr_idx+1) begin
      wdat = $random;
      wdat_array[wr_idx*32+:32] = wdat;
      nofifo_wr_to_data_reg(wdat);
      exp_data = wdat;

      nofifo_get_rdata_reg(rdat);
      rdat_array[(wr_idx+1)*32+:32] = rdat;
    end // for
    // End of traffic
    for(wr_idx=0; wr_idx<3; wr_idx=wr_idx+1) begin
      nofifo_wr_to_data_reg(32'hAAAA_AAAA);
      nofifo_get_rdata_reg(rdat);
      rdat_array[(traffic_length+wr_idx+1)*32+:32] = rdat;
    end

    wait_ip_busy_status(0);

    begin : loop_block
      for(wr_idx=1; wr_idx<16; wr_idx=wr_idx+1) begin
        if(!((rdat_array[15:0] == 16'hAAAA) && (rdat_array[23:16] != 8'hAA))) begin
          rdat_array = rdat_array >> 8;
        end
        else begin
          rdat_array = rdat_array >> 16;
          disable loop_block;
        end
      end
    end // loop_block

    for(rd_idx=0; rd_idx<traffic_length; rd_idx=rd_idx+1) begin
      exp_data = wdat_array[rd_idx*32+:32];
      obs_data = rdat_array[rd_idx*32+:32];
      if(obs_data !== exp_data) begin
        `E_MSG(("[DATA MISCOMPARE!] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                rd_idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
      end
      else begin
        `N_MSG(("[DATA MATCH] [DWORD %0d] Expected = 32'h%4h_%4h : Observed = 32'h%4h_%4h",
                rd_idx,exp_data[31:16],exp_data[15:0],obs_data[31:16],obs_data[15:0]))
      end
    end // for

    `TIME_DELAY(10,clk_i)
    `AXI4_REG_WR32(`OSPI_TEST_MODE_ADDR,32'd0,4'hF); // disable loopback mode
    `AXI4_REG_WR32(`OSPI_SOFT_RESET_ADDR,{27'd0,1'b1,2'b11,1'b0,1'b1},4'hF); // toggle reset - ip core, rx/tx fifo, target
    `TIME_DELAY(10,clk_i)
    tb_top.en_octal_flash = save_en_octal;
    tb_top.en_quad_flash  = save_en_quad;

    if(io_width == SPI_X1) release tb_top.spi_dt_i;

    `TIME_DELAY(10,clk_i)
    `N_MSG(("SPI Loopback Test Mode Done."))
  end
endtask // spi_testmode_loopback_nofifo


// for faster simulation time
`define FLASH_SPEED

`define INTFLASH_WREN_VSR       8'h50

`define INTFLASH_RDID_JEDEC     8'h9F
`define INTFLASH_RDID_MFGDEV    8'h90
`define INTFLASH_RDID_UNIQ      8'h4B
`define INTFLASH_RDID_RPWRDN    8'hAB

// 1-2-2
`define INTFLASH_RDID_MFGDEV_2  8'h92
// 1-4-4
`define INTFLASH_RDID_MFGDEV_4  8'h94

`define INTFLASH_RDSR1          8'h05
`define INTFLASH_RDSR2          8'h35
`define INTFLASH_RDSR3          8'h15

`define INTFLASH_WRSR1          8'h01
`define INTFLASH_WRSR2          8'h31
`define INTFLASH_WRSR3          8'h11

`define INTFLASH_SE             8'h20
`define INTFLASH_BE32K          8'h52
`define INTFLASH_BE64K          8'hD8
`define INTFLASH_CE1            8'h60
`define INTFLASH_CE2            8'hC7

`define INTFLASH_PP             8'h02
`define INTFLASH_QPP            8'h32

`define INTFLASH_READ           8'h03
`define INTFLASH_FASTRD         8'h0B
`define INTFLASH_FASTRD_2O      8'h3B
`define INTFLASH_FASTRD_2IO     8'hBB
`define INTFLASH_FASTRD_4O      8'h6B
`define INTFLASH_FASTRD_4IO     8'hEB

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_rdid;
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input   [1:0]               id_type; // 0 - JEDEC ID, 1 - MFG/Device ID,
                                       // 2 - Unique ID, 3 - release/power down ID

  reg     [31:0]              wdat;
  reg     [31:0]              rdat;
  reg     [31:0]              exp_id[1:0];
  reg     [7:0]               dummy_cycle;
  reg     [7:0]               cmd_code;
  reg     [3:0]               id_length;
  reg                         det_mismatch;
  reg     [3:0]               id_num_dword;
  reg     [31:0]              compare_mask;
  integer                     i;
  begin
    $display("\n\n");
    `N_MSG(("Flash Read ID [type=%0d] Command Started...",id_type))

    dummy_cycle               = (id_type == 1 && io_width[1:0] == 2'd2)? 4 : 0;
    cmd_code                  = (id_type == 1)? ((io_width[1:0] == 2'd1)? `INTFLASH_RDID_MFGDEV_2 :
                                                 (io_width[1:0] == 2'd2)? `INTFLASH_RDID_MFGDEV_4 :
                                                                          `INTFLASH_RDID_MFGDEV    ) :
                                (id_type == 2)? `INTFLASH_RDID_UNIQ   :
                                (id_type == 3)? `INTFLASH_RDID_RPWRDN :
                                                `INTFLASH_RDID_JEDEC;
    id_length                 = (id_type == 1)? 2 :
                                (id_type == 2)? 8 :
                                (id_type == 3)? 1 :
                                                3;
    id_num_dword              = id_length[3:2] + |id_length[1:0];

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[1:0]; // match the data phase io_width
    wdat[PKTDEC_DATRATE]      = 1'b0;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b0;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = (io_width[1:0] != io_width[5:4] && io_width[1:0] == 2'd2)? 16'd4 :
                                (io_width[1:0] != io_width[5:4] && io_width[1:0] == 2'd1)? 16'd2 : 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    if(io_width[1:0] != io_width[5:4] && io_width[1:0] == 2'd2) begin
      `OSPI_TXFIFO_WR32({1{3'd7,cmd_code[1],3'd7,cmd_code[0],3'd7,cmd_code[3],3'd7,cmd_code[2],
                           3'd7,cmd_code[5],3'd7,cmd_code[4],3'd7,cmd_code[7],3'd7,cmd_code[6]}}); // Read ID command code
    end
    else if(io_width[1:0] != io_width[5:4] && io_width[1:0] == 2'd1) begin
      `OSPI_TXFIFO_WR32({2{1'd1,cmd_code[3],1'd1,cmd_code[2],1'd1,cmd_code[1],1'd1,cmd_code[0],
                           1'd1,cmd_code[7],1'd1,cmd_code[6],1'd1,cmd_code[5],1'd1,cmd_code[4]}}); // Read ID command code
    end
    else begin
      `OSPI_TXFIFO_WR32({4{cmd_code}}); // Read ID command code
    end

    if(id_type > 0) begin
      wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_XFERLEN+:16]  = (id_type == 2)? 4 :
                                  (|io_width[1:0])? 4 : 3;
      `OSPI_TXFIFO_WR32(wdat);
      // Address
      if((id_type == 1) && (|io_width[1:0])) begin
        `OSPI_TXFIFO_WR32(32'hFF00_0000);
      end
      else begin
        `OSPI_TXFIFO_WR32(32'd0);
      end
    end

    if((dummy_cycle >= 8'd8)) begin
      // need to provide the required dummy cycle
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = 2'd0;
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b1;
      wdat[PKTDEC_XFERLEN+:16]  = dummy_cycle[7:3]; // multiple of 8
      `OSPI_TXFIFO_WR32(wdat);
    end

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = READ_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
    wdat[PKTDEC_DATRATE]      = 1'b0;
    wdat[PKTDEC_FRM_SOP]      = 1'b0;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = dummy_cycle[2:0];
    wdat[PKTDEC_XFERLEN+:16]  = id_length;
    `OSPI_TXFIFO_WR32(wdat);
    // Start transfer
    `OSPI_START_XFER;

    wait_ip_busy_status(1'b0);

    // Verify Flash ID
    //exp_id = 32'h0016_40EF; // JEDEC ID for W25Q32JV-IQ*/JQ*
    exp_id[1] = 32'h0706_0504; // Unique ID lo
    exp_id[0] = (id_type == 1)? 32'h0000_15EF : // MFG/Device ID
                (id_type == 2)? 32'h0302_0155 : // Unique ID hi
                (id_type == 3)? 32'h0000_0015 : // release power down ID
                                32'h0016_70EF;  // JEDEC ID for W25Q32JV-IM*/JM*

    for(i=0; i<id_num_dword; i=i+1) begin
      rdat   = 32'd0;
      compare_mask = (id_type == 1)? 32'hFFFF_0000 :
                     (id_type == 2)? 32'h0000_0000 :
                     (id_type == 3)? 32'hFFFF_FF00 :
                                     32'hFF00_0000;
      `OSPI_RXFIFO_RD32(rdat);
      rdat      = (rdat & ~compare_mask);
      exp_id[i] = (exp_id[i] & ~compare_mask);
      det_mismatch = (rdat !== exp_id[i]);
      if(det_mismatch) begin
        `E_MSG(("Flash Read ID [type=%0d][%0d] data mismatch! Exp = 32'h%4h_%4h, Obs = 32'h%4h_%4h",
                id_type, i, exp_id[i][31:16], exp_id[i][15:0], rdat[31:16],rdat[15:0]))
        `ENDSIM(20,clk_i)
      end
      else begin
        `N_MSG(("Flash Read ID [type=%0d][%0d] data received (good): 32'h%4h_%4h", id_type, i, rdat[31:16],rdat[15:0]))
      end
    end

    `N_MSG(("Flash Read ID [type=%0d] Command Done.",id_type))
  end
endtask // gencmd_int_flash_rdid

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_rdsr;
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input   [1:0]               sr_type; // status register type (1,2,3)
  reg     [31:0]              wdat;
  reg     [7:0]               dummy_cycle;
  reg     [7:0]               cmd_code;
  begin
    wdat                      = 32'd0;

    $display("\n\n");
    `N_MSG(("Flash Read Status Register [type=%0d] Command Started...",sr_type))

    dummy_cycle               = 8'd0;
    cmd_code                  = (sr_type == 2)? `INTFLASH_RDSR2 :
                                (sr_type == 3)? `INTFLASH_RDSR3 :
                                                `INTFLASH_RDSR1;

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = 1'b0;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b0;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    `OSPI_TXFIFO_WR32({4{cmd_code}}); // Read Status command code

    if((dummy_cycle >= 8'd8)) begin
      // need to provide the required dummy cycle
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = 2'd0;
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b1;
      wdat[PKTDEC_XFERLEN+:16]  = dummy_cycle[7:3]; // multiple of 8
      `OSPI_TXFIFO_WR32(wdat);
    end

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = READ_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
    wdat[PKTDEC_DATRATE]      = 1'b0;
    wdat[PKTDEC_FRM_SOP]      = 1'b0;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = dummy_cycle[2:0];
    wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("Flash Read Status Register [type=%0d] Command Sent.",sr_type))

    wait_ip_busy_status(1'b0);

    `N_MSG(("Flash Read Status Register [type=%0d] Command Done.",sr_type))
  end
endtask // gencmd_int_flash_rdsr

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_wrsr;
  input   [7:0]               reg_val;  // register value to write
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input   [1:0]               sr_type; // status register type (1,2,3)
  input                       reg_typ;  // 0 - volatile, 1 - non-volatile
  reg     [31:0]              wdat;
  reg     [31:0]              rdat;
  reg     [7:0]               cmd_code;
  reg                         cmd_done;
  begin
    wdat                      = 32'd0;

    $display("\n\n");
    `N_MSG(("Flash Write Status Register [type=%0d] Command Started...",sr_type))

    cmd_code                  = (sr_type == 2)? `INTFLASH_WRSR2 :
                                (sr_type == 3)? `INTFLASH_WRSR3 :
                                                `INTFLASH_WRSR1;

    $display("\n\n");
    `N_MSG(("Flash Status Register [type=%0d] Write Command Started...",sr_type))
    `N_MSG(("\t---- Register Data   : 8'h%2h ",reg_val))
    `N_MSG(("\t---- Register Type   : %0s ",str_decode_reg_type(reg_typ)))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = 1'b0;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
    `OSPI_TXFIFO_WR32(wdat);
    // Command Code - Write Enable
    if(reg_typ) begin
      `OSPI_TXFIFO_WR32({4{`CMD_WREN}});
    end
    else begin
      `OSPI_TXFIFO_WR32({4{`INTFLASH_WREN_VSR}}); // volatile write enable
    end

    wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
    wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
    wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
    wdat[PKTDEC_DATRATE]      = 1'b0;
    wdat[PKTDEC_FRM_SOP]      = 1'b1;
    wdat[PKTDEC_FRM_EOP]      = 1'b1;
    wdat[PKTDEC_DUMMYDT]      = 1'b0;
    wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
    wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
    wdat[PKTDEC_XFERLEN+:16]  = 16'd2;
    `OSPI_TXFIFO_WR32(wdat);
      // Command Code and data
    `OSPI_TXFIFO_WR32({{3{reg_val}},cmd_code}); // Write Status command code and data

    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("Flash Write Status Register [type=%0d] Command Sent.",sr_type))

    wait_ip_busy_status(1'b0);

    cmd_done = (reg_typ)? 1'b0 : 1'b1;
    while(!cmd_done) begin
      // Read Status Register
      gencmd_int_flash_rdsr({3{io_width[5:4]}},1);
      `OSPI_RXFIFO_RD32(rdat);
      cmd_done = ~rdat[0];
    end

    `N_MSG(("Flash Write Status Register [type=%0d] Command Done.",sr_type))
  end
endtask // gencmd_int_flash_wrsr

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_set_qe_bit;
  input                       quad_mode; // 0 - legacy SPI only, 1 - quad enable
  reg     [31:0]              rdat;
  begin
    `N_MSG(("Setting Flash Status Register2: QE = %0d",quad_mode))
    gencmd_int_flash_rdsr({3{SPI_X1}},2);
    `OSPI_RXFIFO_RD32(rdat);
    `N_MSG(("Flash Status Register2: Data = 8'h%2h",rdat[7:0]))
    rdat[1] = quad_mode;
    gencmd_int_flash_wrsr(rdat[7:0],{3{SPI_X1}},2,0); // reg2,volatile
    gencmd_int_flash_rdsr({3{SPI_X1}},2);
    `OSPI_RXFIFO_RD32(rdat);
    if(rdat[1] !== quad_mode) begin
      `E_MSG(("Failed to Set Flash Status Register2: QE = %0d",rdat[1]))
    end
    else begin
      `N_MSG(("Done Setting Flash Status Register2: QE = %0d",rdat[1]))
    end
  end
endtask // gencmd_int_flash_set_qe_bit

// ------------------------------------------------------------------------------------------------------------
task int_flash_erase;
  input   [31:0]              addr;     // flash address
  input                       pkt_fmt;  // 0 - generic, 1 - supported flash command
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input   [1:0]               fer_typ;  // flash erase type:
                                        // 0 - 4KB sector erase, 1 - 32KB block erase,
                                        // 2 - 64KB block erase, 3 - chip erase
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes

  input                       chk_ip_status;   // wait for the command to finish
  input                       chk_flash_status;  // read the flash status register

  reg     [31:0]              wdat;
  reg     [31:0]              adr_byte_swap;
  reg                         cmd_done;
  reg     [31:0]              rdat;
  reg     [7:0]               cmd_code;
  integer                     idx;
  begin
    wdat                      = 32'd0;
    rdat                      = 32'd0;

    adr_byte_swap             = (adr_mode)? {addr[7:0],addr[15:8],addr[23:16],addr[31:24]} :
                                            {8'd0,     addr[7: 0],addr[15: 8],addr[23:16]};

    cmd_code                  = (fer_typ == 2'd0)? `INTFLASH_SE    :
                                (fer_typ == 2'd1)? `INTFLASH_BE32K :
                                (fer_typ == 2'd2)? `INTFLASH_BE64K :
                                                   `INTFLASH_CE1   ;


    $display("\n\n");
    `N_MSG(("Flash Erase Command Started..."))
    `N_MSG(("\t---- Flash Erase Type: %0s ",str_decode_qsf_erase(fer_typ)))
    `N_MSG(("\t---- Starting Address: 32'h%4h_%4h ",addr[31:16],addr[15:0]))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))
    `N_MSG(("\t---- Packet Format   : %0s ",str_decode_pkt_format(pkt_fmt)))

    if(pkt_fmt == GEN_SPI_CMD) begin
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Write Enable
      `OSPI_TXFIFO_WR32({4{`QSF_WREN}});

      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = (fer_typ == 2'd3)? 1'b1 : 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Erase
      `OSPI_TXFIFO_WR32({4{cmd_code}});

      if(fer_typ != 2'd3) begin // not chip erase
        wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
        wdat[PKTDEC_FRM_SOP]      = 1'b0;
        wdat[PKTDEC_FRM_EOP]      = 1'b1;
        wdat[PKTDEC_XFERLEN+:16]  = (adr_mode)? 16'd4 : 16'd3;
        `OSPI_TXFIFO_WR32(wdat);
        // Address
        `OSPI_TXFIFO_WR32(adr_byte_swap);
      end

    end // generic command
    else begin // supported flash command
      wdat[PKTDEC_SUP_FCC]      = 1'b1;
      wdat[PKTDEC_WITHDAT]      = 1'b0;
      wdat[PKTDEC_USR_CMD+:5]   = {1'b1,2'd0,CMDPATTERN_3};
      wdat[PKTDEC_EN2BFCC]      = 1'b0;
      wdat[PKTDEC_NUM8SCK+:8]   = 8'd0;
      wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
      `OSPI_TXFIFO_WR32(wdat);

      wdat[PKTDEC_CAD_WID+:4]   = encode_spi_io_width(io_width);
      wdat[PKTDEC_XFRRATE+:3]   = {3{1'b0}};
      wdat[PKTDEC_WAIT_DS]      = 1'b0;
      wdat[PKTDEC_S_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_FADRWID+:3]   = (fer_typ == 2'd3)? 3'd0 :
                                  (adr_mode       )? 3'd3 : 3'd2;
      wdat[PKTDEC_CMDCODE+:16]  = {4{cmd_code}};
      `OSPI_TXFIFO_WR32(wdat);

      if(fer_typ != 2'd3) begin // not chip erase
        // Address
        wdat[PKTDEC_FADDR_0+:32]  = adr_byte_swap;
        `OSPI_TXFIFO_WR32(wdat);
      end

    end // supported flash command

    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("Flash Erase Command Sent."))

    if(chk_ip_status | chk_flash_status) begin
      wait_ip_busy_status(1'b0);
    end

    if(chk_flash_status) begin
      // Check Status of flash command
      cmd_done = 1'b0;
      while(!cmd_done) begin
        // Read Status Register
        gencmd_int_flash_rdsr({3{io_width[5:4]}},1);
        `OSPI_RXFIFO_RD32(rdat);
        cmd_done = ~rdat[0];
      end
    end

    `N_MSG(("Flash Erase Command Done."))
  end
endtask // int_flash_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_4kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = 1'b0;
    fer_typ   = 2'd0; // 4KB sector erase

    int_flash_erase(addr,GEN_SPI_CMD,io_width,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_int_flash_4kb_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_32kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = 1'b0;
    fer_typ   = 2'd1; // 32KB block erase

    int_flash_erase(addr,GEN_SPI_CMD,io_width,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_int_flash_32kb_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_64kb_erase;
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = 1'b0;
    fer_typ   = 2'd2; // 64KB block erase

    int_flash_erase(addr,GEN_SPI_CMD,io_width,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_int_flash_64kb_erase

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_chip_erase;

  reg     [31:0]              addr;     // flash address
  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fer_typ;
  begin
    addr      = 32'd0;
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = 1'b0;
    fer_typ   = 2'd3; // chip erase

    int_flash_erase(addr,GEN_SPI_CMD,io_width,fer_typ,adr_mode,1'b1,1'b1);
  end
endtask // gencmd_int_flash_chip_erase

// ------------------------------------------------------------------------------------------------------------
task int_flash_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address
  input                       pkt_fmt;  // 0 - generic, 1 - supported flash command
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input   [1:0]               fpp_typ;  // flash program type:
                                        // 0 - Page Program, 1 - 4xIO Program  (SPI mode only),
                                        // 2 - 32b Addr Page Program, 3 - 32b Addr 4xIO Program (SPI mode only)
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes

  input                       early_start;  // start the transaction immediately, otherwise start only after writing all payload
  input                       chk_ip_status;   // wait for the command to finish
  input                       chk_flash_status;  // read the flash status register

  reg     [31:0]              wdat;
  reg     [31:0]              adr_byte_swap;
  reg                         cmd_done;
  reg     [31:0]              rdat;
  reg     [7:0]               cmd_code;
  reg     [8:0]               num_bytes;
  reg     [7:0]               num_dwords;
  integer                     idx;
  begin
    wdat                      = 32'd0;
    rdat                      = 32'd0;
    num_bytes                 = nbyt;
    num_dwords                = (num_bytes[8:2] + {8'd0,|num_bytes[1:0]}) & 8'hFF;

    adr_byte_swap             = (adr_mode)? {addr[7:0],addr[15:8],addr[23:16],addr[31:24]} :
                                            {8'd0,     addr[7: 0],addr[15: 8],addr[23:16]};
    cmd_code                  = (fpp_typ == 2'd1)? `INTFLASH_QPP : `INTFLASH_PP;


    $display("\n\n");
    `N_MSG(("Flash Program Command Started..."))
    `N_MSG(("\t---- Program Type    : %0s ",str_decode_qsf_prog(fpp_typ)))
    `N_MSG(("\t---- Number of Bytes : %0d ",nbyt))
    `N_MSG(("\t---- Starting Address: 32'h%4h_%4h ",addr[31:16],addr[15:0]))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))
    `N_MSG(("\t---- Packet Format   : %0s ",str_decode_pkt_format(pkt_fmt)))

    if(pkt_fmt == GEN_SPI_CMD) begin
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[5:4];
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Write Enable
      `OSPI_TXFIFO_WR32({4{`CMD_WREN}});

      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = (fpp_typ)? io_width[1:0] : io_width[5:4];
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = (fpp_typ)? 16'd4 : 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Page Program
      if(fpp_typ) begin
        `OSPI_TXFIFO_WR32({1{3'd7,cmd_code[1],3'd7,cmd_code[0],3'd7,cmd_code[3],3'd7,cmd_code[2],
                             3'd7,cmd_code[5],3'd7,cmd_code[4],3'd7,cmd_code[7],3'd7,cmd_code[6]}});
      end
      else begin
        `OSPI_TXFIFO_WR32({4{cmd_code}});
      end

      wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_XFERLEN+:16]  = (adr_mode)? 16'd4 : 16'd3;
      `OSPI_TXFIFO_WR32(wdat);
      // Address
      `OSPI_TXFIFO_WR32(adr_byte_swap);

      wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

    end // generic command
    else begin // supported flash command
      wdat[PKTDEC_SUP_FCC]      = 1'b1;
      wdat[PKTDEC_WITHDAT]      = 1'b1;
      wdat[PKTDEC_USR_CMD+:5]   = {1'b1,2'd0,CMDPATTERN_3};
      wdat[PKTDEC_EN2BFCC]      = 1'b0;
      wdat[PKTDEC_NUM8SCK+:8]   = 8'd0;
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

      wdat[PKTDEC_CAD_WID+:4]   = encode_spi_io_width(io_width);
      wdat[PKTDEC_XFRRATE+:3]   = {3{1'b0}};
      wdat[PKTDEC_WAIT_DS]      = 1'b0;
      wdat[PKTDEC_S_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_FADRWID+:3]   = (adr_mode)? 3'd3 : 3'd2;
      wdat[PKTDEC_CMDCODE+:16]  = {4{cmd_code}};
      `OSPI_TXFIFO_WR32(wdat);

      // Address
      wdat[PKTDEC_FADDR_0+:32]  = adr_byte_swap;
      `OSPI_TXFIFO_WR32(wdat);

    end // supported flash command

    if(early_start) begin
      // Start transfer
      `OSPI_START_XFER;
    end

    // Data : iterate on payload
    for(idx=0; idx<num_dwords; idx=idx+1) begin
      wdat                      = data[idx*32+:32];
      `N_MSG(("\t---- Flash Program Data: [DWORD %0d] 32'h%4h_%4h",idx,wdat[31:16],wdat[15:0]))
      `OSPI_TXFIFO_WR32(wdat);
    end

    if(~early_start) begin
      // Start transfer
      `OSPI_START_XFER;
    end

    `N_MSG(("Flash Program Command Sent."))

    if(chk_ip_status | chk_flash_status) begin
      wait_ip_busy_status(1'b0);
    end

    if(chk_flash_status) begin
      // Check Status of flash command
      cmd_done = 1'b0;
      while(!cmd_done) begin
        // Read Status Register
        gencmd_int_flash_rdsr({3{io_width[5:4]}},1);
        `OSPI_RXFIFO_RD32(rdat);
        cmd_done = ~rdat[0];
      end
    end

    `N_MSG(("Flash Program Command Done."))
  end
endtask // int_flash_program

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_x1io_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X1};
    io_rate   = 1'b0;
    adr_mode  = 1'b0;
    fpp_typ   = 2'd0; // page program

    int_flash_program(nbyt,data,addr,GEN_SPI_CMD,io_width,fpp_typ,adr_mode,1'b1,1'b1,1'b1);
  end
endtask // gencmd_int_flash_x1io_program

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_quad_program;
  input   [8:0]               nbyt;     // number of bytes
  input   [8*256-1:0]         data;     // payload
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [1:0]               fpp_typ;
  begin
    io_width  = {SPI_X1,SPI_X1,SPI_X4};
    io_rate   = 1'b0;
    adr_mode  = 1'b0;
    fpp_typ   = 2'd1; // page program

    int_flash_program(nbyt,data,addr,GEN_SPI_CMD,io_width,fpp_typ,adr_mode,1'b1,1'b1,1'b1);
  end
endtask // gencmd_int_flash_quad_program

// ------------------------------------------------------------------------------------------------------------
task int_flash_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  input                       pkt_fmt;  // 0 - generic, 1 - supported flash command
  input   [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  input   [3:0]               frd_typ;  // flash read type:
                                        // 0 - Read, 1 - Fast Read, 2 - 2READ, 3 - DREAD, 4 - QREAD
                                        // 5 - FASTDTRD, 6 - 2DTRD, 7 - 4READ, 8 - 4DTRD
  input                       adr_mode; // 0 - 3 bytes, 1 - 4 bytes
  input   [1:0]               dc_cfg;   // dummy cycle config

  input                       chk_ip_status;   // wait for the command to finish

  reg                         io_rate;  // 0 - STR, 1 - DTR
  reg     [31:0]              wdat;
  reg     [31:0]              adr_byte_swap;
  reg     [7:0]               cmd_code;
  reg     [15:0]              num_bytes;
  reg     [7:0]               dummy_cycle;
  reg     [7:0]               num_addr_pad;
  begin
    wdat                      = 32'd0;
    num_bytes                 = nbyt;
    adr_byte_swap             = (adr_mode)? {addr[7:0],addr[15:8],addr[23:16],addr[31:24]} :
                                            {8'hFF,    addr[7: 0],addr[15: 8],addr[23:16]};

    // READ, FASTREAD, 2READ, DREAD, QREAD, FASTDTRD, 2DTRD, 4READ, 4DTRD
    cmd_code                  = (frd_typ == 4'd1)? `INTFLASH_FASTRD     :
                                (frd_typ == 4'd2)? `INTFLASH_FASTRD_2IO :
                                (frd_typ == 4'd3)? `INTFLASH_FASTRD_2O  :
                                (frd_typ == 4'd4)? `INTFLASH_FASTRD_4O  :
                                (frd_typ == 4'd7)? `INTFLASH_FASTRD_4IO :
                                                   `INTFLASH_READ       ;

    dummy_cycle               = (frd_typ == 4'd7)? 8'd4  : // 4READ - 2 dummy in address pad
                                (frd_typ == 4'd4)? 8'd8  : // QREAD
                                (frd_typ == 4'd3)? 8'd8  : // DREAD
                                (frd_typ == 4'd2)? 8'd0  : // 2READ - 4 dummy in address pad
                                (frd_typ == 4'd1)? 8'd8  : // FASTREAD
                                                   8'd0  ; // READ

    num_addr_pad              = (frd_typ == 4'd7 || frd_typ == 4'd2)? 8'd1 : 8'd0;

    $display("\n\n");
    `N_MSG(("Flash Read Command Started..."))
    `N_MSG(("\t---- Flash Read Type : %0s ",str_decode_qsf_read(frd_typ)))
    `N_MSG(("\t---- Number of Bytes : %0d ",nbyt))
    `N_MSG(("\t---- Starting Address: 32'h%4h_%4h ",addr[31:16],addr[15:0]))
    `N_MSG(("\t---- IO Width        : %0s ",str_decode_io_width(io_width)))
    `N_MSG(("\t---- Address Mode    : %0s ",str_decode_addr_mode(adr_mode)))
    `N_MSG(("\t---- Dummy Cycle     : %0d ",dummy_cycle))
    `N_MSG(("\t---- Packet Format   : %0s ",str_decode_pkt_format(pkt_fmt)))

    if(pkt_fmt == GEN_SPI_CMD) begin
      wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
      wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[1:0]; // match the data phase io_width
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b1;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_G_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_NUM1SCK+:3]   = 3'd0;
      wdat[PKTDEC_XFERLEN+:16]  = (io_width[1:0] != io_width[5:4] && io_width[1:0] == 2'd2)? 16'd4 :
                                  (io_width[1:0] != io_width[5:4] && io_width[1:0] == 2'd1)? 16'd2 : 16'd1;
      `OSPI_TXFIFO_WR32(wdat);
      // Command Code - Flash Read
      if(io_width[1:0] != io_width[5:4] && io_width[1:0] == 2'd2) begin
        `OSPI_TXFIFO_WR32({1{3'd7,cmd_code[1],3'd7,cmd_code[0],3'd7,cmd_code[3],3'd7,cmd_code[2],
                             3'd7,cmd_code[5],3'd7,cmd_code[4],3'd7,cmd_code[7],3'd7,cmd_code[6]}});
      end
      else if(io_width[1:0] != io_width[5:4] && io_width[1:0] == 2'd1) begin
        `OSPI_TXFIFO_WR32({2{1'd1,cmd_code[3],1'd1,cmd_code[2],1'd1,cmd_code[1],1'd1,cmd_code[0],
                             1'd1,cmd_code[7],1'd1,cmd_code[6],1'd1,cmd_code[5],1'd1,cmd_code[4]}});
      end
      else begin
        `OSPI_TXFIFO_WR32({4{cmd_code}}); // Read ID command code
      end

      wdat[PKTDEC_LANEWID+:2]   = io_width[3:2];
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b0;
      wdat[PKTDEC_XFERLEN+:16]  = ((adr_mode)? 16'd4 : 16'd3) + num_addr_pad;
      `OSPI_TXFIFO_WR32(wdat);
      // Address
      `OSPI_TXFIFO_WR32(adr_byte_swap);
      if(num_addr_pad && adr_mode) begin // num_addr_pad <= 4
        `OSPI_TXFIFO_WR32(32'hFFFF_FFFF);
      end

      if(dummy_cycle >= 8'd8) begin
        // need to provide the required dummy cycle
        wdat[PKTDEC_SUP_FCC]      = GEN_SPI_CMD;
        wdat[PKTDEC_CMDTYPE]      = WRITE_CMD;
        wdat[PKTDEC_LANEWID+:2]   = 2'd0;
        wdat[PKTDEC_DATRATE]      = 1'b0;
        wdat[PKTDEC_FRM_SOP]      = 1'b0;
        wdat[PKTDEC_FRM_EOP]      = 1'b0;
        wdat[PKTDEC_DUMMYDT]      = 1'b1;
        wdat[PKTDEC_XFERLEN+:16]  = dummy_cycle[7:3]; // multiple of 8
        `OSPI_TXFIFO_WR32(wdat);
      end

      // Data
      wdat[PKTDEC_CMDTYPE]      = READ_CMD;
      wdat[PKTDEC_LANEWID+:2]   = io_width[1:0];
      wdat[PKTDEC_DATRATE]      = 1'b0;
      wdat[PKTDEC_FRM_SOP]      = 1'b0;
      wdat[PKTDEC_FRM_EOP]      = 1'b1;
      wdat[PKTDEC_DUMMYDT]      = 1'b0;
      wdat[PKTDEC_NUM1SCK+:3]   = dummy_cycle[2:0];
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

    end // generic command
    else begin // supported flash command
      wdat[PKTDEC_SUP_FCC]      = 1'b1;
      wdat[PKTDEC_WITHDAT]      = 1'b0;
      wdat[PKTDEC_USR_CMD+:5]   = {1'b0,2'd0,CMDPATTERN_0};
      wdat[PKTDEC_EN2BFCC]      = 1'b0;
      wdat[PKTDEC_NUM8SCK+:8]   = dummy_cycle;
      wdat[PKTDEC_XFERLEN+:16]  = num_bytes;
      `OSPI_TXFIFO_WR32(wdat);

      wdat[PKTDEC_CAD_WID+:4]   = encode_spi_io_width(io_width);
      wdat[PKTDEC_XFRRATE+:3]   = 3'd0;
      wdat[PKTDEC_WAIT_DS]      = 1'b0;
      wdat[PKTDEC_S_TGTCS+:5]   = 5'd0;
      wdat[PKTDEC_FADRWID+:3]   = (adr_mode)? 3'd3 : 3'd2;
      wdat[PKTDEC_CMDCODE+:16]  = {4{cmd_code}};
      `OSPI_TXFIFO_WR32(wdat);

      // Address
      wdat[PKTDEC_FADDR_0+:32]  = adr_byte_swap;
      `OSPI_TXFIFO_WR32(wdat);

    end // supported flash command

    // Start transfer
    `OSPI_START_XFER;

    `N_MSG(("Flash Read Command Sent."))

    if(chk_ip_status) begin
      wait_ip_busy_status(1'b0);
    end

    `N_MSG(("Flash Read Command Done."))
  end
endtask // int_flash_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X1};
    io_rate       = 1'b0;
    adr_mode      = 1'b0;
    frd_typ       = 4'd0; // READ
    dc_cfg        = 2'd0;

    int_flash_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_int_flash_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_fast_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X1};
    io_rate       = 1'b0;
    adr_mode      = 1'b0;
    frd_typ       = 4'd1; // Fast Read
    dc_cfg        = 2'd0;

    int_flash_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_int_flash_fast_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_dual_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X2};
    io_rate       = 1'b0;
    adr_mode      = 1'b0;
    frd_typ       = 4'd3; // DREAD
    dc_cfg        = 2'd0;

    int_flash_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_int_flash_dual_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_2xio_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X2,SPI_X2};
    io_rate       = 1'b0;
    adr_mode      = 1'b0;
    frd_typ       = 4'd2; // 2READ
    dc_cfg        = 2'd0;

    int_flash_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_int_flash_2xio_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_quad_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X1,SPI_X4};
    io_rate       = 1'b0;
    adr_mode      = 1'b0;
    frd_typ       = 4'd4; // QREAD
    dc_cfg        = 2'd0;

    int_flash_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_int_flash_quad_read

// ------------------------------------------------------------------------------------------------------------
task gencmd_int_flash_4xio_read;
  input   [16:0]              nbyt;     // number of bytes
  input   [31:0]              addr;     // flash address

  reg     [5:0]               io_width; // {cmd,adr,dat}: 0 - x1, 1 - x2, 2 - x4, 3 - x8
  reg                         io_rate;
  reg                         adr_mode;
  reg     [3:0]               frd_typ;
  reg     [1:0]               dc_cfg;   // dummy cycle config
  begin
    io_width      = {SPI_X1,SPI_X4,SPI_X4};
    io_rate       = 1'b0;
    adr_mode      = 1'b0;
    frd_typ       = 4'd7; // 4READ
    dc_cfg        = 2'd0;

    int_flash_read(nbyt,addr,GEN_SPI_CMD,io_width,frd_typ,adr_mode,dc_cfg,1'b1);
  end
endtask // gencmd_int_flash_4xio_read

// ------------------------------------------------------------------------------------------------------------


`endif // __TB_UTIL_TASK__
