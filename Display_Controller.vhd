
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Display_Controller is
    port (
        STATE     : in  STD_LOGIC_VECTOR(2 downto 0);
        A_TEMP    : in  STD_LOGIC_VECTOR(9 downto 0);
        B_TEMP    : in  STD_LOGIC_VECTOR(9 downto 0);
        MODE_TEMP : in  STD_LOGIC_VECTOR(1 downto 0);
        RESULT    : in  STD_LOGIC_VECTOR(9 downto 0);
        REMAINDER       : in  STD_LOGIC_VECTOR(9 downto 0);
        V         : in  STD_LOGIC;
        N         : in  STD_LOGIC;
        DONE      : in  STD_LOGIC;

        HEX5      : out STD_LOGIC_VECTOR(7 downto 0);
        HEX4      : out STD_LOGIC_VECTOR(7 downto 0);
        HEX3      : out STD_LOGIC_VECTOR(7 downto 0);
        HEX2      : out STD_LOGIC_VECTOR(7 downto 0);
        HEX1      : out STD_LOGIC_VECTOR(7 downto 0);
        HEX0      : out STD_LOGIC_VECTOR(7 downto 0)
    );
end entity;

architecture RTL of Display_Controller is

    subtype seg8 is STD_LOGIC_VECTOR(7 downto 0);

    constant BLANK : seg8 := "11111111";
    constant MINUS : seg8 := "11111110";
    constant SEP   : seg8 := "01101101";

    function digit(d : integer) return seg8 is
    begin
        case d is
            when 0 => return "00000011"; --abcdefg dp
            when 1 => return "10011111";
            when 2 => return "00100101";
            when 3 => return "00001101";
            when 4 => return "10011001";
            when 5 => return "01001001";
            when 6 => return "01000001";
            when 7 => return "00011111";
            when 8 => return "00000001";
            when 9 => return "00001001";
            when others => return "01110001"; -- F
        end case;
    end function;

    constant F_SEG : seg8 := "01110001";

begin
    process(STATE, A_TEMP, B_TEMP, MODE_TEMP,
            RESULT, REMAINDER, V, N, DONE)

        variable value_int : integer;
        variable magnitude : integer;
        variable hundreds  : integer;
        variable tens      : integer;
        variable ones      : integer;

        variable q, r      : integer;

    begin
        HEX5 <= BLANK;
        HEX4 <= BLANK;
        HEX3 <= BLANK;
        HEX2 <= BLANK;
        HEX1 <= BLANK;
        HEX0 <= BLANK;

        case STATE is

            -- S0: Input A message
            when "000" =>
                HEX5 <= "11110011";
                HEX4 <= "11010101";
                HEX3 <= "00110001";
                HEX2 <= "11000111";
                HEX1 <= "11100000"; -- decimal point on
                HEX0 <= "00010001";

            -- S1: Display temporary A
            when "001" =>
                value_int := to_integer(signed(A_TEMP));

                if value_int < 0 then
                    HEX5 <= MINUS;
                    magnitude := -value_int;
                else
                    magnitude := value_int;
                end if;

                hundreds := magnitude / 100;
                tens := (magnitude / 10) mod 10;
                ones := magnitude mod 10;

                if magnitude >= 100 then
                    HEX4 <= digit(hundreds);
                    HEX3 <= digit(tens);
                    HEX2 <= digit(ones);
                elsif magnitude >= 10 then
                    HEX3 <= digit(tens);
                    HEX2 <= digit(ones);
                else
                    HEX2 <= digit(ones);
                end if;

            -- S2: Function message
            when "010" =>
                HEX5 <= "01110001";
                HEX4 <= "11000111";
                HEX3 <= "11010101";
                HEX2 <= "01100010"; -- decimal point on

            -- S3: Function selection
            when "011" =>
                case MODE_TEMP is
                    when "00" => -- Division
                        HEX5 <= "11111101";
                        HEX4 <= "10010011";
                        HEX3 <= "11111101";

                    when "01" => -- Multiplication
                        HEX5 <= "11110001";
                        HEX4 <= "11110011";

                    when "10" => -- Subtraction
                        HEX5 <= "11111101";
                        HEX4 <= "11111101";

                    when "11" => -- Addition
                        HEX5 <= "10011101";
                        HEX4 <= "11111101";

                    when others =>
                        null;
                end case;

            -- S4: Input B message
            when "100" =>
                HEX5 <= "11110011";
                HEX4 <= "11010101";
                HEX3 <= "00110001";
                HEX2 <= "11000111";
                HEX1 <= "11100000";
                HEX0 <= "00000001";

            -- S5: Display temporary B
            when "101" =>
                value_int := to_integer(signed(B_TEMP));

                if value_int < 0 then
                    HEX5 <= MINUS;
                    magnitude := -value_int;
                else
                    magnitude := value_int;
                end if;

                hundreds := magnitude / 100;
                tens := (magnitude / 10) mod 10;
                ones := magnitude mod 10;

                if magnitude >= 100 then
                    HEX4 <= digit(hundreds);
                    HEX3 <= digit(tens);
                    HEX2 <= digit(ones);
                elsif magnitude >= 10 then
                    HEX3 <= digit(tens);
                    HEX2 <= digit(ones);
                else
                    HEX2 <= digit(ones);
                end if;

            -- S6: Display calculation
            when "110" =>
                if DONE = '0' then
                    if V = '1' then
                        HEX5 <= F_SEG;
                        HEX4 <= F_SEG;
                        HEX3 <= F_SEG;
                        HEX2 <= F_SEG;
                        HEX1 <= F_SEG;
                        HEX0 <= F_SEG;

                    elsif MODE_TEMP = "00" then
                        -- Division: quotient and remainder
                        q := to_integer(signed(RESULT));
                        r := to_integer(signed(REMAINDER));

                        magnitude := abs(q);
                        if magnitude > 99 or abs(r) > 99 then
                            HEX5 <= F_SEG;
                            HEX4 <= F_SEG;
                            HEX3 <= F_SEG;
                            HEX2 <= F_SEG;
                            HEX1 <= F_SEG;
                            HEX0 <= F_SEG;
                        else
                            if q < 0 then
                                HEX5 <= MINUS;
                            end if;

                            HEX4 <= digit(magnitude / 10);
                            HEX3 <= digit(magnitude mod 10);
                            HEX2 <= SEP;

                            HEX1 <= digit(abs(r) / 10);
                            HEX0 <= digit(abs(r) mod 10);
                        end if;

                    else
                        -- Addition, subtraction, multiplication
                        value_int := to_integer(signed(RESULT));

                        if value_int < 0 then
                            HEX5 <= MINUS;
                            magnitude := -value_int;
                        else
                            magnitude := value_int;
                        end if;

                        hundreds := magnitude / 100;
                        tens := (magnitude / 10) mod 10;
                        ones := magnitude mod 10;

                        if magnitude >= 100 then
                            HEX4 <= digit(hundreds);
                            HEX3 <= digit(tens);
                            HEX2 <= digit(ones);
                        elsif magnitude >= 10 then
                            HEX3 <= digit(tens);
                            HEX2 <= digit(ones);
                        else
                            HEX2 <= digit(ones);
                        end if;
                    end if;
                end if;

            when others =>
                null;
        end case;
    end process;
end architecture;
