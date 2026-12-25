--=================================================================================================
-- File Name                           : DDR_write_controller.vhd


-- Targeted device                     : Microchip-SoC
-- Author                              : India Solutions Team
--
-- COPYRIGHT 2022 BY MICROCHIP
-- THE INFORMATION CONTAINED IN THIS DOCUMENT IS SUBJECT TO LICENSING RESTRICTIONS FROM MICROCHIP
-- CORP. IF YOU ARE NOT IN POSSESSION OF WRITTEN AUTHORIZATION FROM MICROCHIP FOR USE OF THIS
-- FILE, THEN THE FILE SHOULD BE IMMEDIATELY DESTROYED AND NO BACK-UP OF THE FILE SHOULD BE MADE.
--
--=================================================================================================

--=================================================================================================
-- Libraries
--=================================================================================================
LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
USE IEEE.STD_LOGIC_SIGNED.ALL;
USE IEEE.STD_LOGIC_ARITH.ALL;

--=================================================================================================
-- DDR_write_controller entity declaration
--=================================================================================================
ENTITY DDR_write_controller IS
GENERIC(
-- Generic list
    -- Video format selection
    g_DDR_AXI_AWIDTH                         : INTEGER := 32
);
PORT(
-- Port list
    -- System reset
    reset_i                                  : IN STD_LOGIC;
    
    -- System clock
    sys_clk_i                                : IN STD_LOGIC;
    
    -- write enable
    start_i                             : IN STD_LOGIC;

    -- write Acknowledgement input      
    write_ackn_i                        : IN STD_LOGIC;

    -- write done input                 
    write_done_i                        : IN STD_LOGIC;      

    -- frame end signal from video source
    frame_valid_i                          : IN STD_LOGIC;      

    -- Horizontal pixel resolution
    horiz_resolution_i                              : IN STD_LOGIC_VECTOR(15 DOWNTO 0);      

    --Frame DDR address
    frame_ddr_addr_i                            : IN STD_LOGIC_VECTOR(7 DOWNTO 0);

    -- write request to DDR
    write_req_o                                : OUT STD_LOGIC;

    -- Read request to fifo
    read_fifo_o                                : OUT STD_LOGIC;

    -- DDR write FRAME ADDRESS
    display_frame_addr_o                        : OUT STD_LOGIC_VECTOR(7 DOWNTO 0);

    -- DDR write START ADDRESS
    write_start_addr_o                              : OUT STD_LOGIC_VECTOR(g_DDR_AXI_AWIDTH-1 DOWNTO 0);

    -- Number of Bytes to write
    write_length_o                                    : OUT STD_LOGIC_VECTOR(15 DOWNTO 0)

);
END DDR_write_controller;

--=================================================================================================
-- DDR_write_controller architecture body
--=================================================================================================

ARCHITECTURE DDR_write_controller OF DDR_write_controller IS

--=================================================================================================
-- Component declarations
--=================================================================================================
--NA--
--=================================================================================================
-- Synthesis Attributes
--=================================================================================================
--NA--
--=================================================================================================
-- Signal declarations
--=================================================================================================


      CONSTANT c_LINE_GAP                           : STD_LOGIC_VECTOR(15 DOWNTO 0):= x"2000";
      TYPE  FSM_STATE  IS                           (IDLE,
                                                    WRITE_REQUESTING,
                                                    WRITING);
      SIGNAL s_state                               : FSM_STATE;
      SIGNAL s_frame_valid_dly1                    : STD_LOGIC;      
      SIGNAL s_frame_valid_dly2                    : STD_LOGIC;  
	  SIGNAL s_frame_valid_dly3                    : STD_LOGIC; 	  
      SIGNAL s_frame_valid_re                      : STD_LOGIC;      
      SIGNAL s_start_dly1                          : STD_LOGIC;      
      SIGNAL s_start_dly2                          : STD_LOGIC; 
      SIGNAL s_start_dly3                          : STD_LOGIC; 	  
      SIGNAL s_start_fe                            : STD_LOGIC;      
      SIGNAL s_write_req                           : STD_LOGIC;      
      SIGNAL s_read_fifo                           : STD_LOGIC;      
      SIGNAL s_write_start_addr                    : STD_LOGIC_VECTOR(g_DDR_AXI_AWIDTH-1 DOWNTO 0);
      SIGNAL s_counter                             : STD_LOGIC_VECTOR(15 DOWNTO 0);
      SIGNAL s_count_max                           : STD_LOGIC_VECTOR(15 DOWNTO 0);
      SIGNAL s_line_counter                        : STD_LOGIC_VECTOR(24 DOWNTO 0);
      SIGNAL s_frame_index                         : STD_LOGIC_VECTOR(1 DOWNTO 0);
      SIGNAL s_disp_frame_index                    : STD_LOGIC_VECTOR(1 DOWNTO 0);


