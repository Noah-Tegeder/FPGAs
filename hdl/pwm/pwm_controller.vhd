library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity pwm_controller is
    generic (
        CLK_PERIOD : time := 20 ns
    );
    port (
        clk : in std_logic;
        rst : in std_logic;
        -- PWM repetition period in milliseconds;
        -- datatype (W.F) is individually assigned
        period : in unsigned(14 - 1 downto 0); -- 14.8
        -- PWM duty cycle between [0 1]; out-of-range values are hard-limited
        -- datatype (W.F) is individually assigned
        duty_cycle : in unsigned(21 - 1 downto 0); -- 21.20
        output : out std_logic
);
end entity pwm_controller;

architecture arch of pwm_controller is

    signal period_count : unsigned(7 downto 0) := "00000000";
    signal duty_count     : unsigned(7 downto 0) := "00000000";

    -- Period * duty_cycle: u35.28
    constant MULT : unsigned(6 downto 0) := resize(period * duty_cycle, 35)(34 downto 28);

    signal output_temp    : std_logic := '0';

    constant period_lim   : unsigned(5 downto 0) := "00000";
    constant duty_lim     : unsigned(7 downto 0) := "00000000";

    constant CLK_FREQUENCY : positive := (1 sec / CLK_PERIOD);
    constant DUTY_LIMIT    : natural := (MULT * CLK_FREQUENCY) / 1 sec;
    constant PERIOD_LIMIT  : natural := (period(13 downto 8) * CLK_FREQUENCY) / 1 sec;

begin

    process (clk)
    begin
        if rst = '1' then
            output <= '0';
        elsif rising_edge(clk) then
            period_count <= period_count + 1;
            if period_count = PERIOD_LIMIT then
                output_temp <= '1';
                period_count <= "00000";
                duty_count <= "00000000";
            end if;
            if output_temp = '1' then 
                duty_count <= duty_count + 1;
                if duty_count = duty_lim then
                    duty_count <= "00000000";
                    output_temp <= '0';
                end if;
            end if;
        end if;
    end process;
    

end architecture;