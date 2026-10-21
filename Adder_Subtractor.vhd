library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Adder_Subtractor is
	generic(
		N : positive := 5
	);
	
	Port(
		A : in STD_LOGIC_VECTOR(N-1 downto 0);
		B : in STD_LOGIC_VECTOR(N-1 downto 0);
		M : in STD_LOGIC;
		
		S : out STD_LOGIC_VECTOR(N-1 downto 0);
		Cout : out STD_LOGIC;
		V : out STD_LOGIC
	);
end entity Adder_Subtractor;

architecture Adder_Subtractor_Logic of Adder_Subtractor is
	
	signal C : STD_LOGIC_VECTOR(N downto 0);
	
begin
	
	C(0) <= NOT M; --M determines mode, M=0;Subtraction, M=1;Addition (Active LOW)
	
	gen_full_adders : for i in 0 to N-1 generate
        FA : entity work.Full_Adder
            port map(
                A    => A(i),
                B    => B(i) XOR (NOT M),
                Cin  => C(i),
                S    => S(i),
                Cout => C(i+1)
            );
   end generate gen_full_adders;
	
	Cout <= C(N);
	
	V <= C(N) XOR C(N-1); --Overflow Check
	
end architecture Adder_Subtractor_Logic;