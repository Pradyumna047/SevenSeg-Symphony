----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03.12.2025 10:27:38
-- Design Name: 
-- Module Name: Digit_mux - Behavioral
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

entity Digit_mux is
    Port ( digit_in : in digit_vector(7 downto 0);
           select_in : in STD_LOGIC_VECTOR (7 downto 0);
           digit_out : out STD_LOGIC_VECTOR (3 downto 0));
end Digit_mux;

architecture Behavioral of Digit_mux is

begin
    with select_in select
    digit_out <= digit_in(0) when "11111110",
                 digit_in(1) when "11111101",
                 digit_in(2) when "11111011",
                 digit_in(3) when "11110111",
                 digit_in(4) when "11101111",
                 digit_in(5) when "11011111",
                 digit_in(6) when "10111111",
                 digit_in(7) when "01111111", "1111" when others;
    
    

end Behavioral;
