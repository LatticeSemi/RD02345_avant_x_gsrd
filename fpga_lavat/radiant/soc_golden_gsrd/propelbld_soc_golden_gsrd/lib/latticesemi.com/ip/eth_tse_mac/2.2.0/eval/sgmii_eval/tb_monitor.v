// port monitor
// modules:
//  tb_port_parser_mii
//  tb_port_monitor
//  tb_mii_monitor

`timescale 1ps/1ps
module tb_port_parser_mii (
   input             rst_n
  ,input             clk
  ,input             enable_in
  ,input       [7:0] data_in
  ,input             err_in
  ,input             GBspeed
  ,output reg  [7:0] data_out
  ,output     [16:0] length_out
  ,output reg        dat_wr
  ,output reg        len_wr
  ,output reg        err_out
);

reg [16:0] count;
reg  [2:0] cfsm;

parameter
  SEEK_EN     = 3'd0,
  DO_WRITE_LO = 3'd1,
  DO_WRITE_HI = 3'd2,
  CAR_EXT_LO  = 3'd3,
  CAR_EXT_HI  = 3'd4,
  DO_WRITE_GB = 3'd5,
  CAR_EXT_GB  = 3'd6;

assign length_out = count;

always @(posedge clk or negedge rst_n) begin
  if (rst_n == 1'b0) begin
    cfsm <= SEEK_EN;
    count <= 17'd0;
    data_out <= 8'd0;
    err_out <= 1'b0;
    dat_wr <= 1'b0;
    len_wr <= 1'b0;
  end
  else begin
    // defaults
    //data_out <= data_in;
    err_out <= err_in;
    dat_wr <= 1'b0;
    len_wr <= 1'b0;

    case(cfsm)
      SEEK_EN: begin
        count <= 17'd1;
        if (enable_in) begin
          if (GBspeed) begin
            // 1GBPS Mode
            dat_wr <= 1'b1;
            data_out <= data_in;
            cfsm <= DO_WRITE_GB;
          end
          else begin
            // 100MBPS or 10MBPS Mode
            data_out[3:0] <= data_in[3:0];
            cfsm <= DO_WRITE_HI;
          end
        end
      end

      DO_WRITE_LO: begin
        data_out[3:0] <= data_in[3:0];
        if (enable_in) begin
          count <= count + 1;
          cfsm <= DO_WRITE_HI;
        end
        else begin
          if (err_in) begin
            count <= count + 1;
            cfsm <= CAR_EXT_HI;
          end
          else begin
            cfsm <= DO_WRITE_HI;
          end
        end
      end
      DO_WRITE_HI: begin
        if (enable_in) begin
          dat_wr <= 1'b1;
          data_out[7:4] <= data_in[3:0];
                cfsm <= DO_WRITE_LO;
        end
        else begin
          if (err_in) begin
            dat_wr <= 1'b1;
            cfsm <= CAR_EXT_LO;
          end
          else begin
            len_wr <= 1'b1;
            cfsm <= SEEK_EN;
          end
        end
      end
      CAR_EXT_LO: begin
        if (err_in) begin
          count <= count + 1;
        end
        data_out[3:0] <= data_in[3:0];
        cfsm <= CAR_EXT_HI;
      end
      CAR_EXT_HI: begin
        if (err_in) begin
          dat_wr <= 1'b1;
          data_out[7:4] <= data_in[3:0];
          cfsm <= CAR_EXT_LO;
        end
        else begin
          len_wr <= 1'b1;
          cfsm <= SEEK_EN;
        end
      end
      DO_WRITE_GB: begin
        data_out <= data_in;
        if (enable_in) begin
          dat_wr <= 1'b1;
          count <= count + 1;
        end
        else begin
          if (err_in) begin
            dat_wr <= 1'b1;
            count <= count + 1;
            cfsm <= CAR_EXT_GB;
          end
          else begin
            len_wr <= 1'b1;
            cfsm <= SEEK_EN;
          end
        end
      end
      CAR_EXT_GB: begin
        data_out <= data_in;
        if (err_in) begin
          dat_wr <= 1'b1;
          count <= count + 1;
          cfsm <= CAR_EXT_GB;
        end
        else begin
          len_wr <= 1'b1;
          cfsm <= SEEK_EN;
        end
      end
      default : begin
        cfsm <= SEEK_EN;
      end
    endcase
  end
end

// synopsys translate_off
reg  [(22*8):1] cfsm_monitor;
always @(*) begin
   case (cfsm)
      SEEK_EN   : cfsm_monitor = "SEEK_EN";
      DO_WRITE_LO   : cfsm_monitor = "DO_WRITE_LO";
      DO_WRITE_HI : cfsm_monitor = "DO_WRITE_HI";
      CAR_EXT_LO  : cfsm_monitor = "CAR_EXT_LO";
      CAR_EXT_HI  : cfsm_monitor = "CAR_EXT_HI";
      DO_WRITE_GB : cfsm_monitor = "DO_WRITE_GB";
      CAR_EXT_GB  : cfsm_monitor = "CAR_EXT_GB";

      default   : cfsm_monitor = "***ERROR***";
   endcase
end
// synopsys translate_on
endmodule

// ============================================================================
// ============================================================================

`timescale 1ps/1ps
module tb_port_monitor (
   input        rst_n
  ,input        clk
  ,input [16:0] len_in_ref
  ,input        len_write_en_ref
  ,input  [7:0] data_in_ref
  ,input        data_write_en_ref
  ,input        err_in_ref
  ,input [16:0] len_in_dut
  ,input        len_write_en_dut
  ,input  [7:0] data_in_dut
  ,input        data_write_en_dut
  ,input        err_in_dut
);

