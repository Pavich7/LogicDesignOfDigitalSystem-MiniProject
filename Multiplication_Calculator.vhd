library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Multiplication_Calculator is
	GENERIC(
		N : integer := 5
	);
	PORT(
		X : in STD_LOGIC_VECTOR(N-1 downto 0);
		Y : in STD_LOGIC_VECTOR(N-1 downto 0);
		
		Product : out STD_LOGIC_VECTOR((N*2)-1 downto 0);
		V : out STD_LOGIC
	);
end entity Multiplication_Calculator;

architecture Multiplication_Calculator_Logic of Multiplication_Calculator is

	SIGNAL X_EXTEND : STD_LOGIC_VECTOR((N*2)-1 downto 0);
	
	
begin

	PROCESS(X, Y, X_EXTEND)
			variable TEMP : unsigned((N*2) downto 0);
		begin
		
		TEMP := (others => '0'); --Initialize TEMP at 0

		X_EXTEND <= std_logic_vector(resize(unsigned(X), 2*N)); --Generic width extension
		
		for i in 0 to N-1 loop
			if Y(i) = '1' then
				TEMP := TEMP + shift_left(unsigned(X_EXTEND), i);
			end if;
		end loop;
		
		if TEMP(N*2) = '1' then --Detect Overflow
			V <= '1';
		else
			V <= '0';
		end if;
		
		Product <= STD_LOGIC_VECTOR(TEMP(N*2-1 downto 0));
		
	end PROCESS;
	
end architecture Multiplication_Calculator_Logic;