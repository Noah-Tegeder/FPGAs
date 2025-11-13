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

    signal period_count   : unsigned(31 downto 0) := "00000000000000000000000000000000";
    signal duty_count     : unsigned(31 downto 0) := "00000000000000000000000000000000";

    -- Period * duty_cycle: u35.28
    signal mult : unsigned(34 downto 0);

    signal output_temp    : std_logic := '0';


    signal clk_frequency : unsigned(25 downto 0) := to_unsigned(1 sec / CLK_PERIOD,26);
    signal duty_limit_temp    : unsigned(60 downto 0);
    signal duty_limit    : unsigned(32 downto 0);
    signal period_limit_temp  : unsigned(39 downto 0);
    signal period_limit  : unsigned(23 downto 0);

begin
    mult <= period * duty_cycle;
    output <= output_temp;
    duty_limit_temp <= (mult * clk_frequency);
    duty_limit <= duty_limit_temp(60 downto 28);
    period_limit_temp <= (period * clk_frequency);
    period_limit <= period_limit_temp(39 downto 16);

    process (clk)
    begin
        if rst = '1' then
            output_temp <= '0';
            period_count <= "00000000000000000000000000000000";
            duty_count   <= "00000000000000000000000000000000";
        elsif rising_edge(clk) then
            period_count <= period_count + 1;
            if to_integer(period_count) = period_limit then
                output_temp <= '1';
                period_count <= "00000000000000000000000000000000";
                duty_count <= "00000000000000000000000000000000";
            elsif output_temp = '1' then 
                duty_count <= duty_count + 1;
                if to_integer(duty_count) = duty_limit then
                    duty_count <= "00000000000000000000000000000000";
                    output_temp <= '0';
                end if;
            end if;
        end if;
    end process;
    

end architecture;