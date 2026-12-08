onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group status /tb_top/u_top/reset_n_i_pad
add wave -noupdate -expand -group status /tb_top/u_top/an_link_ok_o
add wave -noupdate -expand -group status /tb_top/u_top/mr_an_complete_o
add wave -noupdate -expand -group status /tb_top/u_top/tx_an_link_ok_o
add wave -noupdate -expand -group status /tb_top/u_top/rx_pma_rdy_o
add wave -noupdate -expand -group status /tb_top/u_top/tx_pma_rdy_o
add wave -noupdate -expand -group status /tb_top/u_top/usr_clk_ready_o
add wave -noupdate -expand -group serial /tb_top/u_top/pad_rxn_i
add wave -noupdate -expand -group serial /tb_top/u_top/pad_rxp_i
add wave -noupdate -expand -group serial /tb_top/u_top/pad_txn_o
add wave -noupdate -expand -group serial /tb_top/u_top/pad_txp_o
add wave -noupdate -expand -group clocks /tb_top/u_top/pad_refclkn_i
add wave -noupdate -expand -group clocks /tb_top/u_top/pad_refclkp_i
add wave -noupdate -expand -group clocks /tb_top/u_top/sysbus_clk_i
add wave -noupdate -expand -group clocks /tb_top/u_top/clk_125mhz
add wave -noupdate -expand -group clocks /tb_top/u_top/usr_clk_o
add wave -noupdate -expand -group apb /tb_top/u_top/apb_paddr_i
add wave -noupdate -expand -group apb /tb_top/u_top/apb_psel_i
add wave -noupdate -expand -group apb /tb_top/u_top/apb_penable_i
add wave -noupdate -expand -group apb /tb_top/u_top/apb_pwrite_i
add wave -noupdate -expand -group apb /tb_top/u_top/apb_prdata_o
add wave -noupdate -expand -group apb /tb_top/u_top/apb_pwdata_i
add wave -noupdate -expand -group apb /tb_top/u_top/apb_pready_o
add wave -noupdate -expand -group apb /tb_top/u_top/apb_pslverr_o
add wave -noupdate -expand -group apb /tb_top/u_top/apb_done
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_tx_tready_o
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_tx_tvalid_i
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_tx_tlast_i
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_tx_tkeep_i
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_tx_tdata_i
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_rx_tready_i
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_rx_tvalid_o
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_rx_tlast_o
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_rx_tkeep_o
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_rx_tdata_o
add wave -noupdate -expand -group PatternGen_check /tb_top/u_top/start_patgen_i
add wave -noupdate -expand -group PatternGen_check /tb_top/u_top/pause_gen_i
add wave -noupdate -expand -group PatternGen_check /tb_top/u_top/patgen_done_o
add wave -noupdate -expand -group PatternGen_check /tb_top/u_top/patgen_mode_i
add wave -noupdate -expand -group PatternGen_check /tb_top/u_top/cmpfail_o
add wave -noupdate -expand -group sgmii_speed /tb_top/u_top/speed_config_0
add wave -noupdate -expand -group sgmii_speed /tb_top/u_top/speed_config_1
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {243725681750 fs} 0}
quietly wave cursor active 1
configure wave -namecolwidth 418
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 fs} {110 fs}
