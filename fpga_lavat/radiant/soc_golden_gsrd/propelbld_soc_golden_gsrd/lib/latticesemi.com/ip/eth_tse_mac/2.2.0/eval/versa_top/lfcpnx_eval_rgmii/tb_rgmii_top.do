onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group reset /tb_rgmii_avant_e_versa_top/u_top/resetn_i
add wave -noupdate -expand -group status_feedback /tb_rgmii_avant_e_versa_top/u_top/plllock_o
add wave -noupdate -expand -group status_feedback /tb_rgmii_avant_e_versa_top/u_top/apb_done
add wave -noupdate -expand -group apb /tb_rgmii_avant_e_versa_top/u_top/apb_pready_o
add wave -noupdate -expand -group apb /tb_rgmii_avant_e_versa_top/u_top/apb_prdata_o
add wave -noupdate -expand -group apb /tb_rgmii_avant_e_versa_top/u_top/apb_request_o
add wave -noupdate -expand -group apb /tb_rgmii_avant_e_versa_top/u_top/apb_pwrite_i
add wave -noupdate -expand -group apb /tb_rgmii_avant_e_versa_top/u_top/apb_paddr_i
add wave -noupdate -expand -group apb /tb_rgmii_avant_e_versa_top/u_top/apb_pwdata_i
add wave -noupdate -expand -group apb /tb_rgmii_avant_e_versa_top/u_top/apb_done
add wave -noupdate -expand -group axi4s /tb_rgmii_avant_e_versa_top/u_top/axis_tx_tdata_i
add wave -noupdate -expand -group axi4s /tb_rgmii_avant_e_versa_top/u_top/axis_tx_tready_o
add wave -noupdate -expand -group axi4s /tb_rgmii_avant_e_versa_top/u_top/axis_tx_tvalid_i
add wave -noupdate -expand -group axi4s /tb_rgmii_avant_e_versa_top/u_top/axis_tx_tlast_i
add wave -noupdate -expand -group axi4s /tb_rgmii_avant_e_versa_top/u_top/axis_rx_tdata_o
add wave -noupdate -expand -group axi4s /tb_rgmii_avant_e_versa_top/u_top/axis_rx_tvalid_o
add wave -noupdate -expand -group axi4s /tb_rgmii_avant_e_versa_top/u_top/axis_rx_tlast_o
add wave -noupdate -expand -group axi4s /tb_rgmii_avant_e_versa_top/u_top/axis_rx_tkeep_o
add wave -noupdate -expand -group PatternGen_check /tb_rgmii_avant_e_versa_top/u_top/patgen_start
add wave -noupdate -expand -group PatternGen_check /tb_rgmii_avant_e_versa_top/u_top/pause_gen_o
add wave -noupdate -expand -group PatternGen_check /tb_rgmii_avant_e_versa_top/u_top/patgen_done
add wave -noupdate -expand -group PatternGen_check /tb_rgmii_avant_e_versa_top/u_top/compareFail
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {777707596050 fs} 0}
quietly wave cursor active 1
configure wave -namecolwidth 389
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
WaveRestoreZoom {0 fs} {1210507200020 fs}
