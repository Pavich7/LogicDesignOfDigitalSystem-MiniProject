library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Individual_HEX is
    port (
        HEX_IN : in STD_LOGIC_VECTOR(7 downto 0);

        a  : out STD_LOGIC;
        b  : out STD_LOGIC;
        c  : out STD_LOGIC;
        d  : out STD_LOGIC;
        e  : out STD_LOGIC;
        f  : out STD_LOGIC;
        g  : out STD_LOGIC;
        dp : out STD_LOGIC
    );
end entity;

architecture RTL of Individual_HEX is
begin
    a  <= HEX_IN(7);
    b  <= HEX_IN(6);
    c  <= HEX_IN(5);
    d  <= HEX_IN(4);
    e  <= HEX_IN(3);
    f  <= HEX_IN(2);
    g  <= HEX_IN(1);
    dp <= HEX_IN(0);
end architecture;
