library ieee;
use ieee.std_logic_1164.all;

entity calc_tb is
end entity;

architecture tb of calc_tb is
  signal mclk   : std_logic := '0';
  signal clr    : std_logic := '0';
  signal btn    : std_logic_vector(0 downto 0) := (others => '0');
  signal sw     : std_logic_vector(15 downto 0) := (others => '0');
  signal an     : std_logic_vector(7 downto 0);
  signal a_to_g : std_logic_vector(6 downto 0);
  signal dp     : std_logic;
begin
  -- 100 MHz
  mclk <= not mclk after 5 ns;

  dut: entity work.calc_top
    port map (
      mclk => mclk, clr => clr, btn => btn, sw => sw,
      an => an, a_to_g => a_to_g, dp => dp
    );

  stim: process
    procedure press is
    begin
      btn(0) <= '1';  wait for 80 ns;
      btn(0) <= '0';  wait for 120 ns;
    end procedure;
  begin
    clr <= '1'; wait for 100 ns; clr <= '0'; wait for 100 ns;

    -- step 1: S@ -> T  (b)
    sw <= x"5311"; press;

    -- step 2: S@ -> N  (a)
    sw <= x"1234"; press;

    -- steps 3..8: +, DUP, 2*, +, U2/, 1+
    press; press; press; press; press; press;

    wait for 2 us;
  end process;
end architecture;
