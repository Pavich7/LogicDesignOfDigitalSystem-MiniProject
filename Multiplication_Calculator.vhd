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

	PROCESS(X, Y)
		variable TEMP       : unsigned((2*N) downto 0);
		variable X_EXTENDED : unsigned((2*N) downto 0);
	begin
		 TEMP := (others => '0');

		 -- Extend X to match TEMP's width
		 X_EXTENDED := resize(unsigned(X), TEMP'length);

		 for i in 0 to N-1 loop
			  if Y(i) = '1' then
					TEMP := TEMP + shift_left(X_EXTENDED, i);
			  end if;
		 end loop;

		 -- Overflow flag
		 V <= TEMP(2*N);

		 -- Keep the lower 2*N bits as the product
		 Product <= std_logic_vector(TEMP(2*N-1 downto 0));
	END PROCESS;
	
end architecture Multiplication_Calculator_Logic;