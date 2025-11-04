library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.assert_pkg.all;
use work.print_pkg.all;
use work.tb_pkg.all;

entity one_pulse_tb is
end entity one_pulse_tb;

architecture testbench of one_pulse_tb is

    constant CLK_FREQUENCY : positive := (1 sec / CLK_PERIOD);

    signal clk_tb       : std_logic := '0';
    signal rst_tb       : std_logic := '0';
    signal input_tb     : std_logic := '0';
    signal pulse_tb     : std_logic := '0';

    constant BOUNCE_PERIOD : time := 100 ns;

    constant INPUT_HIGH_TIME       : time    := 100 ns;
    constant INPUT_CYCLES_1NS     : natural := INPUT_HIGH_TIME / BOUNCE_PERIOD;
    constant INPUT_CLK_CYCLES_1NS : natural := INPUT_HIGH_TIME / CLK_PERIOD;

    constant IDLE_CYCLES : natural := 5;
    begin

        duv : entity work.one_pulse
            port map (
            clk       => clk_tb,
            rst       => rst_tb,
            input     => input_tb,
            pulse     => pulse_tb
        );
        clk_tb <= not clk_tb after CLK_PERIOD / 2;

        -- Trigger reset at start of program
        rst_tb <= '1', '0' after 50 ns;

        stimuli_generator : process
        begin
            -- Wait for some clock cycles
            wait_for_clock_edges(clk_tb, IDLE_CYCLES);

            wait until rising_edge(clk_tb);

            -- input high for 100 ns
            input_tb <= '1';
            wait for 100 ns;
            input_tb <= '0';
            wait for 100 ns;
            
            std.env.finish;

        end process;

        response_checker : process
        variable pulse_expected : std_logic := '0';
        begin

            print("----------------------------------------------------");
            print("testing one_pulse component");
            print("----------------------------------------------------");
            -- before the inpt goes high
            print("test: before input high");

            for i in 1 to IDLE_CYCLES loop
                wait_for_clock_edge(clk_tb);
                pulse_expected := '0';
                assert_eq(pulse_tb, pulse_expected, "before input high");
            end loop;

            
            loop
                if(input_tb = '1') then
                    print("test: input goes high");
                    pulse_expected := '1';
                    assert_eq(pulse_tb, pulse_expected, "input goes high");
                    wait for CLK_PERIOD/2;
                    print("test: input stays high");
                    pulse_expected := '0';
                    assert_eq(pulse_tb, pulse_expected, "input stays high");
                    wait for CLK_PERIOD * 4;
                    
                end if;
                wait until rising_edge(clk_tb);
            end loop;


        end process;

end architecture testbench;