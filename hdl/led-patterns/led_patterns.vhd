library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity led_patterns is
    generic (
        SYSTEM_CLK_FREQUENCY : natural := 50_000_000
    );
    port (
        clk             : in    std_logic;
        rst             : in    std_logic;
        push_button     : in    std_logic;
        switches        : in    std_logic_vector(3 downto 0);
        sw_led_control  : in    boolean;
        base_period     : in    unsigned(7 downto 0);
        led_reg         : in    std_logic_vector(7 downto 0);
        led             : out   std_logic_vector(7 downto 0)
    );

end entity;

architecture arch of led_patterns is

    begin

end architecture;