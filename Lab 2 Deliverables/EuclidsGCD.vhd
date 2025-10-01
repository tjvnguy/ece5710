
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity reg_n is
  generic ( N : natural := 4 );
  port (
   load : in  std_logic;       
    clk  : in  std_logic;
    clr  : in  std_logic;                               
    d    : in  std_logic_vector(N-1 downto 0);
    q    : out std_logic_vector(N-1 downto 0)
  );
end entity;

architecture rtl_reg of reg_n is
begin
  process(clk, clr)
  begin
    if clr = '1' then
      q <= (others => '0');
    elsif rising_edge(clk) then
      if load = '1' then
        q <= d;
      end if;
    end if;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_unsigned.all;

entity EuclidsGCD is
  generic ( N : natural := 4 );
  port (
    clk : in  std_logic;
    clr : in  std_logic;              
    X   : in  std_logic_vector(N-1 downto 0);       
    Y   : in  std_logic_vector(N-1 downto 0);       
    GCD : out std_logic_vector(N-1 downto 0);      
    done: out std_logic                           
  );
end entity;

architecture structural of EuclidsGCD is
  signal rx_q, ry_q : std_logic_vector(N-1 downto 0);

  signal rx_d, ry_d : std_logic_vector(N-1 downto 0);

  signal z_sm : std_logic_vector(N-1 downto 0);

  signal xmuxsel, ymuxsel : std_logic;
  signal xload,   yload   : std_logic;
begin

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

     rx_d <= z_sm when xmuxsel = '1' else X;
     ry_d <= z_sm when ymuxsel = '1' else Y;

  regX : entity work.reg_n(rtl_reg)
    generic map (N => N)
    port map (
      load => xload,
      clk  => clk,
      clr  => clr,
      d    => rx_d,
      q    => rx_q
    );

  regY : entity work.reg_n(rtl_reg)
    generic map (N => N)
    port map (
      load => yload,
      clk  => clk,
      clr  => clr,
      d    => ry_d,
      q    => ry_q
    );

  u_submax : entity work.submax
    generic map (N => N)
    port map ( 
    x => rx_q, 
    y => ry_q, 
    z => z_sm );

  done <= '1' when (rx_q = ry_q) else '0';
  GCD  <= z_sm when (z_sm > 0) else rx_q;     
  
end architecture structural;
