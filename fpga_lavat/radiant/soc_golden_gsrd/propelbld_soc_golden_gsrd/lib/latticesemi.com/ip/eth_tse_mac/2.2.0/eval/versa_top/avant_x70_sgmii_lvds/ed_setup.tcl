set device_name avant_x70_sgmii_lvds
set script_path [file normalize [info script]]
set path_parts [split $script_path "/"]
set len [llength $path_parts]
set path_index [expr {$len - 5}]
set eth_ip_name [lindex $path_parts $path_index]

prj_add_source "$eth_ip_name/eval/versa_top/$device_name/tb_sgmii_avant_x_versa_top.v" "$eth_ip_name/eval/versa_top/$device_name/sgmii_avant_x_versa_top.v"
prj_add_source "$eth_ip_name/eval/versa_top/$device_name/sgmii_avant_x_versa.pdc"
prj_syn_sim_source -src "$eth_ip_name/eval/versa_top/$device_name/tb_sgmii_avant_x_versa_top.v" SimulateOnly

unset device_name script_path path_parts len path_index eth_ip_name
