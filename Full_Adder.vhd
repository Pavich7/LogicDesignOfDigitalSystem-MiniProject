library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Full_Adder is
	Port(
		A : in STD_LOGIC;
		B : in STD_LOGIC;
		Cin : in STD_LOGIC;
		
		S : out STD_LOGIC;
		Cout : out STD_LOGIC
	);
end entity Full_Adder;

architecture Full_Adder_Logic of Full_Adder is
begin

	S <= A XOR B XOR Cin;
	
	Cout <= (A AND B) OR (Cin AND (A XOR B)); 
	
end architecture Full_Adder_Logic;