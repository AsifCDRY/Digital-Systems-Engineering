library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity cache_controller is
    Port ( 
        clk         : in  STD_LOGIC;
        addr        : in  STD_LOGIC_VECTOR (15 downto 0);
        wr_rd       : in  STD_LOGIC;   -- 1 = write, 0 = read
        cs          : in  STD_LOGIC;
        cpu_rdy     : out STD_LOGIC;
        sdram_addr  : out STD_LOGIC_VECTOR (15 downto 0);
        sdram_wr_rd : out STD_LOGIC;
        mstrb       : out STD_LOGIC;
        sram_addr   : out STD_LOGIC_VECTOR (7 downto 0);
        sram_wen    : out STD_LOGIC;
        din_sel     : out STD_LOGIC;
        dout_sel    : out STD_LOGIC;
        current_state        : out STD_LOGIC_VECTOR(2 downto 0);
        valid        : out STD_LOGIC;
        dirty        : out STD_LOGIC;
        current_tag  : out STD_LOGIC_VECTOR(7 downto 0)
    );
end cache_controller;

architecture Behavioral of cache_controller is
    -- Address breakdown
    signal tag    : std_logic_vector(7 downto 0);
    signal index  : std_logic_vector(2 downto 0);
    signal offset : std_logic_vector(4 downto 0);

    -- Cache metadata
    type tag_memory is array (0 to 7) of std_logic_vector(7 downto 0);
    signal tag_array   : tag_memory := (others => (others => '0'));
    signal valid_array : std_logic_vector(7 downto 0) := (others => '0');
    signal dirty_array : std_logic_vector(7 downto 0) := (others => '0');

    -- FSM states
    type state_type is (READY, CHECKING, HIT_WRITE, HIT_READ, WRITE_BACK, BLOCK_REFILL);
    signal state : state_type := READY;
    
    -- Block transfer
    signal transfer_counter : unsigned(6 downto 0) := (others => '0');
    signal old_tag : std_logic_vector(7 downto 0) := (others => '0');
    signal pending_wr_rd : std_logic := '0';

begin
    -- Address field extraction
    tag    <= addr(15 downto 8);
    index  <= addr(7 downto 5);
    offset <= addr(4 downto 0);
    
    process(clk)
        variable idx : integer range 0 to 7;
    begin
        if rising_edge(clk) then
            idx := to_integer(unsigned(index));
            
            case state is
                ---------------------------------------------------------
                when READY =>
                    cpu_rdy     <= '1';
                    sram_wen    <= '0';
                    din_sel     <= '0';
                    dout_sel    <= '0';
                    mstrb       <= '0';
                    sdram_wr_rd <= '0';
                    transfer_counter <= (others => '0');
                    sram_addr   <= index & offset;
                    sdram_addr  <= addr;
                    
                    if cs = '1' then
                        cpu_rdy <= '0';
                        state <= CHECKING;
                    end if;
                
                ---------------------------------------------------------
                when CHECKING =>
                    -- Check tag/valid/dirty to determine hit/miss
                    if valid_array(idx) = '1' and tag_array(idx) = tag then
                        if wr_rd = '0' then
                            state <= HIT_READ;
                        else
                            state <= HIT_WRITE;
                        end if;
                    else
                        if dirty_array(idx) = '1' then
                            old_tag <= tag_array(idx);
                            pending_wr_rd <= wr_rd;
                            state <= WRITE_BACK;
                        else
                            pending_wr_rd <= wr_rd;
                            state <= BLOCK_REFILL;
                        end if;
                    end if;

                ---------------------------------------------------------

					when HIT_WRITE =>
                    sram_addr <= index & offset;
                    din_sel   <= '0'; 
                    sram_wen  <= '1';
                    mstrb     <= '0';
                    dirty_array(idx) <= '1';
                    cpu_rdy   <= '1';
                    if cs = '0' then
                        state <= READY;
                    end if;
                ---------------------------------------------------------
                when HIT_READ =>
                    sram_addr <= index & offset;
                    dout_sel  <= '1'; 
                    sram_wen  <= '0';
                    mstrb     <= '0';
                    cpu_rdy   <= '1';
                    if cs = '0' then
                        state <= READY;
                    end if;                

                ---------------------------------------------------------
                when WRITE_BACK =>
                    din_sel     <= '0';
                    dout_sel    <= '0'; 
                    sdram_wr_rd <= '1';
                    sram_wen    <= '0';
                    cpu_rdy     <= '0';
                    sram_addr  <= index & std_logic_vector(transfer_counter(4 downto 0));
                    sdram_addr <= old_tag & index & std_logic_vector(transfer_counter(4 downto 0));
                    
                    if transfer_counter(0) = '0' then
                        mstrb <= '1';
                    else
                        mstrb <= '0';
                    end if;
                    
                    if transfer_counter = 63 then
                        transfer_counter <= (others => '0');
                        dirty_array(idx) <= '0';
                        state <= BLOCK_REFILL;
                    else
                        transfer_counter <= transfer_counter + 1;
                    end if;

                ---------------------------------------------------------
                when BLOCK_REFILL =>
                    din_sel     <= '1';
                    dout_sel    <= '0'; -- changed to 0
                    sdram_wr_rd <= '0';
                    sram_wen    <= '1';
                    cpu_rdy     <= '0';
                    sram_addr  <= index & std_logic_vector(transfer_counter(4 downto 0));
                    sdram_addr <= tag & index & std_logic_vector(transfer_counter(4 downto 0));
                    
                    if transfer_counter(0) = '0' then
                        mstrb <= '1';
                    else
                        mstrb <= '0';
                    end if;
                    
                    if transfer_counter = 63 then
                        transfer_counter <= (others => '0');
                        tag_array(idx)   <= tag;
                        valid_array(idx) <= '1';
                        dirty_array(idx) <= '0';
                        if pending_wr_rd = '0' then
                            state <= HIT_READ;
                        else
                            state <= HIT_WRITE;
                        end if;
                    else
                        transfer_counter <= transfer_counter + 1;
                    end if;
            end case;
        end if;
    end process;

    ---------------------------------------------------------
    -- DEBUG OUTPUTS for ILA
    ---------------------------------------------------------
    current_state <= std_logic_vector(to_unsigned(state_type'pos(state), 3));
    valid <= valid_array(to_integer(unsigned(index)));
    dirty <= dirty_array(to_integer(unsigned(index)));
    current_tag <= tag_array(to_integer(unsigned(index)));

end Behavioral;