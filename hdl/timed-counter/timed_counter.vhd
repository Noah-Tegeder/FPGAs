library ieee;
use ieee.std_logic_1164.all;

entity timed_counter is
    generic (
        CLK_FREQUENCY : natural := 50_000_000;
        COUNT_TIME : time := 100 ns
    );
    port (
        clk    : in  std_logic;
        enable : in  boolean;
        done   : out boolean
    );
end entity timed_counter;


architecture counter of timed_counter is

    constant COUNTER_LIMIT : natural := (CLK_FREQUENCY * COUNT_TIME)/ 1 sec;
    signal counter_value : natural range 0 to 20:= 0;

    begin

        timer : process(clk)
        begin
            if rising_edge(clk) then
                done <= False;
                if enable then
                    if counter_value = COUNTER_LIMIT then
                        done <= True;
                        counter_value <= 0;
                    else
                        counter_value <= counter_value + 1;
                    end if;
                end if;
            end if;
            if not(enable) then
                done <= false;
                counter_value <= 0;
            end if;
        end process timer;

end architecture counter;


library ieee;
use ieee.std_logic_1164.all;

entity timed_counter_200ns is
    generic (
        CLK_FREQUENCY : natural := 50_000_000;
        COUNT_TIME : time := 200 ns
    );
    port (
        clk    : in  std_logic;
        enable : in  boolean;
        done   : out boolean
    );
end entity timed_counter_200ns;

architecture counter_200ns of timed_counter_200ns is

    constant COUNTER_LIMIT : natural := (CLK_FREQUENCY * COUNT_TIME)/ 1 sec;
    signal counter_value : natural range 0 to 50:= 0;

    begin

        timer : process(clk)
        begin
            if rising_edge(clk) then
                done <= False;
                if enable then
                    if counter_value = COUNTER_LIMIT then
                        done <= True;
                        counter_value <= 0;
                    else
                        counter_value <= counter_value + 1;
                    end if;
                end if;
            end if;
            if not(enable) then
                done <= false;
                counter_value <= 0;
            end if;
        end process timer;

end architecture counter_200ns;