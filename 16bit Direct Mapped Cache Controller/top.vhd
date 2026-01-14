--------------------------------------------------------------------------------
-- Company: 
-- Engineer:
--
-- Create Date:   17:44:49 09/30/2025
-- Design Name:   
-- Module Name:   /home/student1/ssivapra/Desktop/coe758/Project1/top.vhd
-- Project Name:  Project1
-- Target Device:  
-- Tool versions:  
-- Description:   
-- 
-- VHDL Test Bench Created by ISE for module: cache_controller
-- 
-- Dependencies:
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
-- Notes: 
-- This testbench has been automatically generated using types std_logic and
-- std_logic_vector for the ports of the unit under test.  Xilinx recommends
-- that these types always be used for the top-level I/O of a design in order
-- to guarantee that the testbench will bind correctly to the post-implementation 
-- simulation model.
--------------------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
 
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--USE ieee.numeric_std.ALL;
 
ENTITY top IS
END top;
 
ARCHITECTURE behavior OF top IS 
 
    -- Component Declaration for the Unit Under Test (UUT)
 
    COMPONENT cache_controller
    PORT(
         clk : IN  std_logic;
         addr : IN  std_logic_vector(15 downto 0);
         wr_rd : IN  std_logic;
         cs : IN  std_logic;
         cpu_rdy : OUT  std_logic;
         sdram_addr : OUT  std_logic_vector(15 downto 0);
         sdram_wr_rd : OUT  std_logic;
         mstrb : OUT  std_logic;
         sram_addr : OUT  std_logic_vector(7 downto 0);
         sram_wen : OUT  std_logic;
         din_sel : OUT  std_logic;
         dout_sel : OUT  std_logic
        );
    END COMPONENT;
    

   --Inputs
   signal clk : std_logic := '0';
   signal addr : std_logic_vector(15 downto 0) := (others => '0');
   signal wr_rd : std_logic := '0';
   signal cs : std_logic := '0';

 	--Outputs
   signal cpu_rdy : std_logic;
   signal sdram_addr : std_logic_vector(15 downto 0);
   signal sdram_wr_rd : std_logic;
   signal mstrb : std_logic;
   signal sram_addr : std_logic_vector(7 downto 0);
   signal sram_wen : std_logic;
   signal din_sel : std_logic;
   signal dout_sel : std_logic;

   -- Clock period definitions
   constant clk_period : time := 10 ns;
 
BEGIN
 
	-- Instantiate the Unit Under Test (UUT)
   uut: cache_controller PORT MAP (
          clk => clk,
          addr => addr,
          wr_rd => wr_rd,
          cs => cs,
          cpu_rdy => cpu_rdy,
          sdram_addr => sdram_addr,
          sdram_wr_rd => sdram_wr_rd,
          mstrb => mstrb,
          sram_addr => sram_addr,
          sram_wen => sram_wen,
          din_sel => din_sel,
          dout_sel => dout_sel
        );

   -- Clock process definitions
   clk_process :process
   begin
		clk <= '0';
		wait for clk_period/2;
		clk <= '1';
		wait for clk_period/2;
   end process;
 

   -- Stimulus process
   stim_proc: process
   begin		
      -- hold reset state for 100 ns.
      wait for 100 ns;	

      wait for clk_period*10;

      -- insert stimulus here 

      wait;
   end process;

END;
