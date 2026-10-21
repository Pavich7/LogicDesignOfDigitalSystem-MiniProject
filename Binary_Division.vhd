
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Binary_Division is
    generic (
        WIDTH : positive := 5
    );
    port (
        A : in  STD_LOGIC_VECTOR(WIDTH-1 downto 0);
        B : in  STD_LOGIC_VECTOR(WIDTH-1 downto 0);
        Q : out STD_LOGIC_VECTOR(WIDTH-1 downto 0);
        R : out STD_LOGIC_VECTOR(WIDTH-1 downto 0);
        V : out STD_LOGIC
    );
end Binary_Division;

architecture Behavioral of Binary_Division is
begin

    process(A, B)
        variable remainder_temp : unsigned(WIDTH downto 0);
        variable divisor_temp   : unsigned(WIDTH downto 0);
        variable quotient_temp  : unsigned(WIDTH-1 downto 0);
        variable overflow_temp  : STD_LOGIC;
    begin

        -- Initialize temporary variables
        remainder_temp := (others => '0');
        divisor_temp := resize(unsigned(B), WIDTH+1);
        quotient_temp := (others => '0');
        overflow_temp := '0';

        -- Division by zero
        if unsigned(B) = 0 then
            quotient_temp := (others => '0');
            remainder_temp := resize(unsigned(A), WIDTH+1);
            overflow_temp := '1'; --A/0 causes overflow

        else
		  
				overflow_temp := '0';
            -- Binary restoring division
            for i in WIDTH-1 downto 0 loop

                -- Bring down the next bit of A
                remainder_temp :=
                    shift_left(remainder_temp, 1);

                remainder_temp(0) := A(i);

                -- Compare with divisor
                if remainder_temp >= divisor_temp then

                    -- Subtract divisor
                    remainder_temp :=
                        remainder_temp - divisor_temp;

                    -- Set quotient bit
                    quotient_temp(i) := '1';

                else
                    quotient_temp(i) := '0';
                end if;

            end loop;
        end if;

        -- Assign outputs
        Q <= std_logic_vector(quotient_temp);
        R <= std_logic_vector(
            remainder_temp(WIDTH-1 downto 0)
        );
        V <= overflow_temp;

    end process;

end Behavioral;