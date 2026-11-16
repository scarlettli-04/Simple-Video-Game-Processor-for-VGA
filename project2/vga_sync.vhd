----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    12:06:58 11/16/2026 
-- Design Name: 
-- Module Name:    vga_sync - Behavioral 
-- Project Name: 
-- Target Devices: 
-- Tool versions: 
-- Description: 	 vga synchronization signal logic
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

entity vga_sync is
    Port ( clk_25 : in  STD_LOGIC;
           rst    : in  STD_LOGIC;
          
           hsync 	: out STD_LOGIC;
           vsync 	: out STD_LOGIC;
           active : out STD_LOGIC;
          
           hpos   : out STD_LOGIC_VECTOR (9 downto 0);
           vpos   : out STD_LOGIC_VECTOR (9 downto 0));
end vga_sync;

  
architecture Behavioral of vga_sync is
------------------ Horizontal parameters ------------------
constant H_TOTAL  : integer := 800;      -- Complete Line
constant H_FP     : integer := 16;       -- Front Porch
constant H_SYNC   : integer := 96;       -- Sync Pulse
constant H_BP     : integer := 48;       -- Back Porch
constant H_ACTIVE : integer := 640;      -- Active image area

------------------- Vertical parameters ------------------
constant V_TOTAL  : integer := 525;      -- Complete Frame
constant V_FP     : integer := 10;       -- Front Porch
constant V_SYNC   : integer := 2;        -- Sync Pulse
constant V_BP     : integer := 33;       -- Back Porch 
constant V_ACTIVE : integer := 480;      -- Active image area

------------ Horizontal and vertical counters ------------
signal h_cnt : unsigned(9 downto 0) := (others => '0');
signal v_cnt : unsigned(9 downto 0) := (others => '0');
-- signal h_cnt : integer range 0 to 800 := 0;
-- signal v_cnt : integer range 0 to 525 := 0;

------------------ Active video signals ------------------
signal h_active_sig : STD_LOGIC;
signal v_active_sig : STD_LOGIC;


begin
  ----------- Horizontal and vertical counters -----------
  process(clk_25)
  begin
      if (rising_edge(clk_25)) then
          -- check reset
          if (rst = '1') then
              h_cnt <= (others => '0');
              v_cnt <= (others => '0');
          else
              -- check if h_cnt has reached complete line
              if (h_cnt = H_TOTAL - 1) then
                  h_cnt <= (others => '0');
              else 
                  h_cnt <= h_cnt + 1;
              end if;
      
              -- check if v_cnt has reached complete line
              if (v_cnt = V_TOTAL - 1) then
                  v_cnt <= (others => '0');
              else
                  v_cnt <= v_cnt + 1;
              end if;
          end if;
      end if;
  end process;

  --------------- Generate HSYNC and VSYNC ---------------
  -- ex. for sync signal format ----------------------------__________--------
  --                            <--    active    --><- FP -><- sync -><- BP ->
  process(clk_25)
  begin
      if rising_edge(clk_25) then
          if (rst = '1') then
              hsync <= '1';
              vsync <= '1';
          else
              if ((h_cnt >= H_ACTIVE + H_FP) AND (h_cnt < H_ACTIVE + H_FP + H_SYNC)) then
                  -- sync pulse is 96
                  -- 656 <= h_cnt < 752 snyc pulse is low
                  hsync <= '0';
              else
                  hsync <= '1';
              end if;

              if ((v_cnt >= V_ACTIVE + V_FP) AND (v_cnt < V_ACTIVE + V_FP + V_SYNC)) then
                  -- sync pulse is 2
                  -- 490 <= v_cnt < 492 snyc pulse is low
                  vsync <= '0';
              else
                  vsync <= '1';
              end if;
          end if;
      end if;
  end process;
  
  process(clk_25)
  begin
	  ------------------- Active video area ------------------
	  if (h_cnt < H_ACTIVE) then
			-- 0 <= h_cnt < 640 --> pixel active in horizontal
			h_active_sig <= '1';
	  else
			h_active_sig <= '0';
	  end if;
	  
	  if (v_cnt < V_ACTIVE) then
			-- 0 <= v_cnt < 525 --> pixel active in vertical
			v_active_sig <= '1';
	  else
			v_active_sig <= '0';
	  end if;

	  -- for current pixel to be in visible screen, BOTH counters must be within their active regions
	  active <= (h_active_sig) and (v_active_sig);

	  -------- Horizontal and vertical pixel position --------
	  if (h_active_sig = '1') then
			hpos <= STD_LOGIC_VECTOR(h_cnt);
	  else 
			hpos <= (others => '0');
	  end if;

	  if (v_active_sig = '1') then
			vpos <= STD_LOGIC_VECTOR(v_cnt);
	  else 
			vpos <= (others => '0');
	  end if;
  end process;

end Behavioral;

