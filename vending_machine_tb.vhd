-- ============================================================
-- Testbench for Vending Machine FSM
-- Simulates 3 scenarios:
--   1. Insert 2 coins then select -> DISPENSE (LEDG0 = 1)
--   2. Insert 1 coin then select  -> ERROR   (LEDR0 = 1)
--   3. Select with no coins       -> ERROR   (LEDR0 = 1)
-- ============================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity vending_machine_tb is
end vending_machine_tb;

architecture sim of vending_machine_tb is

    component vending_machine
        port (
            CLOCK_50 : in  std_logic;
            KEY0     : in  std_logic;
            KEY1     : in  std_logic;
            KEY2     : in  std_logic;
            LEDG0    : out std_logic;
            LEDR0    : out std_logic;
            HEX0     : out std_logic_vector(6 downto 0)
        );
    end component;

    signal CLOCK_50 : std_logic := '0';
    signal KEY0     : std_logic := '1';  -- released (HIGH)
    signal KEY1     : std_logic := '1';
    signal KEY2     : std_logic := '1';
    signal LEDG0    : std_logic;
    signal LEDR0    : std_logic;
    signal HEX0     : std_logic_vector(6 downto 0);

    constant CLK_PERIOD    : time := 20 ns;
    constant PRESS_DURATION: time := 100 ms;

begin

    uut: vending_machine
        port map (
            CLOCK_50 => CLOCK_50,
            KEY0     => KEY0,
            KEY1     => KEY1,
            KEY2     => KEY2,
            LEDG0    => LEDG0,
            LEDR0    => LEDR0,
            HEX0     => HEX0
        );

    -- 50 MHz clock
    CLOCK_50 <= not CLOCK_50 after CLK_PERIOD / 2;

    process
    begin
        -- RESET
        report "=== RESET ===" severity note;
        KEY0 <= '0'; wait for 50 ms;
        KEY0 <= '1'; wait for 50 ms;

        -- SCENARIO 1: 2 coins + select -> DISPENSE
        report "=== Scenario 1: 2 coins + select ===" severity note;
        KEY1 <= '0'; wait for PRESS_DURATION;
        KEY1 <= '1'; wait for PRESS_DURATION;
        KEY1 <= '0'; wait for PRESS_DURATION;
        KEY1 <= '1'; wait for PRESS_DURATION;
        KEY2 <= '0'; wait for PRESS_DURATION;
        KEY2 <= '1'; wait for 200 ms;

        -- RESET
        KEY0 <= '0'; wait for 50 ms;
        KEY0 <= '1'; wait for 50 ms;

        -- SCENARIO 2: 1 coin + select -> ERROR
        report "=== Scenario 2: 1 coin + select ===" severity note;
        KEY1 <= '0'; wait for PRESS_DURATION;
        KEY1 <= '1'; wait for PRESS_DURATION;
        KEY2 <= '0'; wait for PRESS_DURATION;
        KEY2 <= '1'; wait for 200 ms;

        -- RESET
        KEY0 <= '0'; wait for 50 ms;
        KEY0 <= '1'; wait for 50 ms;

        -- SCENARIO 3: no coins + select -> ERROR
        report "=== Scenario 3: no coins + select ===" severity note;
        KEY2 <= '0'; wait for PRESS_DURATION;
        KEY2 <= '1'; wait for 200 ms;

        report "=== Simulation complete ===" severity note;
        wait;
    end process;

end sim;
