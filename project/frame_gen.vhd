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
-- Description:    RGB generation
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
	Port ( clk			: in  STD_LOGIC;
		   rst			: in  STD_LOGIC;

		   hpos			: in  STD_LOGIC_VECTOR(9 downto 0);
		   vpos			: in  STD_LOGIC_VECTOR(9 downto 0);
		   active 		: in  STD_LOGIC;

		   ball_x_pos	: in STD_LOGIC_VECTOR (9 downto 0);
		   ball_y_pos 	: in STD_LOGIC_VECTOR (9 downto 0);
		   p1			: in STD_LOGIC_VECTOR (9 downto 0);
		   p2			: in STD_LOGIC_VECTOR (9 downto 0);

		   red			: out STD_LOGIC_VECTOR(7 downto 0);
		   green		: out STD_LOGIC_VECTOR(7 downto 0);
		   blue			: out STD_LOGIC_VECTOR(7 downto 0));
end frame_gen;

architecture Behavioral of frame_gen is
	--------------------- Dynamic elements ---------------------
	constant BALL_SIZE   	: integer := 5; 	-- HALF ball size
	constant PADDLE_H    	: integer := 40; 	-- HALF paddle height
	constant PADDLE_W    	: integer := 10; 	-- paddle width
	constant P1_X 			: integer := 40; 	-- left edge of paddle 1
	constant P2_X			: integer := 590; 	-- left edge of paddle 2
	------------------------------------------------------------
	-- Border dimensions: Top and bottom wall length
	constant WALL_LENGTH_x1	: integer := 10;
	constant WALL_LENGTH_x2	: integer := 630;
	-- Border dimensions: Top and bottom wall width
	constant TOP_WALL_y1	: integer := 10;
	constant TOP_WALL_y2	: integer := 20;
	constant BOTTOM_WALL_y1	: integer := 460;
	constant BOTTOM_WALL_y2	: integer := 470;
	-- Border dimensions: Right and left wall length
	constant WALL_LENGTH_y1	: integer := 20;
	constant WALL_LENGTH_y2	: integer := 460; 
	-- Border dimensions: Right and left wall width
	constant RIGHT_WALL_x1	: integer := 10;
	constant RIGHT_WALL_x2	: integer := 20;
	constant LEFT_WALL_x1	: integer := 620;
	constant LEFT_WALL_x2	: integer := 630;
	---------------------- Gate dimensions --------------------- 
	-- *Must interrupt the left and right walls
	constant TOP_GATE		: integer := 120;
	constant BOTTOM_GATE 	: integer := 360;
	------------------------------------------------------------