BEGIN

--=================================================================================================
-- Top level output port assignments
--=================================================================================================

      write_req_o              <= s_write_req;
      write_start_addr_o       <= s_write_start_addr;
      write_length_o           <= s_count_max - '1';
      read_fifo_o              <= s_read_fifo;
      display_frame_addr_o     <= frame_ddr_addr_i(7 DOWNTO 3) & s_disp_frame_index & '0';

--=================================================================================================
-- Generate blocks
--=================================================================================================

--=================================================================================================
-- Asynchronous blocks
--=================================================================================================

      s_disp_frame_index     <= s_frame_index - '1';
      s_frame_valid_re       <= s_frame_valid_dly2 AND NOT(s_frame_valid_dly3);
      s_start_fe             <= s_start_dly3 AND NOT(s_start_dly2);
      s_write_start_addr     <= frame_ddr_addr_i(7 DOWNTO 3) & s_frame_index & s_line_counter;

--=================================================================================================
-- Synchronous blocks
--=================================================================================================

--------------------------------------------------------------------------
-- Name       : SIGNAL_DELAY
-- Description: Process to delay signal and find rising edge
--------------------------------------------------------------------------
SIGNAL_DELAY:
      PROCESS(SYS_CLK_I,RESET_I)
      BEGIN
            IF (RESET_I = '0') THEN
                  s_frame_valid_dly1      <= '0';
                  s_frame_valid_dly2      <= '0';
				  s_frame_valid_dly3      <= '0';
                  s_start_dly1            <= '0';
                  s_start_dly2            <= '0';
				  s_start_dly3            <= '0';
            ELSIF rising_edge(SYS_CLK_I) THEN
                  s_frame_valid_dly1    <= frame_valid_i;
                  s_frame_valid_dly2    <= s_frame_valid_dly1; 
                  s_frame_valid_dly3    <= s_frame_valid_dly2;  				  
                  s_start_dly1          <= start_i;                  
                  s_start_dly2          <= s_start_dly1; 
                  s_start_dly3          <= s_start_dly2; 				  
            END IF;
      END PROCESS;

--------------------------------------------------------------------------
-- Name       : CORDIC_FSM_PROC
-- Description: FSM implements cordic operations
--------------------------------------------------------------------------
CORDIC_FSM_PROC:
      PROCESS(SYS_CLK_I,RESET_I)
      BEGIN
            IF (RESET_I = '0') THEN
                  s_state                   <= IDLE;                  
                  s_write_req               <= '0';
                  s_read_fifo               <= '0';
                  s_count_max               <= (OTHERS=>'0');
                  s_counter                 <= (OTHERS=>'0');
                  s_frame_index             <= (OTHERS=>'0');
                  s_line_counter            <= (OTHERS=>'0');
            ELSIF rising_edge(SYS_CLK_I) THEN
                  CASE s_state IS
                  --------------------
                  -- IDLE state
                  --------------------
                        WHEN IDLE =>                  
                              s_write_req          <= '0';
                              s_read_fifo          <= '0';
                              s_counter            <= (OTHERS=>'0');
                              IF(s_frame_valid_re = '1') THEN                              
                                    s_frame_index      <= s_frame_index + '1';
                                    s_line_counter     <= (OTHERS=>'0');
                              END IF;
                              IF(s_start_fe = '1' AND horiz_resolution_i > x"00FF") THEN
                                    s_count_max     <= "000" & horiz_resolution_i(15 DOWNTO 3);
                                    s_state         <= WRITE_REQUESTING;
                              END IF;
                  --------------------
                  -- WRITE_REQUESTING state 
                  --------------------
                        WHEN WRITE_REQUESTING =>
                              IF(write_ackn_i = '1') THEN
                                    s_write_req     <= '0';
                                    s_state         <= WRITING;
                              ELSE
                                    s_write_req     <= '1';
                              END IF;
                  --------------------
                  -- WRITING state 
                  --------------------
                        WHEN WRITING =>
                              IF(write_done_i = '1') THEN
                                    s_state                   <= IDLE;
                                    s_line_counter            <= s_line_counter + C_LINE_GAP;      
                              ELSIF(s_counter >= s_count_max) THEN
                                    s_read_fifo              <= '0';
                              ELSE
                                    s_counter                <= s_counter + '1';
                                    s_read_fifo              <= '1';
                              END IF;                              
                  --------------------
                  -- OTHERS state 
                  --------------------
                        WHEN OTHERS =>
                              s_state <= IDLE;
                  END CASE;
            END IF;
      END PROCESS;

--=================================================================================================
-- Component Instantiations
--=================================================================================================
--NA--
END DDR_write_controller;
