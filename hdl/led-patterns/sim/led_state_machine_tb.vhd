library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.tb_pkg.all;

entity led_state_machine_tb is
end entity led_state_machine_tb;

architecture testbench of led_state_machine_tb is

    constant CLK_FREQUENCY : positive := (1 sec / CLK_PERIOD);

    -- Test bench signals
    signal clk_tb : std_logic := '0';
    signal rst_tb : std_logic := '0';
    signal push_button_tb : std_logic := '0';
    signal switches_tb : std_logic_vector(3 downto 0) := "0000";
    signal pattern0_tb : std_logic_vector(6 downto 0) := "0000000";
    signal pattern1_tb : std_logic_vector(6 downto 0) := "0000001";
    signal pattern2_tb : std_logic_vector(6 downto 0) := "0000010";
    signal pattern3_tb : std_logic_vector(6 downto 0) := "0000011";
    signal pattern4_tb : std_logic_vector(6 downto 0) := "0000100";
    signal display_tb : std_logic_vector(6 downto 0) :="0000000";

    begin

    dut : entity work.led_state_machine
        generic map(
            SYSTEM_CLK_FREQUENCY => CLK_FREQUENCY
        )
        port map (
        clk         => clk_tb,
        rst         => rst_tb,
        push_button => push_button_tb,
        switches    => switches_tb,
        pattern0    => pattern0_tb,
        pattern1    => pattern1_tb,
        pattern2    => pattern2_tb,
        pattern3    => pattern3_tb,
        pattern4    => pattern4_tb,
        display     => display_tb
    );

    clk_tb <= not clk_tb after CLK_PERIOD / 2;

    -- Reset at the beginning of the tests
    rst_tb <= '1', '0' after 50 ns;

    stim : process
    begin
        -- Wait for some clock cycles
        wait_for_clock_edges(clk_tb, 8);

        -- Test if system goes to pattern1
        switches_tb <= "0001";
        wait until rising_edge(clk_tb);
        push_button_tb <= '1';
        wait for 20 ns;
        push_button_tb <= '0';

        -- Wait for some clock cycles
        wait_for_clock_edges(clk_tb, 8);

        -- Test if system goes to pattern2
        switches_tb <= "0010";
        wait until rising_edge(clk_tb);
        push_button_tb <= '1';
        wait for 20 ns;
        push_button_tb <= '0';

        -- Wait for some clock cycles
        wait_for_clock_edges(clk_tb, 8);

        -- Test if system goes to pattern3
        switches_tb <= "0011";
        wait until rising_edge(clk_tb);
        push_button_tb <= '1';
        wait for 20 ns;
        push_button_tb <= '0';

        -- Wait for some clock cycles
        wait_for_clock_edges(clk_tb, 8);

        -- Test if system goes to pattern4
        switches_tb <= "0100";
        wait until rising_edge(clk_tb);
        push_button_tb <= '1';
        wait for 20 ns;
        push_button_tb <= '0';

        -- Wait for some clock cycles
        wait_for_clock_edges(clk_tb, 8);

        -- Test if system goes to pattern0
        switches_tb <= "0000";
        wait until rising_edge(clk_tb);
        push_button_tb <= '1';
        wait for 20 ns;
        push_button_tb <= '0';

        -- Wait for some clock cycles
        wait_for_clock_edges(clk_tb, 8);

        -- System goes to pattern4
        switches_tb <= "0100";
        wait until rising_edge(clk_tb);
        push_button_tb <= '1';
        wait for 20 ns;
        push_button_tb <= '0';

        -- Wait for some clock cycles
        wait_for_clock_edges(clk_tb, 8);

        -- Test if system goes back after invalid input
        switches_tb <= "0111";
        wait until rising_edge(clk_tb);
        push_button_tb <= '1';
        wait for 20 ns;
        push_button_tb <= '0';

        -- Wait for some clock cycles
        wait_for_clock_edges(clk_tb, 16);



    end process;



end architecture;