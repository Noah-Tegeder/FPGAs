-- altera vhdl_input_version vhdl_2008
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity led_patterns_avalon is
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
        push_button : in    std_logic;
        switches    : in    std_logic_vector(3 downto 0);
        led         : out   std_logic_vector(7 downto 0)        
    );
end entity;

architecture arch of led_patterns_avalon is

    signal led_control_bool     : boolean := false;
    signal led_control_reg     : std_logic := '0';
    signal led_reg              : std_logic_vector(7 downto 0) := (others => '0');
    signal base_period_reg      : unsigned(7 downto 0) := "0000000";

    begin

    process(led_control_bool)
    begin
        if(led_control_bool = false) then
            led_control_reg <= '0';
        elsif(led_control_bool = true) then
            led_control_reg <= '1';
        else
            led_control_reg <= '0';
        end if;
    end process;

    led_pattern_component : entity work.led_patterns
    port map(
        clk => clk,
        rst => rst,
        push_button => push_button,
        switches => switches,
        sw_led_control => led_control_bool,
        base_period => base_period_reg,
        led_reg => led_reg,
        led => led
    );

    avalon_register_read : process(clk)
    begin
        if rising_edge(clk) and avs_read = '1' then
            case avs_address is 
                when "00"   => avs_readdata(0) <= led_control_reg;
                when "01"   => avs_readdata <= led_reg;
                when "10"   => avs_readdata <= std_logic_vector(base_period_reg);
                when others => avs_readdata <= (others => '0');
            end case;
        end if;
    end process;

    avalon_register_write : process(clk)
    begin
        if rst = '1' then
            led_control_reg <= '0';
            led_reg         <= (others => '0');
            base_period_reg <= (31 downto 7 => '0') & "0000000";

        elsif rising_edge(clk) and avs_write = '1' then
            case avs_address is 
                when "00"   => led_control_reg <= avs_writedata(0);
                when "01"   => led_reg         <= avs_writedata;
                when "10"   => base_period_reg <= unsigned(avs_writedata);
                when others => null;
            end case;
        end if;
    end process;


end architecture arch;
