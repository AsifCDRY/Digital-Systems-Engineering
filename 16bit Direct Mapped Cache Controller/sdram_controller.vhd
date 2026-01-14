library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity sdram_controller is
    Port ( 
        clk   : in  STD_LOGIC;
        addr  : in  STD_LOGIC_VECTOR (15 downto 0);
        din   : in  STD_LOGIC_VECTOR (7 downto 0);
        wr_rd : in  STD_LOGIC;
        MSTRB : in  STD_LOGIC;
        dout  : out STD_LOGIC_VECTOR (7 downto 0)
    );
end sdram_controller;

architecture Behavioral of sdram_controller is
    -- Organize memory as 8 blocks x 32 words (same as cache structure)
    type block_memory is array (0 to 7, 0 to 31) of std_logic_vector(7 downto 0);
    signal sdram_mem : block_memory := (others => (others => (others => '0')));
    
    signal init_done : std_logic := '0';
    
begin
    process (clk)
        variable block_idx : integer range 0 to 7;
        variable word_idx : integer range 0 to 31;
    begin
        if (clk'Event and clk = '1') then
            
            -- Initialize SDRAM on first cycle (optional - pre-populate with test data)
            if init_done = '0' then
                for b in 0 to 7 loop
                    for w in 0 to 31 loop
                        sdram_mem(b, w) <= std_logic_vector(to_unsigned((b * 32 + w) mod 256, 8));
                    end loop;
                end loop;
                init_done <= '1';
            end if;
            
            -- Extract block and word indices from address
            -- addr(7 downto 5) = block index
            -- addr(4 downto 0) = word offset within block
            block_idx := to_integer(unsigned(addr(7 downto 5)));
            word_idx := to_integer(unsigned(addr(4 downto 0)));
            
            -- Perform read or write when MSTRB is asserted
            if MSTRB = '1' then
                if wr_rd = '1' then
                    -- WRITE operation
                    sdram_mem(block_idx, word_idx) <= din;
                else
                    -- READ operation
                    dout <= sdram_mem(block_idx, word_idx);
                end if;
            end if;
            
        end if;
    end process;

end Behavioral;