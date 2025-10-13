library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity calc_top is
  port (
    mclk   : in  std_logic;
    clr    : in  std_logic;
    btn    : in  std_logic_vector(0 downto 0);
    sw     : in  std_logic_vector(15 downto 0);

    an     : out std_logic_vector(7 downto 0);
    a_to_g : out std_logic_vector(6 downto 0);
    dp     : out std_logic
  );
end entity;

architecture rtl of calc_top is
  component clkdiv is
    port ( mclk: in std_logic; clr: in std_logic; clk190: out std_logic );
  end component;
  component clock_pulse is
    port ( clr: in std_logic; inp: in std_logic; clkp: out std_logic );
  end component;
  component pc is
    port ( clkp: in std_logic; clr: in std_logic; addr: out std_logic_vector(2 downto 0) );
  end component;
  component rom8 is
    port ( addr: in std_logic_vector(2 downto 0); M: out std_logic_vector(7 downto 0) );
  end component;
  component funit is
    port ( x, y: in std_logic_vector(15 downto 0);
           fcode: in std_logic_vector(3 downto 0);
           z: out std_logic_vector(15 downto 0) );
  end component;

  -- 32-bit x expected by your module
  component x7segb8 is
    port (
      mclk   : in  std_logic;
      x      : in  std_logic_vector(31 downto 0);
      an     : out std_logic_vector(7 downto 0);
      a_to_g : out std_logic_vector(6 downto 0);
      dp     : out std_logic
    );
  end component;

  component reg16_ld is
    port ( clkp, clr, ld: in std_logic;
           d: in std_logic_vector(15 downto 0);
           q: out std_logic_vector(15 downto 0) );
  end component;

  component mux2_16 is
    port ( sel: in std_logic;
           a, b: in std_logic_vector(15 downto 0);
           y: out std_logic_vector(15 downto 0) );
  end component;

  signal clkp   : std_logic;
  signal clk190 : std_logic;
  signal addr   : std_logic_vector(2 downto 0);
  signal M      : std_logic_vector(7 downto 0);

  alias fcode : std_logic_vector(3 downto 0) is M(3 downto 0);
  alias msel  : std_logic is M(4);
  alias nld   : std_logic is M(5);
  alias tld   : std_logic is M(6);

  signal t, n, z1, tin : std_logic_vector(15 downto 0);
  signal x_disp        : std_logic_vector(31 downto 0); -- for x7segb8
begin
  -- clocks
  u_div   : clkdiv       port map ( mclk => mclk, clr => clr, clk190 => clk190 );
  u_pulse : clock_pulse  port map ( clr => clr, inp => btn(0), clkp => clkp );

  -- control
  u_pc  : pc  port map ( clkp => clkp, clr => clr, addr => addr );
  u_rom : rom8 port map ( addr => addr, M => M );

  -- datapath
  u_mux : mux2_16  port map ( sel => msel, a => sw, b => z1, y => tin );
  u_T   : reg16_ld port map ( clkp => clkp, clr => clr, ld => tld, d => tin, q => t );
  u_N   : reg16_ld port map ( clkp => clkp, clr => clr, ld => nld, d => t,   q => n );
  u_ALU : funit    port map ( x => t, y => n, fcode => fcode, z => z1 );

  -- 32-bit display bus: show N in upper half, T in lower half
  x_disp <= n & t;

  u_disp : x7segb8
    port map ( mclk => mclk, x => x_disp, an => an, a_to_g => a_to_g, dp => dp );
end architecture;
