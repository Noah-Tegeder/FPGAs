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
    signal previous_pulse : std_logic := '0';

    type state_type is (waiting, pulse_state);
    signal state : state_type;

    begin

        process(clk, rst)
        begin
            if(rst = '1') then
                state <= waiting;
            elsif(rising_edge(clk)) then
                case state is  
                    when waiting =>
                        if (input = '1') then
                            pulse <= '1';
                            state <= pulse_state;
                        else
                            state <= waiting;
                        end if;
                    when pulse_state => 
                        pulse <= '0';
                        if(input = '0') then
                            state <= waiting;
                        else
                            state <= pulse_state;
                        end if;
                    end case;
            end if;
        end process;
                        
                        

end architecture arch;