library ieee;
use ieee.std_logic_1164.all;

entity one_pulse is
    port (
        clk     : in    std_logic;
        rst     : in    std_logic;
        input   : in    std_logic;
        pulse   : out   std_logic := '0'
    );
end entity one_pulse;

architecture arch of one_pulse is

    signal pulse_done : boolean := FALSE;
    begin

        stim : process(clk,input)
        begin
            if(rst = '1') then
                pulse <= '0';
            elsif(rising_edge(input)) then
                pulse <= '1';
            elsif(rising_edge(clk)) then
                pulse <= '0';
            end if;
        end process;

end architecture arch;