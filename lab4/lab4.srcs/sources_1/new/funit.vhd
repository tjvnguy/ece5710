-- ==========================================================
-- File: funit.vhd
-- Description: 16-bit Function Unit (ALU) for Forth instructions
-- ==========================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity funit is
  port (
    x      : in  std_logic_vector(15 downto 0);
    y      : in  std_logic_vector(15 downto 0);
    fcode  : in  std_logic_vector(3 downto 0);
    z      : out std_logic_vector(15 downto 0)
  );
end entity;

architecture rtl of funit is
  signal x_s, y_s : signed(15 downto 0);
  signal temp     : signed(15 downto 0);
begin
  x_s <= signed(x);
  y_s <= signed(y);

  process(x_s, y_s, fcode)
  begin
    case fcode is
      when x"0" => temp <= x_s + y_s;                       -- +
      when x"1" => temp <= x_s - y_s;                       -- -
      when x"2" => temp <= x_s - 1;                         -- 1-
      when x"3" => temp <= x_s + 1;                         -- 1+
      when x"4" => temp <= not x_s;                         -- INVERT
      when x"5" => temp <= x_s and y_s;                     -- AND
      when x"6" => temp <= x_s or y_s;                      -- OR
      when x"7" => temp <= x_s xor y_s;                     -- XOR
      when x"8" => temp <= shift_left(x_s, 1);              -- 2*
      when x"9" => temp <= shift_right(x_s, 1);             -- U2/
      when x"A" => temp <= shift_right(x_s, 1);             -- 2/ (arithmetic)
      when x"B" => temp <= -x_s;                            -- NEGATE
      when x"C" =>
        if x_s < 0 then
          temp <= (others => '0');
        else
          temp <= to_signed(2 ** to_integer(x_s), 16);      -- 2**x
        end if;
      when x"D" => temp <= (others => '0');                 -- FALSE
      when x"E" => temp <= (others => '1');                 -- TRUE
      when x"F" => temp <= y_s;                             -- Y (pass-through)
      when others => temp <= (others => '0');
    end case;
  end process;

  z <= std_logic_vector(temp);
end architecture;
