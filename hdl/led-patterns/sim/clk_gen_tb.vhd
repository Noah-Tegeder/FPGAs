-- Debouncer testbench
--
-- Copyright (c) Trevor Vannoy 2024
-- SPDX-License-Identifier: MIT

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.tb_pkg.all;

entity clk_gen_tb is
end entity clk_gen_tb;

architecture testbench of clk_gen_tb is

  constant CLK_FREQUENCY : positive := (1 sec / CLK_PERIOD);

  signal clk_tb       : std_logic := '0';
  signal rst_tb       : std_logic := '0';
  signal base_period_tb   : unsigned(7 downto 0);
  signal clk0_tb : std_logic := '0';
  signal clk1_tb : std_logic := '0';
  signal clk2_tb : std_logic := '0';
  signal clk3_tb : std_logic := '0';
  signal clk4_tb : std_logic := '0';

begin

  dut : entity work.clk_gen
    generic map (
      SYSTEM_CLK_FREQUENCY => CLK_FREQUENCY
    )
    port map (
      clk       => clk_tb,
      rst       => rst_tb,
      base_period     => base_period_tb,
      clk_0 => clk0_tb,
      clk_1 => clk1_tb,
      clk_2 => clk2_tb,
      clk_3 => clk3_tb,
      clk_4 => clk4_tb
    );

  clk_tb <= not clk_tb after CLK_PERIOD / 2;

  -- Reset at the beginning of the tests to make sure the debouncers
  -- are in their reset/idle state.

  rst_tb <= '1', '0' after 50 ns;
  base_period_tb <= "00000011";

end architecture;
