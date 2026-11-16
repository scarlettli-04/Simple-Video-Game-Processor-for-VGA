----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    14:43:09 11/16/2026 
-- Design Name: 
-- Module Name:    frame_gen - Behavioral 
-- Project Name: 
-- Target Devices: 
-- Tool versions: 
-- Description: 
--
-- Dependencies: 
--
-- Revision: 
-- Revision 0.01 - File Created
-- Additional Comments: 
--
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity frame_gen is
    Port ( clk        : in  STD_LOGIC;
           rst        : in  STD_LOGIC;

           hpos       : in  STD_LOGIC_VECTOR(9 downto 0);
           vpos       : in  STD_LOGIC_VECTOR(9 downto 0);
			  active		 : in  STD_LOGIC;
			  
			  ball_x_pos : in STD_LOGIC_VECTOR (9 downto 0);
			  ball_y_pos : in STD_LOGIC_VECTOR (9 downto 0);
			  p1			 : in STD_LOGIC_VECTOR (9 downto 0);
			  p2			 : in STD_LOGIC_VECTOR (9 downto 0);

           red        : out STD_LOGIC_VECTOR(7 downto 0);
           green      : out STD_LOGIC_VECTOR(7 downto 0);
           blue       : out STD_LOGIC_VECTOR(7 downto 0));
end frame_gen;

architecture Behavioral of frame_gen is
	 ------------------------ Dimensions ------------------------
    constant BALL_SIZE   : integer := 12;
    constant PADDLE_H    : integer := 80; -- paddle height
    constant PADDLE_W    : integer := 12; -- paddle width
    constant TOP_WALL    : integer := 10;
    constant BOTTOM_WALL : integer := 470;
	 constant RIGHT_WALL  : integer := 10;
    constant LEFT_WALL 	 : integer := 630;
    constant TOP_GATE    : integer := 100;
    constant BOTTOM_GATE : integer := 370;
	 constant SPEED		 : integer := 2;

begin
   --------------------- Colour generation --------------------
    process(hpos, vpos, ball_x_pos, ball_y_pos, p1, p2, active)
		 -- Horizontal and vertical positions for pixel
		 variable x : integer;
		 variable y : integer;
		 
		 -- Player position
		 variable p1_y : integer;
		 variable p2_y : integer;
		 
		 -- Ball position
		 variable ball_x : integer;
		 variable ball_y : integer;
		 
    begin
        x 		:= to_integer(unsigned(hpos));
        y 		:= to_integer(unsigned(vpos));
		  p1_y 	:= to_integer(unsigned(p1));
        p2_y 	:= to_integer(unsigned(p2));
		  ball_x := to_integer(unsigned(ball_x_pos));
        ball_y := to_integer(unsigned(ball_y_pos));
		  
		  if (active = '1') then
			  -- Default: Green background
			  red   <= "00000000";
			  green <= "11111111";
			  blue  <= "00000000";

			  -- White borders
			  if (x < TOP_WALL) or (x >= 630) or (y < TOP_WALL) or (y >= BOTTOM_WALL) then
					red   <= "11111111";
					green <= "11111111";
					blue  <= "11111111";

			  -- Blue player (p1)
			  -- Paddle width 12 between 30 and 42 
			  -- Paddle height is dynamic 
			  elsif (x >= 30) and (x < 42) and (y >= p1_y) and (y < p1_y + PADDLE_H) then
					red   <= "00000000";
					green <= "00000000";
					blue  <= "11111111";

			  -- Pink player (p2)
			  elsif (x >= 598) and (x < 610) and (y >= p2_y) and (y < p2_y + PADDLE_H) then
					red   <= "11111111";
					green <= "00000000";
					blue  <= "11111111";

			  -- Yellow ball
			  elsif (x >= ball_x) and (x < ball_x + BALL_SIZE) and (y >= ball_y) and (y < ball_y + BALL_SIZE) then
					-- Red ball once ball goes past gate
					if (x <= 10) or (x >= 640) then
						red   <= "11111111";
						green <= "00000000";
						blue  <= "00000000";
					end if;
					
					red   <= "11111111";
					green <= "11111111";
					blue  <= "00000000";
					
			  -- Dashed mid line
			  elsif (x >= 318) and (x <= 321) then
					red   <= "11111111";
					green <= "11111111";
					blue  <= "11111111";
			  end if;
		  end if;

    end process;
end Behavioral;

