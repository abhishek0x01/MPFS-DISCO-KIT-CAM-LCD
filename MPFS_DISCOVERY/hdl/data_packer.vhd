--=================================================================================================
-- File Name                           : data_packer.vhd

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
-- data_packer entity declaration
--=================================================================================================
ENTITY data_packer IS
PORT(
-- Port list
    -- System reset
    reset_i                                  : IN STD_LOGIC;
    
    -- System clock
    sys_clk_i                                : IN STD_LOGIC;
    
    -- enable
    data_valid_i                             : IN STD_LOGIC;

    --Frame end input
    frame_valid_i                            : IN STD_LOGIC;

    -- Data Input
    data_i                                   : IN STD_LOGIC_VECTOR(63 DOWNTO 0);

    -- Data Enable
    data_valid_o                             : OUT STD_LOGIC;

    -- Start DDR write
    start_ddr_w_o                            : OUT STD_LOGIC;

    -- FIFO reset
    fifo_reset_o                             : OUT STD_LOGIC;

    -- Frame valid
    frame_valid_o                            : OUT STD_LOGIC;    

    --Horizontal count detected
    h_count_o                                : OUT STD_LOGIC_VECTOR(15 DOWNTO 0);

    -- Data output
    data_o                                   : OUT STD_LOGIC_VECTOR(511 DOWNTO 0)

);
END data_packer;

--=================================================================================================
-- data_packer architecture body
--=================================================================================================

ARCHITECTURE data_packer_arch OF data_packer IS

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

	SIGNAL s_counter                           : STD_LOGIC_VECTOR(2 DOWNTO 0);            
	SIGNAL s_h_count                           : STD_LOGIC_VECTOR(15 DOWNTO 0);      
	SIGNAL s_h_count_latch                     : STD_LOGIC_VECTOR(15 DOWNTO 0);
	SIGNAL s_v_count                           : STD_LOGIC_VECTOR(15 DOWNTO 0);      
	SIGNAL s_data_pack                         : STD_LOGIC_VECTOR(511 DOWNTO 0);      
	SIGNAL s_dv_fe_ctr                         : STD_LOGIC_VECTOR(3 DOWNTO 0);      
	SIGNAL s_data_valid                        : STD_LOGIC;
	SIGNAL s_data_valid_dly1                   : STD_LOGIC;      
	SIGNAL s_data_valid_dly2                   : STD_LOGIC;      
	SIGNAL s_data_valid_fe                     : STD_LOGIC;      
	SIGNAL s_data_valid_re                     : STD_LOGIC;      
	SIGNAL s_frame_valid_dly1                  : STD_LOGIC;      
	SIGNAL s_frame_valid_dly2                  : STD_LOGIC;      
	SIGNAL s_frame_valid_re                    : STD_LOGIC;
	SIGNAL s_dv_fe_ctr_en                      : STD_LOGIC;
	SIGNAL s_ddr_start                         : STD_LOGIC;
	SIGNAL s_cam_fault                         : STD_LOGIC;      
	SIGNAL frame_valid_gen                     : STD_LOGIC;      
	SIGNAL eof_dly1                            : STD_LOGIC;
	SIGNAL eof_dly2                            : STD_LOGIC;
	SIGNAL eof_dly3                            : STD_LOGIC;
	SIGNAL eof_dly4                            : STD_LOGIC;
	SIGNAL eof_dly5                            : STD_LOGIC;

BEGIN

--=================================================================================================
-- Top level output port assignments
--=================================================================================================

	data_valid_o    <= s_data_valid ;
	data_o          <= s_data_pack;                              
	h_count_o       <= s_h_count_latch;            
	start_ddr_w_o   <= s_ddr_start WHEN (s_cam_fault = '0') ELSE '0';
	fifo_reset_o    <= NOT(s_frame_valid_re);
	frame_valid_o   <= frame_valid_gen ;
