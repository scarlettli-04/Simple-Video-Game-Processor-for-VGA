----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    12:36:39 11/16/2026 
-- Design Name: 
-- Module Name:    game logic - Behavioral 
-- Project Name: 
-- Target Devices: 
-- Tool versions: 
-- Description:    game logic file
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

entity game_logic is
    Port ( clk			: in  STD_LOGIC;
		   rst			: in  STD_LOGIC;
		   frame_tick	: in  STD_LOGIC;

		   SW0			: in  STD_LOGIC; -- p1 movement up
		   SW1			: in  STD_LOGIC; -- p1 movement down
		   SW2			: in  STD_LOGIC; -- p2 movement up
		   SW3			: in  STD_LOGIC; -- p2 movement down

		   ball_x_pos	: out STD_LOGIC_VECTOR (9 downto 0);
		   ball_y_pos	: out STD_LOGIC_VECTOR (9 downto 0);
		   p1			: out STD_LOGIC_VECTOR (9 downto 0);
		   p2			: out STD_LOGIC_VECTOR (9 downto 0));
end game_logic;


architecture Behavioral of game_logic is
	--------------------- Dynamic elements ---------------------
	constant BALL_SIZE		: integer := 5;  -- HALF ball size
	constant PADDLE_H		: integer := 40; -- HALF paddle height
	constant PADDLE_W		: integer := 10; -- paddle width
	constant P1_X			: integer := 40; -- left edge of paddle 1
	constant P2_X			: integer := 590; -- left edge of paddle 2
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
	constant LEFT_WALL_x1	: integer := 10;
	constant LEFT_WALL_x2	: integer := 20;
	constant RIGHT_WALL_x1	: integer := 620;
	constant RIGHT_WALL_x2	: integer := 630;
	---------------------- Gate dimensions --------------------- 
	-- *Must interrupt the left and right walls
	constant TOP_GATE		: integer := 120;
	constant BOTTOM_GATE	: integer := 360;
	------------------------------------------------------------

	constant SPEED			: integer := 2;
	constant PAUSE			: integer := 30;
	signal pause_cnt		: integer range 0 to PAUSE := 0;

	---------------------- Ball position -----------------------
	-- *Ball starts in the middle of the active image area (640 x 480)
	signal ball_x			: integer range 0 to 639 := 320;
	signal ball_y			: integer range 0 to 479 := 240;

	---------------------- Ball movement -----------------------
	-- positive: move right or down
	-- negative: move left or up
	signal dx				: integer range -SPEED to SPEED := SPEED;
	signal dy				: integer range -SPEED to SPEED := SPEED;

	--------------------- Paddle positions ---------------------
	signal p1_y				: integer range 10 to 470 := 240;
	signal p2_y				: integer range 10 to 470 := 240;

