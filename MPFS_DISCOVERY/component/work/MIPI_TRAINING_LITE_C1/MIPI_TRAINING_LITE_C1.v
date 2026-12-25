//////////////////////////////////////////////////////////////////////
// Created by SmartDesign Thu Dec 24 16:21:02 2026
// Version: 2025.2 2025.2.0.14
//////////////////////////////////////////////////////////////////////

`timescale 1ns / 100ps

//////////////////////////////////////////////////////////////////////
// Component Description (Tcl) 
//////////////////////////////////////////////////////////////////////
/*
# Exporting Component Description of MIPI_TRAINING_LITE_C1 to TCL
# Family: PolarFireSoC
# Part Number: MPFS095T-1FCSG325E
# Create and Configure the core component MIPI_TRAINING_LITE_C1
create_and_configure_core -core_vlnv {Microchip:SolutionCore:MIPI_TRAINING_LITE:1.0.0} -component_name {MIPI_TRAINING_LITE_C1} -params {\
"AUTO_RE_TRAINING:1"   }
# Exporting Component Description of MIPI_TRAINING_LITE_C1 to TCL done
*/

// MIPI_TRAINING_LITE_C1
module MIPI_TRAINING_LITE_C1(
    // Inputs
    CLK_I,
    FALSE_FLG_THRESHOLD_I,
    IOD_EARLY_I,
    IOD_LATE_I,
    IOD_OOR_I,
    LP_DATA_N_I,
    PLL_LOCK_I,
    RESET_N_I,
    TAP_DELAYS_I,
    VALID_WIN_LEN_I,
    // Outputs
    BIT_ALGN_CLR_FLAGS_O,
    BIT_ALGN_DIRECTION_O,
    BIT_ALGN_LOAD_O,
    BIT_ALGN_MOVE_O,
    TAP_CNT_FINAL_O,
    TRAINING_ACTIVE_O,
    TRAINING_DONE_O
);

//--------------------------------------------------------------------
// Input
//--------------------------------------------------------------------
input        CLK_I;
input  [3:0] FALSE_FLG_THRESHOLD_I;
input        IOD_EARLY_I;
input        IOD_LATE_I;
input        IOD_OOR_I;
input        LP_DATA_N_I;
input        PLL_LOCK_I;
input        RESET_N_I;
input  [7:0] TAP_DELAYS_I;
input  [7:0] VALID_WIN_LEN_I;
//--------------------------------------------------------------------
// Output
//--------------------------------------------------------------------
output       BIT_ALGN_CLR_FLAGS_O;
output       BIT_ALGN_DIRECTION_O;
output       BIT_ALGN_LOAD_O;
output       BIT_ALGN_MOVE_O;
output [7:0] TAP_CNT_FINAL_O;
output       TRAINING_ACTIVE_O;
output       TRAINING_DONE_O;
//--------------------------------------------------------------------
// Nets
//--------------------------------------------------------------------
wire         BIT_ALGN_CLR_FLAGS_O_net_0;
wire         BIT_ALGN_DIRECTION_O_net_0;
wire         BIT_ALGN_LOAD_O_net_0;
wire         BIT_ALGN_MOVE_O_net_0;
wire         CLK_I;
wire   [3:0] FALSE_FLG_THRESHOLD_I;
wire         IOD_EARLY_I;
wire         IOD_LATE_I;
wire         IOD_OOR_I;
wire         LP_DATA_N_I;
wire         PLL_LOCK_I;
wire         RESET_N_I;
wire   [7:0] TAP_CNT_FINAL_O_net_0;
wire   [7:0] TAP_DELAYS_I;
wire         TRAINING_ACTIVE_O_net_0;
wire         TRAINING_DONE_O_net_0;
wire   [7:0] VALID_WIN_LEN_I;
wire         BIT_ALGN_CLR_FLAGS_O_net_1;
wire         BIT_ALGN_MOVE_O_net_1;
wire         BIT_ALGN_DIRECTION_O_net_1;
wire         BIT_ALGN_LOAD_O_net_1;
wire         TRAINING_ACTIVE_O_net_1;
wire         TRAINING_DONE_O_net_1;
wire   [7:0] TAP_CNT_FINAL_O_net_1;
//--------------------------------------------------------------------
// Top level output port assignments
//--------------------------------------------------------------------
assign BIT_ALGN_CLR_FLAGS_O_net_1 = BIT_ALGN_CLR_FLAGS_O_net_0;
assign BIT_ALGN_CLR_FLAGS_O       = BIT_ALGN_CLR_FLAGS_O_net_1;
assign BIT_ALGN_MOVE_O_net_1      = BIT_ALGN_MOVE_O_net_0;
assign BIT_ALGN_MOVE_O            = BIT_ALGN_MOVE_O_net_1;
assign BIT_ALGN_DIRECTION_O_net_1 = BIT_ALGN_DIRECTION_O_net_0;
assign BIT_ALGN_DIRECTION_O       = BIT_ALGN_DIRECTION_O_net_1;
assign BIT_ALGN_LOAD_O_net_1      = BIT_ALGN_LOAD_O_net_0;
assign BIT_ALGN_LOAD_O            = BIT_ALGN_LOAD_O_net_1;
assign TRAINING_ACTIVE_O_net_1    = TRAINING_ACTIVE_O_net_0;
assign TRAINING_ACTIVE_O          = TRAINING_ACTIVE_O_net_1;
assign TRAINING_DONE_O_net_1      = TRAINING_DONE_O_net_0;
assign TRAINING_DONE_O            = TRAINING_DONE_O_net_1;
assign TAP_CNT_FINAL_O_net_1      = TAP_CNT_FINAL_O_net_0;
assign TAP_CNT_FINAL_O[7:0]       = TAP_CNT_FINAL_O_net_1;
//--------------------------------------------------------------------
// Component instances
//--------------------------------------------------------------------
//--------MIPI_TRAINING_LITE   -   Microchip:SolutionCore:MIPI_TRAINING_LITE:1.0.0
MIPI_TRAINING_LITE #( 
        .AUTO_RE_TRAINING ( 1 ) )
MIPI_TRAINING_LITE_C1_0(
        // Inputs
        .CLK_I                 ( CLK_I ),
        .RESET_N_I             ( RESET_N_I ),
        .PLL_LOCK_I            ( PLL_LOCK_I ),
        .TAP_DELAYS_I          ( TAP_DELAYS_I ),
        .VALID_WIN_LEN_I       ( VALID_WIN_LEN_I ),
        .IOD_EARLY_I           ( IOD_EARLY_I ),
        .IOD_LATE_I            ( IOD_LATE_I ),
        .IOD_OOR_I             ( IOD_OOR_I ),
        .LP_DATA_N_I           ( LP_DATA_N_I ),
        .FALSE_FLG_THRESHOLD_I ( FALSE_FLG_THRESHOLD_I ),
        // Outputs
        .BIT_ALGN_CLR_FLAGS_O  ( BIT_ALGN_CLR_FLAGS_O_net_0 ),
        .BIT_ALGN_MOVE_O       ( BIT_ALGN_MOVE_O_net_0 ),
        .BIT_ALGN_DIRECTION_O  ( BIT_ALGN_DIRECTION_O_net_0 ),
        .BIT_ALGN_LOAD_O       ( BIT_ALGN_LOAD_O_net_0 ),
        .TRAINING_ACTIVE_O     ( TRAINING_ACTIVE_O_net_0 ),
        .DELAY_DONE_O          (  ),
        .TRAINING_DONE_O       ( TRAINING_DONE_O_net_0 ),
        .IOD_EARLY_O           (  ),
        .IOD_LATE_O            (  ),
        .IOD_OOR_O             (  ),
        .TAP_CNT_FINAL_O       ( TAP_CNT_FINAL_O_net_0 ) 
        );


endmodule
