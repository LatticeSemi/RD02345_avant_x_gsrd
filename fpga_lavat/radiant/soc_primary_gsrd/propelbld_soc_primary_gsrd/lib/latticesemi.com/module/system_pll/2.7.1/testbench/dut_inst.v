    system_pll u_system_pll(.rstn_i(rstn_i),
        .clki_i(clki_i),
        .lock_o(lock_o),
        .clkop_o(clkop_o),
        .clkos_o(clkos_o),
        .clkos2_o(clkos2_o),
        .clkos3_o(clkos3_o));
