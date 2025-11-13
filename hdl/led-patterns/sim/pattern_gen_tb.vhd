library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.tb_pkg.all;

entity pattern_gen_tb is
end entity pattern_gen_tb;

architecture testbench of pattern_gen_tb is

  constant CLK_FREQUENCY : positive := (1 sec / CLK_PERIOD);

  signal clk_tb       : std_logic := '0';
  signal rst_tb       : std_logic := '0';
  signal pattern_tb   : std_logic_vector(6 downto 0);

begin

  dut : entity work.pattern_zero_gen
    port map (
      clk       => clk_tb,
      rst       => rst_tb,
      pattern0     => pattern_tb
    );

  clk_tb <= not clk_tb after CLK_PERIOD / 2;

  -- Reset at the beginning of the tests to make sure the debouncers
  -- are in their reset/idle state.

  rst_tb <= '1', '0' after 50 ns;
  

end architecture;
