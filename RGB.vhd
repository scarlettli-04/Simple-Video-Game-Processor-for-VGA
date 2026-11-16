library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity RGB is
    Port ( clk_25 : in  STD_LOGIC;
           rst    : in  STD_LOGIC;

           hsync  : out STD_LOGIC;
           vsync  : out STD_LOGIC;

           rgb_r  : out STD_LOGIC_VECTOR(3 downto 0);
           rgb_g  : out STD_LOGIC_VECTOR(3 downto 0);
           rgb_b  : out STD_LOGIC_VECTOR(3 downto 0)
    );
end RGB;


architecture Behavioral of RGB is
    COMPONENT VGA_Sync 
        Port ( clk_25 : in  STD_LOGIC;
               rst    : in  STD_LOGIC;
              
               hysnch : out STD_LOGIC;
               vsynch : out STD_LOGIC;
               active : out STD_LOGIC;
              
               hpos   : out STD_LOGIC_VECTOR (9 downto 0);
               vpos   : out STD_LOGIC_VECTOR (9 downto 0));
    end COMPONENT;
  
    signal active : STD_LOGIC;
    signal hpos   : STD_LOGIC_VECTOR(9 downto 0);
    signal vpos   : STD_LOGIC_VECTOR(9 downto 0);
    signal cell   : STD_LOGIC;

begin
    RGB_VGA_Sync : VGA_Sync
        port map ( clk_25 => clk_25,
                   rst    => rst,
                   hsync  => hsync,
                   vsync  => vsync,
                   active => active,
                   hpos   => hpos,
                   vpos   => vpos
        );

    -- Checkerboard pattern: alternate colour every 32 pixels
    cell <= hpos(5) xor vpos(5);

    -- Red output
    rgb_r <= "1111" when (active = '1' and cell = '1') else "0000";

    -- Green output
    rgb_g <= "1111" when (active = '1' and cell = '0') else "0000";

    -- Blue output
    rgb_b <= "0000";

end Behavioral;
