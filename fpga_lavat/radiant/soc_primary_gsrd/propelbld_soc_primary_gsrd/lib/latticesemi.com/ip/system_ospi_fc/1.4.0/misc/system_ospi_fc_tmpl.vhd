component system_ospi_fc is
    port(
        rst_n_i: in std_logic;
        clk_i: in std_logic;
        spi_sck_o: out std_logic;
        spi_ds_io: inout std_logic;
        spi_cs_n_o: out std_logic_vector(0 to 0);
        spi_dt_io: inout std_logic_vector(7 downto 0);
        int_o: out std_logic;
        s_axi4_awready_o: out std_logic;
        s_axi4_awvalid_i: in std_logic;
        s_axi4_awid_i: in std_logic_vector(5 downto 0);
        s_axi4_awaddr_i: in std_logic_vector(31 downto 0);
        s_axi4_awlen_i: in std_logic_vector(7 downto 0);
        s_axi4_awsize_i: in std_logic_vector(2 downto 0);
        s_axi4_awburst_i: in std_logic_vector(1 downto 0);
        s_axi4_wready_o: out std_logic;
        s_axi4_wvalid_i: in std_logic;
        s_axi4_wdata_i: in std_logic_vector(31 downto 0);
        s_axi4_wstrb_i: in std_logic_vector(3 downto 0);
        s_axi4_wlast_i: in std_logic;
        s_axi4_bready_i: in std_logic;
        s_axi4_bvalid_o: out std_logic;
        s_axi4_bid_o: out std_logic_vector(5 downto 0);
        s_axi4_bresp_o: out std_logic_vector(1 downto 0);
        s_axi4_arready_o: out std_logic;
        s_axi4_arvalid_i: in std_logic;
        s_axi4_arid_i: in std_logic_vector(5 downto 0);
        s_axi4_araddr_i: in std_logic_vector(31 downto 0);
        s_axi4_arlen_i: in std_logic_vector(7 downto 0);
        s_axi4_arsize_i: in std_logic_vector(2 downto 0);
        s_axi4_arburst_i: in std_logic_vector(1 downto 0);
        s_axi4_rvalid_o: out std_logic;
        s_axi4_rready_i: in std_logic;
        s_axi4_rid_o: out std_logic_vector(5 downto 0);
        s_axi4_rdata_o: out std_logic_vector(31 downto 0);
        s_axi4_rresp_o: out std_logic_vector(1 downto 0);
        s_axi4_rlast_o: out std_logic
    );
end component;

__: system_ospi_fc port map(
    rst_n_i=>,
    clk_i=>,
    spi_sck_o=>,
    spi_ds_io=>,
    spi_cs_n_o=>,
    spi_dt_io=>,
    int_o=>,
    s_axi4_awready_o=>,
    s_axi4_awvalid_i=>,
    s_axi4_awid_i=>,
    s_axi4_awaddr_i=>,
    s_axi4_awlen_i=>,
    s_axi4_awsize_i=>,
    s_axi4_awburst_i=>,
    s_axi4_wready_o=>,
    s_axi4_wvalid_i=>,
    s_axi4_wdata_i=>,
    s_axi4_wstrb_i=>,
    s_axi4_wlast_i=>,
    s_axi4_bready_i=>,
    s_axi4_bvalid_o=>,
    s_axi4_bid_o=>,
    s_axi4_bresp_o=>,
    s_axi4_arready_o=>,
    s_axi4_arvalid_i=>,
    s_axi4_arid_i=>,
    s_axi4_araddr_i=>,
    s_axi4_arlen_i=>,
    s_axi4_arsize_i=>,
    s_axi4_arburst_i=>,
    s_axi4_rvalid_o=>,
    s_axi4_rready_i=>,
    s_axi4_rid_o=>,
    s_axi4_rdata_o=>,
    s_axi4_rresp_o=>,
    s_axi4_rlast_o=>
);