--=================================================================================================
-- Generate blocks
--=================================================================================================
--
--=================================================================================================
-- Asynchronous blocks
--=================================================================================================
	s_data_valid_fe            <= s_data_valid_dly2 AND NOT(s_data_valid_dly1);
	s_data_valid_re            <= s_data_valid_dly1 AND NOT(s_data_valid_dly2);      
	s_frame_valid_re           <= s_frame_valid_dly1 AND NOT(s_frame_valid_dly2);                                          
--=================================================================================================
-- Synchronous blocks
--=================================================================================================      

--------------------------------------------------------------------------
-- Name       : FRAME_VALID
-- Description: Process delays input signals
--------------------------------------------------------------------------
	FRAME_VALID:
	PROCESS(SYS_CLK_I,RESET_I)
	BEGIN
		IF RESET_I = '0' THEN
			frame_valid_gen      <= '0';
		ELSIF rising_edge(SYS_CLK_I) THEN
			IF (eof_dly1 = '1' OR eof_dly2 = '1' OR eof_dly3 = '1') THEN 
				frame_valid_gen <= '0';
			ELSIF (s_data_valid_re = '1') THEN
				frame_valid_gen      <= '1';
			END IF;  
		END IF;
	END PROCESS;      
--------------------------------------------------------------------------
-- Name       : DELAY
-- Description: Process delays input signals
--------------------------------------------------------------------------
	DELAY:
	PROCESS(SYS_CLK_I,RESET_I)
	BEGIN
		IF RESET_I = '0' THEN
			s_data_valid_dly1   <= '0';
			s_data_valid_dly2   <= '0';
			s_frame_valid_dly1  <= '0';
			s_frame_valid_dly2  <= '0';
			eof_dly1            <= '0';
			eof_dly2            <= '0';
			eof_dly3            <= '0';
			eof_dly4            <= '0';
			eof_dly5            <= '0';
		ELSIF rising_edge(SYS_CLK_I) THEN
			s_data_valid_dly1   <= data_valid_i;
			s_data_valid_dly2   <= s_data_valid_dly1;
			s_frame_valid_dly1  <= frame_valid_gen;
			s_frame_valid_dly2  <= s_frame_valid_dly1;
			eof_dly1            <= frame_valid_i;
			eof_dly2            <= eof_dly1;
			eof_dly3            <= eof_dly2;
			eof_dly4            <= eof_dly3;
			eof_dly5            <= eof_dly4;
		END IF;
	END PROCESS;

--------------------------------------------------------------------------
-- Name       : H_COUNTER
-- Description: Counter to count horizontal pixels
--------------------------------------------------------------------------
	H_COUNTER:
	PROCESS(SYS_CLK_I,RESET_I)
	BEGIN
		IF RESET_I = '0' THEN
			s_h_count          <= (OTHERS => '0');
		ELSIF rising_edge(SYS_CLK_I) THEN
			IF(data_valid_i = '1')THEN
				s_h_count       <= s_h_count + '1';
			ELSIF(s_data_valid_fe = '1')THEN
				s_h_count      <= (OTHERS => '0');
			END IF;
		END IF;
	END PROCESS; 
--------------------------------------------------------------------------
-- Name       : V_COUNTER
-- Description: Counter to count horizontal pixels
--------------------------------------------------------------------------
	V_COUNTER:
	PROCESS(SYS_CLK_I,RESET_I)
	BEGIN
		IF RESET_I = '0' THEN
			s_v_count          <= (OTHERS => '0');
		ELSIF rising_edge(SYS_CLK_I) THEN
			IF(s_data_valid_fe = '1')THEN
				s_v_count       <= s_v_count + '1';
			ELSIF(eof_dly5 = '1' OR eof_dly4 = '1' OR eof_dly3 = '1')THEN
				s_v_count      <= (OTHERS => '0');
			END IF;
		END IF;
	END PROCESS;     

