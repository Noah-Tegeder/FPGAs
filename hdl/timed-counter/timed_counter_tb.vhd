library ieee;
use ieee.std_logic_1164.all;
use work.print_pkg.all;
use work.assert_pkg.all;
use work.tb_pkg.all;

entity timed_counter_tb is
end entity timed_counter_tb;

architecture testbench of timed_counter_tb is

    component timed_counter is
        generic (
            CLK_FREQUENCY : natural := 50_000_000;
            COUNT_TIME : time
        );
        port (
            clk    : in  std_logic;
            enable : in  boolean;
            done   : out boolean
        );
    end component timed_counter;

    component timed_counter_200ns is
        generic (
            CLK_FREQUENCY : natural := 50_000_000;
            COUNT_TIME : time
        );
        port (
            clk    : in  std_logic;
            enable : in  boolean;
            done   : out boolean
        );
    end component timed_counter_200ns;

    procedure predict_counter_done (
        constant COUNT_TIME  : in time;
        constant ENABLE      : in boolean;
        constant DONE        : in boolean;
        constant CLOCK_CYCLE : in natural
    ) is

        constant COUNT_TIME_CLOCK_CYCLES : natural := (COUNT_TIME / CLK_PERIOD);

        begin

            if ENABLE then
                if CLOCK_CYCLE < COUNT_TIME_CLOCK_CYCLES then
                    assert_false(DONE, "done should be false: counter is not done");
                elsif CLOCK_CYCLE = COUNT_TIME_CLOCK_CYCLES then
                    assert_true(DONE, "done should be true: counter is done");
                else
                    assert_failure("predict_counter_done only models a single timed_counter iteration");
                end if;
            else
                assert_false(DONE, "done should be false: counter is not enabled");
            end if;

    end procedure predict_counter_done;

    signal clk_tb : std_logic := '0';
    
    signal enable_100ns_tb : boolean := false;
    signal done_100ns_tb   : boolean;

    constant HUNDRED_NS : time := 100 ns;

    signal enable_200ns_tb : boolean := false;
    signal done_200ns_tb   : boolean;

    constant TWOHUNDRED_NS : time := 200 ns;

    begin

        dut_100ns_counter : component timed_counter
            generic map (
                CLK_FREQUENCY => (1 sec / CLK_PERIOD),
                COUNT_TIME    => HUNDRED_NS
            )
            port map (
                clk    => clk_tb,
                enable => enable_100ns_tb,
                done   => done_100ns_tb
            );

        dut_200ns_counter : component timed_counter
            generic map (
                CLK_FREQUENCY => (1 sec / CLK_PERIOD),
                COUNT_TIME    => TWOHUNDRED_NS
            )
            port map (
                clk    => clk_tb,
                enable => enable_200ns_tb,
                done   => done_200ns_tb
            );

        clk_tb <= not clk_tb after CLK_PERIOD /2;

        stimuli_and_checker : process
        begin
            -- test 100 ns timer when it's enabled
            print("testing 100 ns timer: enabled");
            wait_for_clock_edge(clk_tb);
            enable_100ns_tb <= true;

            -- Loop for enough clock cycles to have the done output go high.
            -- There should be 5 clock cycles between enable being latched in
            -- and the done output going high. That means we have 6 rising clock
            -- edges that we need to test.
            for clock_cycle in 0 to (HUNDRED_NS / CLK_PERIOD) loop
                wait_for_clock_edge(clk_tb);
                predict_counter_done(HUNDRED_NS, enable_100ns_tb, done_100ns_tb, clock_cycle);
            end loop; 
            
            print("testing 100 ns timer: disabled");
            wait_for_clock_edge(clk_tb);
            enable_100ns_tb <= false;
            for j in 0 to 1 loop
                for clock_cycle in 0 to (HUNDRED_NS / CLK_PERIOD) loop
                    wait_for_clock_edge(clk_tb);
                    predict_counter_done(HUNDRED_NS, enable_100ns_tb, done_100ns_tb, clock_cycle);
                end loop;
            end loop; 

            print("testing 100 ns timer: mult periods");
            wait_for_clock_edge(clk_tb);
            enable_100ns_tb <= true;
            for j in 0 to 1 loop
                for clock_cycle in 0 to (HUNDRED_NS / CLK_PERIOD) loop
                    wait_for_clock_edge(clk_tb);
                    predict_counter_done(HUNDRED_NS, enable_100ns_tb, done_100ns_tb, clock_cycle);
                end loop;
            end loop; 
            
            print("testing 100 ns timer: disable resets counter");
            wait_for_clock_edge(clk_tb);
            enable_100ns_tb <= false;
            wait_for_clock_edge(clk_tb);
            enable_100ns_tb <= true;
            for clock_cycle in 0 to (HUNDRED_NS / (CLK_PERIOD * 2)) loop
                wait_for_clock_edge(clk_tb);
                predict_counter_done(HUNDRED_NS, enable_100ns_tb, done_100ns_tb, clock_cycle);
            end loop;
            wait_for_clock_edge(clk_tb);
            enable_100ns_tb <= false;
            for clock_cycle in 0 to (HUNDRED_NS / (CLK_PERIOD * 2)) loop
                wait_for_clock_edge(clk_tb);
                predict_counter_done(HUNDRED_NS, enable_100ns_tb, done_100ns_tb, clock_cycle);
            end loop;
            enable_100ns_tb <= true;
            for j in 0 to 1 loop
                for clock_cycle in 0 to (HUNDRED_NS / CLK_PERIOD) loop
                    wait_for_clock_edge(clk_tb);
                    predict_counter_done(HUNDRED_NS, enable_100ns_tb, done_100ns_tb, clock_cycle);
                end loop;
            end loop;
            wait_for_clock_edge(clk_tb);
            enable_100ns_tb <= false;
            
            -- 200ns timed counter test cases
            print("testing 200 ns timer: enabled");
            wait_for_clock_edge(clk_tb);
            enable_200ns_tb <= true;
            for clock_cycle in 0 to (TWOHUNDRED_NS / CLK_PERIOD) loop
                wait_for_clock_edge(clk_tb);
                predict_counter_done(TWOHUNDRED_NS, enable_200ns_tb, done_200ns_tb, clock_cycle);
            end loop; 
            
            print("testing 200 ns timer: disabled");
            wait_for_clock_edge(clk_tb);
            enable_200ns_tb <= false;
            for j in 0 to 1 loop
                for clock_cycle in 0 to (TWOHUNDRED_NS / CLK_PERIOD) loop
                    wait_for_clock_edge(clk_tb);
                    predict_counter_done(TWOHUNDRED_NS, enable_200ns_tb, done_200ns_tb, clock_cycle);
                end loop;
            end loop; 

            print("testing 200 ns timer: mult periods");
            wait_for_clock_edge(clk_tb);
            enable_200ns_tb <= true;
            for j in 0 to 1 loop
                for clock_cycle in 0 to (TWOHUNDRED_NS / CLK_PERIOD) loop
                    wait_for_clock_edge(clk_tb);
                    predict_counter_done(TWOHUNDRED_NS, enable_200ns_tb, done_200ns_tb, clock_cycle);
                end loop;
            end loop; 
            
            print("testing 200 ns timer: disable resets counter");
            wait_for_clock_edge(clk_tb);
            enable_200ns_tb <= false;
            wait_for_clock_edge(clk_tb);
            enable_200ns_tb <= true;
            for clock_cycle in 0 to (TWOHUNDRED_NS / (CLK_PERIOD * 2)) loop
                wait_for_clock_edge(clk_tb);
                predict_counter_done(TWOHUNDRED_NS, enable_200ns_tb, done_200ns_tb, clock_cycle);
            end loop;
            wait_for_clock_edge(clk_tb);
            enable_200ns_tb <= false;
            for clock_cycle in 0 to (TWOHUNDRED_NS / (CLK_PERIOD * 2)) loop
                wait_for_clock_edge(clk_tb);
                predict_counter_done(TWOHUNDRED_NS, enable_200ns_tb, done_200ns_tb, clock_cycle);
            end loop;
            enable_200ns_tb <= true;
            for j in 0 to 1 loop
                for clock_cycle in 0 to (TWOHUNDRED_NS / CLK_PERIOD) loop
                    wait_for_clock_edge(clk_tb);
                    predict_counter_done(TWOHUNDRED_NS, enable_200ns_tb, done_200ns_tb, clock_cycle);
                end loop;
            end loop;


            std.env.finish;
            
        end process stimuli_and_checker;


end architecture;