parameter
  READY         = 4'd0,
  CHECK_DUT_LEN = 4'd1,
  PREAMBLE_REF  = 4'd2,
  PREAMBLE_DUT  = 4'd3,
  DEST_ADD      = 4'd4,
  SRC_ADD       = 4'd5,
  LEN           = 4'd6,
  SEQ_NUM       = 4'd7,
  PAYLD         = 4'd8,
  CHECK_FCS     = 4'd9,
  CHECK_CAR_EXT = 4'd10,
  SUMMARY       = 4'd11;

integer i, preamb_count_ref, preamb_count_dut;
integer hr, tr; // head for ref fifo, tail for ref fifo
integer hd, td; // head for dut fifo, tail for dut fifo
integer l_hr, l_tr; // head for ref length fifo, tail for ref length fifo
integer l_hd, l_td; // head for dut length fifo, tail for dut length fifo
integer words_available_ref, words_available_dut;
integer len_words_available_ref, len_words_available_dut;

reg   [3:0] fsm;
reg  [15:0] payld_count_ref;
reg  [15:0] payld_count_dut;
reg  [47:0] dest_add_ref;
reg  [47:0] dest_add_dut;
reg  [47:0] src_add_ref;
reg  [47:0] src_add_dut;
reg  [15:0] fr_len_ref;
reg  [15:0] fr_len_dut;
reg   [7:0] seq_num_ref;
reg   [7:0] seq_num_dut;
reg  [31:0] fcs_dut;
reg  [31:0] FCS_d0_ref, FCS_d1_ref;
reg  [31:0] FCS_d2_ref, FCS_d3_ref;
reg  [31:0] FCS_d4_ref;
reg  [31:0] FCS_d0_dut, FCS_d1_dut;
reg  [31:0] FCS_d2_dut, FCS_d3_dut;
reg  [31:0] FCS_d4_dut;
reg   [7:0] data_in_ref_d1, data_in_ref_d2;
reg   [7:0] data_in_ref_d3, data_in_ref_d4;
reg  [16:0] len_ref_fifo [0:2560];
reg   [7:0] data_ref_fifo[0:256000];
reg         err_ref_fifo [0:256000];
reg  [16:0] len_dut_fifo [0:2560];
reg   [7:0] data_dut_fifo[0:256000];
reg         err_dut_fifo [0:256000];
reg         data_read_en_ref, data_read_en_dut;
reg         len_read_en_ref, len_read_en_dut;
reg  [16:0] total_len_ref, total_len_dut;
reg  [16:0] total_count_ref, total_count_dut;
reg         data_mismatch, capt_first_mismatch;
reg   [7:0] data_capt_ref, data_capt_dut;
reg  [15:0] mismatch_byte_num;
reg         fcs_fail_ref, fcs_fail_dut;
reg         dest_add_fail, src_add_fail;
reg         fr_len_fail, seq_num_fail;
reg         car_ext_dut;
integer     err_cnt;

