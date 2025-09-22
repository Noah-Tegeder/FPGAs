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
        clk_0         : out   std_logic;
        clk_1         : out   std_logic;
        clk_2         : out   std_logic;
        clk_3         : out   std_logic;
        clk_4         : out   std_logic
    );
end entity clk_gen;

architecture arch of clk_gen is

    -- max counter values
    constant CLK_CYCLES_0 : natural := (SYSTEM_CLK_FREQUENCY * to_integer(base_period));
    constant CLK_CYCLES_1 : natural := (SYSTEM_CLK_FREQUENCY * to_integer(base_period));
    constant CLK_CYCLES_2 : natural := (SYSTEM_CLK_FREQUENCY * to_integer(base_period));
    constant CLK_CYCLES_3 : natural := (SYSTEM_CLK_FREQUENCY * to_integer(base_period));
    constant CLK_CYCLES_4 : natural := (SYSTEM_CLK_FREQUENCY * to_integer(base_period));
    
    -- counter signals for each clock
    signal clk0_counter   : natural := 0;
    signal clk1_counter   : natural := 0;
    signal clk2_counter   : natural := 0;
    signal clk3_counter   : natural := 0;
    signal clk4_counter   : natural := 0;
    
    begin

        gen : process(clk)
        begin
            if(rst = '1') then
                -- Reset clock outputs
                clk_0 <= '0';
                clk_1 <= '0';
                clk_2 <= '0';
                clk_3 <= '0';
                clk_4 <= '0';

                -- reset counters
                clk0_counter <= 0;
                clk1_counter <= 0;
                clk2_counter <= 0;
                clk3_counter <= 0;
                clk4_counter <= 0;

            elsif(rising_edge(clk)) then

                -- Pattern 0 clock
                if(clk0_counter = (CLK_CYCLES_0)) then 
                    clk0_counter <= 0;
                    clk_0 <= not(clk_0);
                else 
                    clk0_counter <= clk0_counter + 1;
                end if;

                -- Pattern 1 clock
                if(clk1_counter = (CLK_CYCLES_1)) then 
                    clk1_counter <= 0;
                    clk_1 <= not(clk_1);
                else 
                    clk1_counter <= clk1_counter + 1;
                end if;

                -- Pattern 2 clock
                if(clk2_counter = (CLK_CYCLES_2)) then 
                    clk2_counter <= 0;
                    clk_2 <= not(clk_2);
                else 
                    clk0_counter <= clk0_counter + 1;
                end if;

                -- Pattern 3 clock
                if(clk3_counter = (CLK_CYCLES_3)) then 
                    clk3_counter <= 0;
                    clk_3 <= not(clk_3);
                else 
                    clk3_counter <= clk3_counter + 1;
                end if;

                -- Pattern 4 clock
                if(clk4_counter = (CLK_CYCLES_4)) then 
                    clk4_counter <= 0;
                    clk_4 <= not(clk_4);
                else 
                    clk4_counter <= clk4_counter + 1;
                end if;
            end if;
        end process;

end architecture arch;