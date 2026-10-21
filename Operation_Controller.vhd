
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Operation_Controller is
    GENERIC (
        N : positive := 10
    );
    PORT (
        A_SAVED    : in STD_LOGIC_VECTOR(N-1 downto 0);
        B_SAVED    : in STD_LOGIC_VECTOR(N-1 downto 0);
        MODE_SAVED : in STD_LOGIC_VECTOR(1 downto 0);
        STATE      : in STD_LOGIC_VECTOR(2 downto 0);
        CLK        : in STD_LOGIC;
        RESET      : in STD_LOGIC;

        RESULT     : out STD_LOGIC_VECTOR(N-1 downto 0);
        REM_OUT    : out STD_LOGIC_VECTOR(N-1 downto 0);
        V          : out STD_LOGIC;
        N_OUT      : out STD_LOGIC;
        DONE       : out STD_LOGIC
    );
end entity Operation_Controller;

architecture RTL of Operation_Controller is

    constant ZERO_N : STD_LOGIC_VECTOR(N-1 downto 0)
        := (others => '0');

    -- Magnitudes and signs
    signal A_MAG, B_MAG :
        STD_LOGIC_VECTOR(N-1 downto 0);

    signal A_SIGN, B_SIGN : STD_LOGIC;

    -- Addition / subtraction
    signal ADD_SUB_RESULT :
        STD_LOGIC_VECTOR(N-1 downto 0);

    signal ADD_SUB_V, ADD_SUB_COUT : STD_LOGIC;
    signal ADD_SUB_MODE : STD_LOGIC;

    -- Division
    signal DIV_Q, DIV_R :
        STD_LOGIC_VECTOR(N-1 downto 0);

    signal DIV_V, DIV_SIGN_POSITIVE : STD_LOGIC;

    -- Multiplication
    signal MULT_PRODUCT :
        STD_LOGIC_VECTOR((2*N)-1 downto 0);

    signal MULT_V : STD_LOGIC;
    signal MULT_NEGATIVE : STD_LOGIC;

    -- Negated magnitudes using the user's subtractor
    signal NEG_Q, NEG_R, NEG_PRODUCT :
        STD_LOGIC_VECTOR(N-1 downto 0);

    signal UNUSED_VQ, UNUSED_VR, UNUSED_VP :
        STD_LOGIC;

    signal UNUSED_CQ, UNUSED_CR, UNUSED_CP :
        STD_LOGIC;

    -- Registered outputs
    signal result_reg, rem_reg :
        STD_LOGIC_VECTOR(N-1 downto 0)
        := (others => '0');

    signal v_reg : STD_LOGIC := '0';
    signal done_reg : STD_LOGIC := '1';
    signal calculated : STD_LOGIC := '0';

