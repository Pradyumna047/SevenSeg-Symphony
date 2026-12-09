----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05.12.2025 22:46:32
-- Design Name: 
-- Module Name: LED_Driver_TBW - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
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
use work.my_package.all;
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity LED_Driver_TBW is
--  Port ( );
end LED_Driver_TBW;

architecture Behavioral of LED_Driver_TBW is
    signal clk_in,reset: std_logic :='0';
    signal digits: digit_vector(7 downto 0);
    signal an_out : std_logic_vector( 7 downto 0);
    signal seg_out : std_logic_vector( 6 downto 0);
    constant Clk_prd : time := 10ns;


begin
UUT: entity work.LED_driver
    port map(digits=>digits, clk_in=>clk_in, reset=>reset, an_out=>an_out, seg_out=>seg_out);

cp: process
    begin
        while true loop
        Clk_in <= '0';
        wait for Clk_prd/2;
        Clk_in <= '1';
        wait for Clk_prd/2;
        end loop;
    end process;

rp: process
    begin 
    reset <= '0'; wait for 50 ns; 
    reset <= '1'; wait; 
    end process;

smp: process
    begin
        digits <= (others => (others => '0')); wait for Clk_prd/2;

        digits(0) <= x"0"; wait for Clk_prd/2;
        digits(1) <= x"1"; wait for Clk_prd/2;
        digits(2) <= x"2"; wait for Clk_prd/2;
        digits(3) <= x"3"; wait for Clk_prd/2;
        digits(4) <= x"4"; wait for Clk_prd/2;
        digits(5) <= x"5"; wait for Clk_prd/2;
        digits(6) <= x"6"; wait for Clk_prd/2;
        digits(7) <= x"7"; wait for Clk_prd/2;
        

        wait;
    end process;


end Behavioral;