wire [16:0] len_ref_fifo_out;
wire  [7:0] data_ref_fifo_out;
wire        err_ref_fifo_out;
wire [16:0] len_dut_fifo_out;
wire  [7:0] data_dut_fifo_out;
wire        err_dut_fifo_out;
wire        read_inhibit_ref, read_inhibit_dut;

initial begin
  err_cnt = 0;
  #100
  wait (tb_top.tests_done);
    if ((err_cnt != 0) | (tb_top.mdio_rd_err != 0))
      $display("***TEST is FAILED*** with %d errors", err_cnt + tb_top.mdio_rd_err);
    else
      $display("***SIMULATION PASSED***");
end

// capture incoming data
always @(posedge clk, negedge rst_n) begin
  if (rst_n == 1'b0) begin
    hr   <= 0; // head for ref fifo
    tr   <= 0; // tail for ref fifo
    hd   <= 0; // head for dut fifo
    td   <= 0; // tail for dut fifo
    l_hr <= 0; // head for ref length fifo
    l_tr <= 0; // tail for ref length fifo
    l_hd <= 0; // head for dut length fifo
    l_td <= 0; // tail for dut length fifo
    words_available_ref <= 0;
    words_available_dut <= 0;
    len_words_available_ref <= 0;
    len_words_available_dut <= 0;
  end
  else begin
    // defaults
    words_available_ref <= hr - tr;
    words_available_dut <= hd - td;
    len_words_available_ref <= l_hr - l_tr;
    len_words_available_dut <= l_hd - l_td;

    ////////////////////////
    // FIFO WRITES
    ////////////////////////
    // capture reference data
    if (data_write_en_ref) begin
      data_ref_fifo[hr] <= data_in_ref;
      err_ref_fifo[hr]  <= err_in_ref;
      if (hr == 256000)  hr <= 0;
      else               hr <= hr + 1;
    end
    // capture dut data
    if (data_write_en_dut) begin
      data_dut_fifo[hd] <= data_in_dut;
      err_dut_fifo[hd]  <= err_in_dut;
      if (hd == 256000)  hd <= 0;
      else               hd <= hd + 1;
    end
    // capture reference lengths
    if (len_write_en_ref) begin
      len_ref_fifo[l_hr] <= len_in_ref;
      if (l_hr == 2560)  l_hr <= 0;
      else               l_hr <= l_hr + 1;
    end
    // capture dut lengths
    if (len_write_en_dut) begin
      len_dut_fifo[l_hd] <= len_in_dut;
      if (l_hd == 2560)  l_hd <= 0;
      else               l_hd <= l_hd + 1;
    end
    /////////////////////////////
    // FIFO READ ADDRESS CONTROL
    /////////////////////////////
    if (data_read_en_ref)
      if (tr == 256000)  tr <= 0;
      else               tr <= tr + 1;

    if (data_read_en_dut)
      if (td == 256000)  td <= 0;
      else               td <= td + 1;

    if (len_read_en_ref)
      if (l_tr == 2560)  l_tr <= 0;
      else               l_tr <= l_tr + 1;

    if (len_read_en_dut)
      if (l_td == 2560)  l_td <= 0;
      else               l_td <= l_td + 1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (rst_n == 1'b0) begin
    fsm <= READY;
    i  <= 0;
    preamb_count_ref  <= 0;
    preamb_count_dut  <= 0;

    payld_count_ref  <= 0;
    payld_count_dut  <= 0;

    dest_add_ref  <= 0;
    dest_add_dut  <= 0;

    src_add_ref  <= 0;
    src_add_dut  <= 0;

    fr_len_ref  <= 0;
    fr_len_dut  <= 0;

    seq_num_ref  <= 0;
    seq_num_dut  <= 0;

    fcs_dut  <= 0;

    FCS_d0_ref  <= 0;
    FCS_d1_ref  <= 0;
    FCS_d2_ref  <= 0;
    FCS_d3_ref  <= 0;
    FCS_d4_ref  <= 0;

    FCS_d0_dut  <= 0;
    FCS_d1_dut  <= 0;
    FCS_d2_dut  <= 0;
    FCS_d3_dut  <= 0;
    FCS_d4_dut  <= 0;

    data_in_ref_d1  <= 0;
    data_in_ref_d2  <= 0;
    data_in_ref_d3  <= 0;
    data_in_ref_d4  <= 0;

    data_read_en_ref <= 0;
    data_read_en_dut <= 0;
    len_read_en_ref <= 0;
    len_read_en_dut <= 0;

    total_len_ref <= 0;
    total_len_dut <= 0;

    total_count_ref <= 0;
    total_count_dut <= 0;

    data_mismatch <= 0;
    capt_first_mismatch <= 0;
    data_capt_ref <= 0;
    data_capt_dut <= 0;
    mismatch_byte_num <= 0;

    fcs_fail_ref <= 0;
    fcs_fail_dut <= 0;

    car_ext_dut <= 0;

    end
  else begin

    // defaults
    FCS_d1_ref <= FCS_d0_ref;
    FCS_d2_ref <= FCS_d1_ref;
    FCS_d3_ref <= FCS_d2_ref;
    FCS_d4_ref <= FCS_d3_ref;

    FCS_d1_dut <= FCS_d0_dut;
    FCS_d2_dut <= FCS_d1_dut;
    FCS_d3_dut <= FCS_d2_dut;
    FCS_d4_dut <= FCS_d3_dut;

    data_in_ref_d1 <= data_in_ref;
    data_in_ref_d2 <= data_in_ref_d1;
    data_in_ref_d3 <= data_in_ref_d2;
    data_in_ref_d4 <= data_in_ref_d3;

    data_read_en_ref <= 0;
    data_read_en_dut <= 0;
    len_read_en_ref <= 0;
    len_read_en_dut <= 0;

    data_mismatch <= 0;

    case(fsm)
      READY:
        begin
        preamb_count_ref  <= 0;
        preamb_count_dut  <= 0;

        payld_count_ref  <= 0;
        payld_count_dut  <= 0;

        dest_add_ref  <= 0;
        dest_add_dut  <= 0;

        src_add_ref  <= 0;
        src_add_dut  <= 0;

        fr_len_ref  <= 0;
        fr_len_dut  <= 0;

        seq_num_ref  <= 0;
        seq_num_dut  <= 0;

        fcs_dut  <= 0;

        FCS_d0_ref  <= 0;
        FCS_d0_dut  <= 0;

        total_count_ref <= 0;
        total_count_dut <= 0;

        data_mismatch <= 0;
        capt_first_mismatch <= 0;
        data_capt_ref <= 0;
        data_capt_dut <= 0;
        mismatch_byte_num <= 0;

        fcs_fail_ref <= 0;
        fcs_fail_dut <= 0;

        car_ext_dut <= 0;

        if (len_words_available_ref > 0) begin
          len_read_en_ref <= 1;
          total_len_ref <= len_ref_fifo_out;
          fsm <= CHECK_DUT_LEN;
        end
        end

      CHECK_DUT_LEN:
        begin

        if (len_words_available_dut > 0) begin
          len_read_en_dut <= 1;
          total_len_dut <= len_dut_fifo_out;

          data_read_en_ref <= 1;

          fsm <= PREAMBLE_REF;
        end

        end

      PREAMBLE_REF:
        begin
        total_count_ref <= total_count_ref + 1;

        if (data_ref_fifo_out == 8'hd5) begin
          data_read_en_ref <= 0;
          data_read_en_dut <= 1;
          fsm <= PREAMBLE_DUT;
        end
        else begin
          data_read_en_ref <= 1;
          preamb_count_ref <= preamb_count_ref + 1;
        end
        end


      PREAMBLE_DUT:
        begin
        total_count_dut <= total_count_dut + 1;
        data_read_en_dut <= 1;

        if (data_dut_fifo_out == 8'hd5) begin
          data_read_en_ref <= 1;
          i <= 1;
          fsm <= DEST_ADD;
        end
        else begin
          preamb_count_dut <= preamb_count_dut + 1;
        end
        end



      DEST_ADD:
        begin
        data_read_en_ref <= ~read_inhibit_ref;
        data_read_en_dut <= ~read_inhibit_dut;

        if (!read_inhibit_ref) begin
          total_count_ref <= total_count_ref + 1;
        end

        if (!read_inhibit_dut) begin
          total_count_dut <= total_count_dut + 1;
        end

        i <= i + 1;
        case (i)
          1: begin dest_add_ref[47:40] <= data_ref_fifo_out; FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out; end
          2: begin dest_add_ref[39:32] <= data_ref_fifo_out; FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out; end
          3: begin dest_add_ref[31:24] <= data_ref_fifo_out; FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out; end
          4: begin dest_add_ref[23:16] <= data_ref_fifo_out; FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out; end
          5: begin dest_add_ref[15:8]  <= data_ref_fifo_out; FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out; end
          6: begin dest_add_ref[7:0]   <= data_ref_fifo_out; FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out; end
          default: dest_add_ref<= dest_add_ref;
        endcase
        case (i)
          1: begin dest_add_dut[47:40] <= data_dut_fifo_out; FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out; end
          2: begin dest_add_dut[39:32] <= data_dut_fifo_out; FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out; end
          3: begin dest_add_dut[31:24] <= data_dut_fifo_out; FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out; end
          4: begin dest_add_dut[23:16] <= data_dut_fifo_out; FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out; end
          5: begin dest_add_dut[15:8]  <= data_dut_fifo_out; FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out; end
          6: begin dest_add_dut[7:0]   <= data_dut_fifo_out; FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out; end
          default: dest_add_dut<= dest_add_dut;
        endcase

        if (i == 6) begin
          i <= 1;
          fsm <= SRC_ADD;
        end
        end

      SRC_ADD:
        begin
        data_read_en_ref <= ~read_inhibit_ref;
        data_read_en_dut <= ~read_inhibit_dut;

        if (!read_inhibit_ref) begin
          total_count_ref <= total_count_ref + 1;
        end

        if (!read_inhibit_dut) begin
          total_count_dut <= total_count_dut + 1;
        end

        i <= i + 1;
        case (i)
          1: begin src_add_ref[47:40] <= data_ref_fifo_out; FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out; end
          2: begin src_add_ref[39:32] <= data_ref_fifo_out; FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out; end
          3: begin src_add_ref[31:24] <= data_ref_fifo_out; FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out; end
          4: begin src_add_ref[23:16] <= data_ref_fifo_out; FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out; end
          5: begin src_add_ref[15:8]  <= data_ref_fifo_out; FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out; end
          6: begin src_add_ref[7:0]   <= data_ref_fifo_out; FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out; end
          default: src_add_ref<= src_add_ref;
        endcase
        case (i)
          1: begin src_add_dut[47:40] <= data_dut_fifo_out; FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out; end
          2: begin src_add_dut[39:32] <= data_dut_fifo_out; FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out; end
          3: begin src_add_dut[31:24] <= data_dut_fifo_out; FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out; end
          4: begin src_add_dut[23:16] <= data_dut_fifo_out; FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out; end
          5: begin src_add_dut[15:8]  <= data_dut_fifo_out; FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out; end
          6: begin src_add_dut[7:0]   <= data_dut_fifo_out; FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out; end
          default: src_add_dut<= src_add_dut;
        endcase
        if (i == 6) begin
          i <= 1;
          fsm <= LEN;
        end
        end

      LEN:
        begin
        data_read_en_ref <= ~read_inhibit_ref;
        data_read_en_dut <= ~read_inhibit_dut;

        if (!read_inhibit_ref) begin
          total_count_ref <= total_count_ref + 1;
        end

        if (!read_inhibit_dut) begin
          total_count_dut <= total_count_dut + 1;
        end

        i <= i + 1;
        case (i)
          1: begin fr_len_ref[15:8]  <= data_ref_fifo_out; FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out; end
          2: begin fr_len_ref[7:0]   <= data_ref_fifo_out; FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out; end
          default: fr_len_ref <= fr_len_ref;
        endcase
        case (i)
          1: begin fr_len_dut[15:8]  <= data_dut_fifo_out; FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out; end
          2: begin fr_len_dut[7:0]   <= data_dut_fifo_out; FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out; end
          default: fr_len_dut <= fr_len_dut;
        endcase
        if (i == 2) begin
          i <= 1;
          fsm <= SEQ_NUM;
        end
        end

      SEQ_NUM:
        begin
        data_read_en_ref <= ~read_inhibit_ref;
        data_read_en_dut <= ~read_inhibit_dut;

        if (!read_inhibit_ref) begin
          total_count_ref <= total_count_ref + 1;
        end

        if (!read_inhibit_dut) begin
          total_count_dut <= total_count_dut + 1;
        end

        seq_num_ref  <= data_ref_fifo_out;
        FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out;
        payld_count_ref <= 2;

        seq_num_dut  <= data_dut_fifo_out;
        FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out;
        payld_count_dut <= 2;

        fsm <= PAYLD;
        end

      PAYLD:
        begin
        data_read_en_ref <= ~read_inhibit_ref;
        data_read_en_dut <= ~read_inhibit_dut;

        if (!read_inhibit_ref) begin
          total_count_ref <= total_count_ref + 1;
        end

        if (!read_inhibit_dut) begin
          total_count_dut <= total_count_dut + 1;
        end

        FCS_d0_ref <= FCS_d0_ref + data_ref_fifo_out;
        FCS_d0_dut <= FCS_d0_dut + data_dut_fifo_out;

        //if (total_count_ref >= (total_len_ref - 5)) begin
        if (payld_count_ref == (fr_len_ref)) begin
          i <= 1;
          fsm <= CHECK_FCS;
        end
        else begin
          payld_count_ref <= payld_count_ref + 1;
          payld_count_dut <= payld_count_dut + 1;
        end

        if (data_ref_fifo_out != data_dut_fifo_out) begin

          if (!capt_first_mismatch) begin
            capt_first_mismatch <= 1;
            data_capt_ref <= data_ref_fifo_out;
            data_capt_dut <= data_dut_fifo_out;
            mismatch_byte_num <= payld_count_ref;
          end

            data_mismatch <= 1;
        end

        end

      CHECK_FCS:
        begin
        if ((i >= 1) && (i <= 3)) begin
          data_read_en_ref <= ~read_inhibit_ref;
          data_read_en_dut <= ~read_inhibit_dut;
        end

        if (!read_inhibit_ref) begin
          total_count_ref <= total_count_ref + 1;
        end

        if (!read_inhibit_dut) begin
          total_count_dut <= total_count_dut + 1;
        end

        case (i)
          1: begin if (FCS_d0_ref[31:24] != data_ref_fifo_out) fcs_fail_ref <= 1; end
          2: begin if (FCS_d0_ref[23:16] != data_ref_fifo_out) fcs_fail_ref <= 1; end
          3: begin if (FCS_d0_ref[15:8]  != data_ref_fifo_out) fcs_fail_ref <= 1; end
          4: begin if (FCS_d0_ref[7:0]   != data_ref_fifo_out) fcs_fail_ref <= 1; end
          default: fcs_fail_ref <= fcs_fail_ref;
        endcase
        case (i)
          1: begin fcs_dut[31:24] <= data_dut_fifo_out; if (FCS_d0_dut[31:24] != data_dut_fifo_out) fcs_fail_dut <= 1; end
          2: begin fcs_dut[23:16] <= data_dut_fifo_out; if (FCS_d0_dut[23:16] != data_dut_fifo_out) fcs_fail_dut <= 1; end
          3: begin fcs_dut[15:8]  <= data_dut_fifo_out; if (FCS_d0_dut[15:8]  != data_dut_fifo_out) fcs_fail_dut <= 1; end
          4: begin fcs_dut[7:0]   <= data_dut_fifo_out; if (FCS_d0_dut[7:0]   != data_dut_fifo_out) fcs_fail_dut <= 1; end
          default: fcs_fail_dut <= fcs_fail_dut;
        endcase

        i <= i + 1;

        if (i == 4) begin
          if ((total_len_dut - total_count_dut) > 1) begin
            data_read_en_dut <= 1;
              fsm <= CHECK_CAR_EXT;
          end
          else begin
              fsm <= SUMMARY;
          end
        end
        end

      CHECK_CAR_EXT:
        begin

        if (!read_inhibit_dut) begin
          total_count_dut <= total_count_dut + 1;
        end

        if ((data_dut_fifo_out == 8'h0f) && (err_dut_fifo_out == 1'b1)) begin
          car_ext_dut <= 1;
        end


        if ((total_len_dut - total_count_dut) > 1) begin
          data_read_en_dut <= 1;
        end
        else begin
            fsm <= SUMMARY;
        end

        end

      SUMMARY:
        begin
        if (dest_add_fail || src_add_fail || fr_len_fail || seq_num_fail || capt_first_mismatch || fcs_fail_dut) begin
          $display("PORT MONITOR: recvd frame : ***** FAILED ***** @ %t", $time);
          if (dest_add_fail) begin
            $display("         expected_dest_addr 0x%0h : actual_dest_addr 0x%0h", dest_add_ref, dest_add_dut);
          end
          if (src_add_fail) begin
            $display("         expected_src_addr 0x%0h : actual_src_addr 0x%0h", src_add_ref, src_add_dut);
          end
          if (fr_len_fail) begin
            $display("         expected_frame_length 0x%0h : actual_frame_length 0x%0h", fr_len_ref, fr_len_dut);
          end
          if (seq_num_fail) begin
            $display("         expected_sequence_number 0x%0h : actual_sequence_number 0x%0h", seq_num_ref, seq_num_dut);
          end
          if (capt_first_mismatch) begin
            $display("         expected_data 0x%0h : actual_data 0x%0h    @ byte_number %d", data_capt_ref, data_capt_dut, mismatch_byte_num);
          end
          if (fcs_fail_dut) begin
            $display("         expected_FCS 0x%0h : actual_FCS 0x%0h", FCS_d0_ref, fcs_dut);
          end
          err_cnt = err_cnt +1;
        end
        else if (car_ext_dut) begin
          $display("\tPORT MONITOR: recvd frame :        GOOD  ---- CARRIER EXTENSION PRESENT ----        @ %t", $time);
        end

        else begin
          $display("\tPORT MONITOR: recvd frame :        GOOD        @ %t", $time);
        end

        //$display("--------------------------------------------------");
        $display("         preamble_size %0d", preamb_count_dut);
        $display("         dest_addr 0x%0h : src_addr 0x%0h", dest_add_dut, src_add_dut);
        $display("         sequence_num %0d : payload_len %0d : FCS 0x%0h ", seq_num_dut, payld_count_dut, FCS_d0_dut);
        $display("                                                  ");

        fsm <= READY;
        end

      default :
        begin
        fsm <= READY;
        end
    endcase
  end
end

always @(*) begin

  if (dest_add_ref == dest_add_dut)
    dest_add_fail <= 0;
  else
    dest_add_fail <= 1;


  if (src_add_ref == src_add_dut)
    src_add_fail <= 0;
  else
    src_add_fail <= 1;


  if (fr_len_ref == fr_len_dut)
    fr_len_fail <= 0;
  else
    fr_len_fail <= 1;


  if (seq_num_ref == seq_num_dut)
    seq_num_fail <= 0;
  else
    seq_num_fail <= 1;

end

// assign FIFO data out
assign len_ref_fifo_out = len_ref_fifo[l_tr];
assign  data_ref_fifo_out = data_ref_fifo [tr];
assign err_ref_fifo_out = err_ref_fifo [tr];

assign len_dut_fifo_out = len_dut_fifo[l_td];
assign  data_dut_fifo_out = data_dut_fifo [td];
assign err_dut_fifo_out = err_dut_fifo [td];

// continuous assignments
assign read_inhibit_ref = (total_count_ref <= total_len_ref) ? 0 : 1;
assign read_inhibit_dut = (total_count_dut <= total_len_dut) ? 0 : 1;

// synopsys translate_off
reg  [(22*8):1] fsm_monitor;
always @(*) begin
   case (fsm)
      READY         : fsm_monitor = "READY";
      CHECK_DUT_LEN : fsm_monitor = "CHECK_DUT_LEN";
      PREAMBLE_REF  : fsm_monitor = "PREAMBLE_REF";
      PREAMBLE_DUT  : fsm_monitor = "PREAMBLE_DUT";
      DEST_ADD      : fsm_monitor = "DEST_ADD";
      SRC_ADD       : fsm_monitor = "SRC_ADD";
      LEN           : fsm_monitor = "LEN";
      SEQ_NUM       : fsm_monitor = "SEQ_NUM";
      PAYLD         : fsm_monitor = "PAYLD";
      CHECK_FCS     : fsm_monitor = "CHECK_FCS";
      CHECK_CAR_EXT : fsm_monitor = "CHECK_CAR_EXT";
      SUMMARY       : fsm_monitor = "SUMMARY";
      default       : fsm_monitor = "***ERROR***";
   endcase
end
// synopsys translate_on
endmodule

// ============================================================================
// ============================================================================

`timescale 1ps/1ps

module tb_mii_monitor (
  input       rst_n,
  input       clk,
  input       GBspeed,
  input [7:0] data_in_ref,
  input       dv_in_ref,
  input       err_in_ref,
  input [7:0] data_in_dut,
  input       dv_in_dut,
  input       err_in_dut
);

wire [16:0] len_ref_pp, len_dut_pp;
wire        len_write_ref_pp, len_write_dut_pp;
wire  [7:0] data_ref_pp, data_dut_pp;
wire        err_ref_pp, data_write_ref_pp;
wire        err_dut_pp, data_write_dut_pp;

tb_port_parser_mii  tb_tst (
  .rst_n (rst_n),
  .clk (clk),
  .GBspeed (GBspeed),
  .enable_in (dv_in_ref),
  .data_in (data_in_ref),
  .err_in (err_in_ref),
  .err_out (err_ref_pp),
  .data_out (data_ref_pp),
  .length_out (len_ref_pp),
  .dat_wr (data_write_ref_pp),
  .len_wr (len_write_ref_pp)
);

tb_port_parser_mii  tb_dut (
  .rst_n (rst_n),
  .clk (clk),
  .GBspeed (GBspeed),
  .enable_in (dv_in_dut),
  .data_in (data_in_dut),
  .err_in (err_in_dut),
  .err_out (err_dut_pp),
  .data_out (data_dut_pp),
  .length_out (len_dut_pp),
  .dat_wr (data_write_dut_pp),
  .len_wr (len_write_dut_pp)
);

tb_port_monitor  tb_port_monitor (
  .rst_n (rst_n),
  .clk (clk),
  .len_in_ref (len_ref_pp),
  .len_write_en_ref (len_write_ref_pp),
  .data_in_ref (data_ref_pp),
  .data_write_en_ref (data_write_ref_pp),
  .err_in_ref (err_ref_pp),
  .len_in_dut (len_dut_pp),
  .len_write_en_dut (len_write_dut_pp),
  .data_in_dut (data_dut_pp),
  .data_write_en_dut (data_write_dut_pp),
  .err_in_dut (err_dut_pp)
);

endmodule