--------------------------------------------------------------------------
-- Name       : CAM_FAULT
-- Description: Camera data fault detection and reset process
--------------------------------------------------------------------------
	CAM_FAULT:
	PROCESS(SYS_CLK_I,RESET_I)
	BEGIN
		IF RESET_I = '0' THEN
			s_cam_fault          <= '0';
		ELSIF rising_edge(SYS_CLK_I) THEN
			IF(s_frame_valid_re = '1')THEN
				s_cam_fault      <= '0';
			ELSIF(s_h_count(11) = '1')THEN
				s_cam_fault      <= '1';
			END IF;
		END IF;
	END PROCESS; 

--------------------------------------------------------------------------
-- Name       : BYTE_COUNT_LATCH_PROC
-- Description: Process latches s_h_count output at falling edge of data enable
--------------------------------------------------------------------------
	BYTE_COUNT_LATCH_PROC:
	PROCESS(SYS_CLK_I,RESET_I)
	BEGIN
		IF RESET_I = '0' THEN
			s_h_count_latch      <= (OTHERS => '0');
		ELSIF rising_edge(SYS_CLK_I) THEN
			IF(s_data_valid_fe = '1')THEN
				s_h_count_latch      <= s_h_count;
			END IF;
		END IF;
	END PROCESS;

--------------------------------------------------------------------------
-- Name       : DATA_VALID_FE_COUNTER
-- Description: PROCESS to extend data_valid falling edge signal to 4 clock cycles
--------------------------------------------------------------------------
	DATA_VALID_FE_COUNTER:
	PROCESS(SYS_CLK_I,RESET_I)
	BEGIN
		IF RESET_I = '0' THEN
			s_dv_fe_ctr         <= (OTHERS => '0');
			s_dv_fe_ctr_en          <= '0';
			s_ddr_start          <= '0';
		ELSIF rising_edge(SYS_CLK_I) THEN
			IF(s_data_valid_fe = '1')THEN
				s_dv_fe_ctr_en      <= '1';
				s_ddr_start      <= '1';
			ELSIF(s_dv_fe_ctr = x"4")THEN
				s_dv_fe_ctr_en      <= '0';
				s_ddr_start      <= '0';
			END IF;
			IF(s_dv_fe_ctr_en = '1')THEN
				s_dv_fe_ctr       <= s_dv_fe_ctr + '1';
			ELSE
				s_dv_fe_ctr          <= (OTHERS => '0');
			END IF;

		END IF;
	END PROCESS; 

--------------------------------------------------------------------------
-- Name       : DATA_COUNTER
-- Description: Counter to count data
--------------------------------------------------------------------------
	DATA_COUNTER:
	PROCESS(SYS_CLK_I,RESET_I)
	BEGIN
		IF RESET_I = '0' THEN
			s_counter      <= (OTHERS => '0');
			s_data_valid <= '0' ;
		ELSIF rising_edge(SYS_CLK_I) THEN
			IF(data_valid_i = '1')THEN
				s_counter       <= s_counter + '1';
			ELSE
				s_counter      <= (OTHERS => '0');
			END IF;
			IF (s_counter = "111") THEN
				s_data_valid <= '1' ;
			ELSE
				s_data_valid <= '0' ;
			END IF;    
		END IF;
	END PROCESS; 

--------------------------------------------------------------------------
-- Name       : DATA_ASSIGN
-- Description: Process assigns data based on counter value
--------------------------------------------------------------------------
	DATA_ASSIGN:
	PROCESS(SYS_CLK_I,RESET_I)
	BEGIN
		IF RESET_I = '0' THEN
			s_data_pack            <= (OTHERS => '0');
		ELSIF rising_edge(SYS_CLK_I) THEN      
			IF(data_valid_i = '1')THEN
				s_data_pack <= data_i & s_data_pack(511 DOWNTO 64) ;
			ELSE
				s_data_pack(447 DOWNTO 0) <= (OTHERS=>'0');
				s_data_pack(511 DOWNTO 448) <= data_i;
			END IF;
		END IF;                  
	END PROCESS; 

--=================================================================================================
-- Component Instantiations
--=================================================================================================
--NA--
END data_packer_arch;
