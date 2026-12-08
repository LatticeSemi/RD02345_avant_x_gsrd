component system_uni_ic is
    port(
        axi_aclk_i: in std_logic;
        axi_aresetn_i: in std_logic;
        axi_S03_aclk_i: in std_logic_vector(0 to 0);
        axi_S03_aresetn_i: in std_logic_vector(0 to 0);
        axi_S00_aclk_i: in std_logic_vector(0 to 0);
        axi_S00_aresetn_i: in std_logic_vector(0 to 0);
        axi_S03_awvalid_i: in std_logic_vector(0 to 0);
        axi_S03_awid_i: in std_logic_vector(3 downto 0);
        axi_S03_awaddr_i: in std_logic_vector(31 downto 0);
        axi_S03_awlen_i: in std_logic_vector(7 downto 0);
        axi_S03_awsize_i: in std_logic_vector(2 downto 0);
        axi_S03_awburst_i: in std_logic_vector(1 downto 0);
        axi_S03_awlock_i: in std_logic_vector(0 to 0);
        axi_S03_awcache_i: in std_logic_vector(3 downto 0);
        axi_S03_awprot_i: in std_logic_vector(2 downto 0);
        axi_S03_awqos_i: in std_logic_vector(3 downto 0);
        axi_S03_awregion_i: in std_logic_vector(3 downto 0);
        axi_S03_awuser_i: in std_logic_vector(0 to 0);
        axi_S03_awready_o: out std_logic_vector(0 to 0);
        axi_S03_wvalid_i: in std_logic_vector(0 to 0);
        axi_S03_wdata_i: in std_logic_vector(31 downto 0);
        axi_S03_wstrb_i: in std_logic_vector(3 downto 0);
        axi_S03_wlast_i: in std_logic_vector(0 to 0);
        axi_S03_wuser_i: in std_logic_vector(0 to 0);
        axi_S03_wready_o: out std_logic_vector(0 to 0);
        axi_S03_bready_i: in std_logic_vector(0 to 0);
        axi_S03_bvalid_o: out std_logic_vector(0 to 0);
        axi_S03_bid_o: out std_logic_vector(3 downto 0);
        axi_S03_bresp_o: out std_logic_vector(1 downto 0);
        axi_S03_buser_o: out std_logic_vector(0 to 0);
        axi_S03_arvalid_i: in std_logic_vector(0 to 0);
        axi_S03_arid_i: in std_logic_vector(3 downto 0);
        axi_S03_araddr_i: in std_logic_vector(31 downto 0);
        axi_S03_arlen_i: in std_logic_vector(7 downto 0);
        axi_S03_arsize_i: in std_logic_vector(2 downto 0);
        axi_S03_arburst_i: in std_logic_vector(1 downto 0);
        axi_S03_arlock_i: in std_logic_vector(0 to 0);
        axi_S03_arcache_i: in std_logic_vector(3 downto 0);
        axi_S03_arprot_i: in std_logic_vector(2 downto 0);
        axi_S03_arqos_i: in std_logic_vector(3 downto 0);
        axi_S03_arregion_i: in std_logic_vector(3 downto 0);
        axi_S03_aruser_i: in std_logic_vector(0 to 0);
        axi_S03_arready_o: out std_logic_vector(0 to 0);
        axi_S03_rready_i: in std_logic_vector(0 to 0);
        axi_S03_rvalid_o: out std_logic_vector(0 to 0);
        axi_S03_rid_o: out std_logic_vector(3 downto 0);
        axi_S03_rdata_o: out std_logic_vector(31 downto 0);
        axi_S03_rresp_o: out std_logic_vector(1 downto 0);
        axi_S03_rlast_o: out std_logic_vector(0 to 0);
        axi_S03_ruser_o: out std_logic_vector(0 to 0);
        axi_S02_awvalid_i: in std_logic_vector(0 to 0);
        axi_S02_awid_i: in std_logic_vector(3 downto 0);
        axi_S02_awaddr_i: in std_logic_vector(31 downto 0);
        axi_S02_awlen_i: in std_logic_vector(7 downto 0);
        axi_S02_awsize_i: in std_logic_vector(2 downto 0);
        axi_S02_awburst_i: in std_logic_vector(1 downto 0);
        axi_S02_awlock_i: in std_logic_vector(0 to 0);
        axi_S02_awcache_i: in std_logic_vector(3 downto 0);
        axi_S02_awprot_i: in std_logic_vector(2 downto 0);
        axi_S02_awqos_i: in std_logic_vector(3 downto 0);
        axi_S02_awregion_i: in std_logic_vector(3 downto 0);
        axi_S02_awuser_i: in std_logic_vector(0 to 0);
        axi_S02_awready_o: out std_logic_vector(0 to 0);
        axi_S02_wvalid_i: in std_logic_vector(0 to 0);
        axi_S02_wdata_i: in std_logic_vector(31 downto 0);
        axi_S02_wstrb_i: in std_logic_vector(3 downto 0);
        axi_S02_wlast_i: in std_logic_vector(0 to 0);
        axi_S02_wuser_i: in std_logic_vector(0 to 0);
        axi_S02_wready_o: out std_logic_vector(0 to 0);
        axi_S02_bready_i: in std_logic_vector(0 to 0);
        axi_S02_bvalid_o: out std_logic_vector(0 to 0);
        axi_S02_bid_o: out std_logic_vector(3 downto 0);
        axi_S02_bresp_o: out std_logic_vector(1 downto 0);
        axi_S02_buser_o: out std_logic_vector(0 to 0);
        axi_S02_arvalid_i: in std_logic_vector(0 to 0);
        axi_S02_arid_i: in std_logic_vector(3 downto 0);
        axi_S02_araddr_i: in std_logic_vector(31 downto 0);
        axi_S02_arlen_i: in std_logic_vector(7 downto 0);
        axi_S02_arsize_i: in std_logic_vector(2 downto 0);
        axi_S02_arburst_i: in std_logic_vector(1 downto 0);
        axi_S02_arlock_i: in std_logic_vector(0 to 0);
        axi_S02_arcache_i: in std_logic_vector(3 downto 0);
        axi_S02_arprot_i: in std_logic_vector(2 downto 0);
        axi_S02_arqos_i: in std_logic_vector(3 downto 0);
        axi_S02_arregion_i: in std_logic_vector(3 downto 0);
        axi_S02_aruser_i: in std_logic_vector(0 to 0);
        axi_S02_arready_o: out std_logic_vector(0 to 0);
        axi_S02_rready_i: in std_logic_vector(0 to 0);
        axi_S02_rvalid_o: out std_logic_vector(0 to 0);
        axi_S02_rid_o: out std_logic_vector(3 downto 0);
        axi_S02_rdata_o: out std_logic_vector(31 downto 0);
        axi_S02_rresp_o: out std_logic_vector(1 downto 0);
        axi_S02_rlast_o: out std_logic_vector(0 to 0);
        axi_S02_ruser_o: out std_logic_vector(0 to 0);
        axi_S01_awvalid_i: in std_logic_vector(0 to 0);
        axi_S01_awid_i: in std_logic_vector(3 downto 0);
        axi_S01_awaddr_i: in std_logic_vector(31 downto 0);
        axi_S01_awlen_i: in std_logic_vector(7 downto 0);
        axi_S01_awsize_i: in std_logic_vector(2 downto 0);
        axi_S01_awburst_i: in std_logic_vector(1 downto 0);
        axi_S01_awlock_i: in std_logic_vector(0 to 0);
        axi_S01_awcache_i: in std_logic_vector(3 downto 0);
        axi_S01_awprot_i: in std_logic_vector(2 downto 0);
        axi_S01_awqos_i: in std_logic_vector(3 downto 0);
        axi_S01_awregion_i: in std_logic_vector(3 downto 0);
        axi_S01_awuser_i: in std_logic_vector(0 to 0);
        axi_S01_awready_o: out std_logic_vector(0 to 0);
        axi_S01_wvalid_i: in std_logic_vector(0 to 0);
        axi_S01_wdata_i: in std_logic_vector(31 downto 0);
        axi_S01_wstrb_i: in std_logic_vector(3 downto 0);
        axi_S01_wlast_i: in std_logic_vector(0 to 0);
        axi_S01_wuser_i: in std_logic_vector(0 to 0);
        axi_S01_wready_o: out std_logic_vector(0 to 0);
        axi_S01_bready_i: in std_logic_vector(0 to 0);
        axi_S01_bvalid_o: out std_logic_vector(0 to 0);
        axi_S01_bid_o: out std_logic_vector(3 downto 0);
        axi_S01_bresp_o: out std_logic_vector(1 downto 0);
        axi_S01_buser_o: out std_logic_vector(0 to 0);
        axi_S01_arvalid_i: in std_logic_vector(0 to 0);
        axi_S01_arid_i: in std_logic_vector(3 downto 0);
        axi_S01_araddr_i: in std_logic_vector(31 downto 0);
        axi_S01_arlen_i: in std_logic_vector(7 downto 0);
        axi_S01_arsize_i: in std_logic_vector(2 downto 0);
        axi_S01_arburst_i: in std_logic_vector(1 downto 0);
        axi_S01_arlock_i: in std_logic_vector(0 to 0);
        axi_S01_arcache_i: in std_logic_vector(3 downto 0);
        axi_S01_arprot_i: in std_logic_vector(2 downto 0);
        axi_S01_arqos_i: in std_logic_vector(3 downto 0);
        axi_S01_arregion_i: in std_logic_vector(3 downto 0);
        axi_S01_aruser_i: in std_logic_vector(0 to 0);
        axi_S01_arready_o: out std_logic_vector(0 to 0);
        axi_S01_rready_i: in std_logic_vector(0 to 0);
        axi_S01_rvalid_o: out std_logic_vector(0 to 0);
        axi_S01_rid_o: out std_logic_vector(3 downto 0);
        axi_S01_rdata_o: out std_logic_vector(31 downto 0);
        axi_S01_rresp_o: out std_logic_vector(1 downto 0);
        axi_S01_rlast_o: out std_logic_vector(0 to 0);
        axi_S01_ruser_o: out std_logic_vector(0 to 0);
        axi_S00_awvalid_i: in std_logic_vector(0 to 0);
        axi_S00_awid_i: in std_logic_vector(3 downto 0);
        axi_S00_awaddr_i: in std_logic_vector(31 downto 0);
        axi_S00_awlen_i: in std_logic_vector(7 downto 0);
        axi_S00_awsize_i: in std_logic_vector(2 downto 0);
        axi_S00_awburst_i: in std_logic_vector(1 downto 0);
        axi_S00_awlock_i: in std_logic_vector(0 to 0);
        axi_S00_awcache_i: in std_logic_vector(3 downto 0);
        axi_S00_awprot_i: in std_logic_vector(2 downto 0);
        axi_S00_awqos_i: in std_logic_vector(3 downto 0);
        axi_S00_awregion_i: in std_logic_vector(3 downto 0);
        axi_S00_awuser_i: in std_logic_vector(0 to 0);
        axi_S00_awready_o: out std_logic_vector(0 to 0);
        axi_S00_wvalid_i: in std_logic_vector(0 to 0);
        axi_S00_wdata_i: in std_logic_vector(31 downto 0);
        axi_S00_wstrb_i: in std_logic_vector(3 downto 0);
        axi_S00_wlast_i: in std_logic_vector(0 to 0);
        axi_S00_wuser_i: in std_logic_vector(0 to 0);
        axi_S00_wready_o: out std_logic_vector(0 to 0);
        axi_S00_bready_i: in std_logic_vector(0 to 0);
        axi_S00_bvalid_o: out std_logic_vector(0 to 0);
        axi_S00_bid_o: out std_logic_vector(3 downto 0);
        axi_S00_bresp_o: out std_logic_vector(1 downto 0);
        axi_S00_buser_o: out std_logic_vector(0 to 0);
        axi_S00_arvalid_i: in std_logic_vector(0 to 0);
        axi_S00_arid_i: in std_logic_vector(3 downto 0);
        axi_S00_araddr_i: in std_logic_vector(31 downto 0);
        axi_S00_arlen_i: in std_logic_vector(7 downto 0);
        axi_S00_arsize_i: in std_logic_vector(2 downto 0);
        axi_S00_arburst_i: in std_logic_vector(1 downto 0);
        axi_S00_arlock_i: in std_logic_vector(0 to 0);
        axi_S00_arcache_i: in std_logic_vector(3 downto 0);
        axi_S00_arprot_i: in std_logic_vector(2 downto 0);
        axi_S00_arqos_i: in std_logic_vector(3 downto 0);
        axi_S00_arregion_i: in std_logic_vector(3 downto 0);
        axi_S00_aruser_i: in std_logic_vector(0 to 0);
        axi_S00_arready_o: out std_logic_vector(0 to 0);
        axi_S00_rready_i: in std_logic_vector(0 to 0);
        axi_S00_rvalid_o: out std_logic_vector(0 to 0);
        axi_S00_rid_o: out std_logic_vector(3 downto 0);
        axi_S00_rdata_o: out std_logic_vector(31 downto 0);
        axi_S00_rresp_o: out std_logic_vector(1 downto 0);
        axi_S00_rlast_o: out std_logic_vector(0 to 0);
        axi_S00_ruser_o: out std_logic_vector(0 to 0);
        axi_M03_aclk_i: in std_logic_vector(0 to 0);
        axi_M03_aresetn_i: in std_logic_vector(0 to 0);
        axi_M02_aclk_i: in std_logic_vector(0 to 0);
        axi_M02_aresetn_i: in std_logic_vector(0 to 0);
        axi_M01_aclk_i: in std_logic_vector(0 to 0);
        axi_M01_aresetn_i: in std_logic_vector(0 to 0);
        axi_M00_aclk_i: in std_logic_vector(0 to 0);
        axi_M00_aresetn_i: in std_logic_vector(0 to 0);
        axi_M03_awvalid_o: out std_logic_vector(0 to 0);
        axi_M03_awid_o: out std_logic_vector(5 downto 0);
        axi_M03_awaddr_o: out std_logic_vector(31 downto 0);
        axi_M03_awlen_o: out std_logic_vector(7 downto 0);
        axi_M03_awsize_o: out std_logic_vector(2 downto 0);
        axi_M03_awburst_o: out std_logic_vector(1 downto 0);
        axi_M03_awlock_o: out std_logic_vector(0 to 0);
        axi_M03_awcache_o: out std_logic_vector(3 downto 0);
        axi_M03_awprot_o: out std_logic_vector(2 downto 0);
        axi_M03_awqos_o: out std_logic_vector(3 downto 0);
        axi_M03_awregion_o: out std_logic_vector(3 downto 0);
        axi_M03_awuser_o: out std_logic_vector(0 to 0);
        axi_M03_awready_i: in std_logic_vector(0 to 0);
        axi_M03_wvalid_o: out std_logic_vector(0 to 0);
        axi_M03_wdata_o: out std_logic_vector(31 downto 0);
        axi_M03_wstrb_o: out std_logic_vector(3 downto 0);
        axi_M03_wlast_o: out std_logic_vector(0 to 0);
        axi_M03_wuser_o: out std_logic_vector(0 to 0);
        axi_M03_wready_i: in std_logic_vector(0 to 0);
        axi_M03_bvalid_i: in std_logic_vector(0 to 0);
        axi_M03_bid_i: in std_logic_vector(5 downto 0);
        axi_M03_bresp_i: in std_logic_vector(1 downto 0);
        axi_M03_buser_i: in std_logic_vector(0 to 0);
        axi_M03_bready_o: out std_logic_vector(0 to 0);
        axi_M03_arvalid_o: out std_logic_vector(0 to 0);
        axi_M03_arid_o: out std_logic_vector(5 downto 0);
        axi_M03_araddr_o: out std_logic_vector(31 downto 0);
        axi_M03_arlen_o: out std_logic_vector(7 downto 0);
        axi_M03_arsize_o: out std_logic_vector(2 downto 0);
        axi_M03_arburst_o: out std_logic_vector(1 downto 0);
        axi_M03_arlock_o: out std_logic_vector(0 to 0);
        axi_M03_arcache_o: out std_logic_vector(3 downto 0);
        axi_M03_arprot_o: out std_logic_vector(2 downto 0);
        axi_M03_arqos_o: out std_logic_vector(3 downto 0);
        axi_M03_arregion_o: out std_logic_vector(3 downto 0);
        axi_M03_aruser_o: out std_logic_vector(0 to 0);
        axi_M03_arready_i: in std_logic_vector(0 to 0);
        axi_M03_rvalid_i: in std_logic_vector(0 to 0);
        axi_M03_rid_i: in std_logic_vector(5 downto 0);
        axi_M03_rdata_i: in std_logic_vector(31 downto 0);
        axi_M03_rresp_i: in std_logic_vector(1 downto 0);
        axi_M03_rlast_i: in std_logic_vector(0 to 0);
        axi_M03_ruser_i: in std_logic_vector(0 to 0);
        axi_M03_rready_o: out std_logic_vector(0 to 0);
        axi_M02_awvalid_o: out std_logic_vector(0 to 0);
        axi_M02_awid_o: out std_logic_vector(5 downto 0);
        axi_M02_awaddr_o: out std_logic_vector(31 downto 0);
        axi_M02_awlen_o: out std_logic_vector(7 downto 0);
        axi_M02_awsize_o: out std_logic_vector(2 downto 0);
        axi_M02_awburst_o: out std_logic_vector(1 downto 0);
        axi_M02_awlock_o: out std_logic_vector(0 to 0);
        axi_M02_awcache_o: out std_logic_vector(3 downto 0);
        axi_M02_awprot_o: out std_logic_vector(2 downto 0);
        axi_M02_awqos_o: out std_logic_vector(3 downto 0);
        axi_M02_awregion_o: out std_logic_vector(3 downto 0);
        axi_M02_awuser_o: out std_logic_vector(0 to 0);
        axi_M02_awready_i: in std_logic_vector(0 to 0);
        axi_M02_wvalid_o: out std_logic_vector(0 to 0);
        axi_M02_wdata_o: out std_logic_vector(31 downto 0);
        axi_M02_wstrb_o: out std_logic_vector(3 downto 0);
        axi_M02_wlast_o: out std_logic_vector(0 to 0);
        axi_M02_wuser_o: out std_logic_vector(0 to 0);
        axi_M02_wready_i: in std_logic_vector(0 to 0);
        axi_M02_bvalid_i: in std_logic_vector(0 to 0);
        axi_M02_bid_i: in std_logic_vector(5 downto 0);
        axi_M02_bresp_i: in std_logic_vector(1 downto 0);
        axi_M02_buser_i: in std_logic_vector(0 to 0);
        axi_M02_bready_o: out std_logic_vector(0 to 0);
        axi_M02_arvalid_o: out std_logic_vector(0 to 0);
        axi_M02_arid_o: out std_logic_vector(5 downto 0);
        axi_M02_araddr_o: out std_logic_vector(31 downto 0);
        axi_M02_arlen_o: out std_logic_vector(7 downto 0);
        axi_M02_arsize_o: out std_logic_vector(2 downto 0);
        axi_M02_arburst_o: out std_logic_vector(1 downto 0);
        axi_M02_arlock_o: out std_logic_vector(0 to 0);
        axi_M02_arcache_o: out std_logic_vector(3 downto 0);
        axi_M02_arprot_o: out std_logic_vector(2 downto 0);
        axi_M02_arqos_o: out std_logic_vector(3 downto 0);
        axi_M02_arregion_o: out std_logic_vector(3 downto 0);
        axi_M02_aruser_o: out std_logic_vector(0 to 0);
        axi_M02_arready_i: in std_logic_vector(0 to 0);
        axi_M02_rvalid_i: in std_logic_vector(0 to 0);
        axi_M02_rid_i: in std_logic_vector(5 downto 0);
        axi_M02_rdata_i: in std_logic_vector(31 downto 0);
        axi_M02_rresp_i: in std_logic_vector(1 downto 0);
        axi_M02_rlast_i: in std_logic_vector(0 to 0);
        axi_M02_ruser_i: in std_logic_vector(0 to 0);
        axi_M02_rready_o: out std_logic_vector(0 to 0);
        axi_M01_awvalid_o: out std_logic_vector(0 to 0);
        axi_M01_awid_o: out std_logic_vector(5 downto 0);
        axi_M01_awaddr_o: out std_logic_vector(31 downto 0);
        axi_M01_awlen_o: out std_logic_vector(7 downto 0);
        axi_M01_awsize_o: out std_logic_vector(2 downto 0);
        axi_M01_awburst_o: out std_logic_vector(1 downto 0);
        axi_M01_awlock_o: out std_logic_vector(0 to 0);
        axi_M01_awcache_o: out std_logic_vector(3 downto 0);
        axi_M01_awprot_o: out std_logic_vector(2 downto 0);
        axi_M01_awqos_o: out std_logic_vector(3 downto 0);
        axi_M01_awregion_o: out std_logic_vector(3 downto 0);
        axi_M01_awuser_o: out std_logic_vector(0 to 0);
        axi_M01_awready_i: in std_logic_vector(0 to 0);
        axi_M01_wvalid_o: out std_logic_vector(0 to 0);
        axi_M01_wdata_o: out std_logic_vector(31 downto 0);
        axi_M01_wstrb_o: out std_logic_vector(3 downto 0);
        axi_M01_wlast_o: out std_logic_vector(0 to 0);
        axi_M01_wuser_o: out std_logic_vector(0 to 0);
        axi_M01_wready_i: in std_logic_vector(0 to 0);
        axi_M01_bvalid_i: in std_logic_vector(0 to 0);
        axi_M01_bid_i: in std_logic_vector(5 downto 0);
        axi_M01_bresp_i: in std_logic_vector(1 downto 0);
        axi_M01_buser_i: in std_logic_vector(0 to 0);
        axi_M01_bready_o: out std_logic_vector(0 to 0);
        axi_M01_arvalid_o: out std_logic_vector(0 to 0);
        axi_M01_arid_o: out std_logic_vector(5 downto 0);
        axi_M01_araddr_o: out std_logic_vector(31 downto 0);
        axi_M01_arlen_o: out std_logic_vector(7 downto 0);
        axi_M01_arsize_o: out std_logic_vector(2 downto 0);
        axi_M01_arburst_o: out std_logic_vector(1 downto 0);
        axi_M01_arlock_o: out std_logic_vector(0 to 0);
        axi_M01_arcache_o: out std_logic_vector(3 downto 0);
        axi_M01_arprot_o: out std_logic_vector(2 downto 0);
        axi_M01_arqos_o: out std_logic_vector(3 downto 0);
        axi_M01_arregion_o: out std_logic_vector(3 downto 0);
        axi_M01_aruser_o: out std_logic_vector(0 to 0);
        axi_M01_arready_i: in std_logic_vector(0 to 0);
        axi_M01_rvalid_i: in std_logic_vector(0 to 0);
        axi_M01_rid_i: in std_logic_vector(5 downto 0);
        axi_M01_rdata_i: in std_logic_vector(31 downto 0);
        axi_M01_rresp_i: in std_logic_vector(1 downto 0);
        axi_M01_rlast_i: in std_logic_vector(0 to 0);
        axi_M01_ruser_i: in std_logic_vector(0 to 0);
        axi_M01_rready_o: out std_logic_vector(0 to 0);
        axi_M00_awvalid_o: out std_logic_vector(0 to 0);
        axi_M00_awid_o: out std_logic_vector(5 downto 0);
        axi_M00_awaddr_o: out std_logic_vector(31 downto 0);
        axi_M00_awlen_o: out std_logic_vector(7 downto 0);
        axi_M00_awsize_o: out std_logic_vector(2 downto 0);
        axi_M00_awburst_o: out std_logic_vector(1 downto 0);
        axi_M00_awlock_o: out std_logic_vector(0 to 0);
        axi_M00_awcache_o: out std_logic_vector(3 downto 0);
        axi_M00_awprot_o: out std_logic_vector(2 downto 0);
        axi_M00_awqos_o: out std_logic_vector(3 downto 0);
        axi_M00_awregion_o: out std_logic_vector(3 downto 0);
        axi_M00_awuser_o: out std_logic_vector(0 to 0);
        axi_M00_awready_i: in std_logic_vector(0 to 0);
        axi_M00_wvalid_o: out std_logic_vector(0 to 0);
        axi_M00_wdata_o: out std_logic_vector(31 downto 0);
        axi_M00_wstrb_o: out std_logic_vector(3 downto 0);
        axi_M00_wlast_o: out std_logic_vector(0 to 0);
        axi_M00_wuser_o: out std_logic_vector(0 to 0);
        axi_M00_wready_i: in std_logic_vector(0 to 0);
        axi_M00_bvalid_i: in std_logic_vector(0 to 0);
        axi_M00_bid_i: in std_logic_vector(5 downto 0);
        axi_M00_bresp_i: in std_logic_vector(1 downto 0);
        axi_M00_buser_i: in std_logic_vector(0 to 0);
        axi_M00_bready_o: out std_logic_vector(0 to 0);
        axi_M00_arvalid_o: out std_logic_vector(0 to 0);
        axi_M00_arid_o: out std_logic_vector(5 downto 0);
        axi_M00_araddr_o: out std_logic_vector(31 downto 0);
        axi_M00_arlen_o: out std_logic_vector(7 downto 0);
        axi_M00_arsize_o: out std_logic_vector(2 downto 0);
        axi_M00_arburst_o: out std_logic_vector(1 downto 0);
        axi_M00_arlock_o: out std_logic_vector(0 to 0);
        axi_M00_arcache_o: out std_logic_vector(3 downto 0);
        axi_M00_arprot_o: out std_logic_vector(2 downto 0);
        axi_M00_arqos_o: out std_logic_vector(3 downto 0);
        axi_M00_arregion_o: out std_logic_vector(3 downto 0);
        axi_M00_aruser_o: out std_logic_vector(0 to 0);
        axi_M00_arready_i: in std_logic_vector(0 to 0);
        axi_M00_rvalid_i: in std_logic_vector(0 to 0);
        axi_M00_rid_i: in std_logic_vector(5 downto 0);
        axi_M00_rdata_i: in std_logic_vector(31 downto 0);
        axi_M00_rresp_i: in std_logic_vector(1 downto 0);
        axi_M00_rlast_i: in std_logic_vector(0 to 0);
        axi_M00_ruser_i: in std_logic_vector(0 to 0);
        axi_M00_rready_o: out std_logic_vector(0 to 0)
    );
