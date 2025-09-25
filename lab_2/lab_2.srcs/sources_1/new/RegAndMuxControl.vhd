-- RegAndMuxControl.vhd
-- Behavioral control for the Euclid GCD datapath
-- Drives mux selects and register load enables based on RegisterX/ RegisterY.
--
-- MUX conventions (per diagram):
--   MX:  sel=0 -> external input x  | sel=1 -> SubMax.z
--   MY:  sel=0 -> external input y  | sel=1 -> SubMax.z
--
-- Control rules:
--   if X=0 and Y=0:      load both from external inputs (init)
--   elsif X>Y:           load X from SubMax.z (X - Y)
--   elsif Y>X:           load Y from SubMax.z (Y - X)
--   else (X=Y):          load none (done)

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity RegAndMuxCtrl is
  generic ( N : natural := 4 );
  port (
    -- Current register values (outputs of RegisterX and RegisterY)
    x       : in  std_logic_vector(N-1 downto 0);
    y       : in  std_logic_vector(N-1 downto 0);

    -- Control outputs to datapath
    xmuxsel : out std_logic;   -- MX select: 0=external x, 1=SubMax.z
    ymuxsel : out std_logic;   -- MY select: 0=external y, 1=SubMax.z
    xload   : out std_logic;   -- RegisterX load enable (active '1')
    yload   : out std_logic    -- RegisterY load enable (active '1')
  );
end entity RegAndMuxCtrl;

architecture behavioral of RegAndMuxCtrl is
begin
  -- Pure combinational controller
  process(x, y)
    variable xu : unsigned(N-1 downto 0);
    variable yu : unsigned(N-1 downto 0);
  begin
    xu := unsigned(x);
    yu := unsigned(y);

    -- safe defaults (no load, selects don't matter but keep tidy)
    xmuxsel <= '0';
    ymuxsel <= '0';
    xload   <= '0';
    yload   <= '0';

    if (xu = 0 and yu = 0) then
      -- Initialization: both registers cleared -> load external inputs
      xmuxsel <= '0';  -- take external x
      ymuxsel <= '0';  -- take external y
      xload   <= '1';
      yload   <= '1';

    elsif (xu > yu) then
      -- X > Y: X := X - Y via SubMax.z ; Y holds
      xmuxsel <= '1';  -- select SubMax.z into RegisterX
      xload   <= '1';
      -- ymuxsel don't-care; keep 0
      yload   <= '0';

    elsif (yu > xu) then
      -- Y > X: Y := Y - X via SubMax.z ; X holds
      ymuxsel <= '1';  -- select SubMax.z into RegisterY
      yload   <= '1';
      -- xmuxsel don't-care; keep 0
      xload   <= '0';

    else
      -- xu = yu: done; no loads (GCD available on both regs)
      -- (defaults already set to no-load)
      null;
    end if;
  end process;
end architecture behavioral;
