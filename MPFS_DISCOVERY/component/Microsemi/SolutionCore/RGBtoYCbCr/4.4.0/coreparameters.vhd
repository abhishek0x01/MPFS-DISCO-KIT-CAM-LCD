----------------------------------------------------------------------
-- Created by Microsemi SmartDesign Thu Dec 24 17:03:15 2026
-- Parameters for RGBtoYCbCr
----------------------------------------------------------------------


LIBRARY ieee;
   USE ieee.std_logic_1164.all;
   USE ieee.std_logic_unsigned.all;
   USE ieee.numeric_std.all;

package coreparameters is
    constant FAMILY : integer := 27;
    constant G_FORMAT : integer := 0;
    constant G_RGB_DATA_BIT_WIDTH : integer := 8;
    constant G_YCbCr_DATA_BIT_WIDTH : integer := 8;
    constant G_YCbCr_FORMAT : integer := 3;
    constant HDL_license : string( 1 to 1 ) := "E";
    constant testbench : string( 1 to 4 ) := "User";
    constant TGIGEN_DISPLAY_SYMBOL : integer := 1;
end coreparameters;