end component;

__: system_uni_ic port map(
    axi_aclk_i=>,
    axi_aresetn_i=>,
    axi_S03_aclk_i=>,
    axi_S03_aresetn_i=>,
    axi_S00_aclk_i=>,
    axi_S00_aresetn_i=>,
    axi_S03_awvalid_i=>,
    axi_S03_awid_i=>,
    axi_S03_awaddr_i=>,
    axi_S03_awlen_i=>,
    axi_S03_awsize_i=>,
    axi_S03_awburst_i=>,
    axi_S03_awlock_i=>,
    axi_S03_awcache_i=>,
    axi_S03_awprot_i=>,
    axi_S03_awqos_i=>,
    axi_S03_awregion_i=>,
    axi_S03_awuser_i=>,
    axi_S03_awready_o=>,
    axi_S03_wvalid_i=>,
    axi_S03_wdata_i=>,
    axi_S03_wstrb_i=>,
    axi_S03_wlast_i=>,
    axi_S03_wuser_i=>,
    axi_S03_wready_o=>,
    axi_S03_bready_i=>,
    axi_S03_bvalid_o=>,
    axi_S03_bid_o=>,
    axi_S03_bresp_o=>,
    axi_S03_buser_o=>,
    axi_S03_arvalid_i=>,
    axi_S03_arid_i=>,
    axi_S03_araddr_i=>,
    axi_S03_arlen_i=>,
    axi_S03_arsize_i=>,
    axi_S03_arburst_i=>,
    axi_S03_arlock_i=>,
    axi_S03_arcache_i=>,
    axi_S03_arprot_i=>,
    axi_S03_arqos_i=>,
    axi_S03_arregion_i=>,
    axi_S03_aruser_i=>,
    axi_S03_arready_o=>,
    axi_S03_rready_i=>,
    axi_S03_rvalid_o=>,
    axi_S03_rid_o=>,
    axi_S03_rdata_o=>,
    axi_S03_rresp_o=>,
    axi_S03_rlast_o=>,
    axi_S03_ruser_o=>,
    axi_S02_awvalid_i=>,
    axi_S02_awid_i=>,
    axi_S02_awaddr_i=>,
    axi_S02_awlen_i=>,
    axi_S02_awsize_i=>,
    axi_S02_awburst_i=>,
    axi_S02_awlock_i=>,
    axi_S02_awcache_i=>,
    axi_S02_awprot_i=>,
    axi_S02_awqos_i=>,
    axi_S02_awregion_i=>,
    axi_S02_awuser_i=>,
    axi_S02_awready_o=>,
    axi_S02_wvalid_i=>,
    axi_S02_wdata_i=>,
    axi_S02_wstrb_i=>,
    axi_S02_wlast_i=>,
    axi_S02_wuser_i=>,
    axi_S02_wready_o=>,
    axi_S02_bready_i=>,
    axi_S02_bvalid_o=>,
    axi_S02_bid_o=>,
    axi_S02_bresp_o=>,
    axi_S02_buser_o=>,
    axi_S02_arvalid_i=>,
    axi_S02_arid_i=>,
    axi_S02_araddr_i=>,
    axi_S02_arlen_i=>,
    axi_S02_arsize_i=>,
    axi_S02_arburst_i=>,
    axi_S02_arlock_i=>,
    axi_S02_arcache_i=>,
    axi_S02_arprot_i=>,
    axi_S02_arqos_i=>,
    axi_S02_arregion_i=>,
    axi_S02_aruser_i=>,
    axi_S02_arready_o=>,
    axi_S02_rready_i=>,
    axi_S02_rvalid_o=>,
    axi_S02_rid_o=>,
    axi_S02_rdata_o=>,
    axi_S02_rresp_o=>,
    axi_S02_rlast_o=>,
    axi_S02_ruser_o=>,
    axi_S01_awvalid_i=>,
    axi_S01_awid_i=>,
    axi_S01_awaddr_i=>,
    axi_S01_awlen_i=>,
    axi_S01_awsize_i=>,
    axi_S01_awburst_i=>,
    axi_S01_awlock_i=>,
    axi_S01_awcache_i=>,
    axi_S01_awprot_i=>,
    axi_S01_awqos_i=>,
    axi_S01_awregion_i=>,
    axi_S01_awuser_i=>,
    axi_S01_awready_o=>,
    axi_S01_wvalid_i=>,
    axi_S01_wdata_i=>,
    axi_S01_wstrb_i=>,
    axi_S01_wlast_i=>,
    axi_S01_wuser_i=>,
    axi_S01_wready_o=>,
    axi_S01_bready_i=>,
    axi_S01_bvalid_o=>,
    axi_S01_bid_o=>,
    axi_S01_bresp_o=>,
    axi_S01_buser_o=>,
    axi_S01_arvalid_i=>,
    axi_S01_arid_i=>,
    axi_S01_araddr_i=>,
    axi_S01_arlen_i=>,
    axi_S01_arsize_i=>,
    axi_S01_arburst_i=>,
    axi_S01_arlock_i=>,
    axi_S01_arcache_i=>,
    axi_S01_arprot_i=>,
    axi_S01_arqos_i=>,
    axi_S01_arregion_i=>,
    axi_S01_aruser_i=>,
    axi_S01_arready_o=>,
    axi_S01_rready_i=>,
    axi_S01_rvalid_o=>,
    axi_S01_rid_o=>,
    axi_S01_rdata_o=>,
    axi_S01_rresp_o=>,
    axi_S01_rlast_o=>,
    axi_S01_ruser_o=>,
    axi_S00_awvalid_i=>,
    axi_S00_awid_i=>,
    axi_S00_awaddr_i=>,
    axi_S00_awlen_i=>,
    axi_S00_awsize_i=>,
    axi_S00_awburst_i=>,
    axi_S00_awlock_i=>,
    axi_S00_awcache_i=>,
    axi_S00_awprot_i=>,
    axi_S00_awqos_i=>,
    axi_S00_awregion_i=>,
    axi_S00_awuser_i=>,
    axi_S00_awready_o=>,
    axi_S00_wvalid_i=>,
    axi_S00_wdata_i=>,
    axi_S00_wstrb_i=>,
    axi_S00_wlast_i=>,
    axi_S00_wuser_i=>,
    axi_S00_wready_o=>,
    axi_S00_bready_i=>,
    axi_S00_bvalid_o=>,
    axi_S00_bid_o=>,
    axi_S00_bresp_o=>,
    axi_S00_buser_o=>,
    axi_S00_arvalid_i=>,
    axi_S00_arid_i=>,
    axi_S00_araddr_i=>,
    axi_S00_arlen_i=>,
    axi_S00_arsize_i=>,
    axi_S00_arburst_i=>,
    axi_S00_arlock_i=>,
    axi_S00_arcache_i=>,
    axi_S00_arprot_i=>,
    axi_S00_arqos_i=>,
    axi_S00_arregion_i=>,
    axi_S00_aruser_i=>,
    axi_S00_arready_o=>,
    axi_S00_rready_i=>,
    axi_S00_rvalid_o=>,
    axi_S00_rid_o=>,
    axi_S00_rdata_o=>,
    axi_S00_rresp_o=>,
    axi_S00_rlast_o=>,
    axi_S00_ruser_o=>,
    axi_M03_aclk_i=>,
    axi_M03_aresetn_i=>,
    axi_M02_aclk_i=>,
    axi_M02_aresetn_i=>,
    axi_M01_aclk_i=>,
    axi_M01_aresetn_i=>,
    axi_M00_aclk_i=>,
    axi_M00_aresetn_i=>,
    axi_M03_awvalid_o=>,
    axi_M03_awid_o=>,
    axi_M03_awaddr_o=>,
    axi_M03_awlen_o=>,
    axi_M03_awsize_o=>,
    axi_M03_awburst_o=>,
    axi_M03_awlock_o=>,
    axi_M03_awcache_o=>,
    axi_M03_awprot_o=>,
    axi_M03_awqos_o=>,
    axi_M03_awregion_o=>,
    axi_M03_awuser_o=>,
    axi_M03_awready_i=>,
    axi_M03_wvalid_o=>,
    axi_M03_wdata_o=>,
    axi_M03_wstrb_o=>,
    axi_M03_wlast_o=>,
    axi_M03_wuser_o=>,
    axi_M03_wready_i=>,
    axi_M03_bvalid_i=>,
    axi_M03_bid_i=>,
    axi_M03_bresp_i=>,
    axi_M03_buser_i=>,
    axi_M03_bready_o=>,
    axi_M03_arvalid_o=>,
    axi_M03_arid_o=>,
    axi_M03_araddr_o=>,
    axi_M03_arlen_o=>,
    axi_M03_arsize_o=>,
    axi_M03_arburst_o=>,
    axi_M03_arlock_o=>,
    axi_M03_arcache_o=>,
    axi_M03_arprot_o=>,
    axi_M03_arqos_o=>,
    axi_M03_arregion_o=>,
    axi_M03_aruser_o=>,
    axi_M03_arready_i=>,
    axi_M03_rvalid_i=>,
    axi_M03_rid_i=>,
    axi_M03_rdata_i=>,
    axi_M03_rresp_i=>,
    axi_M03_rlast_i=>,
    axi_M03_ruser_i=>,
    axi_M03_rready_o=>,
    axi_M02_awvalid_o=>,
    axi_M02_awid_o=>,
    axi_M02_awaddr_o=>,
    axi_M02_awlen_o=>,
    axi_M02_awsize_o=>,
    axi_M02_awburst_o=>,
    axi_M02_awlock_o=>,
    axi_M02_awcache_o=>,
    axi_M02_awprot_o=>,
    axi_M02_awqos_o=>,
    axi_M02_awregion_o=>,
    axi_M02_awuser_o=>,
    axi_M02_awready_i=>,
    axi_M02_wvalid_o=>,
    axi_M02_wdata_o=>,
    axi_M02_wstrb_o=>,
    axi_M02_wlast_o=>,
    axi_M02_wuser_o=>,
    axi_M02_wready_i=>,
    axi_M02_bvalid_i=>,
    axi_M02_bid_i=>,
    axi_M02_bresp_i=>,
    axi_M02_buser_i=>,
    axi_M02_bready_o=>,
    axi_M02_arvalid_o=>,
    axi_M02_arid_o=>,
    axi_M02_araddr_o=>,
    axi_M02_arlen_o=>,
    axi_M02_arsize_o=>,
    axi_M02_arburst_o=>,
    axi_M02_arlock_o=>,
    axi_M02_arcache_o=>,
    axi_M02_arprot_o=>,
    axi_M02_arqos_o=>,
    axi_M02_arregion_o=>,
    axi_M02_aruser_o=>,
    axi_M02_arready_i=>,
    axi_M02_rvalid_i=>,
    axi_M02_rid_i=>,
    axi_M02_rdata_i=>,
    axi_M02_rresp_i=>,
    axi_M02_rlast_i=>,
    axi_M02_ruser_i=>,
    axi_M02_rready_o=>,
    axi_M01_awvalid_o=>,
    axi_M01_awid_o=>,
    axi_M01_awaddr_o=>,
    axi_M01_awlen_o=>,
    axi_M01_awsize_o=>,
    axi_M01_awburst_o=>,
    axi_M01_awlock_o=>,
    axi_M01_awcache_o=>,
    axi_M01_awprot_o=>,
    axi_M01_awqos_o=>,
    axi_M01_awregion_o=>,
    axi_M01_awuser_o=>,
    axi_M01_awready_i=>,
    axi_M01_wvalid_o=>,
    axi_M01_wdata_o=>,
    axi_M01_wstrb_o=>,
    axi_M01_wlast_o=>,
    axi_M01_wuser_o=>,
    axi_M01_wready_i=>,
    axi_M01_bvalid_i=>,
    axi_M01_bid_i=>,
    axi_M01_bresp_i=>,
    axi_M01_buser_i=>,
    axi_M01_bready_o=>,
    axi_M01_arvalid_o=>,
    axi_M01_arid_o=>,
    axi_M01_araddr_o=>,
    axi_M01_arlen_o=>,
    axi_M01_arsize_o=>,
    axi_M01_arburst_o=>,
    axi_M01_arlock_o=>,
    axi_M01_arcache_o=>,
    axi_M01_arprot_o=>,
    axi_M01_arqos_o=>,
    axi_M01_arregion_o=>,
    axi_M01_aruser_o=>,
    axi_M01_arready_i=>,
    axi_M01_rvalid_i=>,
    axi_M01_rid_i=>,
    axi_M01_rdata_i=>,
    axi_M01_rresp_i=>,
    axi_M01_rlast_i=>,
    axi_M01_ruser_i=>,
    axi_M01_rready_o=>,
    axi_M00_awvalid_o=>,
    axi_M00_awid_o=>,
    axi_M00_awaddr_o=>,
    axi_M00_awlen_o=>,
    axi_M00_awsize_o=>,
    axi_M00_awburst_o=>,
    axi_M00_awlock_o=>,
    axi_M00_awcache_o=>,
    axi_M00_awprot_o=>,
    axi_M00_awqos_o=>,
    axi_M00_awregion_o=>,
    axi_M00_awuser_o=>,
    axi_M00_awready_i=>,
    axi_M00_wvalid_o=>,
    axi_M00_wdata_o=>,
    axi_M00_wstrb_o=>,
    axi_M00_wlast_o=>,
    axi_M00_wuser_o=>,
    axi_M00_wready_i=>,
    axi_M00_bvalid_i=>,
    axi_M00_bid_i=>,
    axi_M00_bresp_i=>,
    axi_M00_buser_i=>,
    axi_M00_bready_o=>,
    axi_M00_arvalid_o=>,
    axi_M00_arid_o=>,
    axi_M00_araddr_o=>,
    axi_M00_arlen_o=>,
    axi_M00_arsize_o=>,
    axi_M00_arburst_o=>,
    axi_M00_arlock_o=>,
    axi_M00_arcache_o=>,
    axi_M00_arprot_o=>,
    axi_M00_arqos_o=>,
    axi_M00_arregion_o=>,
    axi_M00_aruser_o=>,
    axi_M00_arready_i=>,
    axi_M00_rvalid_i=>,
    axi_M00_rid_i=>,
    axi_M00_rdata_i=>,
    axi_M00_rresp_i=>,
    axi_M00_rlast_i=>,
    axi_M00_ruser_i=>,
    axi_M00_rready_o=>
);
