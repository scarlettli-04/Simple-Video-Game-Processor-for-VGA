----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    12:36:39 11/16/2026 
-- Design Name: 
-- Module Name:    game - Behavioral 
-- Project Name: 
-- Target Devices: 
-- Tool versions: 
-- Description: 	 game logic file AND RGB generation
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
			  p1			 : out STD_LOGIC_VECTOR (9 downto 0);
			  p2			 : out STD_LOGIC_VECTOR (9 downto 0));
end game_logic;


architecture Behavioral of game_logic is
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
	 
	 ---------------------- Ball position -----------------------
    -- *Ball starts in the middle of the active image area (640 x 480)
    signal ball_x : integer range 0 to 639 := 320;
    signal ball_y : integer range 0 to 479 := 240;

    ---------------------- Ball movement -----------------------
    -- positive: move right or down
    -- -negative: move left or up
    signal dx : integer range -SPEED to SPEED := SPEED;
    signal dy : integer range -SPEED to SPEED := SPEED;

    --------------------- Paddle positions ---------------------
    signal p1_y : integer range 10 to 470 := 240;
    signal p2_y : integer range 10 to 470 := 240;

    --------------------- Game update pulse --------------------
    signal game_tick : STD_LOGIC := '0';
    signal counter : integer range 0 to 500000 := 0;

begin
    --------------------- Game update clock --------------------
    process(clk)
    begin
        if (rising_edge(clk)) then
            if (rst = '1') then
                counter <= 0;
                game_tick <= '0';
            elsif (counter = 500000) then
                counter <= 0;
                game_tick <= '1';
            else
                counter <= counter + 1;
                game_tick <= '0';
            end if;
        end if;
    end process;
    
    ------------- Movement and collisions detection ------------
    process(clk)
    begin
        if (rising_edge(clk)) then
            if (rst = '1') then
                ball_x <= 320;
                ball_y <= 240;
                dx <= 1;
                dy <= 1;
                p1_y <= 240;
                p2_y <= 240;
            elsif (game_tick = '1') then
                -- Player 1 movement
                if (SW0 = '1') or (p1_y > TOP_WALL) then
                    p1_y <= p1_y - SPEED; -- move paddle down
                elsif (SW1 = '1') or (p1_y < BOTTOM_WALL) then
                    p1_y <= p1_y + SPEED; -- move paddle up
                end if;

                -- Player 2 movement
                if (SW2 = '1') or (p2_y > TOP_WALL) then
                    p2_y <= p2_y - SPEED; -- move paddle down
                elsif (SW3 = '1') or (p2_y < BOTTOM_WALL) then
                    p2_y <= p2_y + SPEED; -- move paddle up
                end if;

                -- Ball movement
                ball_x <= ball_x + dx;
                ball_y <= ball_y + dy;

                -- Top and bottom wall collisions
                if (ball_y <= TOP_WALL) or (ball_y >= BOTTOM_WALL - BALL_SIZE) then
                    dy <= -dy;
                end if;
					 
					 -- Left and right wall collisions
                if ((ball_x <= RIGHT_WALL) and ((ball_y >= TOP_GATE) or (ball_y <= BOTTOM_GATE))) or
						 ((ball_x >= LEFT_WALL) and ((ball_y >= TOP_GATE) or (ball_y <= BOTTOM_GATE))) then
						  dx <= -dx;
                end if;

                -- Left paddle collision
                if (dx = -1) and (ball_x <= 40) and (ball_y + BALL_SIZE >= p1_y) and (ball_y <= p1_y + PADDLE_H) then
                    dx <= dx;
                end if;

                -- Right paddle collision
                if (dx = 1) and (ball_x + BALL_SIZE >= 600) and (ball_y + BALL_SIZE >= p2_y) and (ball_y <= p2_y + PADDLE_H) then
                    dx <= -dx;
                end if;

                -- Ball passes left or right gate
                if (ball_x <= 0) or (ball_x >= 640) then
                    ball_x <= 320;
						  ball_y <= 240;
						  dx <= 1;
						  dy <= 1;
						  p1_y <= 240;
						  p2_y <= 240;
                end if;
					 
					 ball_x_pos <= std_logic_vector(to_signed(ball_x, ball_x_pos'length));
					 ball_y_pos <= std_logic_vector(to_signed(ball_y, ball_y_pos'length));
					 p1 <= std_logic_vector(to_signed(p1_y, p1'length));
					 p2 <= std_logic_vector(to_signed(p2_y, p2'length));
					 
            end if;
        end if;
    end process;
end Behavioral;
