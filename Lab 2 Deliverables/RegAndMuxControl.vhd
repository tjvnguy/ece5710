
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity RegAndMuxCtrl is
  generic ( N : natural := 4 );
  port (
    x       : in  std_logic_vector(N-1 downto 0);
    y       : in  std_logic_vector(N-1 downto 0);

    xmuxsel : out std_logic;  
    ymuxsel : out std_logic; 
    xload   : out std_logic;   
    yload   : out std_logic    
  );
end entity RegAndMuxCtrl;

architecture behavioral of RegAndMuxCtrl is
begin

  process(x, y)
    variable xu : unsigned(N-1 downto 0);
    variable yu : unsigned(N-1 downto 0);
  begin
    xu := unsigned(x);
    yu := unsigned(y);

    xmuxsel <= '0';
    ymuxsel <= '0';
    xload   <= '0';
    yload   <= '0';

    if (xu = 0 and yu = 0) then
      xmuxsel <= '0';  
      ymuxsel <= '0';  
      xload   <= '1';
      yload   <= '1';

    elsif (xu > yu) then
      xmuxsel <= '1';  
      xload   <= '1';
      yload   <= '0';

    elsif (yu > xu) then
      ymuxsel <= '1';  
      yload   <= '1';
      xload   <= '0';

    else

      null;
    end if;
  end process;
end architecture behavioral;
