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
    Port ( clk        : in  STD_LOGIC;
           rst        : in  STD_LOGIC;

           SW0        : in  STD_LOGIC; -- p1 movement up
           SW1        : in  STD_LOGIC; -- p1 movement down
           SW2        : in  STD_LOGIC; -- p2 movement up
           SW3        : in  STD_LOGIC; -- p2 movement down
			  
		   ball_x_pos : out STD_LOGIC_VECTOR (9 downto 0);
		   ball_y_pos : out STD_LOGIC_VECTOR (9 downto 0);
		   p1		  : out STD_LOGIC_VECTOR (9 downto 0);
		   p2		  : out STD_LOGIC_VECTOR (9 downto 0));
end game_logic;


architecture Behavioral of game_logic is
	--------------------- Dynamic elements ---------------------
    constant BALL_SIZE   	: integer := 5;  -- HALF ball size
    constant PADDLE_H    	: integer := 40; -- HALF paddle height
    constant PADDLE_W    	: integer := 10; -- paddle width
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
	constant TOP_GATE    : integer := 100;
    constant BOTTOM_GATE : integer := 360;
	------------------------------------------------------------

	constant SPEED		 : integer := 2;
	 
	---------------------- Ball position -----------------------
    -- *Ball starts in the middle of the active image area (640 x 480)
    signal ball_x 		: integer range 0 to 639 := 320;
    signal ball_y 		: integer range 0 to 479 := 240;

    ---------------------- Ball movement -----------------------
    -- positive: move right or down
    -- -negative: move left or up
    signal dx 			: integer range -SPEED to SPEED := SPEED;
    signal dy 			: integer range -SPEED to SPEED := SPEED;

    --------------------- Paddle positions ---------------------
    signal p1_y 		: integer range 10 to 470 := 240;
    signal p2_y 		: integer range 10 to 470 := 240;

    --------------------- Game update pulse --------------------
    signal game_tick 	: STD_LOGIC := '0';
    signal counter 		: integer range 0 to 500000 := 0;

begin
    --------------------- Game update clock --------------------
    process(clk)
    begin
        if (rising_edge(clk)) then
            if (rst = '1') then
                counter 	<= 0;
                game_tick 	<= '0';
            elsif (counter = 500000) then
                counter 	<= 0;
                game_tick 	<= '1';
            else
                counter 	<= counter + 1;
                game_tick 	<= '0';
            end if;
        end if;
    end process;
    
    ------------- Movement and collisions detection ------------
    process(clk)
    begin
        if (rising_edge(clk)) then
            if (rst = '1') then
                ball_x 	<= 320;
                ball_y 	<= 240;
                dx 		<= SPEED;
                dy 		<= SPEED;
                p1_y 	<= 240;
                p2_y 	<= 240;
            elsif (game_tick = '1') then
                --------------------- Player 1 movement --------------------
				-- Movement up and down is permitted if p1 position is between 20 < p1_y < 460
                if (SW0 = '1') and (p1_y + BALL_SIZE < TOP_WALL_y2) then
                    p1_y <= p1_y - SPEED; -- move paddle up
				end if;

                if (SW1 = '1') and (p1_y - BALL_SIZE > BOTTOM_WALL_y1) then
                    p1_y <= p1_y + SPEED; -- move paddle down
                end if;
				------------------------------------------------------------

                --------------------- Player 2 movement --------------------
				-- Movement up and down is permitted if p1 position is between 20 < p1_y < 460
                if (SW2 = '1') and (p2_y + BALL_SIZE < TOP_WALL_y2) then
                    p2_y <= p2_y - SPEED; -- move paddle up
                end if;

				if (SW3 = '1') and (p2_y - BALL_SIZE > BOTTOM_WALL_y1) then
                    p2_y <= p2_y + SPEED; -- move paddle down
                end if;
				------------------------------------------------------------

                ----------------------- Ball movement ----------------------
                ball_x <= ball_x + dx;
                ball_y <= ball_y + dy;

                -- Top and bottom wall collisions
                if (ball_y - BALL_SIZE <= TOP_WALL_y2) or (ball_y + BALL_SIZE >= BOTTOM_WALL_y1) then
                    dy <= -dy;
                end if;
					 
				-- Left and right wall collisions
                if (ball_x - BALL_SIZE <= RIGHT_WALL_x2) or (ball_x + BALL_SIZE >= LEFT_WALL_x1) then
					-- Check if ball hits gate, y-direction changes
					if (ball_y - BALL_SIZE <= TOP_GATE) or (ball_y + BALL_SIZE >= BOTTOM_GATE) then
						dy <= -dy;
					end if;
					-- x-direction changes regardless
					dx <= -dx;
                end if;

                -- Left paddle collision (p1)
				-- Paddles comes out 40 pixels from left
                if (ball_x - BALL_SIZE <= 40 + PADDLE_W) and (ball_x + BALL_SIZE >= 40) and (ball_y + BALL_SIZE >= p1_y - PADDLE_H) and (ball_y - BALL_SIZE <= p1_y + PADDLE_H) then
					dx <= -dx;
					-- Check if ball hits top or bottom of paddle specifically
					if (ball_y + BALL_SIZE >= p1_y - PADDLE_H) or (ball_y - BALL_SIZE <= p1_y + PADDLE_H) then
						dy <= -dy;
					end if;
                end if;

                -- Right paddle collision (p2)
				-- Paddles outer edge is at 590 pixels
                if (ball_x - BALL_SIZE <= 590 + PADDLE_W) and (ball_x + BALL_SIZE >= 590) and (ball_y + BALL_SIZE >= p2_y - PADDLE_H) and (ball_y - BALL_SIZE <= p2_y + PADDLE_H) then
                    dx <= -dx;
					-- Check if ball hits top or bottom of paddle specifically
					if (ball_y + BALL_SIZE >= p2_y - PADDLE_H) or (ball_y - BALL_SIZE <= p2_y + PADDLE_H) then
						dy <= -dy;
					end if;
                end if;

                -- Ball passes left or right gate
                if (ball_x <= 0) or (ball_x >= 640) then
	                ball_x 	<= 320;
	                ball_y 	<= 240;
	                dx 		<= SPEED;
	                dy 		<= SPEED;
	                p1_y 	<= 240;
	                p2_y 	<= 240;
                end if;
				------------------------------------------------------------
					 
				 ball_x_pos <= std_logic_vector(to_signed(ball_x, ball_x_pos'length));
				 ball_y_pos <= std_logic_vector(to_signed(ball_y, ball_y_pos'length));
				 p1 <= std_logic_vector(to_signed(p1_y, p1'length));
				 p2 <= std_logic_vector(to_signed(p2_y, p2'length));
					 
            end if;
        end if;
    end process;
end Behavioral;
