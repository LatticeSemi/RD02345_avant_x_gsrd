component eth_sgdma is
    port(
        apb_pclk_i: in std_logic;
        apb_presetn_i: in std_logic;
        clk: in std_logic;
        rstn: in std_logic;
        s_apb_pwdata_i: in std_logic_vector(31 downto 0);
        s_apb_paddr_i: in std_logic_vector(31 downto 0);
        s_apb_psel_i: in std_logic;
        s_apb_penable_i: in std_logic;
        s_apb_pwrite_i: in std_logic;
        s_apb_prdata_o: out std_logic_vector(31 downto 0);
        s_apb_pready_o: out std_logic;
        s_apb_pslverr_o: out std_logic;
        m_axi_mm2s_arready_i: in std_logic;
        m_axi_mm2s_arid_o: out std_logic_vector(3 downto 0);
        m_axi_mm2s_araddr_o: out std_logic_vector(31 downto 0);
        m_axi_mm2s_arregion_o: out std_logic_vector(3 downto 0);
        m_axi_mm2s_arlen_o: out std_logic_vector(7 downto 0);
        m_axi_mm2s_arsize_o: out std_logic_vector(2 downto 0);
        m_axi_mm2s_arburst_o: out std_logic_vector(1 downto 0);
        m_axi_mm2s_arlock_o: out std_logic;
        m_axi_mm2s_arcache_o: out std_logic_vector(3 downto 0);
        m_axi_mm2s_arprot_o: out std_logic_vector(2 downto 0);
        m_axi_mm2s_arqos_o: out std_logic_vector(3 downto 0);
        m_axi_mm2s_arvalid_o: out std_logic;
        m_axi_mm2s_rready_o: out std_logic;
        m_axi_mm2s_rid_i: in std_logic_vector(3 downto 0);
        m_axi_mm2s_rdata_i: in std_logic_vector(31 downto 0);
        m_axi_mm2s_rresp_i: in std_logic_vector(1 downto 0);
        m_axi_mm2s_rlast_i: in std_logic;
        m_axi_mm2s_rvalid_i: in std_logic;
        m_axi_s2mm_awready_i: in std_logic;
        m_axi_s2mm_awid_o: out std_logic_vector(3 downto 0);
        m_axi_s2mm_awaddr_o: out std_logic_vector(31 downto 0);
        m_axi_s2mm_awregion_o: out std_logic_vector(3 downto 0);
        m_axi_s2mm_awlen_o: out std_logic_vector(7 downto 0);
        m_axi_s2mm_awsize_o: out std_logic_vector(2 downto 0);
        m_axi_s2mm_awburst_o: out std_logic_vector(1 downto 0);
        m_axi_s2mm_awlock_o: out std_logic;
        m_axi_s2mm_awcache_o: out std_logic_vector(3 downto 0);
        m_axi_s2mm_awprot_o: out std_logic_vector(2 downto 0);
        m_axi_s2mm_awqos_o: out std_logic_vector(3 downto 0);
        m_axi_s2mm_awvalid_o: out std_logic;
        m_axi_s2mm_wready_i: in std_logic;
        m_axi_s2mm_wdata_o: out std_logic_vector(31 downto 0);
        m_axi_s2mm_wstrb_o: out std_logic_vector(3 downto 0);
        m_axi_s2mm_wlast_o: out std_logic;
        m_axi_s2mm_wvalid_o: out std_logic;
        m_axi_s2mm_bready_o: out std_logic;
        m_axi_s2mm_bid_i: in std_logic_vector(3 downto 0);
        m_axi_s2mm_bresp_i: in std_logic_vector(1 downto 0);
        m_axi_s2mm_bvalid_i: in std_logic;
        m_axi_bd_awready_i: in std_logic;
        m_axi_bd_awid_o: out std_logic_vector(3 downto 0);
        m_axi_bd_awaddr_o: out std_logic_vector(31 downto 0);
        m_axi_bd_awregion_o: out std_logic_vector(3 downto 0);
        m_axi_bd_awlen_o: out std_logic_vector(7 downto 0);
        m_axi_bd_awsize_o: out std_logic_vector(2 downto 0);
        m_axi_bd_awburst_o: out std_logic_vector(1 downto 0);
        m_axi_bd_awlock_o: out std_logic;
        m_axi_bd_awcache_o: out std_logic_vector(3 downto 0);
        m_axi_bd_awprot_o: out std_logic_vector(2 downto 0);
        m_axi_bd_awqos_o: out std_logic_vector(3 downto 0);
        m_axi_bd_awvalid_o: out std_logic;
        m_axi_bd_wready_i: in std_logic;
        m_axi_bd_wdata_o: out std_logic_vector(31 downto 0);
        m_axi_bd_wstrb_o: out std_logic_vector(3 downto 0);
        m_axi_bd_wlast_o: out std_logic;
        m_axi_bd_wvalid_o: out std_logic;
        m_axi_bd_bready_o: out std_logic;
        m_axi_bd_bid_i: in std_logic_vector(3 downto 0);
        m_axi_bd_bresp_i: in std_logic_vector(1 downto 0);
        m_axi_bd_bvalid_i: in std_logic;
        m_axi_bd_arready_i: in std_logic;
        m_axi_bd_arid_o: out std_logic_vector(3 downto 0);
        m_axi_bd_araddr_o: out std_logic_vector(31 downto 0);
        m_axi_bd_arregion_o: out std_logic_vector(3 downto 0);
        m_axi_bd_arlen_o: out std_logic_vector(7 downto 0);
        m_axi_bd_arsize_o: out std_logic_vector(2 downto 0);
        m_axi_bd_arburst_o: out std_logic_vector(1 downto 0);
        m_axi_bd_arlock_o: out std_logic;
        m_axi_bd_arcache_o: out std_logic_vector(3 downto 0);
        m_axi_bd_arprot_o: out std_logic_vector(2 downto 0);
        m_axi_bd_arqos_o: out std_logic_vector(3 downto 0);
        m_axi_bd_arvalid_o: out std_logic;
        m_axi_bd_rready_o: out std_logic;
        m_axi_bd_rid_i: in std_logic_vector(3 downto 0);
        m_axi_bd_rdata_i: in std_logic_vector(31 downto 0);
        m_axi_bd_rresp_i: in std_logic_vector(1 downto 0);
        m_axi_bd_rlast_i: in std_logic;
        m_axi_bd_rvalid_i: in std_logic;
        tx_axis_mm2s_tready_i: in std_logic;
        tx_axis_mm2s_tvalid_o: out std_logic;
        tx_axis_mm2s_tdata_o: out std_logic_vector(7 downto 0);
        tx_axis_mm2s_tkeep_o: out std_logic_vector(0 to 0);
        tx_axis_mm2s_tlast_o: out std_logic;
        tx_axis_mm2s_tid_o: out std_logic_vector(0 to 0);
        tx_axis_mm2s_tdest_o: out std_logic_vector(0 to 0);
        rx_axis_s2mm_tvalid_i: in std_logic;
        rx_axis_s2mm_tdata_i: in std_logic_vector(7 downto 0);
        rx_axis_s2mm_tkeep_i: in std_logic_vector(0 to 0);
        rx_axis_s2mm_tlast_i: in std_logic;
        rx_axis_s2mm_tid_i: in std_logic_vector(0 to 0);
        rx_axis_s2mm_tready_o: out std_logic;
        rx_axis_s2mm_tdest_i: in std_logic_vector(0 to 0);
        s2mm_xfer_cmpl_irq_o: out std_logic;
        mm2s_xfer_cmpl_irq_o: out std_logic
    );
