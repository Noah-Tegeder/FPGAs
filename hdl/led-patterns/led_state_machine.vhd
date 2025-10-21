library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity led_state_machine is
    generic (
        SYSTEM_CLK_FREQUENCY : natural := 50_000_000
    );
    port (
        clk         : in    std_logic;
        rst         : in    std_logic;
        push_button : in    std_logic;
        switches    : in    std_logic_vector(3 downto 0);
        pattern0    : in    std_logic_vector(6 downto 0);
        pattern1    : in    std_logic_vector(6 downto 0);
        pattern2    : in    std_logic_vector(6 downto 0);
        pattern3    : in    std_logic_vector(6 downto 0);
        pattern4    : in    std_logic_vector(6 downto 0);
        display     : out   std_logic_vector(6 downto 0)
    );
end entity led_state_machine;

architecture arch of led_state_machine is

    type state_type is (pat0, pat1, pat2, pat3, pat4, show);
    signal state : state_type;
    -- Remeber previous state
    signal prev_state : state_type := pat0;

    -- Time for one second long counter
    signal clk_freq_uns   : unsigned(25 downto 0);
    signal one_sec : unsigned(7 downto 0) := "10000000";
    signal clk_cycles_full : unsigned(33 downto 0);
    signal clk_cycles_one_sec : unsigned(26 downto 0);

    -- Counter for show state
    signal show_counter : natural := 0;

    

    begin

        -- Clock cycle calculations for base clock
        clk_freq_uns <= to_unsigned(SYSTEM_CLK_FREQUENCY,26);
        clk_cycles_full <= clk_freq_uns * one_sec;
        clk_cycles_one_sec <= clk_cycles_full(33 downto 7);

        -- synchronous state machine logic
        state_logic : process(clk,rst)
        begin
            if rst = '1' then
                state <= pat0;
                show_counter <= 0;
            elsif rising_edge(clk) then
                case state is  
                    when pat0 =>
                        prev_state <= pat0;
								if push_button = '1' then
									state <= show;
								else
									state <= pat0;
								end if;
                    when pat1 =>
                        prev_state <= pat1;
                        if push_button = '1' then
									state <= show;
								else
									state <= pat1;
								end if;
                    when pat2 =>
                        prev_state <= pat2;
                        if push_button = '1' then
									state <= show;
								else
									state <= pat2;
								end if;
                    when pat3 =>
                        prev_state <= pat3;
                        if push_button = '1' then
									state <= show;
								else
									state <= pat3;
								end if;
                    when pat4 =>
                        prev_state <= pat4;
                        if push_button = '1' then
									state <= show;
								else
									state <= pat4;
								end if;
                    when show =>
                        if(show_counter = clk_cycles_one_sec) then
                            show_counter <= 0;
                            case switches is  
                                when "0000" =>
                                    state <= pat0;
                                when "0001" =>
                                    state <= pat1;
                                when "0010" =>
                                    state <= pat2;
                                when "0011" =>
                                    state <= pat3;
                                when "0100" =>
                                    state <= pat4;
                                when others =>
                                    state <= prev_state;
                            end case;
                        else
                            state <= show;
                            show_counter <= show_counter + 1;
                        end if;
                    end case;
                end if;
            end process; 

            -- combinational state_machine logic
            output_logic : process(state,push_button)
            begin
                case state is  
                    when pat0 =>
                        display <= pattern0;
                    when pat1 =>
                        display <= pattern1;
                    when pat2 =>
                        display <= pattern2;
                    when pat3 =>
                        display <= pattern3;
                    when pat4 =>
                        display <= pattern4;
                    when show =>
                        display <= "000" & switches;
                end case;
            end process;




end architecture;
