library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pattern_four_gen is
    port (
        clk           : in    std_logic;
        rst           : in    std_logic;
        pattern4      : out   std_logic_vector(6 downto 0)
    );
end entity pattern_four_gen;

architecture arch of pattern_four_gen is

    -- internal signals for pattern transition calculations
    signal internal_pattern1 : std_logic_vector(2 downto 0) := "100";
    signal internal_pattern2 : std_logic_vector(3 downto 0) := "0001";

    begin

        pattern4(6 downto 4) <= internal_pattern1;
        pattern4(3 downto 0) <= internal_pattern2;

        process(clk)
        begin
            if(rst = '1') then
                internal_pattern1 <= "100";
                internal_pattern2 <= "0001";
            elsif(rising_edge(clk)) then
                internal_pattern1 <= std_logic_vector(rotate_right(unsigned(internal_pattern1),1));
                internal_pattern2 <= std_logic_vector(rotate_left(unsigned(internal_pattern2),1));
            end if;

        end process;


end architecture arch;