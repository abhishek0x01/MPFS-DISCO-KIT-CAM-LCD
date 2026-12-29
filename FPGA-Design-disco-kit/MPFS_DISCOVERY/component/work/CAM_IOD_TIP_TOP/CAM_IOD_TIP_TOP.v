//////////////////////////////////////////////////////////////////////
// Created by SmartDesign Mon Dec 28 10:58:27 2026
// Version: 2025.2 2025.2.0.14
//////////////////////////////////////////////////////////////////////

`timescale 1ns / 100ps

// CAM_IOD_TIP_TOP
module CAM_IOD_TIP_TOP(
    // Inputs
    ARST_N,
    HS_IO_CLK_PAUSE,
    HS_SEL,
    RESTART_TRNG,
    RXD,
    RXD_N,
    RX_CLK_N,
    RX_CLK_P,
    SKIP_TRNG,
    TRAINING_RESETN,
    // Outputs
    L0_LP_DATA,
    L0_LP_DATA_N,
    L0_RXD_DATA,
    L1_LP_DATA,
    L1_LP_DATA_N,
    L1_RXD_DATA,
    RX_CLK_G,
    training_done_o
);

//--------------------------------------------------------------------
// Input
//--------------------------------------------------------------------
input        ARST_N;
input        HS_IO_CLK_PAUSE;
input        HS_SEL;
input        RESTART_TRNG;
input  [1:0] RXD;
input  [1:0] RXD_N;
input        RX_CLK_N;
input        RX_CLK_P;
input        SKIP_TRNG;
input        TRAINING_RESETN;
//--------------------------------------------------------------------
// Output
//--------------------------------------------------------------------
output       L0_LP_DATA;
output       L0_LP_DATA_N;
output [7:0] L0_RXD_DATA;
output       L1_LP_DATA;
output       L1_LP_DATA_N;
output [7:0] L1_RXD_DATA;
output       RX_CLK_G;
output       training_done_o;
//--------------------------------------------------------------------
// Nets
//--------------------------------------------------------------------
wire         ARST_N;
wire         CORERESET_PF_C2_0_FABRIC_RESET_N;
wire         HS_IO_CLK_PAUSE;
wire         HS_SEL;
wire         L0_LP_DATA_net_0;
wire         L0_LP_DATA_N_net_0;
wire   [7:0] L0_RXD_DATA_net_0;
wire         L1_LP_DATA_net_0;
wire         L1_LP_DATA_N_net_0;
wire   [7:0] L1_RXD_DATA_net_0;
wire         MIPI_TRAINING_LITE_C0_0_BIT_ALGN_CLR_FLAGS_O;
wire         MIPI_TRAINING_LITE_C0_0_BIT_ALGN_DIRECTION_O;
wire         MIPI_TRAINING_LITE_C0_0_BIT_ALGN_LOAD_O;
wire         MIPI_TRAINING_LITE_C0_0_BIT_ALGN_MOVE_O;
wire         MIPI_TRAINING_LITE_C0_0_TRAINING_DONE_O;
wire         MIPI_TRAINING_LITE_C1_0_BIT_ALGN_CLR_FLAGS_O;
wire         MIPI_TRAINING_LITE_C1_0_BIT_ALGN_DIRECTION_O;
wire         MIPI_TRAINING_LITE_C1_0_BIT_ALGN_LOAD_O;
wire         MIPI_TRAINING_LITE_C1_0_BIT_ALGN_MOVE_O;
wire         MIPI_TRAINING_LITE_C1_0_TRAINING_DONE_O;
wire   [0:0] PF_IOD_GENERIC_RX_C0_0_DELAY_LINE_OUT_OF_RANGE0to0;
wire   [1:1] PF_IOD_GENERIC_RX_C0_0_DELAY_LINE_OUT_OF_RANGE1to1;
wire   [0:0] PF_IOD_GENERIC_RX_C0_0_EYE_MONITOR_EARLY0to0;
wire   [1:1] PF_IOD_GENERIC_RX_C0_0_EYE_MONITOR_EARLY1to1;
wire   [0:0] PF_IOD_GENERIC_RX_C0_0_EYE_MONITOR_LATE0to0;
wire   [1:1] PF_IOD_GENERIC_RX_C0_0_EYE_MONITOR_LATE1to1;
wire         RX_CLK_G_net_0;
wire         RX_CLK_N;
wire         RX_CLK_P;
wire   [1:0] RXD;
wire   [1:0] RXD_N;
wire         training_done_o_net_0;
wire         TRAINING_RESETN;
wire         L0_LP_DATA_N_net_1;
wire         L0_LP_DATA_net_1;
wire         L1_LP_DATA_N_net_1;
wire         L1_LP_DATA_net_1;
wire         RX_CLK_G_net_1;
wire         training_done_o_net_1;
wire   [7:0] L0_RXD_DATA_net_1;
wire   [7:0] L1_RXD_DATA_net_1;
wire   [1:0] EYE_MONITOR_CLEAR_FLAGS_net_0;
wire   [1:0] EYE_MONITOR_EARLY_net_0;
wire   [1:0] EYE_MONITOR_LATE_net_0;
wire   [1:0] DELAY_LINE_MOVE_net_0;
wire   [1:0] DELAY_LINE_DIRECTION_net_0;
wire   [1:0] DELAY_LINE_LOAD_net_0;
wire   [1:0] DELAY_LINE_OUT_OF_RANGE_net_0;
//--------------------------------------------------------------------
// TiedOff Nets
//--------------------------------------------------------------------
wire         VCC_net;
wire         GND_net;
wire   [7:0] TAP_DELAYS_I_const_net_0;
wire   [7:0] VALID_WIN_LEN_I_const_net_0;
wire   [3:0] FALSE_FLG_THRESHOLD_I_const_net_0;
wire   [7:0] TAP_DELAYS_I_const_net_1;
wire   [7:0] VALID_WIN_LEN_I_const_net_1;
wire   [3:0] FALSE_FLG_THRESHOLD_I_const_net_1;
wire   [2:0] EYE_MONITOR_WIDTH_const_net_0;
//--------------------------------------------------------------------
// Constant assignments
//--------------------------------------------------------------------
assign VCC_net                           = 1'b1;
assign GND_net                           = 1'b0;
assign TAP_DELAYS_I_const_net_0          = 8'h0A;
assign VALID_WIN_LEN_I_const_net_0       = 8'h07;
assign FALSE_FLG_THRESHOLD_I_const_net_0 = 4'hA;
assign TAP_DELAYS_I_const_net_1          = 8'h0A;
assign VALID_WIN_LEN_I_const_net_1       = 8'h07;
assign FALSE_FLG_THRESHOLD_I_const_net_1 = 4'hA;
assign EYE_MONITOR_WIDTH_const_net_0     = 3'h1;
//--------------------------------------------------------------------
// Top level output port assignments
//--------------------------------------------------------------------
assign L0_LP_DATA_N_net_1    = L0_LP_DATA_N_net_0;
assign L0_LP_DATA_N          = L0_LP_DATA_N_net_1;
assign L0_LP_DATA_net_1      = L0_LP_DATA_net_0;
assign L0_LP_DATA            = L0_LP_DATA_net_1;
assign L1_LP_DATA_N_net_1    = L1_LP_DATA_N_net_0;
assign L1_LP_DATA_N          = L1_LP_DATA_N_net_1;
assign L1_LP_DATA_net_1      = L1_LP_DATA_net_0;
assign L1_LP_DATA            = L1_LP_DATA_net_1;
assign RX_CLK_G_net_1        = RX_CLK_G_net_0;
assign RX_CLK_G              = RX_CLK_G_net_1;
assign training_done_o_net_1 = training_done_o_net_0;
assign training_done_o       = training_done_o_net_1;
assign L0_RXD_DATA_net_1     = L0_RXD_DATA_net_0;
assign L0_RXD_DATA[7:0]      = L0_RXD_DATA_net_1;
assign L1_RXD_DATA_net_1     = L1_RXD_DATA_net_0;
assign L1_RXD_DATA[7:0]      = L1_RXD_DATA_net_1;
//--------------------------------------------------------------------
// Slices assignments
//--------------------------------------------------------------------
assign PF_IOD_GENERIC_RX_C0_0_DELAY_LINE_OUT_OF_RANGE0to0[0] = DELAY_LINE_OUT_OF_RANGE_net_0[0:0];
assign PF_IOD_GENERIC_RX_C0_0_DELAY_LINE_OUT_OF_RANGE1to1[1] = DELAY_LINE_OUT_OF_RANGE_net_0[1:1];
assign PF_IOD_GENERIC_RX_C0_0_EYE_MONITOR_EARLY0to0[0]       = EYE_MONITOR_EARLY_net_0[0:0];
assign PF_IOD_GENERIC_RX_C0_0_EYE_MONITOR_EARLY1to1[1]       = EYE_MONITOR_EARLY_net_0[1:1];
assign PF_IOD_GENERIC_RX_C0_0_EYE_MONITOR_LATE0to0[0]        = EYE_MONITOR_LATE_net_0[0:0];
assign PF_IOD_GENERIC_RX_C0_0_EYE_MONITOR_LATE1to1[1]        = EYE_MONITOR_LATE_net_0[1:1];
//--------------------------------------------------------------------
// Concatenation assignments
//--------------------------------------------------------------------
assign EYE_MONITOR_CLEAR_FLAGS_net_0 = { MIPI_TRAINING_LITE_C1_0_BIT_ALGN_CLR_FLAGS_O , MIPI_TRAINING_LITE_C0_0_BIT_ALGN_CLR_FLAGS_O };
assign DELAY_LINE_MOVE_net_0         = { MIPI_TRAINING_LITE_C1_0_BIT_ALGN_MOVE_O , MIPI_TRAINING_LITE_C0_0_BIT_ALGN_MOVE_O };
assign DELAY_LINE_DIRECTION_net_0    = { MIPI_TRAINING_LITE_C1_0_BIT_ALGN_DIRECTION_O , MIPI_TRAINING_LITE_C0_0_BIT_ALGN_DIRECTION_O };
assign DELAY_LINE_LOAD_net_0         = { MIPI_TRAINING_LITE_C1_0_BIT_ALGN_LOAD_O , MIPI_TRAINING_LITE_C0_0_BIT_ALGN_LOAD_O };
//--------------------------------------------------------------------
// Component instances
//--------------------------------------------------------------------
//--------AND2
AND2 AND2_0(
        // Inputs
        .A ( MIPI_TRAINING_LITE_C0_0_TRAINING_DONE_O ),
        .B ( MIPI_TRAINING_LITE_C1_0_TRAINING_DONE_O ),
        // Outputs
        .Y ( training_done_o_net_0 ) 
        );

//--------CORERESET_PF_C2
CORERESET_PF_C2 CORERESET_PF_C2_0(
        // Inputs
        .CLK                ( RX_CLK_G_net_0 ),
        .EXT_RST_N          ( TRAINING_RESETN ),
        .BANK_x_VDDI_STATUS ( VCC_net ),
        .BANK_y_VDDI_STATUS ( VCC_net ),
        .PLL_LOCK           ( VCC_net ),
        .SS_BUSY            ( GND_net ),
        .INIT_DONE          ( VCC_net ),
        .FF_US_RESTORE      ( GND_net ),
        .FPGA_POR_N         ( GND_net ),
        // Outputs
        .PLL_POWERDOWN_B    (  ),
        .FABRIC_RESET_N     ( CORERESET_PF_C2_0_FABRIC_RESET_N ) 
        );

//--------MIPI_TRAINING_LITE_C0
MIPI_TRAINING_LITE_C0 MIPI_TRAINING_LITE_C0_0(
        // Inputs
        .CLK_I                 ( RX_CLK_G_net_0 ),
        .RESET_N_I             ( CORERESET_PF_C2_0_FABRIC_RESET_N ),
        .PLL_LOCK_I            ( VCC_net ),
        .IOD_EARLY_I           ( PF_IOD_GENERIC_RX_C0_0_EYE_MONITOR_EARLY0to0 ),
        .IOD_LATE_I            ( PF_IOD_GENERIC_RX_C0_0_EYE_MONITOR_LATE0to0 ),
        .IOD_OOR_I             ( PF_IOD_GENERIC_RX_C0_0_DELAY_LINE_OUT_OF_RANGE0to0 ),
        .LP_DATA_N_I           ( L0_LP_DATA_N_net_0 ),
        .TAP_DELAYS_I          ( TAP_DELAYS_I_const_net_0 ),
        .VALID_WIN_LEN_I       ( VALID_WIN_LEN_I_const_net_0 ),
        .FALSE_FLG_THRESHOLD_I ( FALSE_FLG_THRESHOLD_I_const_net_0 ),
        // Outputs
        .BIT_ALGN_CLR_FLAGS_O  ( MIPI_TRAINING_LITE_C0_0_BIT_ALGN_CLR_FLAGS_O ),
        .BIT_ALGN_MOVE_O       ( MIPI_TRAINING_LITE_C0_0_BIT_ALGN_MOVE_O ),
        .BIT_ALGN_DIRECTION_O  ( MIPI_TRAINING_LITE_C0_0_BIT_ALGN_DIRECTION_O ),
        .BIT_ALGN_LOAD_O       ( MIPI_TRAINING_LITE_C0_0_BIT_ALGN_LOAD_O ),
        .TRAINING_ACTIVE_O     (  ),
        .TRAINING_DONE_O       ( MIPI_TRAINING_LITE_C0_0_TRAINING_DONE_O ),
        .TAP_CNT_FINAL_O       (  ) 
        );

//--------MIPI_TRAINING_LITE_C1
MIPI_TRAINING_LITE_C1 MIPI_TRAINING_LITE_C1_0(
        // Inputs
        .CLK_I                 ( RX_CLK_G_net_0 ),
        .RESET_N_I             ( CORERESET_PF_C2_0_FABRIC_RESET_N ),
        .PLL_LOCK_I            ( VCC_net ),
        .IOD_EARLY_I           ( PF_IOD_GENERIC_RX_C0_0_EYE_MONITOR_EARLY1to1 ),
        .IOD_LATE_I            ( PF_IOD_GENERIC_RX_C0_0_EYE_MONITOR_LATE1to1 ),
        .IOD_OOR_I             ( PF_IOD_GENERIC_RX_C0_0_DELAY_LINE_OUT_OF_RANGE1to1 ),
        .LP_DATA_N_I           ( L1_LP_DATA_N_net_0 ),
        .TAP_DELAYS_I          ( TAP_DELAYS_I_const_net_1 ),
        .VALID_WIN_LEN_I       ( VALID_WIN_LEN_I_const_net_1 ),
        .FALSE_FLG_THRESHOLD_I ( FALSE_FLG_THRESHOLD_I_const_net_1 ),
        // Outputs
        .BIT_ALGN_CLR_FLAGS_O  ( MIPI_TRAINING_LITE_C1_0_BIT_ALGN_CLR_FLAGS_O ),
        .BIT_ALGN_MOVE_O       ( MIPI_TRAINING_LITE_C1_0_BIT_ALGN_MOVE_O ),
        .BIT_ALGN_DIRECTION_O  ( MIPI_TRAINING_LITE_C1_0_BIT_ALGN_DIRECTION_O ),
        .BIT_ALGN_LOAD_O       ( MIPI_TRAINING_LITE_C1_0_BIT_ALGN_LOAD_O ),
        .TRAINING_ACTIVE_O     (  ),
        .TRAINING_DONE_O       ( MIPI_TRAINING_LITE_C1_0_TRAINING_DONE_O ),
        .TAP_CNT_FINAL_O       (  ) 
        );

//--------PF_IOD_GENERIC_RX_C0
PF_IOD_GENERIC_RX_C0 PF_IOD_GENERIC_RX_C0_0(
        // Inputs
        .RX_CLK_P                ( RX_CLK_P ),
        .RX_CLK_N                ( RX_CLK_N ),
        .HS_SEL                  ( HS_SEL ),
        .ARST_N                  ( ARST_N ),
        .HS_IO_CLK_PAUSE         ( HS_IO_CLK_PAUSE ),
        .RXD                     ( RXD ),
        .RXD_N                   ( RXD_N ),
        .EYE_MONITOR_CLEAR_FLAGS ( EYE_MONITOR_CLEAR_FLAGS_net_0 ),
        .DELAY_LINE_MOVE         ( DELAY_LINE_MOVE_net_0 ),
        .DELAY_LINE_DIRECTION    ( DELAY_LINE_DIRECTION_net_0 ),
        .DELAY_LINE_LOAD         ( DELAY_LINE_LOAD_net_0 ),
        .EYE_MONITOR_WIDTH       ( EYE_MONITOR_WIDTH_const_net_0 ),
        // Outputs
        .L0_LP_DATA              ( L0_LP_DATA_net_0 ),
        .L0_LP_DATA_N            ( L0_LP_DATA_N_net_0 ),
        .L1_LP_DATA              ( L1_LP_DATA_net_0 ),
        .L1_LP_DATA_N            ( L1_LP_DATA_N_net_0 ),
        .RX_CLK_G                ( RX_CLK_G_net_0 ),
        .CLK_TRAIN_DONE          (  ),
        .CLK_TRAIN_ERROR         (  ),
        .L0_RXD_DATA             ( L0_RXD_DATA_net_0 ),
        .L1_RXD_DATA             ( L1_RXD_DATA_net_0 ),
        .EYE_MONITOR_EARLY       ( EYE_MONITOR_EARLY_net_0 ),
        .EYE_MONITOR_LATE        ( EYE_MONITOR_LATE_net_0 ),
        .DELAY_LINE_OUT_OF_RANGE ( DELAY_LINE_OUT_OF_RANGE_net_0 ) 
        );


endmodule
