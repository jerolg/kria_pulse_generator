
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity axis_master is
    generic (
        C_DATA_WIDTH         : integer := 14;
        C_M_AXIS_TDATA_WIDTH : integer := 16
    );
    port (
        -- Native data input
        data_in         : in std_logic_vector(C_DATA_WIDTH-1 downto 0);

        -- AXI4-Stream Master Interface
        m_axis_aclk     : in std_logic;
        m_axis_aresetn  : in std_logic;
        m_axis_tdata    : out std_logic_vector(C_M_AXIS_TDATA_WIDTH-1 downto 0);
        m_axis_tvalid   : out std_logic;
        m_axis_tready   : in std_logic
    );
end axis_master;

architecture arch_impl of axis_master is

    -- AXI4-Stream interface attributes
    ATTRIBUTE X_INTERFACE_INFO : STRING;
    ATTRIBUTE X_INTERFACE_PARAMETER : STRING;

    ATTRIBUTE X_INTERFACE_INFO of m_axis_tdata : SIGNAL is
        "xilinx.com:interface:axis:1.0 M_AXIS TDATA";

    ATTRIBUTE X_INTERFACE_INFO of m_axis_tvalid : SIGNAL is
        "xilinx.com:interface:axis:1.0 M_AXIS TVALID";

    ATTRIBUTE X_INTERFACE_INFO of m_axis_tready : SIGNAL is
        "xilinx.com:interface:axis:1.0 M_AXIS TREADY";

    -- Clock interface
    ATTRIBUTE X_INTERFACE_INFO of m_axis_aclk : SIGNAL is
        "xilinx.com:signal:clock:1.0 M_AXIS_ACLK CLK";

    ATTRIBUTE X_INTERFACE_PARAMETER of m_axis_aclk : SIGNAL is
        "ASSOCIATED_BUSIF M_AXIS, ASSOCIATED_RESET m_axis_aresetn";

    -- Reset interface
    ATTRIBUTE X_INTERFACE_INFO of m_axis_aresetn : SIGNAL is
        "xilinx.com:signal:reset:1.0 M_AXIS_ARESETN RST";

    ATTRIBUTE X_INTERFACE_PARAMETER of m_axis_aresetn : SIGNAL is
        "POLARITY ACTIVE_LOW";

    -- Internal signals
    signal axis_tdata  : std_logic_vector(C_M_AXIS_TDATA_WIDTH-1 downto 0);
    signal axis_tvalid : std_logic;

begin

    assert C_DATA_WIDTH > 0 and
           C_M_AXIS_TDATA_WIDTH >= C_DATA_WIDTH and
           C_M_AXIS_TDATA_WIDTH mod 8 = 0
        report "Invalid AXI4-Stream data width"
        severity failure;

    -- AXI4-Stream output assignments
    m_axis_tdata  <= axis_tdata;
    m_axis_tvalid <= axis_tvalid;

    -- AXI4-Stream transmission
    process(m_axis_aclk)
    begin
        if rising_edge(m_axis_aclk) then

            if m_axis_aresetn = '0' then

                axis_tdata  <= (others => '0');
                axis_tvalid <= '0';

            elsif m_axis_tready = '1' or axis_tvalid = '0' then

                axis_tdata <= std_logic_vector(
                    resize(unsigned(data_in), C_M_AXIS_TDATA_WIDTH)
                );

                axis_tvalid <= '1';

            end if;

        end if;
    end process;

end arch_impl;
