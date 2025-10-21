library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pattern_two_gen is
    port (
        clk           : in    std_logic;
        rst           : in    std_logic;
        pattern2      : out   std_logic_vector(6 downto 0)
    );
end entity pattern_two_gen;

architecture arch of pattern_two_gen is

    -- internal signal for pattern transition calculations
    signal internal_pattern : unsigned(6 downto 0) := "0000000";

    begin

        pattern2 <= std_logic_vector(internal_pattern);

        process(clk)
        begin
            if(rst = '1') then
                internal_pattern <= "0000000";
            elsif(rising_edge(clk)) then
                if(internal_pattern = "1111111") then
                    internal_pattern <= "0000000";
                else
                    internal_pattern <= internal_pattern + 1;
                end if;
            end if;

        end process;


end architecture arch;