library ieee;
use ieee.std_logic_1164.all;

entity debouncer is
    generic (
        CLK_FREQUENCY : positive := 50_000_000;
        DEBOUNCE_TIME : time     := 100 ms
    );
    port ( 
        clk     : in    std_logic;
        rst     : in    std_logic;
        input   : in    std_logic;
        debounced : out std_logic
    );
end entity debouncer;

architecture arch of debouncer is

    constant DEBOUNCER_LIMIT : natural := (CLK_FREQUENCY * DEBOUNCE_TIME)/ 1 sec;
    signal counter : natural := 1;
    signal ignore : BOOLEAN := FALSE;


    begin

        debounce_check : process(clk)
        begin
            if(rst = '1') then
                debounced <= '0';
            elsif(rising_edge(clk)) then
                if(debounced /= input and ignore = FALSE) then
                    debounced <= input;
                    ignore <= TRUE;
                end if;
                if(ignore = TRUE) then
                    counter <= counter + 1;
                    if (counter = DEBOUNCER_LIMIT-1) then
                        counter <= 1;
                        ignore <= FALSE;
                    end if;
                end if;
            end if;
        end process debounce_check;



end architecture arch;