onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group reset /tb_top/u_top/reset_n_i
add wave -noupdate -expand -group clocks /tb_top/u_top/usr_clk_o
add wave -noupdate -expand -group clocks /tb_top/u_top/sgmii_tx_clk_en_o
add wave -noupdate -expand -group clocks /tb_top/u_top/sgmii_rx_clk_en_o
add wave -noupdate -expand -group clocks /tb_top/u_top/pllclk_125
add wave -noupdate -expand -group apb /tb_top/u_top/apb_request_o
add wave -noupdate -expand -group apb /tb_top/u_top/apb_pwrite_i
add wave -noupdate -expand -group apb /tb_top/u_top/apb_pwdata_i
add wave -noupdate -expand -group apb /tb_top/u_top/apb_pslverr_o
add wave -noupdate -expand -group apb /tb_top/u_top/apb_psel_i
add wave -noupdate -expand -group apb /tb_top/u_top/apb_pready_o
add wave -noupdate -expand -group apb /tb_top/u_top/apb_prdata_o
add wave -noupdate -expand -group apb /tb_top/u_top/apb_penable_i
add wave -noupdate -expand -group apb /tb_top/u_top/apb_paddr_i
add wave -noupdate -expand -group apb /tb_top/u_top/apb_done
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_tx_tvalid_i
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_tx_tready_o
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_tx_tlast_i
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_tx_tdata_i
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_rx_tvalid_o
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_rx_tready_i
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_rx_tlast_o
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_rx_tkeep_o
add wave -noupdate -expand -group axi4s /tb_top/u_top/axis_rx_tdata_o
add wave -noupdate -expand -group PatternGen_check /tb_top/u_top/pause_i
add wave -noupdate -expand -group PatternGen_check /tb_top/u_top/patgen_done_o
add wave -noupdate -expand -group PatternGen_check /tb_top/u_top/cmpfail_o
add wave -noupdate -expand -group PatternGen_check /tb_top/u_top/start_patgen_i
add wave -noupdate -expand -group sgmii_speed /tb_top/u_top/speed_config_0
add wave -noupdate -expand -group sgmii_speed /tb_top/u_top/speed_config_1
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {25466239500 fs} 0}
quietly wave cursor active 1
configure wave -namecolwidth 256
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
configure wave -timelineunits fs
update
WaveRestoreZoom {0 fs} {55384612290 fs}
