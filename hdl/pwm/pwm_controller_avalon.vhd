-- altera vhdl_input_version vhdl_2008
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pwm_controller_avalon is
    port (
        clk : in    std_logic;
        rst : in    std_logic;

        -- avalon memory-mapped slave interface
        avs_read        : in    std_logic;
        avs_write       : in    std_logic;
        avs_address     : in    std_logic_vector(1 downto 0);
        avs_readdata    : out    std_logic_vector(31 downto 0);
        avs_writedata   : in    std_logic_vector(31 downto 0);

        -- external I/O; export to top-level
        green_led       : out    std_logic;
        blue_led        : out    std_logic;
        red_led         : out   std_logic        
    );
end entity;

architecture arch of pwm_controller_avalon is

    signal green_duty_reg   : std_logic_vector(31 downto 0) := "00000000000000000000111000000000";
    signal red_duty_reg     : std_logic_vector(31 downto 0) := "00000000000000000000111000000000";
    signal blue_duty_reg    : std_logic_vector(31 downto 0) := "00000000000000000000111000000000";
    signal period_reg       : std_logic_vector(31 downto 0) := "00000000000000000000001100000000";

    signal blue    : std_logic;
    signal red     : std_logic;
    signal green   : std_logic;

    begin

    blue_led <= not(blue);
    red_led  <= not(red);
    green_led <= not(green);

    red_led_pwm : entity work.pwm_controller
    port map (
        clk     => clk,
        rst     => rst,
        period  => unsigned(period_reg(13 downto 0)),
        duty_cycle => unsigned(red_duty_reg(20 downto 0)),
        output  => red
    );

    green_led_pwm : entity work.pwm_controller
    port map (
        clk     => clk,
        rst     => rst,
        period  => unsigned(period_reg(13 downto 0)),
        duty_cycle => unsigned(green_duty_reg(20 downto 0)),
        output  => green
    );

    blue_led_pwm : entity work.pwm_controller
    port map (
        clk     => clk,
        rst     => rst,
        period  => unsigned(period_reg(13 downto 0)),
        duty_cycle => unsigned(blue_duty_reg(20 downto 0)),
        output  => blue
    );

    avalon_register_read : process(clk)
    begin
        if rising_edge(clk) and avs_read = '1' then
            case avs_address is 
                when "00"   => avs_readdata <= period_reg;
                when "01"   => avs_readdata <= red_duty_reg;
                when "10"   => avs_readdata <= green_duty_reg;
                when "11"   => avs_readdata <= blue_duty_reg;
                when others => avs_readdata <= (others => '0');
            end case;
        end if;
    end process;

    avalon_register_write : process(clk)
    begin
        if rst = '1' then
            period_reg      <= "00000000000000000000001100000000";
            red_duty_reg    <= "00000000000000000000111000000000";
            green_duty_reg  <= "00000000000000000000111000000000";
            blue_duty_reg   <= "00000000000000000000111000000000";

        elsif rising_edge(clk) and avs_write = '1' then
            case avs_address is 
                when "00"   => period_reg       <= avs_writedata;
                when "01"   => red_duty_reg     <= avs_writedata;
                when "10"   => green_duty_reg   <= avs_writedata;
                when "11"   => blue_duty_reg    <= avs_writedata;
                when others => null;
            end case;
        end if;
    end process;


end architecture arch;
