library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity vga_controller is
    Port ( clk       : in  STD_LOGIC;
           SW0       : in  STD_LOGIC; -- p1 movement up
           SW1       : in  STD_LOGIC; -- p1 movement down
           SW2       : in  STD_LOGIC; -- p2 movement up
           SW3       : in  STD_LOGIC; -- p2 movement down
end vga_controller;

  
architecture Behavioral of vga_controller is
  component clock_divider is
    Port ( clk_in  : in  STD_LOGIC;
           clk_out : out STD_LOGIC);
  end component;
  
  component vga_sync is
    Port ( clk_25 : in  STD_LOGIC;
           rst    : in  STD_LOGIC;
          
           hsync  : out STD_LOGIC;
           vsync  : out STD_LOGIC;
           active : out STD_LOGIC;
          
           hpos   : out STD_LOGIC_VECTOR (9 downto 0);
           vpos   : out STD_LOGIC_VECTOR (9 downto 0));
  end component;

  component game is
    Port ( clk       : in  STD_LOGIC;
           rst       : in  STD_LOGIC;

           SW0       : in  STD_LOGIC; -- p1 movement up
           SW1       : in  STD_LOGIC; -- p1 movement down
           SW2       : in  STD_LOGIC; -- p2 movement up
           SW3       : in  STD_LOGIC; -- p2 movement down

           hpos      : in  STD_LOGIC_VECTOR(9 downto 0);
           vpos      : in  STD_LOGIC_VECTOR(9 downto 0);

           red       : out STD_LOGIC_VECTOR(7 downto 0);
           green     : out STD_LOGIC_VECTOR(7 downto 0);
           blue      : out STD_LOGIC_VECTOR(7 downto 0));
end component;

signal DAC_clk   : STD_LOGIC;
signal reset     : STD_LOGIC;
signal x         : STD_LOGIC_VECTOR (9 downto 0);
signal y         : STD_LOGIC_VECTOR (9 downto 0);

begin
  sys_clock_divider : clock_divider 
      Port map ( clk     => clk,
                 clk_out => DAC_clk);

  sys_vga_sync : vga_sync
      Port map ( clk_25  => DAC_clk,
                 rst     => reset,
                 hsync   => hsync,
                 vsync   => vsync,
                 active  => active,
                 hpos    => x,
                 vpos    => y);
  
  sys_game : game
    Port map ( clk     => clk,
               rst     => reset,
               SW0     => SW0,
               SW1     => SW1,
               SW2     => SW2,
               SW3     => SW3,
               hpos    => x,
               vpos    => y,
               red     => red,
               green   => green,
               blue    => blue);
end Behavioral;
