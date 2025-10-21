library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pattern_zero_gen is
    port (
        clk           : in    std_logic;
        rst           : in    std_logic;
        pattern0      : out   std_logic_vector(6 downto 0)
    );
end entity pattern_zero_gen;

architecture arch of pattern_zero_gen is

    -- internal signal for pattern transition calculations
    signal internal_pattern : std_logic_vector(6 downto 0) := "1000000";

    begin

        pattern0 <= internal_pattern;

        process(clk)
        begin
            if(rst = '1') then
                internal_pattern <= "1000000";
            elsif(rising_edge(clk)) then
                internal_pattern <= std_logic_vector(rotate_right(unsigned(internal_pattern),1));
            end if;

        end process;


end architecture arch;