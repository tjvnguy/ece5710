
library ieee;
use ieee.std_logic_1164.all;
use IEEE.STD_LOGIC_unsigned.ALL;
use ieee.numeric_std.all;

entity mux2n is
  generic ( N : natural := 4 );
  port (
    x  : in  std_logic_vector(N-1 downto 0);
    y  : in  std_logic_vector(N-1 downto 0);
    lt : in  std_logic;
    z  : out std_logic_vector(N-1 downto 0)
  );
end entity;

architecture rtl of mux2n is
begin
  p1 : process (x,y,lt)
    begin
        if lt = '0' then
            z <= x;
        else
            z <= y;
        end if;
    end process; 
end architecture;

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_unsigned.ALL;
use ieee.numeric_std.all;
entity sub_n is
  generic ( N : natural := 4 );
  port (
    a : in  std_logic_vector(N-1 downto 0);
    b : in  std_logic_vector(N-1 downto 0);
    y : out std_logic_vector(N-1 downto 0)
  );
end entity;

architecture rtl of sub_n is
begin
  	process(a, b)
	begin
	y <= a - b;
   end process;
end architecture;


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_unsigned.ALL;
use ieee.numeric_std.all;
entity comp_lt_n is
  generic ( N : natural := 4 );
  port (
    x  : in  std_logic_vector(N-1 downto 0);
    y  : in  std_logic_vector(N-1 downto 0);
    lt : out std_logic
  );
end entity;

architecture rtl of comp_lt_n is
begin
  process(x, y)
	begin
		lt <= '0';
		if (x < y) then
			lt <= '1';
		elsif (x = y) then
			lt <= '0';
		elsif (x < y) then
			lt <= '0';
		end if;
	end process;
end architecture;


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_unsigned.ALL;
use ieee.numeric_std.all;

entity submax is
  generic ( N : natural := 4 );
  port (
    x : in  std_logic_vector(N-1 downto 0);
    y : in  std_logic_vector(N-1 downto 0);
    z : out std_logic_vector(N-1 downto 0)
  );
end entity;

architecture structural of submax is
  signal x_minus_y : std_logic_vector(N-1 downto 0);
  signal y_minus_x : std_logic_vector(N-1 downto 0);
  signal lt_xy     : std_logic;
begin
  u_sub_yx : entity work.sub_n
    generic map (N => N)
    port map    (a => y, b => x, y => y_minus_x);

  u_sub_xy : entity work.sub_n
    generic map (N => N)
    port map    (a => x, b => y, y => x_minus_y);

  u_cmp : entity work.comp_lt_n
    generic map (N => N)
    port map    (x => x, y => y, lt => lt_xy);

  u_mux : entity work.mux2n
    generic map (N => N)
    port map    (x => x_minus_y,
                 y => y_minus_x,
                 lt => lt_xy,
                 z  => z);
end architecture;