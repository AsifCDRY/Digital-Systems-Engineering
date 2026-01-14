-- Cache SRAM - 256 bytes (8 blocks × 32 words)
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity cache_sram is
    Port ( 
        clk  : in  STD_LOGIC;
        addr : in  STD_LOGIC_VECTOR (7 downto 0);
        din  : in  STD_LOGIC_VECTOR (7 downto 0);
        wen  : in  STD_LOGIC;
        dout : out STD_LOGIC_VECTOR (7 downto 0)
    );
end cache_sram;

architecture Behavioral of cache_sram is
    type memory is array (0 to 255) of std_logic_vector(7 downto 0);
    signal sram : memory := (others => (others => '0'));
begin
    process (clk)
    begin
        if (clk'Event and clk ='1') then
            if wen = '1' then
                sram(to_integer(unsigned(addr))) <= din;
            end if;
            dout <= sram(to_integer(unsigned(addr)));
        end if;
    end process;
end Behavioral;