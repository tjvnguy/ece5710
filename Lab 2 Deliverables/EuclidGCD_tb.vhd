
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity EuclidsGCD_tb is
end entity;

architecture tb of EuclidsGCD_tb is
  constant N           : natural := 4; 
  constant CLK_PERIOD  : time    := 5 ns;

  signal clk  : std_logic := '0';
  signal clr  : std_logic := '0';
  signal X    : std_logic_vector(N-1 downto 0) := (others => '0');
  signal Y    : std_logic_vector(N-1 downto 0) := (others => '0');
  signal GCD  : std_logic_vector(N-1 downto 0);
  signal done : std_logic;

  function slv(v : natural) return std_logic_vector is
  begin
    return std_logic_vector(to_unsigned(v, N));
  end;
begin

  clk <= not clk after CLK_PERIOD/2;

  dut : entity work.EuclidsGCD
    generic map (N => N)
    port map (
      clk  => clk,
      clr  => clr,
      X    => X,
      Y    => Y,
      GCD  => GCD,
      done => done
    );

  stim : process
    procedure run_case(xi, yi : natural) is
      variable cycles : integer := 0;
      constant MAX_CYCLES : integer :=10;
    begin
      X   <= slv(xi);
      Y   <= slv(yi);
      clr <= '1';
      wait for 1*CLK_PERIOD;
      clr <= '0';

      while done = '0' loop
        wait until rising_edge(clk);
        cycles := cycles + 1;
   
      end loop;
      wait for 5*CLK_PERIOD;

    end procedure;
  begin
    -- Case 1: x=14, y=6 => gcd=2
    run_case(14, 6);
    
    -- Case 2: x=9, y=15 => gcd=3
   run_case(9, 15);

    wait;
  end process;

end architecture;
