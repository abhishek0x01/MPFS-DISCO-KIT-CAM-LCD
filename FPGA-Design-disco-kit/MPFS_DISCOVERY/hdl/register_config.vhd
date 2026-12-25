--=================================================================================================
-- File Name                           : register_Config.vhd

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
-- register_config entity declaration
--=================================================================================================
ENTITY Register_Config IS
GENERIC(
-- Generic list
    -- Video format selection
    G_REGISTER_WIDTH                         : INTEGER := 513
);
PORT(
-- Port list
    -- System reset
    RESETN_I                           : IN STD_LOGIC;
    
    -- System clock
    SYS_CLK_I                          : IN STD_LOGIC;
    
    --Data In
    Data_I                             : IN STD_LOGIC_VECTOR(G_REGISTER_WIDTH - 1 DOWNTO 0) ;

    --Data Out
    Data_O                             : OUT STD_LOGIC_VECTOR(G_REGISTER_WIDTH -1 DOWNTO 0)
   
);
END Register_Config;

--=================================================================================================
-- Register_Config architecture body
--=================================================================================================

ARCHITECTURE Register_Config OF Register_Config IS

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
--NA--


BEGIN

--------------------------------------------------------------------------
-- Name       : Register_Data
-- Description: Register Input data
--------------------------------------------------------------------------
Register_Data:
      PROCESS(SYS_CLK_I,RESETN_I)
      BEGIN
            IF RESETN_I = '0' THEN
                  Data_O <= (OTHERS=>'0');
            ELSIF rising_edge(SYS_CLK_I) THEN
                  Data_O <= Data_I ;
            END IF;
      END PROCESS;
                
END Register_Config;
