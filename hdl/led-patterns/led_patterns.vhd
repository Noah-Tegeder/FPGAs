-- altera vhdl_input_version vhdl_2008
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

    -- Clock generation component
    component clk_gen is
        generic (
            SYSTEM_CLK_FREQUENCY : natural := 50_000_000
        );
        port (
            clk           : in    std_logic;
            rst           : in    std_logic;
            base_period   : in    unsigned(7 downto 0);
            clk_base      : out   std_logic;
            clk_0         : out   std_logic;
            clk_1         : out   std_logic;
            clk_2         : out   std_logic;
            clk_3         : out   std_logic;
            clk_4         : out   std_logic
        );
    end component clk_gen;

    -- Signal conditioner component
    component async_conditioner is
        generic (
            CLK_FREQUENCY : positive := 50_000_000
        );
        port (
            clk : in std_logic;
            rst : in std_logic;
            async : in std_logic;
            sync : out std_logic
        );
    end component async_conditioner;

    -- State machine component
    component led_state_machine is
        generic (
            SYSTEM_CLK_FREQUENCY : natural := 50_000_000
        );
        port (
            clk         : in    std_logic;
            rst         : in    std_logic;
            push_button : in    std_logic;
            switches    : in    std_logic_vector(3 downto 0);
            pattern0    : in    std_logic_vector(6 downto 0);
            pattern1    : in    std_logic_vector(6 downto 0);
            pattern2    : in    std_logic_vector(6 downto 0);
            pattern3    : in    std_logic_vector(6 downto 0);
            pattern4    : in    std_logic_vector(6 downto 0);
            display     : out   std_logic_vector(6 downto 0)
        );
    end component led_state_machine;

    -- Pattern generation components
    component pattern_zero_gen is
        port (
            clk           : in    std_logic;
            rst           : in    std_logic;
            pattern0      : out   std_logic_vector(6 downto 0)
        );
    end component pattern_zero_gen;    

    component pattern_one_gen is
        port (
            clk           : in    std_logic;
            rst           : in    std_logic;
            pattern1      : out   std_logic_vector(6 downto 0)
        );
    end component pattern_one_gen; 

    component pattern_two_gen is
        port (
            clk           : in    std_logic;
            rst           : in    std_logic;
            pattern2      : out   std_logic_vector(6 downto 0)
        );
    end component pattern_two_gen; 

    component pattern_three_gen is
        port (
            clk           : in    std_logic;
            rst           : in    std_logic;
            pattern3      : out   std_logic_vector(6 downto 0)
        );
    end component pattern_three_gen; 

    component pattern_four_gen is
        port (
            clk           : in    std_logic;
            rst           : in    std_logic;
            pattern4      : out   std_logic_vector(6 downto 0)
        );
    end component pattern_four_gen; 

    -- Conditioned button press output
    signal button_out   : std_logic := '0';

    -- Internal clock signals to connect components
    signal clk_base_out : std_logic := '0';
    signal clk0_out     : std_logic := '0';
    signal clk1_out     : std_logic := '0';
    signal clk2_out     : std_logic := '0';
    signal clk3_out     : std_logic := '0';
    signal clk4_out     : std_logic := '0';

    -- Internal signals to connect each pattern generated to the state machine
    signal pattern0_out : std_logic_vector(6 downto 0);
    signal pattern1_out : std_logic_vector(6 downto 0);
    signal pattern2_out : std_logic_vector(6 downto 0);
    signal pattern3_out : std_logic_vector(6 downto 0);
    signal pattern4_out : std_logic_vector(6 downto 0);

    signal pattern_leds : std_logic_vector(6 downto 0);
    

    begin

        

        output_control : process(clk)
        begin
            if(rising_edge(clk)) then
                if(sw_led_control = false) then
                    -- Blink led(7) every base period
                    led(7) <= clk_base_out;
                    led(6 downto 0) <= pattern_leds;
                elsif(sw_led_control = true) then
                    led <= led_reg;
                end if;
            end if;
        end process;


        -- Clock generation port map
        clk_component : clk_gen
            generic map(
                SYSTEM_CLK_FREQUENCY => SYSTEM_CLK_FREQUENCY
            )
            port map(
                clk => clk,
                rst => rst,
                base_period => base_period,
                clk_base => clk_base_out,
                clk_0 => clk0_out,
                clk_1 => clk1_out,
                clk_2 => clk2_out,
                clk_3 => clk3_out,
                clk_4 => clk4_out
        );

        -- Conditioner port map
        conditioner_component : async_conditioner
         generic map(
            CLK_FREQUENCY => SYSTEM_CLK_FREQUENCY
        )
         port map(
            clk => clk,
            rst => rst,
            async => push_button,
            sync => button_out
        );

        -- State machine port map
        state_machine_component : led_state_machine
         generic map(
            SYSTEM_CLK_FREQUENCY => SYSTEM_CLK_FREQUENCY
        )
         port map(
            clk => clk,
            rst => rst,
            push_button => button_out,
            switches => switches,
            pattern0 => pattern0_out,
            pattern1 => pattern1_out,
            pattern2 => pattern2_out,
            pattern3 => pattern3_out,
            pattern4 => pattern4_out,
            display  => pattern_leds
        );

        -- Pattern generation port maps
        pattern0_component : pattern_zero_gen
         port map(
            clk => clk0_out,
            rst => rst,
            pattern0 => pattern0_out
        );
        pattern1_component : pattern_one_gen
         port map(
            clk => clk1_out,
            rst => rst,
            pattern1 => pattern1_out
        );
        pattern2_component : pattern_two_gen
         port map(
            clk => clk2_out,
            rst => rst,
            pattern2 => pattern2_out
        );
        pattern3_component : pattern_three_gen
         port map(
            clk => clk3_out,
            rst => rst,
            pattern3 => pattern3_out
        );
        pattern4_component : pattern_four_gen
         port map(
            clk => clk4_out,
            rst => rst,
            pattern4 => pattern4_out
        );


end architecture;