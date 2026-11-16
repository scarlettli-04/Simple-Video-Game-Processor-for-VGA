library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity game is
    Port ( clk    : in  STD_LOGIC;
           rst    : in  STD_LOGIC;

           SW0       : in  STD_LOGIC;
           SW1       : in  STD_LOGIC;
           SW2       : in  STD_LOGIC;
           SW3       : in  STD_LOGIC;

           pixel_x   : in  STD_LOGIC_VECTOR(9 downto 0);
           pixel_y   : in  STD_LOGIC_VECTOR(9 downto 0);

           red       : out STD_LOGIC_VECTOR(7 downto 0);
           green     : out STD_LOGIC_VECTOR(7 downto 0);
           blue      : out STD_LOGIC_VECTOR(7 downto 0));
end game;


architecture Behavioral of game is
    ---------------------- Ball position ----------------------
    signal ball_x : integer range 0 to 639 := 320;
    signal ball_y : integer range 0 to 479 := 240;

    ---------------------- Ball direction ---------------------
    signal dx : integer range -1 to 1 := 1;
    signal dy : integer range -1 to 1 := 1;

    --------------------- Paddle positions --------------------
    signal p1_y : integer range 10 to 400 := 200;
    signal p2_y : integer range 10 to 400 := 200;

    ------------------------ Dimensions ------------------------
    constant BALL_SIZE   : integer := 12;
    constant PADDLE_H    : integer := 70;
    constant PADDLE_W    : integer := 12;

    constant TOP_WALL    : integer := 10;
    constant BOTTOM_WALL : integer := 470;

    --------------------- Game update pulse ---------------------
    signal game_tick : STD_LOGIC := '0';
    signal counter : integer range 0 to 1000000 := 0;

begin
    --------------------- Game update clock ---------------------
    process(clk)
    begin
        if (rising_edge(clk)) then

            if (reset = '1') then
                counter <= 0;
                game_tick <= '0';
            elsif (counter = 1000000) then
                counter <= 0;
                game_tick <= '1';
            else
                counter <= counter + 1;
                game_tick <= '0';
            end if;
        end if;
    end process;
    
    ------------- Movement and collisions detection -------------
    process(clk)
    begin
        if (rising_edge(clk)) then
            if (reset = '1') then
                ball_x <= 320;
                ball_y <= 240;
        
                dx <= 1;
                dy <= 1;

                player1_y <= 200;
                player2_y <= 200;
            elsif (game_tick = '1') then
                -- Player 1 movement
                if (SW0 = '1') and (p1_y > 10) then
                    p1_y <= p1_y - 5;
                elsif (SW1 = '1') and (player1_y < 400) then
                    p1_y <= p1_y + 5;
                end if;

                -- Player 2 movement
                if (SW2 = '1') and (p2_y > 10) then
                    p2_y <= p2_y - 5;
                elsif (SW3 = '1') and (p2_y < 400) then
                    p2_y <= p2_y + 5;
                end if;

                -- Ball movement
                ball_x <= ball_x + dx;
                ball_y <= ball_y + dy;

                -- Top and bottom wall collisions
                if (ball_y <= TOP_WALL) or (ball_y >= BOTTOM_WALL - BALL_SIZE) then
                    dy <= -dy;
                end if;

                -- Left paddle collision
                if (dx = -1) and (ball_x <= 40) and (ball_y + BALL_SIZE >= p1_y) and (ball_y <= p1_y + PADDLE_H) then
                    dx <= 1;
                end if;

                -- Right paddle collision
                if (dx = 1) and (ball_x + BALL_SIZE >= 600) and (ball_y + BALL_SIZE >= p2_y) and (ball_y <= p2_y + PADDLE_H) then
                    dx <= -1;
                end if;

                -- Ball passes left or right gate
                if (ball_x <= 0) or (ball_x >= 628) then
                    ball_x <= 320;
                    ball_y <= 240;
                    
                    dx <= -dx;
                    dy <= -dy;
                end if;
            end if;
        end if;
    end process;

    --------------------- Colour generation ---------------------
    process(pixel_x, pixel_y, ball_x, ball_y, p1_y, p2_y)
        variable x : integer;
        variable y : integer;
    begin
        x := to_integer(unsigned(pixel_x));
        y := to_integer(unsigned(pixel_y));

        -- Default: Green background
        red   <= "00000000";
        green <= "11111111";
        blue  <= "00000000";

        -- White borders
        if (x < 10) or (x >= 630) or (y < 10) or (y >= 470) then
            red   <= "11111111";
            green <= "11111111";
            blue  <= "11111111";

        -- Blue player
        elsif (x >= 30) and (x < 42) and (y >= p1_y) and (y < p1_y + PADDLE_H) then
            red   <= "00000000";
            green <= "00000000";
            blue  <= "11111111";

        -- Pink player
        elsif (x >= 598) and (x < 610) and (y >= p2_y) and (y < p2_y + PADDLE_H) then
            red   <= "11111111"";
            green <= "00000000";
            blue  <= "11111111"";

        -- Yellow ball
        elsif (x >= ball_x) and (x < ball_x + BALL_SIZE) and (y >= ball_y) and (y < ball_y + BALL_SIZE) then
            red   <= "11111111"";
            green <= "11111111"";
            blue  <= "00000000";
        end if;
    end process;
end Behavioral;
