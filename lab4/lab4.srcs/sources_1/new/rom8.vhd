library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_unsigned.all;

entity rom8 is
  port (
    addr : in  STD_LOGIC_VECTOR(2 downto 0);
    M    : out STD_LOGIC_VECTOR(7 downto 0)
  );
end rom8;

architecture rom8 of rom8 is
  -- M(7)=0, M(6)=tld, M(5)=nld, M(4)=msel, M(3:0)=fcode
  constant data0 : STD_LOGIC_VECTOR(7 downto 0) := x"50"; -- S@ (load T)
  constant data1 : STD_LOGIC_VECTOR(7 downto 0) := x"30"; -- S@ (load N)
  constant data2 : STD_LOGIC_VECTOR(7 downto 0) := x"60"; -- +  (a+b)
  constant data3 : STD_LOGIC_VECTOR(7 downto 0) := x"20"; -- DUP
  constant data4 : STD_LOGIC_VECTOR(7 downto 0) := x"48"; -- 2*
  constant data5 : STD_LOGIC_VECTOR(7 downto 0) := x"40"; -- +
  constant data6 : STD_LOGIC_VECTOR(7 downto 0) := x"49"; -- U2/
  constant data7 : STD_LOGIC_VECTOR(7 downto 0) := x"43"; -- 1+

  type rom_array is array (natural range <>) of STD_LOGIC_VECTOR(7 downto 0);
  constant rom : rom_array := (data0, data1, data2, data3, data4, data5, data6, data7);

begin
  process(addr)
    variable j : integer;
  begin
    j := conv_integer(addr);
    M <= rom(j);
  end process;
end architecture;
