
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity ClockDivider190Hz is
  port (
    mclk   : in  std_logic;   
    clr    : in  std_logic;    
    clk190 : out std_logic  
  );
end entity;

architecture rtl of ClockDivider190Hz is
  signal q : std_logic_vector(23 downto 0);
begin
  process(mclk, clr)
  begin
    if clr = '1' then
      q<=X"000000";
    elsif rising_edge(mclk) then
     q <=  q+1;
    end if;
  end process;
  clk190 <= q(18);
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity ClockPulse is
  port (
    cclk : in  std_logic;
    clr  : in  std_logic;  
    inp  : in  std_logic;  
    outp : out std_logic   
  );
end entity;

architecture rtl of ClockPulse is
  signal delay1, delay2, delay3 : std_logic := '0';
begin
  process(cclk, clr)
  begin
    if clr = '1' then
      delay1 <= '0';
      delay2 <= '0';
      delay3 <= '0';
    elsif rising_edge(cclk) then
      delay1 <= inp;      
      delay2 <= delay1;     
      delay3 <= delay2;     
    end if;
  end process;

  outp <= delay1 and delay2 and not delay3;
end architecture;



library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity EuclidsGCD_top is
  generic ( N : natural := 4 );
  port (
    mclk : in  std_logic;               
    btn  : in  std_logic_vector(3 downto 2);   
    sw   : in  std_logic_vector(7 downto 0);   
    ld   : out std_logic_vector(7 downto 0)      
  );
end entity;

architecture top of EuclidsGCD_top is
  signal clk190_s   : std_logic;
  signal step_pulse : std_logic;
  signal gcd_s      : std_logic_vector(N-1 downto 0);
  signal done_s     : std_logic;  
begin

  u_div : entity work.ClockDivider190Hz
    port map (
      mclk   => mclk,
      clr    => btn(3),
      clk190 => clk190_s
    );

  u_pulse : entity work.ClockPulse
    port map (
      cclk => clk190_s,
      clr  => btn(3),
      inp  => btn(2),
      outp => step_pulse
    );

  u_gcd : entity work.EuclidsGCD
    generic map (N => N)
    port map (
      clk  => step_pulse,    
      clr  => btn(3),             
      X    => sw(7 downto 4),
      Y    => sw(3 downto 0),
      GCD  => gcd_s,
      done => done_s
    );


  ld(7 downto 4) <= gcd_s;
  ld(3 downto 1) <= (others => '0');
  ld(0)          <= '0';  -- or: done_s

end architecture;
