----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03.12.2025 10:30:08
-- Design Name: 
-- Module Name: my_package - Behavioral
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
use IEEE.numeric_std.ALL;
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

package my_package is
--  Port ( );
type digit_vector is array(natural range <>) of std_logic_vector(3 downto 0); 

procedure bin2_bcd( signal bin: in std_logic_vector( 4 downto 0);
                    signal digits: out digit_vector( 7 downto 0));


end my_package;

package body  my_package is

procedure bin2_bcd( signal bin: in std_logic_vector( 4 downto 0);
                    signal digits: out digit_vector( 7 downto 0))is
                    variable temp: std_logic_vector(4 downto 0) := bin;
                    variable bcd: unsigned(7 downto 0); 
                    begin
                    for i in 0 to 4 loop
                        if bcd(3 downto 0)>4 then 
                            bcd(3 downto 0):= bcd(3 downto 0) + 3;
                        end if;
                        bcd:= bcd(6 downto 0) & temp(4);
                        temp:= temp( 3 downto 0) & '0';
                        
                    end loop;
                    digits(0) <= std_logic_vector(bcd( 3 downto 0));
                    digits(1) <= std_logic_vector(bcd( 7 downto 4));
                    end procedure;


end my_package;
