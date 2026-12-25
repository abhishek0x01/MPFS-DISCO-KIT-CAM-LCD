//////////////////////////////////////////////////////////////////////
// Created by SmartDesign Thu Dec 24 16:43:10 2026
// Version: 2025.2 2025.2.0.14
//////////////////////////////////////////////////////////////////////

`timescale 1ns / 100ps

// IMX219_IF_TOP
module IMX219_IF_TOP(
    // Inputs
    ARST_N,
    CAM1_RXD,
    CAM1_RX_CLK_N,
    CAM1_RX_CLK_P,
    FAB_REF_CLK,
    INIT_DONE,
    RESTART_TRNG,
    RXD_N,
    SKIP_TRNG,
    TRNG_RST_N,
    // Outputs
    CAMCLK_RESET_N,
    CAMERA_CLK,
    PARALLEL_CLOCK,
    c1_data_out_o,
    frame_end_o,
    frame_start_o,
    frame_valid_o,
    line_valid_o,
    pll_lock_o,
    training_done_o
);

//--------------------------------------------------------------------
// Input
//--------------------------------------------------------------------
input         ARST_N;
input  [1:0]  CAM1_RXD;
input         CAM1_RX_CLK_N;
input         CAM1_RX_CLK_P;
input         FAB_REF_CLK;
input         INIT_DONE;
input         RESTART_TRNG;
input  [1:0]  RXD_N;
input         SKIP_TRNG;
input         TRNG_RST_N;
//--------------------------------------------------------------------
// Output
//--------------------------------------------------------------------
output        CAMCLK_RESET_N;
output        CAMERA_CLK;
output        PARALLEL_CLOCK;
output [31:0] c1_data_out_o;
output        frame_end_o;
output        frame_start_o;
output        frame_valid_o;
output        line_valid_o;
output        pll_lock_o;
output        training_done_o;
//--------------------------------------------------------------------
// Nets
//--------------------------------------------------------------------
wire           AND2_0_Y;
wire           ARST_N;
wire   [19:12] c1_data_out_o_net_0;
wire   [29:22] c1_data_out_o_0;
wire   [39:32] c1_data_out_o_1;
wire   [9:2]   c1_data_out_o_2;
wire           CAM1_RX_CLK_N;
wire           CAM1_RX_CLK_P;
wire   [1:0]   CAM1_RXD;
wire           CAM_IOD_TIP_TOP_0_L0_LP_DATA;
wire           CAM_IOD_TIP_TOP_0_L0_LP_DATA_N;
wire   [7:0]   CAM_IOD_TIP_TOP_0_L0_RXD_DATA;
wire           CAM_IOD_TIP_TOP_0_L1_LP_DATA;
wire           CAM_IOD_TIP_TOP_0_L1_LP_DATA_N;
wire   [7:0]   CAM_IOD_TIP_TOP_0_L1_RXD_DATA;
wire           CAMCLK_RESET_N_net_0;
wire           CAMERA_CLK_net_0;
wire           FAB_REF_CLK;
wire           frame_end_o_net_0;
wire           frame_start_o_net_0;
wire           frame_valid_o_net_0;
wire           INIT_DONE;
wire           line_valid_o_net_0;
wire           PARALLEL_CLOCK_net_0;
wire           pll_lock_o_net_0;
wire           RESTART_TRNG;
wire   [1:0]   RXD_N;
wire           SKIP_TRNG;
wire           training_done_o_net_0;
wire           TRNG_RST_N;
wire           CAMCLK_RESET_N_net_1;
wire           CAMERA_CLK_net_1;
wire           PARALLEL_CLOCK_net_1;
wire           frame_end_o_net_1;
wire           frame_start_o_net_1;
wire           frame_valid_o_net_1;
wire           line_valid_o_net_1;
wire           pll_lock_o_net_1;
wire           training_done_o_net_1;
wire   [15:8]  c1_data_out_o_net_1;
wire   [23:16] c1_data_out_o_0_net_0;
wire   [31:24] c1_data_out_o_1_net_0;
wire   [7:0]   c1_data_out_o_2_net_0;
wire   [39:0]  DATA_O_net_0;
//--------------------------------------------------------------------
// TiedOff Nets
//--------------------------------------------------------------------
wire           GND_net;
wire           VCC_net;
//--------------------------------------------------------------------
// Constant assignments
//--------------------------------------------------------------------
assign GND_net = 1'b0;
assign VCC_net = 1'b1;
//--------------------------------------------------------------------
// Top level output port assignments
//--------------------------------------------------------------------
assign CAMCLK_RESET_N_net_1  = CAMCLK_RESET_N_net_0;
assign CAMCLK_RESET_N        = CAMCLK_RESET_N_net_1;
assign CAMERA_CLK_net_1      = CAMERA_CLK_net_0;
assign CAMERA_CLK            = CAMERA_CLK_net_1;
assign PARALLEL_CLOCK_net_1  = PARALLEL_CLOCK_net_0;
assign PARALLEL_CLOCK        = PARALLEL_CLOCK_net_1;
assign frame_end_o_net_1     = frame_end_o_net_0;
assign frame_end_o           = frame_end_o_net_1;
assign frame_start_o_net_1   = frame_start_o_net_0;
assign frame_start_o         = frame_start_o_net_1;
assign frame_valid_o_net_1   = frame_valid_o_net_0;
assign frame_valid_o         = frame_valid_o_net_1;
assign line_valid_o_net_1    = line_valid_o_net_0;
assign line_valid_o          = line_valid_o_net_1;
assign pll_lock_o_net_1      = pll_lock_o_net_0;
assign pll_lock_o            = pll_lock_o_net_1;
assign training_done_o_net_1 = training_done_o_net_0;
assign training_done_o       = training_done_o_net_1;
assign c1_data_out_o_net_1   = c1_data_out_o_net_0;
assign c1_data_out_o[15:8]   = c1_data_out_o_net_1;
assign c1_data_out_o_0_net_0 = c1_data_out_o_0;
assign c1_data_out_o[23:16]  = c1_data_out_o_0_net_0;
assign c1_data_out_o_1_net_0 = c1_data_out_o_1;
assign c1_data_out_o[31:24]  = c1_data_out_o_1_net_0;
assign c1_data_out_o_2_net_0 = c1_data_out_o_2;
assign c1_data_out_o[7:0]    = c1_data_out_o_2_net_0;
//--------------------------------------------------------------------
// Slices assignments
//--------------------------------------------------------------------
assign c1_data_out_o_net_0 = DATA_O_net_0[19:12];
assign c1_data_out_o_0     = DATA_O_net_0[29:22];
assign c1_data_out_o_1     = DATA_O_net_0[39:32];
assign c1_data_out_o_2     = DATA_O_net_0[9:2];
//--------------------------------------------------------------------
// Component instances
//--------------------------------------------------------------------
//--------AND2
AND2 AND2_0(
        // Inputs
        .A ( TRNG_RST_N ),
        .B ( pll_lock_o_net_0 ),
        // Outputs
        .Y ( AND2_0_Y ) 
        );

//--------CAM_IOD_TIP_TOP
CAM_IOD_TIP_TOP CAM_IOD_TIP_TOP_0(
        // Inputs
        .ARST_N          ( ARST_N ),
        .HS_IO_CLK_PAUSE ( GND_net ),
        .HS_SEL          ( VCC_net ),
        .RESTART_TRNG    ( RESTART_TRNG ),
        .RX_CLK_N        ( CAM1_RX_CLK_N ),
        .RX_CLK_P        ( CAM1_RX_CLK_P ),
        .SKIP_TRNG       ( SKIP_TRNG ),
        .TRAINING_RESETN ( AND2_0_Y ),
        .RXD_N           ( RXD_N ),
        .RXD             ( CAM1_RXD ),
        // Outputs
        .L0_LP_DATA_N    ( CAM_IOD_TIP_TOP_0_L0_LP_DATA_N ),
        .L0_LP_DATA      ( CAM_IOD_TIP_TOP_0_L0_LP_DATA ),
        .L1_LP_DATA_N    ( CAM_IOD_TIP_TOP_0_L1_LP_DATA_N ),
        .L1_LP_DATA      ( CAM_IOD_TIP_TOP_0_L1_LP_DATA ),
        .RX_CLK_G        ( CAMERA_CLK_net_0 ),
        .training_done_o ( training_done_o_net_0 ),
        .L0_RXD_DATA     ( CAM_IOD_TIP_TOP_0_L0_RXD_DATA ),
        .L1_RXD_DATA     ( CAM_IOD_TIP_TOP_0_L1_RXD_DATA ) 
        );

//--------CORERESET_PF_C3
CORERESET_PF_C3 CORERESET_PF_C3_0(
        // Inputs
        .CLK                ( PARALLEL_CLOCK_net_0 ),
        .EXT_RST_N          ( training_done_o_net_0 ),
        .BANK_x_VDDI_STATUS ( VCC_net ),
        .BANK_y_VDDI_STATUS ( VCC_net ),
        .PLL_LOCK           ( pll_lock_o_net_0 ),
        .SS_BUSY            ( GND_net ),
        .INIT_DONE          ( INIT_DONE ),
        .FF_US_RESTORE      ( GND_net ),
        .FPGA_POR_N         ( GND_net ),
        // Outputs
        .PLL_POWERDOWN_B    (  ),
        .FABRIC_RESET_N     ( CAMCLK_RESET_N_net_0 ) 
        );

//--------mipicsi2rxdecoderPF_C1
mipicsi2rxdecoderPF_C1 mipicsi2rxdecoderPF_C0_0(
        // Inputs
        .CAM_CLOCK_I       ( CAMERA_CLK_net_0 ),
        .PARALLEL_CLOCK_I  ( PARALLEL_CLOCK_net_0 ),
        .RESET_N_I         ( CAMCLK_RESET_N_net_0 ),
        .L0_LP_DATA_I      ( CAM_IOD_TIP_TOP_0_L0_LP_DATA ),
        .L0_LP_DATA_N_I    ( CAM_IOD_TIP_TOP_0_L0_LP_DATA_N ),
        .L1_LP_DATA_I      ( CAM_IOD_TIP_TOP_0_L1_LP_DATA ),
        .L1_LP_DATA_N_I    ( CAM_IOD_TIP_TOP_0_L1_LP_DATA_N ),
        .L0_HS_DATA_I      ( CAM_IOD_TIP_TOP_0_L0_RXD_DATA ),
        .L1_HS_DATA_I      ( CAM_IOD_TIP_TOP_0_L1_RXD_DATA ),
        // Outputs
        .FRAME_VALID_O     ( frame_valid_o_net_0 ),
        .FRAME_START_O     ( frame_start_o_net_0 ),
        .FRAME_END_O       ( frame_end_o_net_0 ),
        .LINE_VALID_O      ( line_valid_o_net_0 ),
        .LINE_START_O      (  ),
        .LINE_END_O        (  ),
        .ECC_ERROR_O       (  ),
        .CRC_ERROR_O       (  ),
        .EBD_VALID_O       (  ),
        .DATA_O            ( DATA_O_net_0 ),
        .VIRTUAL_CHANNEL_O (  ),
        .DATA_TYPE_O       (  ),
        .WORD_COUNT_O      (  ) 
        );

//--------PF_CCC_C2
PF_CCC_C2 PF_CCC_C2_0(
        // Inputs
        .REF_CLK_0         ( FAB_REF_CLK ),
        .PLL_POWERDOWN_N_0 ( VCC_net ),
        // Outputs
        .OUT0_FABCLK_0     ( PARALLEL_CLOCK_net_0 ),
        .PLL_LOCK_0        ( pll_lock_o_net_0 ) 
        );


endmodule
