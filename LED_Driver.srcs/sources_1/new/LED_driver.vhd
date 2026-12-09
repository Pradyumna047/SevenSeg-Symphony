----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03.12.2025 11:05:41
-- Design Name: 
-- Module Name: LED_driver - Behavioral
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

entity LED_driver is
    Port ( digits : in digit_vector(7 downto 0);
           clk_in : in STD_LOGIC;
           reset : in STD_LOGIC;
           an_out : out STD_LOGIC_VECTOR (7 downto 0);
           seg_out : out STD_LOGIC_VECTOR (6 downto 0));
end LED_driver;

architecture Behavioral of LED_driver is
signal digit: std_logic_vector(3 downto 0);
signal digit_select: std_logic_vector(7 downto 0);
signal clk: std_logic;
begin
U1: entity work.Digit_mux port map( digit_in=>digits, select_in=>digit_select, digit_out=>digit);

U2: entity work.clk_div generic map(5000)
    port map ( Clk_in => clk_in, reset => reset, Clk_out => clk); 

U3: entity work.ring_cnt generic map(7)
    port map ( Clk_in => clk, reset => reset, LED_out => digit_select);

U4: entity work.dec_to_7seg port map( digit_in => digit, segment_out => seg_out);
 
an_out <= digit_select; 
end Behavioral;
