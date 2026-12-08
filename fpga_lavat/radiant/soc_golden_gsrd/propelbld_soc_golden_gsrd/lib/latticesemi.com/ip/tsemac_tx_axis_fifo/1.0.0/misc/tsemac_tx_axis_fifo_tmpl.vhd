component tsemac_tx_axis_fifo is
    port(
        s_aclk_i: in std_logic;
        s_aresetn_i: in std_logic;
        m_aclk_i: in std_logic;
        m_aresetn_i: in std_logic;
        s_axis_tvalid_i: in std_logic;
        s_axis_tdata_i: in std_logic_vector(7 downto 0);
        s_axis_tkeep_i: in std_logic_vector(0 to 0);
        s_axis_tlast_i: in std_logic;
        s_axis_tid_i: in std_logic_vector(0 to 0);
        s_axis_tdest_i: in std_logic_vector(0 to 0);
        s_axis_tready_o: out std_logic;
        m_axis_tready_i: in std_logic;
        m_axis_tvalid_o: out std_logic;
        m_axis_tdata_o: out std_logic_vector(7 downto 0);
        m_axis_tkeep_o: out std_logic_vector(0 to 0);
        m_axis_tlast_o: out std_logic;
        m_axis_tid_o: out std_logic_vector(0 to 0);
        m_axis_tdest_o: out std_logic_vector(0 to 0)
    );
end component;

__: tsemac_tx_axis_fifo port map(
    s_aclk_i=>,
    s_aresetn_i=>,
    m_aclk_i=>,
    m_aresetn_i=>,
    s_axis_tvalid_i=>,
    s_axis_tdata_i=>,
    s_axis_tkeep_i=>,
    s_axis_tlast_i=>,
    s_axis_tid_i=>,
    s_axis_tdest_i=>,
    s_axis_tready_o=>,
    m_axis_tready_i=>,
    m_axis_tvalid_o=>,
    m_axis_tdata_o=>,
    m_axis_tkeep_o=>,
    m_axis_tlast_o=>,
    m_axis_tid_o=>,
    m_axis_tdest_o=>
);