begin
	--------------------- Colour generation --------------------
	process(clk, rst, hpos, vpos, active, ball_x_pos, ball_y_pos, p1, p2)
		-- Horizontal and vertical positions for pixel
		variable x		: integer;
		variable y		: integer;
		-- Player position
		variable p1_y	: integer;
		variable p2_y	: integer;
		-- Ball position
		variable ball_x	: integer;
		variable ball_y	: integer;
	begin
		if rising_edge(clk) then
			-- Assigning input values to variabels
			x		:= to_integer(unsigned(hpos));
			y		:= to_integer(unsigned(vpos));
			p1_y	:= to_integer(unsigned(p1));
			p2_y	:= to_integer(unsigned(p2));
			ball_x	:= to_integer(unsigned(ball_x_pos));
			ball_y	:= to_integer(unsigned(ball_y_pos));
			if (rst = '1') then
				-- Default: Green background
				red   <= "00000000";
				green <= "11111111";
				blue  <= "00000000";
			else
				if (active = '1') then
					-- Default: Green background
					red   <= "00000000";
					green <= "11111111";
					blue  <= "00000000";

					---------------------- White border generation ---------------------
					if ((x >= WALL_LENGTH_x1) and (x <= WALL_LENGTH_x2)) and 
					(((y >= TOP_WALL_y1) and (y <= TOP_WALL_y2)) or ((y >= BOTTOM_WALL_y1) and (y <= BOTTOM_WALL_y2))) then
						-- Top and bottom border
						-- Check if hpos is between wall length 10 < x < 630
						-- Check if vpos is either i) 10 < y < 20; ii) 460 < y < 470
						red   <= "11111111";
						green <= "11111111";
						blue  <= "11111111";
					elsif (((y >= WALL_LENGTH_y1) and (y <= TOP_GATE)) or ((y >= BOTTOM_GATE) and (y <= WALL_LENGTH_y2))) and 
					(((x >= RIGHT_WALL_x1) and (x <= RIGHT_WALL_x2)) or ((x >= LEFT_WALL_x1) and (x <= LEFT_WALL_x2))) then
						-- Left and right border (not including space allocated for gate)
						-- Check if vpos is between wall length i) 20 < y < 100; ii) 360 < y < 460
						-- Check if hpos is either i) 10 < y < 20; ii) 460 < y < 470
						red   <= "11111111";
						green <= "11111111";
						blue  <= "11111111";
					--------------------------------------------------------------------

					-------------------- Blue paddle generation (p1) -------------------
					-- Paddle comes out 40 pixels from left (border ends at 20 --> leaves a 20 pixel gap)
					-- Check if hpos is between 40 < x < 50 AND vpos is between (p1_y - 40) < y < (p1_y + 40)
					elsif (x >= P1_X) and (x <= P1_X + PADDLE_W) and (y >= p1_y - PADDLE_H) and (y <= p1_y + PADDLE_H) then
						red   <= "00000000";
						green <= "00000000";
						blue  <= "11111111";
					--------------------------------------------------------------------

					-------------------- Pink paddle generation (p2) -------------------
					-- Paddle comes out 590 pixels from left (border ends at 620 --> leaves a 20 pixel gap after adding paddle width)
					-- Check if hpos is between 590 < x < 600 AND vpos is between (p2_y - 40) < y < (p2_y + 40)
					elsif (x >= P2_X) and (x <= P2_X + PADDLE_W) and (y >= p2_y - PADDLE_H) and (y <= p2_y + PADDLE_H) then
						red   <= "11111111";
						green <= "00000000";
						blue  <= "11111111";
					--------------------------------------------------------------------

					----------------------- Ball generation (p2) -----------------------
					-- Check if hpos is between (ball_x - 5) < x < (ball_x + 5)
					-- and if vpos is between (ball_y - 5) < y < (ball_y + 5)
					elsif (x >= ball_x - BALL_SIZE) and (x <= ball_x + BALL_SIZE) and (y >= ball_y - BALL_SIZE) and (y <= ball_y + BALL_SIZE) then
						-- Check if ball passes gate --> ball changes to red
						if (ball_x <= RIGHT_WALL_x1) or (ball_x >= LEFT_WALL_x2) then
							red   <= "11111111";
							green <= "00000000";
							blue  <= "00000000";
						else
							-- Otherwise, ball is yellow
							red   <= "11111111";
							green <= "11111111";
							blue  <= "00000000";
						end if;
					--------------------------------------------------------------------

					--------------------------- Center point ---------------------------
					-- Check if hpos is between 318 < x < 322
					-- Check if vpos is between intervals of 55
					elsif (x >= 318) and (x <= 322) and 
					(((y > TOP_WALL_y2) and (y < 75)) or ((y > 130) and (y < 185)) or ((y > 240) and (y < 295)) or ((y > 350) and (y < 405))) then
						red   <= "00000000";
						green <= "00000000";
						blue  <= "00000000";
					end if;
					--------------------------------------------------------------------
				else
					-- If screen is not active, it is black
					red   <= "00000000";
					green <= "00000000";
					blue  <= "00000000";
				end if;
			end if;
		end if;
	end process;
end Behavioral;
