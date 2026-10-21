library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Magnitude_and_Sign is
	GENERIC(
		N : integer := 5
	);
	Port(
		INPUT : in STD_LOGIC_VECTOR(N-1 downto 0); --5 bits input
		
		MAG : out STD_LOGIC_VECTOR(N-1 downto 0);
		SIGN : out STD_LOGIC
	);
end entity Magnitude_and_Sign;

architecture Magnitude_and_Sign_Logic of Magnitude_and_Sign is
begin

	process(INPUT)
	
		variable SIGNED_INPUT: signed(N-1 downto 0); --declare signed variable named "SIGNED_INPUT"
	begin
		SIGNED_INPUT := signed(INPUT);
		
		SIGN <= not SIGNED_INPUT(N-1); --5th digit of input determines negativity, send result out as output (Active Low)
		
		if SIGNED_INPUT(N-1) = '1' then
			MAG <= STD_LOGIC_VECTOR(unsigned(-SIGNED_INPUT));
		else
			MAG <= STD_LOGIC_VECTOR(unsigned(SIGNED_INPUT));
		end if;
	end process;

end architecture Magnitude_and_Sign_Logic;