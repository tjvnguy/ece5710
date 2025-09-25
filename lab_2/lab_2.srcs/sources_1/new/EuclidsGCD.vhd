-- EuclidsGCD.vhd
-- Structural Euclid's GCD using iterative subtraction with SubMax + controller.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

------------------------------------------------------------------------
-- Simple N-bit register with synchronous load and async reset
------------------------------------------------------------------------
entity reg_n is
  generic ( N : natural := 4 );
  port (
    clk  : in  std_logic;
    rst  : in  std_logic;                               -- async active-high
    d    : in  std_logic_vector(N-1 downto 0);
    load : in  std_logic;                               -- load enable
    q    : out std_logic_vector(N-1 downto 0)
  );
end entity;

architecture rtl_reg of reg_n is
  signal q_i : std_logic_vector(N-1 downto 0) := (others => '0');
begin
  q <= q_i;
  process(clk, rst)
  begin
    if rst = '1' then
      q_i <= (others => '0');
    elsif rising_edge(clk) then
      if load = '1' then
        q_i <= d;
      end if;
    end if;
  end process;
end architecture;

------------------------------------------------------------------------
-- DECLARATIONS for external components already created elsewhere
------------------------------------------------------------------------
-- SubMax: z = (x < y) ? (y - x) : (x - y)
--component work.submax is
--  generic ( N : natural := 4 );
--  port (
--    x : in  std_logic_vector(N-1 downto 0);
--    y : in  std_logic_vector(N-1 downto 0);
--    z : out std_logic_vector(N-1 downto 0)
--  );
--end component;

---- Controller that drives mux selects and register loads
--component RegAndMuxCtrl is
--  generic ( N : natural := 4 );
--  port (
--    x       : in  std_logic_vector(N-1 downto 0);  -- RegisterX.q
--    y       : in  std_logic_vector(N-1 downto 0);  -- RegisterY.q
--    xmuxsel : out std_logic;                       -- 0=external X, 1=SubMax.z
--    ymuxsel : out std_logic;                       -- 0=external Y, 1=SubMax.z
--    xload   : out std_logic;
--    yload   : out std_logic
--  );
--end component;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
------------------------------------------------------------------------
-- TOP: EuclidsGCD
------------------------------------------------------------------------
entity EuclidsGCD is
  generic ( N : natural := 4 );
  port (
    clk : in  std_logic;
    rst : in  std_logic;                            -- assert to clear regs to 0
    X   : in  std_logic_vector(N-1 downto 0);       -- external input X
    Y   : in  std_logic_vector(N-1 downto 0);       -- external input Y
    GCD : out std_logic_vector(N-1 downto 0);       -- result (when done)
    done: out std_logic                             -- '1' when X = Y
  );
end entity;

architecture structural of EuclidsGCD is
  -- Register outputs
  signal rx_q, ry_q : std_logic_vector(N-1 downto 0);

  -- Muxed register inputs (MX/MY)
  signal rx_d, ry_d : std_logic_vector(N-1 downto 0);

  -- SubMax output
  signal z_sm : std_logic_vector(N-1 downto 0);

  -- Control signals
  signal xmuxsel, ymuxsel : std_logic;
  signal xload,   yload   : std_logic;
begin
  --------------------------------------------------------------------
  -- Controller (pure combinational)
  --------------------------------------------------------------------
  u_ctrl : entity work.RegAndMuxCtrl
    generic map (N => N)
    port map (
      x       => rx_q,
      y       => ry_q,
      xmuxsel => xmuxsel,
      ymuxsel => ymuxsel,
      xload   => xload,
      yload   => yload
    );

  --------------------------------------------------------------------
  -- Muxes in front of the registers
  -- MX: 0 -> external X, 1 -> SubMax.z
  -- MY: 0 -> external Y, 1 -> SubMax.z
  --------------------------------------------------------------------
  rx_d <= z_sm when xmuxsel = '1' else X;
  ry_d <= z_sm when ymuxsel = '1' else Y;

  --------------------------------------------------------------------
  -- Registers
  --------------------------------------------------------------------
  regX : entity work.reg_n(rtl_reg)
    generic map (N => N)
    port map (
      clk  => clk,
      rst  => rst,
      d    => rx_d,
      load => xload,
      q    => rx_q
    );

  regY : entity work.reg_n(rtl_reg)
    generic map (N => N)
    port map (
      clk  => clk,
      rst  => rst,
      d    => ry_d,
      load => yload,
      q    => ry_q
    );

  --------------------------------------------------------------------
  -- Subtractor-max block
  --------------------------------------------------------------------
  u_submax : entity work.submax
    generic map (N => N)
    port map ( x => rx_q, y => ry_q, z => z_sm );

  --------------------------------------------------------------------
  -- Outputs
  --------------------------------------------------------------------
  GCD  <= rx_q;                                      -- valid when done='1'
  done <= '1' when (rx_q = ry_q) else '0';

end architecture structural;
