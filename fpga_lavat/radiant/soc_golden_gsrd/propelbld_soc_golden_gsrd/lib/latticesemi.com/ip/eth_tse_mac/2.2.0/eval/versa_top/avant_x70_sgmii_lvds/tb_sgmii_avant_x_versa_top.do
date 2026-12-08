onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group reset /tb_top/u_versa_top/reset_n_i
add wave -noupdate -expand -group status_feedback /tb_top/u_versa_top/an_link_ok_o
add wave -noupdate -expand -group status_feedback /tb_top/u_versa_top/apb_done
add wave -noupdate -expand -group clock /tb_top/u_versa_top/clk_i
add wave -noupdate -expand -group clock /tb_top/u_versa_top/usr_clk_o
add wave -noupdate -expand -group clock /tb_top/u_versa_top/sgmii_rx_clk_en_o
add wave -noupdate -expand -group clock /tb_top/u_versa_top/sgmii_tx_clk_en_o
add wave -noupdate -expand -group apb /tb_top/u_versa_top/apb_paddr_i
add wave -noupdate -expand -group apb /tb_top/u_versa_top/apb_penable_i
add wave -noupdate -expand -group apb /tb_top/u_versa_top/apb_prdata_o
add wave -noupdate -expand -group apb /tb_top/u_versa_top/apb_pready_o
add wave -noupdate -expand -group apb /tb_top/u_versa_top/apb_psel_i
add wave -noupdate -expand -group apb /tb_top/u_versa_top/apb_pslverr_o
add wave -noupdate -expand -group apb /tb_top/u_versa_top/apb_pwdata_i
add wave -noupdate -expand -group apb /tb_top/u_versa_top/apb_pwrite_i
add wave -noupdate -expand -group apb /tb_top/u_versa_top/apb_request_o
add wave -noupdate -expand -group axi4s /tb_top/u_versa_top/axis_rx_tdata_o
add wave -noupdate -expand -group axi4s /tb_top/u_versa_top/axis_rx_tkeep_o
add wave -noupdate -expand -group axi4s /tb_top/u_versa_top/axis_rx_tlast_o
add wave -noupdate -expand -group axi4s /tb_top/u_versa_top/axis_rx_tready_i
add wave -noupdate -expand -group axi4s /tb_top/u_versa_top/axis_rx_tvalid_o
add wave -noupdate -expand -group axi4s /tb_top/u_versa_top/axis_tx_tdata_i
add wave -noupdate -expand -group axi4s /tb_top/u_versa_top/axis_tx_tlast_i
add wave -noupdate -expand -group axi4s /tb_top/u_versa_top/axis_tx_tready_o
add wave -noupdate -expand -group axi4s /tb_top/u_versa_top/axis_tx_tvalid_i
add wave -noupdate -expand -group PatternGen_check /tb_top/u_versa_top/start_patgen_i
add wave -noupdate -expand -group PatternGen_check /tb_top/u_versa_top/pause_gen_o
add wave -noupdate -expand -group PatternGen_check /tb_top/u_versa_top/patgen_done_o
add wave -noupdate -expand -group PatternGen_check /tb_top/u_versa_top/cmpfail_o
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
quietly wave cursor active 0
configure wave -namecolwidth 263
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
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ps} {167361629 ps}
