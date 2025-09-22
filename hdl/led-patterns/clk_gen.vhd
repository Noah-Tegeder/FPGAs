library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity clk_gen is
    generic (
        SYSTEM_CLK_FREQUENCY : natural := 50_000_000
    );
    port (
        clk           : in    std_logic;
        rst           : in    std_logic;
        base_period   : in    unsigned(7 downto 0);
        clk_0         : out   std_logic
        --clk_1         : out   std_logic;
        --clk_2         : out   std_logic;
        --clk_3         : out   std_logic;
        --clk_4         : out   std_logic
    );
end entity clk_gen;

architecture arch of clk_gen is

    constant CLK_CYCLES_0 : natural := (SYSTEM_CLK_FREQUENCY * to_integer(base_period));
    signal clk0_counter   : natural := 0;
    begin

        gen : process(clk)
        begin
            if(rst = '1') then
                clk_0 <= '0';
            elsif(rising_edge(clk)) then
                clk0_counter <= clk0_counter + 1;
                if(clk0_counter = CLK_CYCLES_0) then 
                    clk0_counter <= 0;
                    clk_0 <= not(clk_0);
                end if;
            end if;
        end process;

end architecture arch;