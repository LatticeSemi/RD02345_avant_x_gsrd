component eth_tx_pll is
    port(
        rstn_i: in std_logic;
        clki_i: in std_logic;
        lock_o: out std_logic;
        clkop_o: out std_logic;
        apb_pclk_i: in std_logic;
        apb_preset_n_i: in std_logic;
        apb_penable_i: in std_logic;
        apb_psel_i: in std_logic;
        apb_pwrite_i: in std_logic;
        apb_paddr_i: in std_logic_vector(6 downto 0);
        apb_pwdata_i: in std_logic_vector(31 downto 0);
        apb_pready_o: out std_logic;
        apb_pslverr_o: out std_logic;
        apb_prdata_o: out std_logic_vector(31 downto 0)
    );
end component;

__: eth_tx_pll port map(
    rstn_i=>,
    clki_i=>,
    lock_o=>,
    clkop_o=>,
    apb_pclk_i=>,
    apb_preset_n_i=>,
    apb_penable_i=>,
    apb_psel_i=>,
    apb_pwrite_i=>,
    apb_paddr_i=>,
    apb_pwdata_i=>,
    apb_pready_o=>,
    apb_pslverr_o=>,
    apb_prdata_o=>
);
