set device_name lfcpnx_versa_rmii
set script_path [file normalize [info script]]
set path_parts [split $script_path "/"]
set len [llength $path_parts]
set path_index [expr {$len - 5}]
set eth_ip_name [lindex $path_parts $path_index]

prj_add_source "$eth_ip_name/eval/versa_top/$device_name/tb_rmii_top.v" "$eth_ip_name/eval/versa_top/$device_name/rmii_top.v"
prj_add_source "$eth_ip_name/eval/versa_top/$device_name/cpnx_rmii.pdc"
prj_syn_sim_source -src "$eth_ip_name/eval/versa_top/$device_name/tb_rmii_top.v" SimulateOnly

unset device_name script_path path_parts len path_index eth_ip_name
