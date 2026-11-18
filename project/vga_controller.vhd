----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    12:49:53 11/16/2026 
-- Design Name: 
-- Module Name:    vga_controller - Behavioral 
-- Project Name: 
-- Target Devices: 
-- Tool versions: 
-- Description:    top level entity for vga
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

entity vga_controller is
    Port ( clk      : in  STD_LOGIC;
		   DAC_CLK	: out STD_LOGIC;
           switches	: in 	STD_LOGIC_VECTOR (3 downto 0);

		   H		: out STD_LOGIC;
		   V		: out STD_LOGIC;

		   Rout		: out STD_LOGIC_VECTOR (7 downto 0);
		   Gout		: out STD_LOGIC_VECTOR (7 downto 0);
		   Bout		: out STD_LOGIC_VECTOR (7 downto 0));
end vga_controller;


architecture Behavioral of vga_controller is
  component clock_divider is
    Port ( clk_in  	  : in  STD_LOGIC;
           clk_out 	  : out STD_LOGIC);
  end component;
  
  component vga_sync is
    Port ( clk_25 	  : in  STD_LOGIC;
           rst    	  : in  STD_LOGIC;
          
           hsync      : out STD_LOGIC;
           vsync      : out STD_LOGIC;
           active     : out STD_LOGIC;
          
           hpos   	  : out STD_LOGIC_VECTOR (9 downto 0);
           vpos   	  : out STD_LOGIC_VECTOR (9 downto 0));
  end component;

  component game_logic is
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
  end component;
  
  component frame_gen is
    Port ( clk        : in  STD_LOGIC;
           rst        : in  STD_LOGIC;

           hpos       : in  STD_LOGIC_VECTOR(9 downto 0);
           vpos       : in  STD_LOGIC_VECTOR(9 downto 0);
		   active	  : in  STD_LOGIC;
			  
		   ball_x_pos : in STD_LOGIC_VECTOR (9 downto 0);
		   ball_y_pos : in STD_LOGIC_VECTOR (9 downto 0);
		   p1		  : in STD_LOGIC_VECTOR (9 downto 0);
		   p2		  : in STD_LOGIC_VECTOR (9 downto 0);

           red        : out STD_LOGIC_VECTOR(7 downto 0);
           green      : out STD_LOGIC_VECTOR(7 downto 0);
           blue       : out STD_LOGIC_VECTOR(7 downto 0));
  end component;

signal pixel_clk	: STD_LOGIC;
signal reset      	: STD_LOGIC;

-- Position coordinates for horizontal and vertical pixels
signal x          	: STD_LOGIC_VECTOR (9 downto 0);
signal y          	: STD_LOGIC_VECTOR (9 downto 0);

-- Position coordinates for ball
signal ball_x		: STD_LOGIC_VECTOR (9 downto 0);
signal ball_y		: STD_LOGIC_VECTOR (9 downto 0);

-- Position of paddles
signal p1_y			: STD_LOGIC_VECTOR (9 downto 0);
signal p2_y			: STD_LOGIC_VECTOR (9 downto 0);

-- vga_sync symbols
signal vga_active : STD_LOGIC;

begin
  sys_clock_divider : clock_divider 
      Port map ( clk_in  		=> clk,
                 clk_out 		=> pixel_clk);

  sys_vga_sync : vga_sync
      Port map ( clk_25  		=> pixel_clk,
                 rst     		=> reset,
                 hsync   		=> H,
                 vsync   		=> V,
                 active  		=> vga_active,
                 hpos    		=> x,
                 vpos    		=> y);
  
  sys_game_logic : game_logic
	  Port map ( clk     		=> clk,
				 rst     		=> reset,
                 SW0     		=> switches(0),
                 SW1     		=> switches(1),
                 SW2     		=> switches(2),
                 SW3     		=> switches(3),
                 ball_x_pos		=> ball_x,
				 ball_y_pos		=> ball_y,
				 p1				=> p1_y,
				 p2				=> p2_y);
					  
  sys_frame_gen : frame_gen
	  Port map ( clk        	=> clk,
				 rst        	=> reset,
				 hpos           => x,
				 vpos       	=> y,
				 active			=> vga_active,
				 ball_x_pos  	=> ball_x,
				 ball_y_pos		=> ball_y,
				 p1			 	=> p1_y,
				 p2			 	=> p2_y,
				 red        	=> Rout,
				 green      	=> Gout,
				 blue       	=> Bout);

  process(clk)
  begin 
		DAC_CLK <= pixel_clk;
  end process;
  
end Behavioral;
