library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity clock_divider is
    Port ( clk_in  : in  STD_LOGIC;
           clk_out : out STD_LOGIC);
end clock_divider;

architecture Behavioral of clock_divider is
    signal temp : STD_LOGIC := '0';
begin
    process(clk_in)
    begin
        if (rising_edge(clk_in)) then
            temp <= not temp;
        end if;
    end process;
    
    clk_out <= temp;

end Behavioral;
