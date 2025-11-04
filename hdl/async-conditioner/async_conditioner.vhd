library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity async_conditioner is
    generic (
        CLK_FREQUENCY : positive := 50_000_000
    );
    port (
        clk : in std_logic;
        rst : in std_logic;
        async : in std_logic;
        sync : out std_logic
    );
end entity async_conditioner;


architecture arch of async_conditioner is

    component synchronizer is
    port (
        clk   : in    std_logic;
        async : in    std_logic;
        sync  : out   std_logic
    );
    end component synchronizer;
    
    component debouncer is
    port ( 
        clk     : in    std_logic;
        rst     : in    std_logic;
        input   : in    std_logic;
        debounced : out std_logic
    );
    end component debouncer;
    
    component one_pulse is
        port (
            clk     : in    std_logic;
            rst     : in    std_logic;
            input   : in    std_logic;
            pulse   : out   std_logic := '0'
            );
    end component one_pulse;

    signal sync_out : std_logic := '0';
    signal deb_out :std_logic := '0';

    begin
        
        -- synchronizer instantiation
        sync_component: synchronizer
            port map (
                clk => clk,
                async => async,
                sync => sync_out
            );

        -- synchronizer instantiation
        deb_component: debouncer
            port map (
                clk => clk,
                rst => rst,
                input => sync_out,
                debounced => deb_out
            );

        -- one pulse instantiation
        pulse_component : one_pulse
            port map (
                clk => clk,
                rst => rst,
                input => deb_out,
                pulse => sync
            );

end architecture arch;