begin    
	------------- Movement and collisions detection ------------
	process(clk, frame_tick)
		-- Variable definitions for ball position, ball direction, paddle direction, and gate flag
		variable n_x, n_y	: integer range -64 to 1023;
		variable n_dx, n_dy	: integer range -SPEED to SPEED;
		variable n_p1, n_p2	: integer range 0 to 1023;
		variable in_gate	: boolean;
	begin
		if (rising_edge(clk)) then
			if (rst = '1') then
				ball_x 	<= 320;
				ball_y 	<= 240;
				dx 		<= SPEED;
				dy 		<= SPEED;
				p1_y 	<= 240;
				p2_y 	<= 240;
			elsif (frame_tick = '1') then
				if(pause_cnt > 0) then
				------------------------ Goal score ------------------------
				-- Have ball pause red, then reset
					pause_cnt <= pause_cnt - 1;
					if (pause_cnt = 1)then
						ball_x 	<= 320;
						ball_y 	<= 240;
						dx 		<= SPEED;
						dy 		<= SPEED;
						p1_y 	<= 240;
						p2_y 	<= 240;
					end if;
				------------------------------------------------------------
				else
					-- Assigning variables to inputs
					n_p1 	:= 	p1_y;
					n_p2 	:= 	p2_y;
					n_x 	:= 	ball_x + dx;
					n_y 	:= 	ball_y + dy;
					n_dx 	:= 	dx;
					n_dy 	:= 	dy;
					--------------------- Player 1 movement --------------------
					-- Movement up and down is permitted if p1 position is between 20 < p1_y < 460
					if (SW0 = '1') and (n_p1 - PADDLE_H - SPEED >= TOP_WALL_y2) then
						n_p1 := n_p1 - SPEED; -- move paddle up
					end if;

					if (SW1 = '1') and (n_p1 + PADDLE_H + SPEED <= BOTTOM_WALL_y1) then
						n_p1 := n_p1 + SPEED; -- move paddle down
					end if;
					------------------------------------------------------------

					--------------------- Player 2 movement --------------------
					-- Movement up and down is permitted if p1 position is between 20 < p1_y < 460
					if (SW2 = '1') and (n_p2 - PADDLE_H - SPEED >= TOP_WALL_y2) then
						n_p2 := n_p2 - SPEED; -- move paddle up
					end if;

					if (SW3 = '1') and (n_p2 + PADDLE_H + SPEED <= BOTTOM_WALL_y1) then
						n_p2 := n_p2 + SPEED; -- move paddle down
					end if;
					------------------------------------------------------------

					----------------------- Ball movement ----------------------
					-- Top and bottom wall collisions
					if (n_y - BALL_SIZE <= TOP_WALL_y2) then
						n_dy := SPEED;
					elsif (n_y + BALL_SIZE >= BOTTOM_WALL_y1) then
						n_dy := -SPEED;
					end if;

					-- Left and right wall collisions
					-- First, check if ball is in gate, else bounces off wall
					in_gate := (n_y - BALL_SIZE > TOP_GATE) and (n_y + BALL_SIZE < BOTTOM_GATE);

					if (not in_gate) then
						if( n_x - BALL_SIZE <= LEFT_WALL_x2) then
							n_dx := SPEED;
						elsif (n_x + BALL_SIZE >= RIGHT_WALL_x1) then
							n_dx := -SPEED;
						end if;
					end if;

					-- Left paddle collision (p1)
					if (n_x - BALL_SIZE <= P1_X + PADDLE_W) and (n_x + BALL_SIZE >= P1_X) and (n_y + BALL_SIZE >= n_p1 - PADDLE_H) and (n_y - BALL_SIZE <= n_p1 + PADDLE_H) then
						if (n_x >= P1_X + PADDLE_W) then
							n_dx := SPEED; -- Front hit
						else
							n_dx := -SPEED; -- Back hit
						end if;

						-- Check if top or bottom paddle has collision
						if (n_y < n_p1 - PADDLE_H) then
							n_dy := -SPEED;
						elsif (n_y > n_p1 + PADDLE_H) then
							n_dy := SPEED;
						end if;
					end if;

					-- Right paddle collision (p2)
					if (n_x - BALL_SIZE <= P2_X + PADDLE_W) and (n_x + BALL_SIZE >= P2_X) and (n_y + BALL_SIZE >= n_p2 - PADDLE_H) and (n_y - BALL_SIZE <= n_p2 + PADDLE_H) then
						if (n_x <= P2_X + PADDLE_W) then
							n_dx := -SPEED; -- Front hit
						else
							n_dx := SPEED; -- Back hit
						end if;

						-- Check if top or bottom paddle has collision
						if (n_y < n_p2 - PADDLE_H) then
							n_dy := -SPEED;
						elsif (n_y > n_p2 + PADDLE_H) then
							n_dy := SPEED;
						end if;
					end if;

					-- Ball passes left or right gate
					if (n_x <= LEFT_WALL_x1) then
						n_x := LEFT_WALL_x1;
						pause_cnt <= PAUSE;
					elsif (n_x >= RIGHT_WALL_x2) then
						n_x := RIGHT_WALL_x2;
						pause_cnt <= PAUSE;
					end if;
					------------------------------------------------------------

					-- Update variables
					ball_x 	<= 	n_x;
					ball_y 	<= 	n_y;
					dx 		<= 	n_dx;
					dy 		<= 	n_dy;
					p1_y 	<= 	n_p1;
					p2_y 	<= 	n_p2;
				end if;		 
			end if;
		end if;
	end process;

	-- Set outputs
	ball_x_pos 	<= std_logic_vector(to_signed(ball_x, ball_x_pos'length));
	ball_y_pos 	<= std_logic_vector(to_signed(ball_y, ball_y_pos'length));
	p1 			<= std_logic_vector(to_signed(p1_y, p1'length));
	p2 			<= std_logic_vector(to_signed(p2_y, p2'length));

end Behavioral;
