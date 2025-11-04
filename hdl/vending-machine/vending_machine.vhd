library ieee;
use ieee.std_logic_1164.all;

entity vending_machine is
  port (
    clk : in std_ulogic;
    rst : in std_ulogic;
    nickel : in std_ulogic;
    dime : in std_ulogic;
    dispense : out std_ulogic;
    amount : out natural range 0 to 15
  );
end entity vending_machine;

architecture machine of vending_machine is

  type state_type is (idle, c5, c10, c15);
  signal state : state_type;

begin
  -- synchronous
  state_logic : process(clk, rst)
  begin
    if rst = '1' then
      state <= idle;
    elsif rising_edge(clk) then
      case state is
        when idle =>
          state <= c10 when dime = '1' else
          c5 when nickel = '1' else idle;
        when c5 =>
          state <= c15 when dime = '1' else 
          c10 when nickel = '1' else c5;
        when c10 =>
          state <= c15 when dime = '1' else 
          c15 when nickel = '1' else c10;
        when others =>
          state <= idle;
      end case;
    end if;
  end process state_logic;

  -- combinational
  output_logic : process(all)
  begin
    case state is
      when idle =>
        dispense <= '0';
        amount <= 0;
      when c5 =>
        dispense <= '0';
        amount <= 5;
      when c10 =>
        dispense <= '0';
        amount <= 10;
      when c15 =>
        dispense <= '1';
        amount <= 15;
    end case;
  end process output_logic;

end architecture machine;