end component;

__: eth_sgdma port map(
    apb_pclk_i=>,
    apb_presetn_i=>,
    clk=>,
    rstn=>,
    s_apb_pwdata_i=>,
    s_apb_paddr_i=>,
    s_apb_psel_i=>,
    s_apb_penable_i=>,
    s_apb_pwrite_i=>,
    s_apb_prdata_o=>,
    s_apb_pready_o=>,
    s_apb_pslverr_o=>,
    m_axi_mm2s_arready_i=>,
    m_axi_mm2s_arid_o=>,
    m_axi_mm2s_araddr_o=>,
    m_axi_mm2s_arregion_o=>,
    m_axi_mm2s_arlen_o=>,
    m_axi_mm2s_arsize_o=>,
    m_axi_mm2s_arburst_o=>,
    m_axi_mm2s_arlock_o=>,
    m_axi_mm2s_arcache_o=>,
    m_axi_mm2s_arprot_o=>,
    m_axi_mm2s_arqos_o=>,
    m_axi_mm2s_arvalid_o=>,
    m_axi_mm2s_rready_o=>,
    m_axi_mm2s_rid_i=>,
    m_axi_mm2s_rdata_i=>,
    m_axi_mm2s_rresp_i=>,
    m_axi_mm2s_rlast_i=>,
    m_axi_mm2s_rvalid_i=>,
    m_axi_s2mm_awready_i=>,
    m_axi_s2mm_awid_o=>,
    m_axi_s2mm_awaddr_o=>,
    m_axi_s2mm_awregion_o=>,
    m_axi_s2mm_awlen_o=>,
    m_axi_s2mm_awsize_o=>,
    m_axi_s2mm_awburst_o=>,
    m_axi_s2mm_awlock_o=>,
    m_axi_s2mm_awcache_o=>,
    m_axi_s2mm_awprot_o=>,
    m_axi_s2mm_awqos_o=>,
    m_axi_s2mm_awvalid_o=>,
    m_axi_s2mm_wready_i=>,
    m_axi_s2mm_wdata_o=>,
    m_axi_s2mm_wstrb_o=>,
    m_axi_s2mm_wlast_o=>,
    m_axi_s2mm_wvalid_o=>,
    m_axi_s2mm_bready_o=>,
    m_axi_s2mm_bid_i=>,
    m_axi_s2mm_bresp_i=>,
    m_axi_s2mm_bvalid_i=>,
    m_axi_bd_awready_i=>,
    m_axi_bd_awid_o=>,
    m_axi_bd_awaddr_o=>,
    m_axi_bd_awregion_o=>,
    m_axi_bd_awlen_o=>,
    m_axi_bd_awsize_o=>,
    m_axi_bd_awburst_o=>,
    m_axi_bd_awlock_o=>,
    m_axi_bd_awcache_o=>,
    m_axi_bd_awprot_o=>,
    m_axi_bd_awqos_o=>,
    m_axi_bd_awvalid_o=>,
    m_axi_bd_wready_i=>,
    m_axi_bd_wdata_o=>,
    m_axi_bd_wstrb_o=>,
    m_axi_bd_wlast_o=>,
    m_axi_bd_wvalid_o=>,
    m_axi_bd_bready_o=>,
    m_axi_bd_bid_i=>,
    m_axi_bd_bresp_i=>,
    m_axi_bd_bvalid_i=>,
    m_axi_bd_arready_i=>,
    m_axi_bd_arid_o=>,
    m_axi_bd_araddr_o=>,
    m_axi_bd_arregion_o=>,
    m_axi_bd_arlen_o=>,
    m_axi_bd_arsize_o=>,
    m_axi_bd_arburst_o=>,
    m_axi_bd_arlock_o=>,
    m_axi_bd_arcache_o=>,
    m_axi_bd_arprot_o=>,
    m_axi_bd_arqos_o=>,
    m_axi_bd_arvalid_o=>,
    m_axi_bd_rready_o=>,
    m_axi_bd_rid_i=>,
    m_axi_bd_rdata_i=>,
    m_axi_bd_rresp_i=>,
    m_axi_bd_rlast_i=>,
    m_axi_bd_rvalid_i=>,
    tx_axis_mm2s_tready_i=>,
    tx_axis_mm2s_tvalid_o=>,
    tx_axis_mm2s_tdata_o=>,
    tx_axis_mm2s_tkeep_o=>,
    tx_axis_mm2s_tlast_o=>,
    tx_axis_mm2s_tid_o=>,
    tx_axis_mm2s_tdest_o=>,
    rx_axis_s2mm_tvalid_i=>,
    rx_axis_s2mm_tdata_i=>,
    rx_axis_s2mm_tkeep_i=>,
    rx_axis_s2mm_tlast_i=>,
    rx_axis_s2mm_tid_i=>,
    rx_axis_s2mm_tready_o=>,
    rx_axis_s2mm_tdest_i=>,
    s2mm_xfer_cmpl_irq_o=>,
    mm2s_xfer_cmpl_irq_o=>
);
