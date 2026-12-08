onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group reset /tb_rmii_top/u_versa_top/reset_n_i
add wave -noupdate -expand -group clock /tb_rmii_top/u_versa_top/pll_clk_50
add wave -noupdate -expand -group clock /tb_rmii_top/u_versa_top/pll_clk_125
add wave -noupdate -expand -group clock /tb_rmii_top/u_versa_top/rmii_tx_en_o
add wave -noupdate -expand -group clock /tb_rmii_top/u_versa_top/rmii_clk_en_o
add wave -noupdate -expand -group clock /tb_rmii_top/u_versa_top/rmii_ref_clk_i
add wave -noupdate -expand -group apb /tb_rmii_top/u_versa_top/apb_request_o
add wave -noupdate -expand -group apb /tb_rmii_top/u_versa_top/apb_pwrite_i
add wave -noupdate -expand -group apb /tb_rmii_top/u_versa_top/apb_pwdata_i
add wave -noupdate -expand -group apb /tb_rmii_top/u_versa_top/apb_pslverr_o
add wave -noupdate -expand -group apb /tb_rmii_top/u_versa_top/apb_psel_i
add wave -noupdate -expand -group apb /tb_rmii_top/u_versa_top/apb_pready_o
add wave -noupdate -expand -group apb /tb_rmii_top/u_versa_top/apb_prdata_o
add wave -noupdate -expand -group apb /tb_rmii_top/u_versa_top/apb_penable_i
add wave -noupdate -expand -group apb /tb_rmii_top/u_versa_top/apb_paddr_i
add wave -noupdate -expand -group apb /tb_rmii_top/u_versa_top/apb_done
add wave -noupdate -expand -group axi4s /tb_rmii_top/u_versa_top/axis_tx_tvalid_i
add wave -noupdate -expand -group axi4s /tb_rmii_top/u_versa_top/axis_tx_tready_o
add wave -noupdate -expand -group axi4s /tb_rmii_top/u_versa_top/axis_tx_tlast_i
add wave -noupdate -expand -group axi4s /tb_rmii_top/u_versa_top/axis_tx_tkeep_i
add wave -noupdate -expand -group axi4s /tb_rmii_top/u_versa_top/axis_tx_tdata_i
add wave -noupdate -expand -group axi4s /tb_rmii_top/u_versa_top/axis_rx_tvalid_o
add wave -noupdate -expand -group axi4s /tb_rmii_top/u_versa_top/axis_rx_tready_i
add wave -noupdate -expand -group axi4s /tb_rmii_top/u_versa_top/axis_rx_tlast_o
add wave -noupdate -expand -group axi4s /tb_rmii_top/u_versa_top/axis_rx_tdata_o
add wave -noupdate -expand -group rmii /tb_rmii_top/u_versa_top/rmii_txd_o
add wave -noupdate -expand -group rmii /tb_rmii_top/u_versa_top/rmii_rxd_i
add wave -noupdate -expand -group rmii /tb_rmii_top/u_versa_top/rmii_rx_er_i
add wave -noupdate -expand -group rmii /tb_rmii_top/u_versa_top/rmii_rx_crs_dv_i
add wave -noupdate -expand -group PatternGen_check /tb_rmii_top/u_versa_top/patgen_start
add wave -noupdate -expand -group PatternGen_check /tb_rmii_top/u_versa_top/pause_i
add wave -noupdate -expand -group PatternGen_check /tb_rmii_top/u_versa_top/compareFail
add wave -noupdate -expand -group PatternGen_check /tb_rmii_top/u_versa_top/patgen_done
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {269835470420 fs} 0}
quietly wave cursor active 1
configure wave -namecolwidth 383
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
WaveRestoreZoom {0 fs} {296782104260 fs}
