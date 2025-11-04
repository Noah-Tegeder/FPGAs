library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pattern_three_gen is
    port (
        clk           : in    std_logic;
        rst           : in    std_logic;
        pattern3      : out   std_logic_vector(6 downto 0)
    );
end entity pattern_three_gen;

architecture arch of pattern_three_gen is

    -- internal signal for pattern transition calculations
    signal internal_pattern : unsigned(6 downto 0) := "1111111";

    begin

        pattern3 <= std_logic_vector(internal_pattern);

        process(clk)
        begin
            if(rst = '1') then
                internal_pattern <= "1111111";
            elsif(rising_edge(clk)) then
                if(internal_pattern = "0000000") then
                    internal_pattern <= "1111111";
                else
                    internal_pattern <= internal_pattern - 1;
                end if;
            end if;

        end process;


end architecture arch;