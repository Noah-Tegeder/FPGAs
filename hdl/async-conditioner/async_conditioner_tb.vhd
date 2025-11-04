library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.assert_pkg.all;
use work.print_pkg.all;
use work.tb_pkg.all;


entity async_conditioner_tb is
end entity async_conditioner_tb;

architecture testbench of async_conditioner_tb is

    constant CLK_FREQUENCY : positive := (1 sec / CLK_PERIOD);

    signal clk_tb       : std_logic := '0';
    signal rst_tb       : std_logic := '0';
    signal async_tb     : std_logic := '0';
    signal sync_tb      : std_logic := '0';

    constant IDLE_CYCLES : natural := 5;

    begin

        dut : entity work.async_conditioner
            port map (
            clk       => clk_tb,
            rst       => rst_tb,
            async     => async_tb,
            sync => sync_tb
        );

        clk_tb <= not clk_tb after CLK_PERIOD / 2;

        -- Reset high for a short period
        rst_tb <= '1', '0' after 50 ns;

        stimuli : process 
        begin

            -- Let the input sit low for a while
            wait_for_clock_edges(clk_tb, IDLE_CYCLES);

            wait until rising_edge(clk_tb);
            
            -- Wait until partway through clock cycle
            -- and then set async_tb high
            wait for (CLK_PERIOD * 0.75);
            async_tb <= '1';
            wait for (CLK_PERIOD * 0.25);

            wait for (CLK_PERIOD * 4);
            async_tb <= '0';

            wait_for_clock_edges(clk_tb, IDLE_CYCLES);

            std.env.finish;


        end process;

        checking : process 
            variable sync_expected : std_logic := '0';
        begin

            print("----------------------------------------------------");
            print("testing conditioner");
            print("----------------------------------------------------");

            -- before the button has been pressed
            print("test: before button pressed");

            for i in 1 to IDLE_CYCLES loop
                wait_for_clock_edge(clk_tb);
                sync_expected := '0';
                assert_eq(sync_tb, sync_expected, "before button pressed");
            end loop;
            wait until rising_edge(clk_tb);
            
            -- Wait to align with stimulus
            wait for (CLK_PERIOD * 3);

            print("test: after button pressed, get pulse");
            sync_expected := '1';

            wait until falling_edge(clk_tb);
            assert_eq(sync_tb, sync_expected, "after button pressed, get pulse");
            
            wait until rising_edge(clk_tb);

            wait for (CLK_PERIOD * 1);

            print("test: long after button pressed, no pulse");
            sync_expected := '0';

            wait until falling_edge(clk_tb);
            assert_eq(sync_tb, sync_expected, "after button pressed, no pulse");

            wait for (CLK_PERIOD * 3);

            wait_for_clock_edges(clk_tb, IDLE_CYCLES);
        end process;

end architecture testbench;