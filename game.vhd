library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity game is
    Port ( clk_25 : in  STD_LOGIC;
           rst    : in  STD_LOGIC;
          
           hysnch : out STD_LOGIC;
           vsynch : out STD_LOGIC;
           active : out STD_LOGIC;
          
           hpos   : out STD_LOGIC_VECTOR (9 downto 0);
           vpos   : out STD_LOGIC_VECTOR (9 downto 0));
end game;
