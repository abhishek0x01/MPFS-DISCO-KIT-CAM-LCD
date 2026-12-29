//////////////////////////////////////////////////////////////////////
// Created by SmartDesign Mon Dec 28 13:04:38 2026
// Version: 2025.2 2025.2.0.14
//////////////////////////////////////////////////////////////////////

`timescale 1ns / 100ps

// DDR_Write
module DDR_Write(
    // Inputs
    bayer_format,
    data_i,
    data_valid_i,
    ddr_clock_i,
    frame_ddr_addr_i,
    frame_valid_i,
    parallel_clk_i,
    reset_i,
    write_ackn_i,
    write_done_i,
    // Outputs
    beats_to_write_o,
    display_frame_addr_o,
    rdata_o,
    rdata_rdy_o,
    write_req_o,
    write_start_addr_o
);

//--------------------------------------------------------------------
// Input
//--------------------------------------------------------------------
input  [1:0]   bayer_format;
input  [31:0]  data_i;
input          data_valid_i;
input          ddr_clock_i;
input  [7:0]   frame_ddr_addr_i;
input          frame_valid_i;
input          parallel_clk_i;
input          reset_i;
input          write_ackn_i;
input          write_done_i;
//--------------------------------------------------------------------
// Output
//--------------------------------------------------------------------
output [15:0]  beats_to_write_o;
output [7:0]   display_frame_addr_o;
output [511:0] rdata_o;
output         rdata_rdy_o;
output         write_req_o;
output [31:0]  write_start_addr_o;
//--------------------------------------------------------------------
// Nets
//--------------------------------------------------------------------
wire           AND3_0_Y;
wire   [1:0]   bayer_format;
wire   [7:0]   Bayer_Interpolation_C2_0_B_O7to0;
wire   [15:8]  Bayer_Interpolation_C2_0_B_O15to8;
wire   [23:16] Bayer_Interpolation_C2_0_B_O23to16;
wire   [31:24] Bayer_Interpolation_C2_0_B_O31to24;
wire           Bayer_Interpolation_C2_0_EOF_O;
wire   [7:0]   Bayer_Interpolation_C2_0_G_O7to0;
wire   [15:8]  Bayer_Interpolation_C2_0_G_O15to8;
wire   [23:16] Bayer_Interpolation_C2_0_G_O23to16;
wire   [31:24] Bayer_Interpolation_C2_0_G_O31to24;
wire   [7:0]   Bayer_Interpolation_C2_0_R_O7to0;
wire   [15:8]  Bayer_Interpolation_C2_0_R_O15to8;
wire   [23:16] Bayer_Interpolation_C2_0_R_O23to16;
wire   [31:24] Bayer_Interpolation_C2_0_R_O31to24;
wire           Bayer_Interpolation_C2_0_RGB_VALID_O;
wire   [15:0]  beats_to_write_o_net_0;
wire   [31:0]  data_i;
wire   [511:0] data_packer_0_data_o;
wire           data_packer_0_data_valid_o;
wire           data_packer_0_fifo_reset_o;
wire           data_packer_0_frame_valid_o;
wire           data_packer_0_start_ddr_w_o;
wire   [7:0]   data_packer_SDI_TX_0_data_o7to0;
wire   [15:8]  data_packer_SDI_TX_0_data_o15to8;
wire   [23:16] data_packer_SDI_TX_0_data_o23to16;
wire   [31:24] data_packer_SDI_TX_0_data_o31to24;
wire           data_packer_SDI_TX_0_data_valid_o;
wire           data_packer_SDI_TX_0_eof_o;
wire           data_packer_SDI_TX_0_fifo_reset_o;
wire   [15:0]  data_packer_SDI_TX_0_h_count_o;
wire           data_valid_i;
wire           ddr_clock_i;
wire           DDR_write_controller_0_read_fifo_o;
wire   [7:0]   display_frame_addr_o_net_0;
wire   [7:0]   frame_ddr_addr_i;
wire           frame_valid_i;
wire           parallel_clk_i;
wire   [511:0] rdata_o_net_0;
wire   [0:0]   rdata_rdy_o_net_0;
wire           reset_i;
wire   [7:0]   RGB2YCbCr_C2_0_Cb_OUT_O;
wire           RGB2YCbCr_C2_0_DATA_VALID_O;
wire   [7:0]   RGB2YCbCr_C2_0_Y_OUT_O;
wire   [7:0]   RGB2YCbCr_C2_1_Cr_OUT_O;
wire   [7:0]   RGB2YCbCr_C2_1_Y_OUT_O;
wire   [7:0]   RGB2YCbCr_C2_2_Cb_OUT_O;
wire   [7:0]   RGB2YCbCr_C2_2_Y_OUT_O;
wire   [7:0]   RGB2YCbCr_C2_3_Cr_OUT_O;
wire   [7:0]   RGB2YCbCr_C2_3_Y_OUT_O;
wire           write_ackn_i;
wire           write_done_i;
wire           write_req_o_net_0;
wire   [31:0]  write_start_addr_o_net_0;
wire           rdata_rdy_o_net_1;
wire           write_req_o_net_1;
wire   [15:0]  beats_to_write_o_net_1;
wire   [7:0]   display_frame_addr_o_net_1;
wire   [511:0] rdata_o_net_1;
wire   [31:0]  write_start_addr_o_net_1;
wire   [31:0]  DATA_I_net_0;
wire   [31:0]  R_O_net_0;
wire   [31:0]  G_O_net_0;
wire   [31:0]  B_O_net_0;
wire   [63:0]  data_i_net_1;
wire   [31:0]  data_o_net_0;
//--------------------------------------------------------------------
// Top level output port assignments
//--------------------------------------------------------------------
assign rdata_rdy_o_net_1          = rdata_rdy_o_net_0[0];
assign rdata_rdy_o                = rdata_rdy_o_net_1;
assign write_req_o_net_1          = write_req_o_net_0;
assign write_req_o                = write_req_o_net_1;
assign beats_to_write_o_net_1     = beats_to_write_o_net_0;
assign beats_to_write_o[15:0]     = beats_to_write_o_net_1;
assign display_frame_addr_o_net_1 = display_frame_addr_o_net_0;
assign display_frame_addr_o[7:0]  = display_frame_addr_o_net_1;
assign rdata_o_net_1              = rdata_o_net_0;
assign rdata_o[511:0]             = rdata_o_net_1;
assign write_start_addr_o_net_1   = write_start_addr_o_net_0;
assign write_start_addr_o[31:0]   = write_start_addr_o_net_1;
//--------------------------------------------------------------------
// Slices assignments
//--------------------------------------------------------------------
assign Bayer_Interpolation_C2_0_B_O7to0   = B_O_net_0[7:0];
assign Bayer_Interpolation_C2_0_B_O15to8  = B_O_net_0[15:8];
assign Bayer_Interpolation_C2_0_B_O23to16 = B_O_net_0[23:16];
assign Bayer_Interpolation_C2_0_B_O31to24 = B_O_net_0[31:24];
assign Bayer_Interpolation_C2_0_G_O7to0   = G_O_net_0[7:0];
assign Bayer_Interpolation_C2_0_G_O15to8  = G_O_net_0[15:8];
assign Bayer_Interpolation_C2_0_G_O23to16 = G_O_net_0[23:16];
assign Bayer_Interpolation_C2_0_G_O31to24 = G_O_net_0[31:24];
assign Bayer_Interpolation_C2_0_R_O7to0   = R_O_net_0[7:0];
assign Bayer_Interpolation_C2_0_R_O15to8  = R_O_net_0[15:8];
assign Bayer_Interpolation_C2_0_R_O23to16 = R_O_net_0[23:16];
assign Bayer_Interpolation_C2_0_R_O31to24 = R_O_net_0[31:24];
assign data_packer_SDI_TX_0_data_o7to0    = data_o_net_0[7:0];
assign data_packer_SDI_TX_0_data_o15to8   = data_o_net_0[15:8];
assign data_packer_SDI_TX_0_data_o23to16  = data_o_net_0[23:16];
assign data_packer_SDI_TX_0_data_o31to24  = data_o_net_0[31:24];
//--------------------------------------------------------------------
// Concatenation assignments
//--------------------------------------------------------------------
assign DATA_I_net_0 = { data_packer_SDI_TX_0_data_o7to0 , data_packer_SDI_TX_0_data_o15to8 , data_packer_SDI_TX_0_data_o23to16 , data_packer_SDI_TX_0_data_o31to24 };
assign data_i_net_1 = { RGB2YCbCr_C2_3_Cr_OUT_O , RGB2YCbCr_C2_3_Y_OUT_O , RGB2YCbCr_C2_2_Cb_OUT_O , RGB2YCbCr_C2_2_Y_OUT_O , RGB2YCbCr_C2_1_Cr_OUT_O , RGB2YCbCr_C2_1_Y_OUT_O , RGB2YCbCr_C2_0_Cb_OUT_O , RGB2YCbCr_C2_0_Y_OUT_O };
//--------------------------------------------------------------------
// Component instances
//--------------------------------------------------------------------
//--------AND3
AND3 AND3_0(
        // Inputs
        .A ( reset_i ),
        .B ( data_packer_SDI_TX_0_fifo_reset_o ),
        .C ( data_packer_0_fifo_reset_o ),
        // Outputs
        .Y ( AND3_0_Y ) 
        );

//--------Bayer_Interpolation_C2
Bayer_Interpolation_C2 Bayer_Interpolation_C2_0(
        // Inputs
        .RESETN_I     ( reset_i ),
        .SYS_CLK_I    ( parallel_clk_i ),
        .DATA_VALID_I ( data_packer_SDI_TX_0_data_valid_o ),
        .EOF_I        ( data_packer_SDI_TX_0_eof_o ),
        .DATA_I       ( DATA_I_net_0 ),
        .BAYER_FORMAT ( bayer_format ),
        // Outputs
        .RGB_VALID_O  ( Bayer_Interpolation_C2_0_RGB_VALID_O ),
        .EOF_O        ( Bayer_Interpolation_C2_0_EOF_O ),
        .R_O          ( R_O_net_0 ),
        .G_O          ( G_O_net_0 ),
        .B_O          ( B_O_net_0 ) 
        );

//--------data_packer
data_packer data_packer_0(
        // Inputs
        .reset_i       ( reset_i ),
        .sys_clk_i     ( parallel_clk_i ),
        .data_valid_i  ( RGB2YCbCr_C2_0_DATA_VALID_O ),
        .frame_valid_i ( Bayer_Interpolation_C2_0_EOF_O ),
        .data_i        ( data_i_net_1 ),
        // Outputs
        .data_valid_o  ( data_packer_0_data_valid_o ),
        .start_ddr_w_o ( data_packer_0_start_ddr_w_o ),
        .fifo_reset_o  ( data_packer_0_fifo_reset_o ),
        .frame_valid_o ( data_packer_0_frame_valid_o ),
        .h_count_o     (  ),
        .data_o        ( data_packer_0_data_o ) 
        );

//--------data_packer_SDI_TX
data_packer_SDI_TX data_packer_SDI_TX_0(
        // Inputs
        .reset_i       ( reset_i ),
        .sys_clk_i     ( parallel_clk_i ),
        .data_valid_i  ( data_valid_i ),
        .frame_valid_i ( frame_valid_i ),
        .data_i        ( data_i ),
        // Outputs
        .data_valid_o  ( data_packer_SDI_TX_0_data_valid_o ),
        .start_ddr_w_o (  ),
        .fifo_reset_o  ( data_packer_SDI_TX_0_fifo_reset_o ),
        .eof_o         ( data_packer_SDI_TX_0_eof_o ),
        .h_count_o     ( data_packer_SDI_TX_0_h_count_o ),
        .data_o        ( data_o_net_0 ) 
        );

//--------DDR_write_controller
DDR_write_controller DDR_write_controller_0(
        // Inputs
        .reset_i              ( reset_i ),
        .sys_clk_i            ( ddr_clock_i ),
        .start_i              ( data_packer_0_start_ddr_w_o ),
        .write_ackn_i         ( write_ackn_i ),
        .write_done_i         ( write_done_i ),
        .frame_valid_i        ( data_packer_0_frame_valid_o ),
        .horiz_resolution_i   ( data_packer_SDI_TX_0_h_count_o ),
        .frame_ddr_addr_i     ( frame_ddr_addr_i ),
        // Outputs
        .write_req_o          ( write_req_o_net_0 ),
        .read_fifo_o          ( DDR_write_controller_0_read_fifo_o ),
        .display_frame_addr_o ( display_frame_addr_o_net_0 ),
        .write_start_addr_o   ( write_start_addr_o_net_0 ),
        .write_length_o       ( beats_to_write_o_net_0 ) 
        );

//--------Register_Config
Register_Config #( 
        .G_REGISTER_WIDTH ( 1 ) )
Register_Config_0(
        // Inputs
        .RESETN_I  ( reset_i ),
        .SYS_CLK_I ( ddr_clock_i ),
        .Data_I    ( DDR_write_controller_0_read_fifo_o ),
        // Outputs
        .Data_O    ( rdata_rdy_o_net_0 ) 
        );

//--------RGBtoYCbCr_C0
RGBtoYCbCr_C0 RGB2YCbCr_C2_0(
        // Inputs
        .RESET_N_I    ( reset_i ),
        .CLOCK_I      ( parallel_clk_i ),
        .DATA_VALID_I ( Bayer_Interpolation_C2_0_RGB_VALID_O ),
        .RED_I        ( Bayer_Interpolation_C2_0_R_O7to0 ),
        .GREEN_I      ( Bayer_Interpolation_C2_0_G_O7to0 ),
        .BLUE_I       ( Bayer_Interpolation_C2_0_B_O7to0 ),
        // Outputs
        .DATA_VALID_O ( RGB2YCbCr_C2_0_DATA_VALID_O ),
        .Y_OUT_O      ( RGB2YCbCr_C2_0_Y_OUT_O ),
        .Cb_OUT_O     ( RGB2YCbCr_C2_0_Cb_OUT_O ),
        .Cr_OUT_O     (  ) 
        );

//--------RGBtoYCbCr_C0
RGBtoYCbCr_C0 RGB2YCbCr_C2_1(
        // Inputs
        .RESET_N_I    ( reset_i ),
        .CLOCK_I      ( parallel_clk_i ),
        .DATA_VALID_I ( Bayer_Interpolation_C2_0_RGB_VALID_O ),
        .RED_I        ( Bayer_Interpolation_C2_0_R_O15to8 ),
        .GREEN_I      ( Bayer_Interpolation_C2_0_G_O15to8 ),
        .BLUE_I       ( Bayer_Interpolation_C2_0_B_O15to8 ),
        // Outputs
        .DATA_VALID_O (  ),
        .Y_OUT_O      ( RGB2YCbCr_C2_1_Y_OUT_O ),
        .Cb_OUT_O     (  ),
        .Cr_OUT_O     ( RGB2YCbCr_C2_1_Cr_OUT_O ) 
        );

//--------RGBtoYCbCr_C0
RGBtoYCbCr_C0 RGB2YCbCr_C2_2(
        // Inputs
        .RESET_N_I    ( reset_i ),
        .CLOCK_I      ( parallel_clk_i ),
        .DATA_VALID_I ( Bayer_Interpolation_C2_0_RGB_VALID_O ),
        .RED_I        ( Bayer_Interpolation_C2_0_R_O23to16 ),
        .GREEN_I      ( Bayer_Interpolation_C2_0_G_O23to16 ),
        .BLUE_I       ( Bayer_Interpolation_C2_0_B_O23to16 ),
        // Outputs
        .DATA_VALID_O (  ),
        .Y_OUT_O      ( RGB2YCbCr_C2_2_Y_OUT_O ),
        .Cb_OUT_O     ( RGB2YCbCr_C2_2_Cb_OUT_O ),
        .Cr_OUT_O     (  ) 
        );

//--------RGBtoYCbCr_C0
RGBtoYCbCr_C0 RGB2YCbCr_C2_3(
        // Inputs
        .RESET_N_I    ( reset_i ),
        .CLOCK_I      ( parallel_clk_i ),
        .DATA_VALID_I ( Bayer_Interpolation_C2_0_RGB_VALID_O ),
        .RED_I        ( Bayer_Interpolation_C2_0_R_O31to24 ),
        .GREEN_I      ( Bayer_Interpolation_C2_0_G_O31to24 ),
        .BLUE_I       ( Bayer_Interpolation_C2_0_B_O31to24 ),
        // Outputs
        .DATA_VALID_O (  ),
        .Y_OUT_O      ( RGB2YCbCr_C2_3_Y_OUT_O ),
        .Cb_OUT_O     (  ),
        .Cr_OUT_O     ( RGB2YCbCr_C2_3_Cr_OUT_O ) 
        );

//--------video_fifo
video_fifo #( 
        .g_HALF_EMPTY_THRESHOLD       ( 800 ),
        .g_INPUT_VIDEO_DATA_BIT_WIDTH ( 512 ),
        .g_VIDEO_FIFO_AWIDTH          ( 10 ) )
video_fifo_0(
        // Inputs
        .wclock_i      ( parallel_clk_i ),
        .wresetn_i     ( AND3_0_Y ),
        .wen_i         ( data_packer_0_data_valid_o ),
        .rclock_i      ( ddr_clock_i ),
        .rresetn_i     ( AND3_0_Y ),
        .ren_i         ( DDR_write_controller_0_read_fifo_o ),
        .wdata_i       ( data_packer_0_data_o ),
        // Outputs
        .wfull_o       (  ),
        .wafull_o      (  ),
        .rdata_rdy_o   (  ),
        .rempty_o      (  ),
        .raempty_o     (  ),
        .rhempty_o     (  ),
        .wdata_count_o (  ),
        .rdata_o       ( rdata_o_net_0 ),
        .rdata_count_o (  ) 
        );


endmodule
