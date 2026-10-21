library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Binary_Division_Top is
	GENERIC(
		N : integer := 5
	);
	PORT(
		Atop : in STD_LOGIC_VECTOR(N-1 downto 0);
		Btop : in STD_LOGIC_VECTOR(N-1 downto 0);
		
		Qtop : out STD_LOGIC_VECTOR(N-1 downto 0);
		Rtop : out STD_LOGIC_VECTOR(N-1 downto 0);
		Vtop : out STD_LOGIC;
		Mtop : out STD_LOGIC
	);

end entity Binary_Division_Top;


architecture Binary_Division_Top_Logic of Binary_Division_Top is

    SIGNAL A_Mag : STD_LOGIC_VECTOR(N-1 downto 0);
    SIGNAL B_Mag : STD_LOGIC_VECTOR(N-1 downto 0);

    SIGNAL A_Sign : STD_LOGIC;
    SIGNAL B_Sign : STD_LOGIC;

    SIGNAL Q_internal : STD_LOGIC_VECTOR(N-1 downto 0);
    SIGNAL V_internal : STD_LOGIC;

begin

    U_A : entity work.Magnitude_And_Sign
        GENERIC map(
            N => N
        )
        PORT map(
            INPUT => Atop,
            MAG => A_Mag,
            SIGN => A_Sign
        );

    U_B : entity work.Magnitude_And_Sign
        GENERIC map(
            N => N
        )
        PORT map(
            INPUT => Btop,
            MAG => B_Mag,
            SIGN => B_Sign
        );

    U_Div : entity work.Binary_Division
        GENERIC map(
            WIDTH => N
        )
        PORT map(
            A => A_Mag,
            B => B_Mag,
            Q => Q_internal,
            R => Rtop,
            V => V_internal
        );

    -- Connect internal signals to output ports
    Qtop <= Q_internal;
    Vtop <= V_internal;

    -- Determine the quotient sign
    process(A_Sign, B_Sign, Q_internal, V_internal)
    begin
        if V_internal = '1' then
            -- Division by zero: result is invalid
            Mtop <= '1';

        elsif unsigned(Q_internal) = 0 then
            -- Normalize zero to positive zero
            Mtop <= '1';

        else
            -- Same signs = positive; different signs = negative
            Mtop <= not (A_Sign XOR B_Sign);
        end if;
    end process;

end architecture Binary_Division_Top_Logic;
