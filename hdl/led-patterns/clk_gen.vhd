-- altera vhdl_input_version vhdl_2008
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
        clk_base      : out   std_logic;
        clk_0         : out   std_logic;
        clk_1         : out   std_logic;
        clk_2         : out   std_logic;
        clk_3         : out   std_logic;
        clk_4         : out   std_logic
    );
end entity clk_gen;

architecture arch of clk_gen is

    -- Base clock cycles
    signal clk_cycles_full : unsigned(33 downto 0);
    signal clk_cycles_base : unsigned(26 downto 0);

    -- max counter values
    signal clk_cycles_0 : unsigned(26 downto 0);
    signal clk_cycles_1 : unsigned(26 downto 0);
    signal clk_cycles_2 : unsigned(26 downto 0);
    signal clk_cycles_3 : unsigned(26 downto 0);
    signal clk_cycles_4 : unsigned(26 downto 0);
    
    -- counter signals for each clock
    signal clk_counter    : natural := 0;
    signal clk0_counter   : natural := 0;
    signal clk1_counter   : natural := 0;
    signal clk2_counter   : natural := 0;
    signal clk3_counter   : natural := 0;
    signal clk4_counter   : natural := 0;

    signal clk_freq_uns   : unsigned(25 downto 0);

    
    begin

        -- Clock cycle calculations for base clock
        clk_freq_uns <= to_unsigned(SYSTEM_CLK_FREQUENCY,26);
        clk_cycles_full <= clk_freq_uns * base_period;
        clk_cycles_base <= clk_cycles_full(33 downto 7);

        -- Clock max value counter calculations
        clk_cycles_0 <= shift_right(clk_cycles_base,1);
        clk_cycles_1 <= shift_right(clk_cycles_base,2);
        clk_cycles_2 <= shift_left(clk_cycles_base,1);
        clk_cycles_3 <= shift_right(clk_cycles_base,3);
        clk_cycles_4 <= clk_cycles_base;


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

                -- Base transition period clock
                if(clk_counter = (clk_cycles_base)) then 
                    clk_counter <= 0;
                    clk_base <= not(clk_base);
                else 
                    clk_counter <= clk_counter + 1;
                end if;

                -- Pattern 0 clock
                if(clk0_counter = (clk_cycles_0)) then 
                    clk0_counter <= 0;
                    clk_0 <= not(clk_0);
                else 
                    clk0_counter <= clk0_counter + 1;
                end if;

                -- Pattern 1 clock
                if(clk1_counter = (clk_cycles_1)) then 
                    clk1_counter <= 0;
                    clk_1 <= not(clk_1);
                else 
                    clk1_counter <= clk1_counter + 1;
                end if;

                -- Pattern 2 clock
                if(clk2_counter = (clk_cycles_2)) then 
                    clk2_counter <= 0;
                    clk_2 <= not(clk_2);
                else 
                    clk2_counter <= clk2_counter + 1;
                end if;

                -- Pattern 3 clock
                if(clk3_counter = (clk_cycles_3)) then 
                    clk3_counter <= 0;
                    clk_3 <= not(clk_3);
                else 
                    clk3_counter <= clk3_counter + 1;
                end if;

                -- Pattern 4 clock
                if(clk4_counter = (clk_cycles_4)) then 
                    clk4_counter <= 0;
                    clk_4 <= not(clk_4);
                else 
                    clk4_counter <= clk4_counter + 1;
                end if;
            end if;
        end process;

end architecture arch;