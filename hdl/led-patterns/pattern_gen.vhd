library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pattern_gen is
    port (
        clk           : in    std_logic;
        rst           : in    std_logic;
        clk_0         : in    std_logic;
        clk_1         : in    std_logic;
        clk_2         : in    std_logic;
        clk_3         : in    std_logic;
        clk_4         : in    std_logic;
        pattern1      : out   std_logic_vector(6 downto 0)
    );
end entity pattern_gen;

architecture arch of pattern_gen is

    begin

end architecture arch;