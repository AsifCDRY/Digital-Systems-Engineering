
-- VHDL Instantiation Created from source file cache_controller.vhd -- 13:41:54 10/08/2025
--
-- Notes: 
-- 1) This instantiation template has been automatically generated using types
-- std_logic and std_logic_vector for the ports of the instantiated module
-- 2) To use this template to instantiate this entity, cut-and-paste and then edit

	COMPONENT cache_controller
	PORT(
		clk : IN std_logic;
		addr : IN std_logic_vector(15 downto 0);
		wr_rd : IN std_logic;
		cs : IN std_logic;          
		cpu_rdy : OUT std_logic;
		sdram_addr : OUT std_logic_vector(15 downto 0);
		sdram_wr_rd : OUT std_logic;
		mstrb : OUT std_logic;
		sram_addr : OUT std_logic_vector(7 downto 0);
		sram_wen : OUT std_logic;
		din_sel : OUT std_logic;
		dout_sel : OUT std_logic
		);
	END COMPONENT;

	Inst_cache_controller: cache_controller PORT MAP(
		clk => ,
		addr => ,
		wr_rd => ,
		cs => ,
		cpu_rdy => ,
		sdram_addr => ,
		sdram_wr_rd => ,
		mstrb => ,
		sram_addr => ,
		sram_wen => ,
		din_sel => ,
		dout_sel => 
	);


