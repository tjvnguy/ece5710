-- ==========================================================
-- File: calc_top.vhd
-- Top-level for the calculator from Fig. 3
-- ==========================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity calc_top is
  port (
    mclk   : in  std_logic;                 -- board clock
    clr    : in  std_logic;                 -- async clear (active high)
    btn    : in  std_logic_vector(0 downto 0); -- btn(0) step
    sw     : in  std_logic_vector(15 downto 0);-- 16 switches (S@ source)

    an     : out std_logic_vector(7 downto 0);
    a_to_g : out std_logic_vector(6 downto 0);
    dp     : out std_logic
  );
end entity;

architecture rtl of calc_top is
  --------------------------------------------------------------------
  -- Components (use the versions provided in your course materials)
  --------------------------------------------------------------------
  component clkdiv is
    port (
      mclk   : in  std_logic;
      clr    : in  std_logic;
      clk190 : out std_logic
    );
  end component;

  component clock_pulse is
    port (
      clr : in  std_logic;
      inp : in  std_logic;
      clkp: out std_logic
    );
  end component;

  component pc is                     -- 3-bit program counter
    port (
      clkp : in  std_logic;
      clr  : in  std_logic;
      addr : out std_logic_vector(2 downto 0)
    );
  end component;

  component rom8 is
    port (
      addr : in  std_logic_vector(2 downto 0);
      M    : out std_logic_vector(7 downto 0)
    );
  end component;

  component funit is
    port (
      x      : in  std_logic_vector(15 downto 0);
      y      : in  std_logic_vector(15 downto 0);
      fcode  : in  std_logic_vector(3 downto 0);
      z      : out std_logic_vector(15 downto 0)
    );
  end component;

  component x7segb8 is
    port (
      mclk   : in  std_logic;
      x      : in  std_logic_vector(15 downto 0);
      an     : out std_logic_vector(7 downto 0);
      a_to_g : out std_logic_vector(6 downto 0);
      dp     : out std_logic
    );
  end component;

  --------------------------------------------------------------------
  -- Simple 16-bit registers with load enable (Treg / Nreg)
  --------------------------------------------------------------------
  component reg16_ld is
    port (
      clkp : in  std_logic;
      clr  : in  std_logic;
      ld   : in  std_logic;
      d    : in  std_logic_vector(15 downto 0);
      q    : out std_logic_vector(15 downto 0)
    );
  end component;

  -- MUX that feeds Treg input: sw or ALU result z1
  component mux2_16 is
    port (
      sel  : in  std_logic;  -- 1: sw, 0: z1 (ALU)
      a    : in  std_logic_vector(15 downto 0); -- sw
      b    : in  std_logic_vector(15 downto 0); -- z1
      y    : out std_logic_vector(15 downto 0)
    );
  end component;

  --------------------------------------------------------------------
  -- Signals
  --------------------------------------------------------------------
  signal clk190 : std_logic;  -- for seven-seg refresh (from clkdiv)
  signal clkp   : std_logic;  -- single-step pulse (from clock_pulse)

  signal addr   : std_logic_vector(2 downto 0);
  signal M      : std_logic_vector(7 downto 0);

  alias fcode : std_logic_vector(3 downto 0) is M(3 downto 0);
  alias msel  : std_logic is M(4);
  alias nld   : std_logic is M(5);
  alias tld   : std_logic is M(6);

  signal tin   : std_logic_vector(15 downto 0); -- input to Treg
  signal t     : std_logic_vector(15 downto 0); -- T register output
  signal n     : std_logic_vector(15 downto 0); -- N register output
  signal z1    : std_logic_vector(15 downto 0); -- ALU result
begin
  --------------------------------------------------------------------
  -- Clocking blocks
  --------------------------------------------------------------------
  u_div : clkdiv
    port map (
      mclk   => mclk,
      clr    => clr,
      clk190 => clk190
    );

  u_pulse : clock_pulse
    port map (
      clr => clr,
      inp => btn(0),
      clkp => clkp
    );

  --------------------------------------------------------------------
  -- Control path: PC -> ROM8 -> control bits
  --------------------------------------------------------------------
  u_pc : pc
    port map (
      clkp => clkp,
      clr  => clr,
      addr => addr
    );

  u_rom : rom8
    port map (
      addr => addr,
      M    => M
    );

  --------------------------------------------------------------------
  -- Data path: switches/ALU -> Treg/Nreg -> Funit
  --------------------------------------------------------------------
  u_mux : mux2_16
    port map (
      sel => msel,           -- M(4): 1=sw, 0=ALU result
      a   => sw,
      b   => z1,
      y   => tin
    );

  u_Treg : reg16_ld
    port map (
      clkp => clkp,
      clr  => clr,
      ld   => tld,           -- M(6)
      d    => tin,
      q    => t
    );

  u_Nreg : reg16_ld
    port map (
      clkp => clkp,
      clr  => clr,
      ld   => nld,           -- M(5)
      d    => t,             -- DUP / push old T path
      q    => n
    );

  u_ALU : funit
    port map (
      x     => t,            -- T is ALU x
      y     => n,            -- N is ALU y
      fcode => fcode,        -- M(3:0)
      z     => z1
    );

  --------------------------------------------------------------------
  -- Display the T register on the seven-segment module
  --------------------------------------------------------------------
  u_disp : x7segb8
    port map (
      mclk   => mclk,
      x      => t,
      an     => an,
      a_to_g => a_to_g,
      dp     => dp
    );

  --------------------------------------------------------------------
  -- Simple local implementations for the tiny helper blocks
  -- (If your lab already provides these, you can remove them here.)
  --------------------------------------------------------------------
end architecture;

----------------------------------------------------------------------
-- Below are lightweight implementations for reg16_ld and mux2_16
-- Include them in the same file or as separate files if needed.
----------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity reg16_ld is
  port (
    clkp : in  std_logic;
    clr  : in  std_logic;
    ld   : in  std_logic;
    d    : in  std_logic_vector(15 downto 0);
    q    : out std_logic_vector(15 downto 0)
  );
end entity;

architecture beh of reg16_ld is
  signal r : std_logic_vector(15 downto 0);
begin
  process(clkp, clr)
  begin
    if clr = '1' then
      r <= (others => '0');
    elsif rising_edge(clkp) then
      if ld = '1' then
        r <= d;
      end if;
    end if;
  end process;
  q <= r;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity mux2_16 is
  port (
    sel  : in  std_logic;
    a    : in  std_logic_vector(15 downto 0);
    b    : in  std_logic_vector(15 downto 0);
    y    : out std_logic_vector(15 downto 0)
  );
end entity;

architecture comb of mux2_16 is
begin
  y <= a when sel = '1' else b;
end architecture;
