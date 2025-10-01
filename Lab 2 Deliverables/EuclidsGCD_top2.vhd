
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

entity EuclidsGCD_top2 is
  generic ( N : natural := 4 );
  port (
    mclk   : in  std_logic;                      
    btn    : in  std_logic_vector(3 downto 0);     
    sw     : in  std_logic_vector(7 downto 0);    
    a_to_g : out std_logic_vector(6 downto 0);    
    an     : out std_logic_vector(3 downto 0);     
    dp     : out std_logic                        
  );
end entity;

architecture top of EuclidsGCD_top2 is
  signal clk190_s, step_pulse : std_logic;
  signal gcd_s                : std_logic_vector(N-1 downto 0);

  signal seven_x : std_logic_vector(15 downto 0);
begin

  u_div : entity work.ClockDivider190Hz
    port map ( mclk => mclk, clr => btn(3), clk190 => clk190_s );

  u_pulse : entity work.ClockPulse
    port map ( cclk => clk190_s, clr => btn(3), inp => btn(2), outp => step_pulse );

  u_gcd : entity work.EuclidsGCD
    generic map (N => N)
    port map (
      clk  => step_pulse,
      clr  => btn(3),
      X    => sw(7 downto 4),
      Y    => sw(3 downto 0),
      GCD  => gcd_s,
      done => open
    );

  seven_x <= "0000" & sw(7 downto 4) & sw(3 downto 0) & gcd_s;

  u_seg : entity work.x7segb
    port map (
      clk    => mclk,        
      clr    => btn(3),
      x      => seven_x,      
      a_to_g => a_to_g,
      an     => an,
      dp     => dp
    );
end architecture;
