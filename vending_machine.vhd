-- ============================================================
-- Vending Machine FSM - Cyclone II FPGA Starter Board
-- Board: Altera Cyclone II EP2C20 (Terasic)
-- Tool:  Quartus II
--
-- Inputs:
--   CLOCK_50   : PIN_L1  - 50 MHz clock
--   KEY0       : PIN_R22 - Reset (active LOW)
--   KEY1       : PIN_R21 - Insert 1 DT coin (active LOW)
--   KEY2       : PIN_T22 - Select / Buy button (active LOW)
--
-- Outputs:
--   LEDG0      : PIN_U22 - Dispense (product delivered)
--   LEDR0      : PIN_R20 - Error (not enough money)
--   HEX0[6:0]  : PIN_J2..PIN_E2 - shows coin count (0, 1 or 2)
-- ============================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity vending_machine is
    port (
        CLOCK_50 : in  std_logic;
        KEY0     : in  std_logic;
        KEY1     : in  std_logic;
        KEY2     : in  std_logic;
        LEDG0    : out std_logic;
        LEDR0    : out std_logic;
        HEX0     : out std_logic_vector(6 downto 0)
    );
end vending_machine;

architecture Behavioral of vending_machine is

    -- Internal signals (active HIGH after inversion of KEYs)
    signal reset      : std_logic;
    signal coin       : std_logic;
    signal sel        : std_logic;

    -- Edge detection for coin and select buttons
    signal coin_prev  : std_logic;
    signal sel_prev   : std_logic;
    signal coin_pulse : std_logic;
    signal sel_pulse  : std_logic;

    -- Clock divider: slow down 50MHz to ~6Hz
    signal clk_div    : std_logic_vector(22 downto 0);
    signal slow_clk   : std_logic;

    -- FSM States
    type state_type is (IDLE, ONE_DT, TWO_DT, DISPENSE, ERROR_STATE);
    signal current_state : state_type;
    signal next_state    : state_type;

    -- Output signals
    signal dispense_sig : std_logic;
    signal error_sig    : std_logic;

    -- 7-segment encoding (active LOW), segments: gfedcba
    type seg7_array is array (0 to 2) of std_logic_vector(6 downto 0);
    constant SEG7 : seg7_array := (
        "1000000",  -- 0
        "1111001",  -- 1
        "0100100"   -- 2
    );

    signal coin_count : integer range 0 to 2;

begin

    -- Invert KEY inputs (active LOW -> active HIGH)
    reset <= not KEY0;
    coin  <= not KEY1;
    sel   <= not KEY2;

    -- -------------------------------------------------------
    -- Clock Divider: 50 MHz -> ~6 Hz
    -- -------------------------------------------------------
    process(CLOCK_50)
    begin
        if rising_edge(CLOCK_50) then
            clk_div <= clk_div + 1;
        end if;
    end process;
    slow_clk <= clk_div(22);

    -- -------------------------------------------------------
    -- Edge Detection: generates single pulse on button press
    -- -------------------------------------------------------
    process(slow_clk, reset)
    begin
        if reset = '1' then
            coin_prev <= '0';
            sel_prev  <= '0';
        elsif rising_edge(slow_clk) then
            coin_prev <= coin;
            sel_prev  <= sel;
        end if;
    end process;

    coin_pulse <= coin and (not coin_prev);
    sel_pulse  <= sel  and (not sel_prev);

    -- -------------------------------------------------------
    -- State Register (synchronous reset)
    -- -------------------------------------------------------
    process(slow_clk, reset)
    begin
        if reset = '1' then
            current_state <= IDLE;
        elsif rising_edge(slow_clk) then
            current_state <= next_state;
        end if;
    end process;

    -- -------------------------------------------------------
    -- Next-State Logic + Output Logic (Mealy Machine)
    -- Outputs depend on BOTH current state AND inputs
    -- -------------------------------------------------------
    process(current_state, coin_pulse, sel_pulse)
    begin
        -- Default outputs
        dispense_sig <= '0';
        error_sig    <= '0';
        next_state   <= current_state;

        case current_state is

            when IDLE =>
                coin_count <= 0;
                if coin_pulse = '1' then
                    next_state <= ONE_DT;
                elsif sel_pulse = '1' then
                    error_sig  <= '1';
                    next_state <= ERROR_STATE;
                end if;

            when ONE_DT =>
                coin_count <= 1;
                if coin_pulse = '1' then
                    next_state <= TWO_DT;
                elsif sel_pulse = '1' then
                    error_sig  <= '1';
                    next_state <= ERROR_STATE;
                end if;

            when TWO_DT =>
                coin_count <= 2;
                if sel_pulse = '1' then
                    dispense_sig <= '1';
                    next_state   <= DISPENSE;
                end if;

            when DISPENSE =>
                coin_count   <= 0;
                dispense_sig <= '1';
                next_state   <= IDLE;

            when ERROR_STATE =>
                coin_count <= 0;
                error_sig  <= '1';
                next_state <= IDLE;

        end case;
    end process;

    -- -------------------------------------------------------
    -- Output Assignments
    -- -------------------------------------------------------
    LEDG0 <= dispense_sig;
    LEDR0 <= error_sig;
    HEX0  <= SEG7(coin_count);

end Behavioral;
