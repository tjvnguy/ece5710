-- EuclidsGCD_tb.vhd
-- Tests EuclidsGCD for (14,6) => 2 and (9,15) => 3

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity EuclidsGCD_tb is
end entity;

architecture tb of EuclidsGCD_tb is
  constant N           : natural := 4;       -- 4 bits covers 0..15
  constant CLK_PERIOD  : time    := 10 ns;

  signal clk  : std_logic := '0';
  signal rst  : std_logic := '0';
  signal X    : std_logic_vector(N-1 downto 0) := (others => '0');
  signal Y    : std_logic_vector(N-1 downto 0) := (others => '0');
  signal GCD  : std_logic_vector(N-1 downto 0);
  signal done : std_logic;

  -- convenience
  function slv(v : natural) return std_logic_vector is
  begin
    return std_logic_vector(to_unsigned(v, N));
  end;
begin
  --------------------------------------------------------------------
  -- Clock
  --------------------------------------------------------------------
  clk <= not clk after CLK_PERIOD/2;

  --------------------------------------------------------------------
  -- DUT
  --------------------------------------------------------------------
  dut : entity work.EuclidsGCD
    generic map (N => N)
    port map (
      clk  => clk,
      rst  => rst,
      X    => X,
      Y    => Y,
      GCD  => GCD,
      done => done
    );

  --------------------------------------------------------------------
  -- Stimulus
  --------------------------------------------------------------------
  stim : process
    procedure run_case(xi, yi : natural) is
      variable cycles : integer := 0;
      constant MAX_CYCLES : integer := 64;
    begin
      -- Apply inputs and reset to clear regs -> controller will load X,Y
      X   <= slv(xi);
      Y   <= slv(yi);
      rst <= '1';
      wait for 2*CLK_PERIOD;
      rst <= '0';

      -- Iterate until 'done' asserted (X=Y)
      while done = '0' loop
        wait until rising_edge(clk);
        cycles := cycles + 1;
        
      end loop;

      -- Check result
      
      -- small gap before next test
      --wait for 5*CLK_PERIOD;
    end procedure;
  begin
    -- Case 1: x=14, y=6 => gcd=2
    run_case(14, 6);

    -- Case 2: x=9, y=15 => gcd=3
    run_case(9, 15);

  end process;

end architecture;
