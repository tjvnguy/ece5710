-- ==========================================================
-- File: funit_tb.vhd
-- ==========================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity funit_tb is
end entity;

architecture tb of funit_tb is
  signal x, y, z : std_logic_vector(15 downto 0);
  signal fcode   : std_logic_vector(3 downto 0);
begin
  uut: entity work.funit
    port map (
      x => x,
      y => y,
      fcode => fcode,
      z => z
    );

  process
    variable i : integer;
  begin
    x <= x"ABBA";
    y <= x"00B1";
    for i in 0 to 15 loop
      fcode <= std_logic_vector(to_unsigned(i, 4));
      wait for 10 ns;
    end loop;
    wait;
  end process;
end architecture;
