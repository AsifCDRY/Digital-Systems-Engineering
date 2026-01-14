library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity top_level is
    Port ( 
        clk : in  STD_LOGIC;
        led : out STD_LOGIC_VECTOR (7 downto 0);
        switches : in  STD_LOGIC_VECTOR (3 downto 0)
    );
end top_level;

architecture Behavioral of top_level is
    ---------------------------------------------------------
    -- ChipScope components and signals
    ---------------------------------------------------------
    component icon
        PORT (
            CONTROL0 : INOUT STD_LOGIC_VECTOR(35 DOWNTO 0)
        );
    end component;
    
    component ila
        PORT (
            CONTROL : INOUT STD_LOGIC_VECTOR(35 DOWNTO 0);
            CLK : IN STD_LOGIC;
            DATA : IN STD_LOGIC_VECTOR(98 DOWNTO 0);
            TRIG0 : IN STD_LOGIC_VECTOR(7 DOWNTO 0)
        );
    end component;
    
    signal control0 : std_logic_vector(35 downto 0);
    signal ila_data : std_logic_vector(98 downto 0);
    signal trig0    : std_logic_vector(7 downto 0);
    
    ---------------------------------------------------------
    -- CPU Component
    ---------------------------------------------------------
    component CPU_gen
        Port (
            clk     : in  STD_LOGIC;
            rst     : in  STD_LOGIC;
            trig    : in  STD_LOGIC;
            Address : out STD_LOGIC_VECTOR (15 downto 0);
            wr_rd   : out STD_LOGIC;
            cs      : out STD_LOGIC;
            DOut    : out STD_LOGIC_VECTOR (7 downto 0)
        );
    end component;
    
    ---------------------------------------------------------
    -- Cache Controller Component
    ---------------------------------------------------------
    component cache_controller
        Port (
            clk         : in  STD_LOGIC;
            addr        : in  STD_LOGIC_VECTOR (15 downto 0);
            wr_rd       : in  STD_LOGIC;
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
    end component;
    
    ---------------------------------------------------------
    -- SRAM (BlockRAM) Component
    ---------------------------------------------------------
    component sram
        PORT (
            clka : IN STD_LOGIC;
            wea : IN STD_LOGIC_VECTOR(0 DOWNTO 0);
            addra : IN STD_LOGIC_VECTOR(7 DOWNTO 0);
            dina : IN STD_LOGIC_VECTOR(7 DOWNTO 0);
            douta : OUT STD_LOGIC_VECTOR(7 DOWNTO 0)
        );
    end component;
    
    ---------------------------------------------------------
    -- SDRAM Component
    ---------------------------------------------------------
    component sdram_controller
        Port (
            clk   : in  STD_LOGIC;
            addr  : in  STD_LOGIC_VECTOR (15 downto 0);
            din   : in  STD_LOGIC_VECTOR (7 downto 0);
            wr_rd : in  STD_LOGIC;
            MSTRB : in  STD_LOGIC;
            dout  : out STD_LOGIC_VECTOR (7 downto 0)
        );
    end component;
    
    ---------------------------------------------------------
    -- System signals
    ---------------------------------------------------------
    signal cpu_addr  : std_logic_vector(15 downto 0);
    signal cpu_dout  : std_logic_vector(7 downto 0);
    signal cpu_wr_rd : std_logic;
    signal cpu_cs    : std_logic;
    signal cpu_rdy   : std_logic;
    
    signal sram_addr : std_logic_vector(7 downto 0);
    signal sram_din  : std_logic_vector(7 downto 0);
    signal sram_dout : std_logic_vector(7 downto 0);
    signal sram_wen_sig : std_logic;
    signal sram_wen_vec : std_logic_vector(0 downto 0);
    
    signal sdram_addr  : std_logic_vector(15 downto 0);
    signal sdram_din   : std_logic_vector(7 downto 0);
    signal sdram_dout  : std_logic_vector(7 downto 0);
    signal sdram_wr_rd : std_logic;
    signal mstrb       : std_logic;
    
    signal din_sel  : std_logic;
    signal dout_sel : std_logic;
    
    -- Visual feedback counter
    signal counter : std_logic_vector(29 downto 0);
    
    -- AUTO-TRIGGER signals
    signal auto_trigger : std_logic := '0';
    signal trigger_counter : std_logic_vector(27 downto 0) := (others => '0');

    -- Debug from cache controller
    signal current_state        : std_logic_vector(2 downto 0);
    signal valid        : std_logic;
    signal dirty        : std_logic;
    signal current_tag  : std_logic_vector(7 downto 0);
	 
	 
	 signal cpu_din : std_logic_vector(7 downto 0);

begin
    ---------------------------------------------------------
    -- ChipScope components
    ---------------------------------------------------------
    sys_icon : icon
        port map (
            CONTROL0 => control0
        );
    
    sys_ila : ila
        port map (
            CONTROL => control0,
            CLK => clk,
            DATA => ila_data,
            TRIG0 => trig0
        );
    
    ---------------------------------------------------------
    -- AUTO-TRIGGER GENERATOR
    ---------------------------------------------------------
    process(clk)
    begin
        if rising_edge(clk) then
            if trigger_counter = X"0000100" then
                auto_trigger <= '1';
                trigger_counter <= (others => '0');
            else
                auto_trigger <= '0';
                trigger_counter <= trigger_counter + '1';
            end if;
        end if;
    end process;
    
    ---------------------------------------------------------
    -- Visual counter (LED feedback)
    ---------------------------------------------------------
    process(clk)
    begin
        if rising_edge(clk) then
            if switches(0) = '1' then
                counter <= counter + '1';
            else
                counter <= counter - '1';
            end if;
        end if;
    end process;
    
    ---------------------------------------------------------
    -- System components instantiation
    ---------------------------------------------------------
    Inst_CPU_gen : CPU_gen
        port map (
            clk     => clk,
            rst     => '0',
            trig    => auto_trigger,
            Address => cpu_addr,
            wr_rd   => cpu_wr_rd,
            cs      => cpu_cs,
            DOut    => cpu_dout
        );
    
    Inst_cache_controller : cache_controller
        port map (
            clk         => clk,
            addr        => cpu_addr,
            wr_rd       => cpu_wr_rd,
            cs          => cpu_cs,
            cpu_rdy     => cpu_rdy,
            sdram_addr  => sdram_addr,
            sdram_wr_rd => sdram_wr_rd,
            mstrb       => mstrb,
            sram_addr   => sram_addr,
            sram_wen    => sram_wen_sig,
            din_sel     => din_sel,
            dout_sel    => dout_sel,
            current_state       => current_state,
            valid       => valid,
            dirty       => dirty,
            current_tag => current_tag
        );
    
    -- Convert single bit to vector for BRAM
    sram_wen_vec(0) <= sram_wen_sig;
    
    Inst_cache_sram : sram
        port map (
            clka  => clk,
            addra => sram_addr,
            dina  => sram_din,
            wea   => sram_wen_vec,
            douta => sram_dout
        );
    
    Inst_sdram_controller : sdram_controller
        port map (
            clk   => clk,
            addr  => sdram_addr,
            din   => sdram_din,
            wr_rd => sdram_wr_rd,
            MSTRB => mstrb,
            dout  => sdram_dout
        );
    
    ---------------------------------------------------------
    -- Data path with mux and demux for CPU reads
	 -----------------------------------------------------
		sram_din  <= cpu_dout when din_sel = '0' else sdram_dout;
		sdram_din <= sram_dout when dout_sel = '0' else (others => '0');
		cpu_din   <= sram_dout when dout_sel = '1' else (others => '0');
    
    ---------------------------------------------------------
    -- LED output
    ---------------------------------------------------------
    led(7 downto 0) <= counter(29 downto 22);
    
    ---------------------------------------------------------
    -- ILA data signal connections (64 bits for clarity)
    ---------------------------------------------------------
    ila_data(0)  <= cpu_cs;
    ila_data(1)  <= cpu_rdy;
    ila_data(2)  <= cpu_wr_rd;
    ila_data(3)  <= mstrb;
    ila_data(4)  <= sram_wen_sig;
    ila_data(5)  <= din_sel;
    ila_data(6)  <= dout_sel;
    ila_data(7)  <= sdram_wr_rd;
    ila_data(23 downto 8)  <= cpu_addr;             
    ila_data(31 downto 24) <= sram_dout;
    ila_data(39 downto 32) <= sdram_dout;
    ila_data(42 downto 40) <= current_state;
    ila_data(43) <= valid;
    ila_data(44) <= dirty;
    ila_data(52 downto 45) <= current_tag;
	 ila_data(68 downto 53) <= sdram_addr;
	 ila_data (76 downto 69) <= sram_addr;
	 ila_data (84 downto 77) <= cpu_din;
    ila_data(98 downto 85) <= (others => '0');

    ---------------------------------------------------------
    -- ILA trigger signal connections
    ---------------------------------------------------------
    trig0(0) <= cpu_cs;
    trig0(1) <= cpu_rdy;
    trig0(2) <= valid;
    trig0(3) <= dirty;
    trig0(7 downto 4) <= (others => '0');

end Behavioral;