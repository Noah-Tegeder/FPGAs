library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.tb_pkg.all;

entity pwm_controller_tb is
end entity pwm_controller_tb;

architecture testbench of pwm_controller_tb is

    constant CLK_PERIOD : time := 20 ns;
    constant CLK_FREQUENCY : positive := (1 sec / CLK_PERIOD);
    
    signal clk_tb : std_logic := '0';
    signal rst_tb : std_logic := '0';
    signal period_tb : unsigned(14 - 1 downto 0) := "00000100000000"; -- 14.8
    signal duty_cycle_tb : unsigned(21 - 1 downto 0) := "000000000000111111111"; -- 21.20
    signal output_tb : std_logic := '0';

begin

  dut : entity work.pwm_controller
    port map (
        clk     => clk_tb,
        rst     => rst_tb,
        period  => period_tb,
        duty_cycle => duty_cycle_tb,
        output  => output_tb
    );

  clk_tb <= not clk_tb after CLK_PERIOD / 2;

  -- Reset at the beginning of the tests to make sure the debouncers
  -- are in their reset/idle state.

  rst_tb <= '1', '0' after 50 ns;


  process
  begin
    wait for 10 ms;
    period_tb <= "00001100000000";
    duty_cycle_tb <= "000000000111000000000";
    wait for 10 ms;
    period_tb <= "00000111000000";
    duty_cycle_tb <= "000011111000000000000";
    wait for 50 ms;
  end process;


end architecture;