library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Input_State_Register is
    port (
        SW          : in  STD_LOGIC_VECTOR(9 downto 0);
        START       : in  STD_LOGIC;  -- KEY1, active low
        RESET       : in  STD_LOGIC;  -- KEY0, active low
        CLK         : in  STD_LOGIC;

        STATE       : out STD_LOGIC_VECTOR(2 downto 0);
        MODE_TEMP   : out STD_LOGIC_VECTOR(1 downto 0);
        MODE_SAVED  : out STD_LOGIC_VECTOR(1 downto 0);
        A_TEMP      : out STD_LOGIC_VECTOR(9 downto 0);
        B_TEMP      : out STD_LOGIC_VECTOR(9 downto 0);
        A_SAVED     : out STD_LOGIC_VECTOR(9 downto 0);
        B_SAVED     : out STD_LOGIC_VECTOR(9 downto 0)
    );
end entity;

architecture RTL of Input_State_Register is
    constant S0 : STD_LOGIC_VECTOR(2 downto 0) := "000";
    constant S1 : STD_LOGIC_VECTOR(2 downto 0) := "001";
    constant S2 : STD_LOGIC_VECTOR(2 downto 0) := "010";
    constant S3 : STD_LOGIC_VECTOR(2 downto 0) := "011";
    constant S4 : STD_LOGIC_VECTOR(2 downto 0) := "100";
    constant S5 : STD_LOGIC_VECTOR(2 downto 0) := "101";
    constant S6 : STD_LOGIC_VECTOR(2 downto 0) := "110";

    signal state_reg : STD_LOGIC_VECTOR(2 downto 0) := S0;
    signal start_prev : STD_LOGIC := '1';

    signal a_temp_reg, b_temp_reg :
        STD_LOGIC_VECTOR(9 downto 0) := (others => '0');

    signal a_saved_reg, b_saved_reg :
        STD_LOGIC_VECTOR(9 downto 0) := (others => '0');

    signal mode_temp_reg, mode_saved_reg :
        STD_LOGIC_VECTOR(1 downto 0) := (others => '0');

begin
    STATE      <= state_reg;
    A_TEMP     <= a_temp_reg;
    B_TEMP     <= b_temp_reg;
    A_SAVED    <= a_saved_reg;
    B_SAVED    <= b_saved_reg;
    MODE_TEMP  <= mode_temp_reg;
    MODE_SAVED <= mode_saved_reg;

    process(CLK, RESET)
    begin
        if RESET = '0' then
            state_reg      <= S0;
            start_prev     <= '1';

            a_temp_reg     <= (others => '0');
            b_temp_reg     <= (others => '0');
            a_saved_reg    <= (others => '0');
            b_saved_reg    <= (others => '0');
            mode_temp_reg  <= (others => '0');
            mode_saved_reg <= (others => '0');

        elsif rising_edge(CLK) then

            -- Detect one active-low START press.
            if start_prev = '1' and START = '0' then

                case state_reg is
                    when S0 =>
                        state_reg <= S1;

                    when S1 =>
                        a_saved_reg <= SW;
                        state_reg <= S2;

                    when S2 =>
                        state_reg <= S3;

                    when S3 =>
                        mode_saved_reg <= SW(1 downto 0);
                        state_reg <= S4;

                    when S4 =>
                        state_reg <= S5;

                    when S5 =>
                        b_saved_reg <= SW;
                        state_reg <= S6;

                    when S6 =>
                        -- Calculation complete; wait for RESET.
                        state_reg <= S6;

                    when others =>
                        state_reg <= S0;
                end case;
            end if;

            start_prev <= START;

            -- Temporary inputs follow the switches.
            -- Saved inputs are changed only in the
            -- appropriate START transition.
            if state_reg = S1 then
                a_temp_reg <= SW;
            end if;

            if state_reg = S3 then
                mode_temp_reg <= SW(1 downto 0);
            end if;

            if state_reg = S5 then
                b_temp_reg <= SW;
            end if;
        end if;
    end process;
end architecture;