begin

    RESULT  <= result_reg;
    REM_OUT <= rem_reg;
    V       <= v_reg;
    N_OUT   <= result_reg(N-1);
    DONE    <= done_reg;

    ----------------------------------------------------------------
    -- 1. Convert the signed inputs into unsigned magnitudes.
    --    SIGN='0' means negative; SIGN='1' means nonnegative.
    ----------------------------------------------------------------

    U_A_MAG : entity work.Magnitude_and_Sign
        generic map (
            N => N
        )
        port map (
            INPUT => A_SAVED,
            MAG   => A_MAG,
            SIGN  => A_SIGN
        );

    U_B_MAG : entity work.Magnitude_and_Sign
        generic map (
            N => N
        )
        port map (
            INPUT => B_SAVED,
            MAG   => B_MAG,
            SIGN  => B_SIGN
        );

    ----------------------------------------------------------------
    -- 2. Addition and subtraction.
    --    Your circuit: M='0' subtracts, M='1' adds.
    ----------------------------------------------------------------

    ADD_SUB_MODE <= '0' when MODE_SAVED = "10"
                    else '1';

    U_ADD_SUB : entity work.Adder_Subtractor
        generic map (
            N => N
        )
        port map (
            A    => A_SAVED,
            B    => B_SAVED,
            M    => ADD_SUB_MODE,
            S    => ADD_SUB_RESULT,
            Cout => ADD_SUB_COUT,
            V    => ADD_SUB_V
        );

    ----------------------------------------------------------------
    -- 3. Unsigned magnitude division.
    --    Mtop='0' means a negative quotient;
    --    Mtop='1' means a nonnegative quotient.
    ----------------------------------------------------------------

    U_DIV : entity work.Binary_Division_Top
        generic map (
            N => N
        )
        port map (
            Atop => A_SAVED,
            Btop => B_SAVED,
            Qtop => DIV_Q,
            Rtop => DIV_R,
            Vtop => DIV_V,
            Mtop => DIV_SIGN_POSITIVE
        );

    ----------------------------------------------------------------
    -- 4. Unsigned magnitude multiplication.
    ----------------------------------------------------------------

    MULT_NEGATIVE <= A_SIGN XOR B_SIGN;

    U_MULT : entity work.Multiplication_Calculator
        generic map (
            N => N
        )
        port map (
            X       => A_MAG,
            Y       => B_MAG,
            Product => MULT_PRODUCT,
            V       => MULT_V
        );

    ----------------------------------------------------------------
    -- 5. Reuse the user's Adder_Subtractor to negate magnitudes.
    --    ZERO - magnitude = two's-complement negative magnitude.
    ----------------------------------------------------------------

    U_NEG_Q : entity work.Adder_Subtractor
        generic map (
            N => N
        )
        port map (
            A    => ZERO_N,
            B    => DIV_Q,
            M    => '0',
            S    => NEG_Q,
            Cout => UNUSED_CQ,
            V    => UNUSED_VQ
        );

    U_NEG_R : entity work.Adder_Subtractor
        generic map (
            N => N
        )
        port map (
            A    => ZERO_N,
            B    => DIV_R,
            M    => '0',
            S    => NEG_R,
            Cout => UNUSED_CR,
            V    => UNUSED_VR
        );

    U_NEG_PRODUCT : entity work.Adder_Subtractor
        generic map (
            N => N
        )
        port map (
            A    => ZERO_N,
            B    => MULT_PRODUCT(N-1 downto 0),
            M    => '0',
            S    => NEG_PRODUCT,
            Cout => UNUSED_CP,
            V    => UNUSED_VP
        );

    ----------------------------------------------------------------
    -- 6. Capture the selected result when STATE reaches S6.
    --    RESET is asynchronous and active-low.
    --    DONE='0' means calculation completed.
    ----------------------------------------------------------------

    process(CLK, RESET)

        variable product_magnitude : unsigned(2*N-1 downto 0);

        variable result_temp : STD_LOGIC_VECTOR(N-1 downto 0);
        variable rem_temp    : STD_LOGIC_VECTOR(N-1 downto 0);

        variable overflow_temp : STD_LOGIC;
        variable quotient_negative : BOOLEAN;
        variable remainder_negative : BOOLEAN;
        variable product_negative : BOOLEAN;

    begin
        if RESET = '0' then

            result_reg <= (others => '0');
            rem_reg    <= (others => '0');
            v_reg      <= '0';
            done_reg   <= '1';
            calculated <= '0';

        elsif rising_edge(CLK) then

            if STATE /= "110" then
                calculated <= '0';
                done_reg   <= '1';

                result_reg <= (others => '0');
                rem_reg    <= (others => '0');
                v_reg      <= '0';

            elsif calculated = '0' then

                result_temp  := (others => '0');
                rem_temp     := (others => '0');
                overflow_temp := '0';

                case MODE_SAVED is

                    ------------------------------------------------
                    -- MODE 00: Signed division
                    ------------------------------------------------
                    when "00" =>

                        if DIV_V = '1' then
                            overflow_temp := '1';

                        else
                            quotient_negative :=
                                (DIV_SIGN_POSITIVE = '0');

                            remainder_negative :=
                                (A_SIGN = '0');

                            -- A negative quotient is allowed to
                            -- have magnitude 512; positive only 511.
                            if quotient_negative then
                                if unsigned(DIV_Q) >
                                   to_unsigned(2**(N-1), N) then
                                    overflow_temp := '1';
                                end if;
                            else
                                if unsigned(DIV_Q) >=
                                   to_unsigned(2**(N-1), N) then
                                    overflow_temp := '1';
                                end if;
                            end if;

                            if overflow_temp = '0' then
                                if quotient_negative and
                                   unsigned(DIV_Q) /= 0 then
                                    result_temp := NEG_Q;
                                else
                                    result_temp := DIV_Q;
                                end if;

                                if remainder_negative and
                                   unsigned(DIV_R) /= 0 then
                                    rem_temp := NEG_R;
                                else
                                    rem_temp := DIV_R;
                                end if;
                            end if;
                        end if;

                    ------------------------------------------------
                    -- MODE 01: Signed multiplication
                    ------------------------------------------------
                    when "01" =>

                        product_magnitude :=
                            unsigned(MULT_PRODUCT);

                        product_negative :=
                            (MULT_NEGATIVE = '1');

                        -- Positive result max = 2^(N-1)-1.
                        -- Negative result magnitude max = 2^(N-1).
                        if product_negative then
                            if product_magnitude >
                               to_unsigned(2**(N-1), 2*N) then
                                overflow_temp := '1';
                            end if;
                        else
                            if product_magnitude >=
                               to_unsigned(2**(N-1), 2*N) then
                                overflow_temp := '1';
                            end if;
                        end if;

                        if overflow_temp = '0' then
                            if product_negative and
                               product_magnitude /= 0 then
                                result_temp := NEG_PRODUCT;
                            else
                                result_temp :=
                                    MULT_PRODUCT(N-1 downto 0);
                            end if;
                        end if;

                    ------------------------------------------------
                    -- MODE 10: Signed subtraction
                    ------------------------------------------------
                    when "10" =>

                        result_temp := ADD_SUB_RESULT;
                        overflow_temp := ADD_SUB_V;

                    ------------------------------------------------
                    -- MODE 11: Signed addition
                    ------------------------------------------------
                    when "11" =>

                        result_temp := ADD_SUB_RESULT;
                        overflow_temp := ADD_SUB_V;

                    when others =>
                        overflow_temp := '1';

                end case;

                result_reg <= result_temp;
                rem_reg    <= rem_temp;
                v_reg      <= overflow_temp;

                done_reg   <= '0';
                calculated <= '1';

            end if;
        end if;
    end process;

end architecture RTL;