set device "LAV-AT-X70"
set device_int "ap6a400c"
set package "LFG1156"
set package_int "LFG1156"
set speed "3"
set speed_int "3"
set operation "Industrial"
set family "LAV-AT"
set architecture "ap6a00b"
set partnumber "LAV-AT-X70-3LFG1156I"
set WRAPPER_INST "lscc_unified_interconnect_inst"
set TOTAL_EXTMAS_CNT 4
set TOTAL_EXTSLV_CNT 4
set FAMILY "LAV-AT"
set AXI_USER_WIDTH 1
set LARGE_FIFO_MEM_TYPE "LUT"
set SIMULATION_EN 0
set XBAR_MODE 1
set EXT_MAS_AXI_ID_WIDTH 4
set EXT_MAS_MAX_ADDR_WIDTH 32
set EXT_MAS_MAX_DATA_WIDTH 32
set EXT_MAS_PRIORITY_SCHEME 0
set EXT_SLV_AXI_ID_WIDTH 6
set EXT_SLV_MAX_ADDR_WIDTH 32
set EXT_SLV_MAX_DATA_WIDTH 32
set EXT_SLV_MAX_FRAGMENT_CNT 8
set EXT_MAS_ACCESS_TYPE "{2'd2,2'd2,2'd2,2'd2}"
set EXT_MAS_AXI_PROTOCOL  "{1'd0,1'd0,1'd0,1'd0}"
set EXT_MAS_CDC_EN "{1'd1,1'd0,1'd0,1'd1}"
set EXT_MAS_AXI_ADDR_WIDTH "{7'd32,7'd32,7'd32,7'd32}"
set EXT_MAS_AXI_DATA_WIDTH "{11'd32,11'd32,11'd32,11'd32}"
set EXT_MAS_AXI_WR_ACCEPTANCE_LIMIT "{6'd2,6'd2,6'd2,6'd2}"
set EXT_MAS_AXI_RD_ACCEPTANCE_LIMIT "{6'd2,6'd2,6'd2,6'd2}"
set EXT_MAS_AXI_WR_ADDR_DEPTH "{5'd8,5'd0,5'd0,5'd8}"
set EXT_MAS_AXI_RD_ADDR_DEPTH "{5'd8,5'd0,5'd0,5'd8}"
set EXT_MAS_BRESP_FIFO_DEPTH "{5'd8,5'd0,5'd0,5'd8}"
set EXT_MAS_WR_DATA_FIFO_DEPTH "{10'd8,10'd2,10'd2,10'd8}"
set EXT_MAS_RD_DATA_FIFO_DEPTH "{10'd8,10'd0,10'd0,10'd8}"
set EXT_MAS_FIXED_PRIORITY  "{5'd3,5'd2,5'd1,5'd0}"
set EXT_SLV_ACCESS_TYPE "{2'd2,2'd2,2'd2,2'd2}"
set EXT_SLV_AXI_PROTOCOL  "{1'd0,1'd0,1'd0,1'd0}"
set EXT_SLV_CDC_EN "{1'd1,1'd1,1'd1,1'd1}"
set EXT_SLV_AXI_ADDR_WIDTH "{7'd32,7'd32,7'd32,7'd32}"
set EXT_SLV_AXI_DATA_WIDTH "{11'd32,11'd32,11'd32,11'd32}"
set EXT_SLV_AXI_WR_ADDR_DEPTH "{5'd8,5'd8,5'd8,5'd8}"
set EXT_SLV_AXI_RD_ADDR_DEPTH "{5'd8,5'd8,5'd8,5'd8}"
set EXT_SLV_BRESP_FIFO_DEPTH "{5'd8,5'd8,5'd8,5'd8}"
set EXT_SLV_WR_DATA_FIFO_DEPTH "{10'd8,10'd8,10'd8,10'd8}"
set EXT_SLV_RD_DATA_FIFO_DEPTH "{10'd8,10'd8,10'd8,10'd8}"
set  EXT_SLV_FRAGMENT_CNT "{5'd1,5'd1,5'd1,5'd1}"
set EXT_SLV_FRAGMENT_BASE_ADDR "{64'h37000,64'h36000,64'h35000,64'h34000,64'h33000,64'h32000,64'h31000,64'h30000,64'h27000,64'h26000,64'h25000,64'h24000,64'h23000,64'h22000,64'h21000,64'h20000,64'h17000,64'h16000,64'h15000,64'h14000,64'h13000,64'h12000,64'h11000,64'h10000,64'h7000,64'h6000,64'h5000,64'h4000,64'h3000,64'h2000,64'h1000,64'h0}"
set EXT_SLV_FRAGMENT_END_ADDR   "{64'h37fff,64'h36fff,64'h35fff,64'h34fff,64'h33fff,64'h32fff,64'h31fff,64'h30fff,64'h27fff,64'h26fff,64'h25fff,64'h24fff,64'h23fff,64'h22fff,64'h21fff,64'h20fff,64'h17fff,64'h16fff,64'h15fff,64'h14fff,64'h13fff,64'h12fff,64'h11fff,64'h10fff,64'h7fff,64'h6fff,64'h5fff,64'h4fff,64'h3fff,64'h2fff,64'h1fff,64'hfff}"


# function grep parameter set true or false
proc parameter_enable {parameter} {
    foreach item $parameter {
        if {[regexp {1'd1} $item]} {
            return true
        }
    }
    return false
}

# function grep parameter value
proc parameter_value {parameter} {
    regsub -all {\{|\}} $parameter "" cleaned
    set items [split $cleaned ","]
    set values ""

    foreach item $items {
        # Match any digit prefix like 7'd or 6'd and capture the number
        if {[regexp {(\d+)'d(\d+)} $item -> width value]} {
            append values "$value "
        }
    }
    return $values
}

# Check each part MAS CDC
set MAS_CDC_ENABLE_TRUE [parameter_enable $EXT_MAS_CDC_EN]


# Check each part SLV CDC
set SLV_CDC_ENABLE_TRUE [parameter_enable $EXT_SLV_CDC_EN]


# Check each WR ACCEPTANCE
set WR_ACCEPTANCE_LIMIT_EANBLE false
foreach value [parameter_value $EXT_MAS_AXI_WR_ACCEPTANCE_LIMIT]  {
    if {$value >2} {
        set WR_ACCEPTANCE_LIMIT_EANBLE true
        break
    }
}

# Check each SLV RD FIFO
set SLV_RD_DATA_FIFO_DEPTH_2 false
foreach value [parameter_value $EXT_SLV_RD_DATA_FIFO_DEPTH]  {
    if {$value == 2} {
        set SLV_RD_DATA_FIFO_DEPTH_2 true
        break
    }
}

# Set each data width max delay
set max_delay 6.5
foreach value [parameter_value $EXT_MAS_AXI_DATA_WIDTH]  {
    if {$value >= 128} {
        set max_delay 10
        break
    }
}

# extract speed
regexp {^(\d+)_} $speed match speed_number

