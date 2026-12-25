/*****************************************************************************************************************************
--
--    File Name    : mipicsi2rxdecoderPF.v 

--    Description  : This is the top level module of MIPI CSI-2 interface.


-- Targeted device : MICROCHIP-SoC                     
-- Author          : India Solutions Team

-- SVN Revision Information:
-- SVN $Revision: TBD
-- SVN $Date: TBD
--
--
--
-- COPYRIGHT 2022 BY MICROCHIP 
-- THE INFORMATION CONTAINED IN THIS DOCUMENT IS SUBJECT TO LICENSING RESTRICTIONS 
-- FROM MICROCHIP CORP.  IF YOU ARE NOT IN POSSESSION OF WRITTEN AUTHORIZATION FROM 
-- MICROCHIP FOR USE OF THIS FILE, THEN THE FILE SHOULD BE IMMEDIATELY DESTROYED AND 
-- NO BACK-UP OF THE FILE SHOULD BE MADE. 
-- 

--******************************************************************************************************************************/

module mipicsi2rxdecoderPF 
#(
    parameter g_DATAWIDTH         = 8,     // Width of input/output data 
    parameter g_LANE_WIDTH        = 1,     // No of MIPI Lanes -->  1 indicates : 1 LANE,2: 2 LANES,4: 4 LANES,8: 8 LANES
    parameter g_NUM_OF_PIXELS     = 1,     // Number of pixels to output -->	1 indicates : 1Pixel,4: 4Pixels
    parameter g_INPUT_DATA_INVERT = 0,     // Choose to invert the incoming input data -- 1: implies invert the incoming data,// 0: do not invert the incoming data
    parameter g_FIFO_SIZE         = 12,    // Fifo Address width in Byte2pixel conversion module
    parameter g_NO_OF_VC          = 1,     // Virtual channel 1 : 1VC , 2: 2VC , 3: 3VC , 4: 4VC Enable upto 4 VCs
    parameter g_FORMAT			      = 0	     // 0= NAtive, 1= AXI4 Stream
  )
  (
    // Input Ports                    
    input                                      CAM_CLOCK_I,                // Clock from sensor (Byte Clock)
    input                                      PARALLEL_CLOCK_I,           // Pixel Clock
    input                                      RESET_N_I,                  // System Reset
    input [7 : 0]                              L0_HS_DATA_I,               // HS Image Data from Lane 0
    input [7 : 0]                              L1_HS_DATA_I,               // HS Image Data from Lane 1
    input [7 : 0]                              L2_HS_DATA_I,               // HS Image Data from Lane 2
    input [7 : 0]                              L3_HS_DATA_I,               // HS Image Data from Lane 3
    input [7 : 0]                              L4_HS_DATA_I,               // HS Image Data from Lane 4
    input [7 : 0]                              L5_HS_DATA_I,               // HS Image Data from Lane 5
    input [7 : 0]                              L6_HS_DATA_I,               // HS Image Data from Lane 6
    input [7 : 0]                              L7_HS_DATA_I,		           // HS Image Data from Lane 7	
    input                                      L0_LP_DATA_N_I,             // LP signals from Lane 0
    input                                      L1_LP_DATA_N_I,             // LP signals from Lane 1
    input                                      L2_LP_DATA_N_I,             // LP signals from Lane 2
    input                                      L3_LP_DATA_N_I,             // LP signals from Lane 3
    input                                      L4_LP_DATA_N_I,             // LP signals from Lane 4	
    input                                      L5_LP_DATA_N_I,             // LP signals from Lane 5
    input                                      L6_LP_DATA_N_I,             // LP signals from Lane 6
    input                                      L7_LP_DATA_N_I,	           // LP signals from Lane 7    				   
    input                                      L0_LP_DATA_I,               // LP signals from Lane 0
    input                                      L1_LP_DATA_I,               // LP signals from Lane 1
    input                                      L2_LP_DATA_I,               // LP signals from Lane 2
    input                                      L3_LP_DATA_I,               // LP signals from Lane 3
    input                                      L4_LP_DATA_I,               // LP signals from Lane 4
    input                                      L5_LP_DATA_I,               // LP signals from Lane 5
    input                                      L6_LP_DATA_I,               // LP signals from Lane 6
    input                                      L7_LP_DATA_I,               // LP signals from Lane 7

    // Output Ports
    output                                     FRAME_VALID_O,
    output                                     FRAME_START_O,
    output                                     FRAME_END_O,

    output                                     LINE_VALID_O,
    output                                     LINE_START_O,
    output                                     LINE_END_O,
    output [g_NUM_OF_PIXELS*g_DATAWIDTH-1 : 0] DATA_O,                     // Output Data VC0
	  output [1:0]                               VIRTUAL_CHANNEL_O,          // Virtual Channel Number (2-bits)
	  output [7:0]                               DATA_TYPE_O,                // MIPI Data Type
	  output                                     ECC_ERROR_O,                // MIPI Packet Error Correction Code(ECC) status
	  output                                     CRC_ERROR_O,                // MIPI Packet Error Correction Code(ECC) status
    output [15 : 0]                            WORD_COUNT_O,               // Output Horizontal Resolution in bytes
    output                                     EBD_VALID_O,                // Embedded data Valid
	  
    // AXI Stream out
    output [g_NUM_OF_PIXELS*g_DATAWIDTH-1 : 0] TDATA_O,                    // AXI Interface ports
	  output [g_DATAWIDTH/8 - 1 : 0]             TSTRB_O,
	  output [g_DATAWIDTH/8 - 1 : 0]             TKEEP_O,
	  output 									                   TVALID_O,
    output									                   TLAST_O,
    output [3 : 0]							               TUSER_O 
  );

  
//-------------------------------------------------
// Nets
//-------------------------------------------------
   wire	[g_NUM_OF_PIXELS*g_DATAWIDTH-1 : 0]	axi_data;
   wire										                  sof_axi;
   wire										                  frame_valid_axi;
   wire										                  line_valid_axi;

//-------------------------------------------------
// MIPI RXD Native
//-------------------------------------------------
generate if (g_FORMAT == 0)
   mipicsi2rxdecoderPF_native #(
						 // Parameters
						 .g_DATAWIDTH			    ( g_DATAWIDTH         ),
						 .g_LANE_WIDTH			  ( g_LANE_WIDTH        ),
						 .g_NUM_OF_PIXELS		  ( g_NUM_OF_PIXELS     ),
						 .g_INPUT_DATA_INVERT	( g_INPUT_DATA_INVERT ),
						 .g_FIFO_SIZE			    ( g_FIFO_SIZE         ),
             .g_NO_OF_VC          ( g_NO_OF_VC          )
   ) mipicsi2rxdecoderPF_native
						 (
						 // Input Ports
              .CAM_CLOCK_I       ( CAM_CLOCK_I       ),
              .PARALLEL_CLOCK_I  ( PARALLEL_CLOCK_I  ),
						  .RESET_N_I     	   ( RESET_N_I         ),
              .L0_HS_DATA_I      ( L0_HS_DATA_I      ),
              .L1_HS_DATA_I      ( L1_HS_DATA_I      ),
              .L2_HS_DATA_I      ( L2_HS_DATA_I      ),
              .L3_HS_DATA_I      ( L3_HS_DATA_I      ),
              .L4_HS_DATA_I      ( L4_HS_DATA_I      ),
              .L5_HS_DATA_I      ( L5_HS_DATA_I      ),
              .L6_HS_DATA_I      ( L6_HS_DATA_I      ),
              .L7_HS_DATA_I      ( L7_HS_DATA_I      ),
              .L0_LP_DATA_N_I    ( L0_LP_DATA_N_I    ),
              .L1_LP_DATA_N_I    ( L1_LP_DATA_N_I    ),
              .L2_LP_DATA_N_I    ( L2_LP_DATA_N_I    ),
              .L3_LP_DATA_N_I    ( L3_LP_DATA_N_I    ),
              .L4_LP_DATA_N_I    ( L4_LP_DATA_N_I    ),
              .L5_LP_DATA_N_I    ( L5_LP_DATA_N_I    ),
              .L6_LP_DATA_N_I    ( L6_LP_DATA_N_I    ),
              .L7_LP_DATA_N_I    ( L7_LP_DATA_N_I    ),
              .L0_LP_DATA_I      ( L0_LP_DATA_I      ),
						  // Output Ports
              .EBD_VALID_O       ( EBD_VALID_O       ),
              .FRAME_VALID_O     ( FRAME_VALID_O     ),
              .FRAME_START_O     ( FRAME_START_O     ),
              .FRAME_END_O       ( FRAME_END_O       ),
              .LINE_VALID_O      ( LINE_VALID_O      ),
              .LINE_START_O      ( LINE_START_O      ),
              .LINE_END_O        ( LINE_END_O        ),
						  .DATA_O            ( DATA_O            ),
              .VIRTUAL_CHANNEL_O ( VIRTUAL_CHANNEL_O ),
              .DATA_TYPE_O       ( DATA_TYPE_O       ),
              .ECC_ERROR_O       ( ECC_ERROR_O       ),
              .CRC_ERROR_O       ( CRC_ERROR_O       ),
              .WORD_COUNT_O      ( WORD_COUNT_O      )
						  );
endgenerate   

//-------------------------------------------------
// MIPI RXD AXI Stream
//-------------------------------------------------
generate if (g_FORMAT == 1)
mipicsi2rxdecoderPF_native #(
						 // Parameters
						 .g_DATAWIDTH			    ( g_DATAWIDTH         ),
						 .g_LANE_WIDTH			  ( g_LANE_WIDTH        ),
						 .g_NUM_OF_PIXELS		  ( g_NUM_OF_PIXELS     ),
						 .g_INPUT_DATA_INVERT	( g_INPUT_DATA_INVERT ),
						 .g_FIFO_SIZE			    ( g_FIFO_SIZE         ),
             .g_NO_OF_VC          ( g_NO_OF_VC          )
						 ) mipicsi2rxdecoderPF_AXI
						 (
						 // Input Ports
              .CAM_CLOCK_I       ( CAM_CLOCK_I       ),
              .PARALLEL_CLOCK_I  ( PARALLEL_CLOCK_I  ),
						  .RESET_N_I     	   ( RESET_N_I         ),
              .L0_HS_DATA_I      ( L0_HS_DATA_I      ),
              .L1_HS_DATA_I      ( L1_HS_DATA_I      ),
              .L2_HS_DATA_I      ( L2_HS_DATA_I      ),
              .L3_HS_DATA_I      ( L3_HS_DATA_I      ),
              .L4_HS_DATA_I      ( L4_HS_DATA_I      ),
              .L5_HS_DATA_I      ( L5_HS_DATA_I      ),
              .L6_HS_DATA_I      ( L6_HS_DATA_I      ),
              .L7_HS_DATA_I      ( L7_HS_DATA_I      ),
              .L0_LP_DATA_N_I    ( L0_LP_DATA_N_I    ),
              .L1_LP_DATA_N_I    ( L1_LP_DATA_N_I    ),
              .L2_LP_DATA_N_I    ( L2_LP_DATA_N_I    ),
              .L3_LP_DATA_N_I    ( L3_LP_DATA_N_I    ),
              .L4_LP_DATA_N_I    ( L4_LP_DATA_N_I    ),
              .L5_LP_DATA_N_I    ( L5_LP_DATA_N_I    ),
              .L6_LP_DATA_N_I    ( L6_LP_DATA_N_I    ),
              .L7_LP_DATA_N_I    ( L7_LP_DATA_N_I    ),
              .L0_LP_DATA_I      ( L0_LP_DATA_I      ),
						  // Output Ports
              .EBD_VALID_O       ( EBD_VALID_O       ),
              .FRAME_VALID_O     ( frame_valid_axi   ),
              .FRAME_START_O     ( sof_axi           ),
              .FRAME_END_O       ( frame_end_o       ),
              .LINE_VALID_O      ( line_valid_axi    ),
              .LINE_START_O      ( line_start_o      ),
              .LINE_END_O        ( LINE_END_O        ),
						  .DATA_O            ( axi_data          ),
              .VIRTUAL_CHANNEL_O ( VIRTUAL_CHANNEL_O ),
              .DATA_TYPE_O       ( DATA_TYPE_O       ),
              .ECC_ERROR_O       ( ECC_ERROR_O       ),
              .CRC_ERROR_O       ( CRC_ERROR_O       ),
              .WORD_COUNT_O      ( WORD_COUNT_O      )
						  );
endgenerate

generate if (g_FORMAT == 1)					
	AXI4S_INITIATOR_MIPIRX #(
						// Parameters
						.g_DATAWIDTH		  ( g_DATAWIDTH     ),
						.g_NUM_OF_PIXELS	( g_NUM_OF_PIXELS )
						) AXI4S_INIT_MIPIRX_0
						(
						//Input Ports
						.CLOCK_I		    ( PARALLEL_CLOCK_I ),
						.RESET_n_I	    ( RESET_N_I        ),
						.DATA_I			    ( axi_data         ),
						.DATA_VALID_I	  ( line_valid_axi   ),
						.EOF_I			    ( sof_axi          ),
						.FRAME_VALID_I	( frame_valid_axi  ),
						//Output Ports
						.TDATA_O        ( TDATA_O          ),
						.TSTRB_O        ( TSTRB_O          ),
						.TKEEP_O        ( TKEEP_O          ), 
						.TVALID_O       ( TVALID_O         ),
            .TLAST_O        ( TLAST_O          ),
            .TUSER_O        ( TUSER_O          )
						);
endgenerate
endmodule/*****************************************************************************************************************************
--
--    File Name    : mipicsi2rxdecoderPF_native.v 

--    Description  : This is the top level native module of MIPI CSI-2 interface.


-- Targeted device : MICROCHIP-SoC                     
-- Author          : India Solutions Team

-- SVN Revision Information:
-- SVN $Revision: TBD
-- SVN $Date: TBD
--
--
--
-- COPYRIGHT 2022 BY MICROCHIP 
-- THE INFORMATION CONTAINED IN THIS DOCUMENT IS SUBJECT TO LICENSING RESTRICTIONS 
-- FROM MICROCHIP CORP.  IF YOU ARE NOT IN POSSESSION OF WRITTEN AUTHORIZATION FROM 
-- MICROCHIP FOR USE OF THIS FILE, THEN THE FILE SHOULD BE IMMEDIATELY DESTROYED AND 
-- NO BACK-UP OF THE FILE SHOULD BE MADE. 
-- 

--******************************************************************************************************************************/

module mipicsi2rxdecoderPF_native 
#(
    parameter g_DATAWIDTH         = 8,    // Width of input/output data 
    parameter g_LANE_WIDTH        = 1,    // No of MIPI Lanes -->  1 indicates : 1 LANE,2: 2 LANES,4: 4 LANES,8: 8 LANES
    parameter g_NUM_OF_PIXELS     = 1,    // Number of pixels to output -->	1 indicates : 1Pixel,4: 4Pixels
    parameter g_INPUT_DATA_INVERT = 0,    // Choose to invert the incoming input data -- 1: implies invert the incoming data,// 0: do not invert the incoming data
    parameter g_FIFO_SIZE         = 12,   // Fifo Address width in Byte2pixel conversion module
    parameter g_NO_OF_VC          = 1     // Virtual channel 1 : 1VC , 2: 2VC , 3: 3VC , 4: 4VC Enable upto 4 VCs
  )
  (
    // Input Ports                    
    input                                      CAM_CLOCK_I,                // Clock from sensor (Byte Clock)
    input                                      PARALLEL_CLOCK_I,           // Pixel Clock
    input                                      RESET_N_I,                  // System Reset
    input [7 : 0]                              L0_HS_DATA_I,               // HS Image Data from Lane 0
    input [7 : 0]                              L1_HS_DATA_I,               // HS Image Data from Lane 1
    input [7 : 0]                              L2_HS_DATA_I,               // HS Image Data from Lane 2
    input [7 : 0]                              L3_HS_DATA_I,               // HS Image Data from Lane 3
    input [7 : 0]                              L4_HS_DATA_I,               // HS Image Data from Lane 4
    input [7 : 0]                              L5_HS_DATA_I,               // HS Image Data from Lane 5
    input [7 : 0]                              L6_HS_DATA_I,               // HS Image Data from Lane 6
    input [7 : 0]                              L7_HS_DATA_I,		           // HS Image Data from Lane 7	
    input                                      L0_LP_DATA_N_I,             // LP signals from Lane 0
    input                                      L1_LP_DATA_N_I,             // LP signals from Lane 1
    input                                      L2_LP_DATA_N_I,             // LP signals from Lane 2
    input                                      L3_LP_DATA_N_I,             // LP signals from Lane 3
    input                                      L4_LP_DATA_N_I,             // LP signals from Lane 4	
    input                                      L5_LP_DATA_N_I,             // LP signals from Lane 5
    input                                      L6_LP_DATA_N_I,             // LP signals from Lane 6
    input                                      L7_LP_DATA_N_I,	           // LP signals from Lane 7    				   
    input                                      L0_LP_DATA_I,               // LP signals from Lane 0
    input                                      L1_LP_DATA_I,               // LP signals from Lane 1
    input                                      L2_LP_DATA_I,               // LP signals from Lane 2
    input                                      L3_LP_DATA_I,               // LP signals from Lane 3
    input                                      L4_LP_DATA_I,               // LP signals from Lane 4
    input                                      L5_LP_DATA_I,               // LP signals from Lane 5
    input                                      L6_LP_DATA_I,               // LP signals from Lane 6
    input                                      L7_LP_DATA_I,               // LP signals from Lane 7

    // Output Ports
    output                                     FRAME_VALID_O,
    output                                     FRAME_START_O,
    output                                     FRAME_END_O,

    output                                     LINE_VALID_O,
    output                                     LINE_START_O,
    output                                     LINE_END_O,
    output [g_NUM_OF_PIXELS*g_DATAWIDTH-1 : 0] DATA_O,                     // Output Data VC0
	  output [1:0]                               VIRTUAL_CHANNEL_O,          // Virtual Channel Number (2-bits)
	  output [7:0]                               DATA_TYPE_O,                // MIPI Data Type
	  output                                     ECC_ERROR_O,                // MIPI Packet Error Correction Code(ECC) status
	  output                                     CRC_ERROR_O,                // MIPI Packet Error Correction Code(ECC) status
    output [15 : 0]                            WORD_COUNT_O,               // Output Horizontal Resolution in bytes
    output                                     EBD_VALID_O                 // Embedded data Valid

  );
   
 // ----------------------------------------------
 // Nets Declaration
 // ----------------------------------------------
 
  wire [7 : 0]                             embsync_detect_0_L0_DATA_O;
  wire [7 : 0]                             embsync_detect_0_L1_DATA_O;
  wire [7 : 0]                             embsync_detect_0_L2_DATA_O;
  wire [7 : 0]                             embsync_detect_0_L3_DATA_O;
  wire [7 : 0]                             embsync_detect_0_L4_DATA_O;
  wire [7 : 0]                             embsync_detect_0_L5_DATA_O;
  wire [7 : 0]                             embsync_detect_0_L6_DATA_O;
  wire [7 : 0]                             embsync_detect_0_L7_DATA_O;
  wire                                     start_of_pckt_w;
  wire                                     FRAME_VALID_VC0_O;          // Image Active frame pulse
  wire                                     FRAME_START_VC0_O;          // Image Frame start pulse 
  wire                                     FRAME_END_VC0_O;            // Image Frame End pulse
  wire                                     LINE_VALID_VC0_O;           // Image data pixel Valid
  wire                                     LINE_START_VC0_O;           // Image Line start pulse
  wire                                     LINE_END_VC0_O;             // Image Line End pulse
  wire [g_NUM_OF_PIXELS*g_DATAWIDTH-1 : 0] DATA_VC0_O;                 // Output Data VC0

  wire                                     FRAME_VALID_VC1_O;          // Image Active frame pulse
  wire                                     FRAME_START_VC1_O;          // Image Frame start pulse 
  wire                                     FRAME_END_VC1_O;            // Image Frame End pulse
  wire                                     LINE_VALID_VC1_O;           // Image data pixel Valid
  wire                                     LINE_START_VC1_O;           // Image Line start pulse
  wire                                     LINE_END_VC1_O;             // Image Line End pulse
  wire [g_NUM_OF_PIXELS*g_DATAWIDTH-1 : 0] DATA_VC1_O;                 // Output Data VC1

  wire                                     FRAME_VALID_VC2_O;          // Image Active frame pulse
  wire                                     FRAME_START_VC2_O;          // Image Frame start pulse 
  wire                                     FRAME_END_VC2_O;            // Image Frame End pulse
  wire                                     LINE_VALID_VC2_O;           // Image data pixel Valid
  wire                                     LINE_START_VC2_O;           // Image Line start pulse
  wire                                     LINE_END_VC2_O;             // Image Line End pulse
  wire [g_NUM_OF_PIXELS*g_DATAWIDTH-1 : 0] DATA_VC2_O;                 // Output Data VC2

  wire                                     FRAME_VALID_VC3_O;          // Image Active frame pulse
  wire                                     FRAME_START_VC3_O;          // Image Frame start pulse 
  wire                                     FRAME_END_VC3_O;            // Image Frame End pulse
  wire                                     LINE_VALID_VC3_O;           // Image data pixel Valid
  wire                                     LINE_START_VC3_O;           // Image Line start pulse
  wire                                     LINE_END_VC3_O;             // Image Line End pulse
  wire [g_NUM_OF_PIXELS*g_DATAWIDTH-1 : 0] DATA_VC3_O;                 // Output Data VC3

  wire                                     line_valid_sel_VC1;
  wire                                     line_valid_sel_VC2;
  wire                                     line_valid_sel_VC3;
  wire [7:0]                               data_type_w;

 // ----------------------------------------------
 // Output Assignment 
 // ----------------------------------------------
 assign DATA_TYPE_O        = data_type_w;
 assign line_valid_sel_VC1 = (g_NO_OF_VC == 1) ? 1'b0 : (LINE_VALID_VC1_O ); // logic : (Line_valid_vc1 && 0) for vc==1 ; (Line_valid_vc1 && 1) for vc==2 
 assign line_valid_sel_VC2 = (g_NO_OF_VC <= 2) ? 1'b0 : (LINE_VALID_VC2_O ); // logic : (Line_valid_vc1 && 0) for vc==1 ; (Line_valid_vc1 && 1) for vc==2 
 assign line_valid_sel_VC3 = (g_NO_OF_VC <= 3) ? 1'b0 : (LINE_VALID_VC3_O ); // logic : (Line_valid_vc1 && 0) for vc==1 ; (Line_valid_vc1 && 1) for vc==2 

 assign FRAME_VALID_O  = FRAME_VALID_VC0_O | FRAME_VALID_VC1_O | FRAME_VALID_VC2_O | FRAME_VALID_VC3_O;
 assign FRAME_START_O  = FRAME_START_VC0_O;
 assign FRAME_END_O    = (g_NO_OF_VC == 4) ? FRAME_END_VC3_O :
                         (g_NO_OF_VC == 3) ? FRAME_END_VC2_O :
                         (g_NO_OF_VC == 2) ? FRAME_END_VC1_O :
                         (g_NO_OF_VC == 1) ? FRAME_END_VC0_O : 1'b0;

 assign LINE_VALID_O   = (data_type_w == 'h12) ? 1'b0 : (LINE_VALID_VC0_O  | line_valid_sel_VC1 | line_valid_sel_VC2 | line_valid_sel_VC3); 
 assign LINE_START_O   = (g_NO_OF_VC == 4) ? LINE_START_VC0_O | LINE_START_VC1_O | LINE_START_VC2_O | LINE_START_VC3_O:
                         (g_NO_OF_VC == 3) ? LINE_START_VC0_O | LINE_START_VC1_O | LINE_START_VC2_O :
                         (g_NO_OF_VC == 2) ? LINE_START_VC0_O | LINE_START_VC1_O :
                         (g_NO_OF_VC == 1) ? LINE_START_VC0_O : 0;
 
 assign LINE_END_O   = (g_NO_OF_VC == 4) ? LINE_END_VC0_O | LINE_END_VC1_O | LINE_END_VC2_O | LINE_END_VC3_O:
                       (g_NO_OF_VC == 3) ? LINE_END_VC0_O | LINE_END_VC1_O | LINE_END_VC2_O :
                       (g_NO_OF_VC == 2) ? LINE_END_VC0_O | LINE_END_VC1_O :
                       (g_NO_OF_VC == 1) ? LINE_END_VC0_O : 0;

 assign DATA_O         = LINE_VALID_VC0_O   ? DATA_VC0_O : 
                         line_valid_sel_VC1 ? DATA_VC1_O : 
                         line_valid_sel_VC2 ? DATA_VC2_O : 
                         line_valid_sel_VC3 ? DATA_VC3_O : 0;

 assign EBD_VALID_O    = (data_type_w == 'h12) ?  (LINE_VALID_VC0_O  | line_valid_sel_VC1 | line_valid_sel_VC2 | line_valid_sel_VC3) : 1'b0;

 // ----------------------------------------------
 // Embsync_detect Module Instantiation
 // ----------------------------------------------
 
mipi_csi2_rx_embsync_detect  #(
  // Parameters
   .g_LANE_WIDTH ( g_LANE_WIDTH )
  ) embsync_detect_0
  (
   // Input Ports
   .RESET_N_I      ( RESET_N_I                  ),
   .CLOCK_I        ( CAM_CLOCK_I                ),
   .L0_DATA_I      ( L0_HS_DATA_I               ),
   .L1_DATA_I      ( L1_HS_DATA_I               ),
   .L2_DATA_I      ( L2_HS_DATA_I               ),
   .L3_DATA_I      ( L3_HS_DATA_I               ),
   .L4_DATA_I      ( L4_HS_DATA_I               ),
   .L5_DATA_I      ( L5_HS_DATA_I               ),
   .L6_DATA_I      ( L6_HS_DATA_I               ),
   .L7_DATA_I      ( L7_HS_DATA_I               ),
   .L0_LP_DATA_N_I ( L0_LP_DATA_N_I             ),
   .L1_LP_DATA_N_I ( L1_LP_DATA_N_I             ),
   .L2_LP_DATA_N_I ( L2_LP_DATA_N_I             ),
   .L3_LP_DATA_N_I ( L3_LP_DATA_N_I             ),
   .L4_LP_DATA_N_I ( L4_LP_DATA_N_I             ),
   .L5_LP_DATA_N_I ( L5_LP_DATA_N_I             ),
   .L6_LP_DATA_N_I ( L6_LP_DATA_N_I             ),
   .L7_LP_DATA_N_I ( L7_LP_DATA_N_I             ),
   // Output Ports
   .L0_DATA_O      ( embsync_detect_0_L0_DATA_O ),
   .L1_DATA_O      ( embsync_detect_0_L1_DATA_O ),
   .L2_DATA_O      ( embsync_detect_0_L2_DATA_O ),
   .L3_DATA_O      ( embsync_detect_0_L3_DATA_O ),
   .L4_DATA_O      ( embsync_detect_0_L4_DATA_O ),
   .L5_DATA_O      ( embsync_detect_0_L5_DATA_O ),
   .L6_DATA_O      ( embsync_detect_0_L6_DATA_O ),
   .L7_DATA_O      ( embsync_detect_0_L7_DATA_O ),
   .start_of_pckt  ( start_of_pckt_w            )
  );

 // ----------------------------------------------
 // MIPI_CSI2_rxdecoder Module Instantiation
 // ----------------------------------------------

mipi_csi2_rxdecoder  #(
  // Parameters
   .g_DATAWIDTH         ( g_DATAWIDTH         ), 
   .g_INPUT_DATA_INVERT ( g_INPUT_DATA_INVERT ), 
   .g_LANE_WIDTH        ( g_LANE_WIDTH        ), 
   .g_NUM_OF_PIXELS     ( g_NUM_OF_PIXELS     ),
   .g_FIFO_SIZE         ( g_FIFO_SIZE         ), 
   .g_NO_OF_VC          ( g_NO_OF_VC          ) 
  ) mipi_csi2_rxdecoder_0
  (
     // Input Ports
     .CAM_CLOCK_I         ( CAM_CLOCK_I                ),
     .READ_CLOCK_I        ( PARALLEL_CLOCK_I           ),
     .RESET_n_I           ( RESET_N_I                  ),
     .ChannelA_i          ( embsync_detect_0_L0_DATA_O ),
     .ChannelB_i          ( embsync_detect_0_L1_DATA_O ),
     .ChannelC_i          ( embsync_detect_0_L2_DATA_O ),
     .ChannelD_i          ( embsync_detect_0_L3_DATA_O ),
     .ChannelE_i          ( embsync_detect_0_L4_DATA_O ),
	   .ChannelF_i          ( embsync_detect_0_L5_DATA_O ),
	   .ChannelG_i          ( embsync_detect_0_L6_DATA_O ),
	   .ChannelH_i          ( embsync_detect_0_L7_DATA_O ),
     .start_of_pckt_i     ( start_of_pckt_w            ),
     // Output Ports
     .data_type_o         ( data_type_w                ),
     .virtual_channel_o   ( VIRTUAL_CHANNEL_O          ),
     .ecc_error_o         ( ECC_ERROR_O                ),
     .crc_error_o         ( CRC_ERROR_O                ),
     .word_count_o        ( WORD_COUNT_O               ),
     .frame_start_VC0_o   ( FRAME_START_VC0_O          ),
     .frame_end_VC0_o     ( FRAME_END_VC0_O            ),
     .frame_valid_VC0_o   ( FRAME_VALID_VC0_O          ),
     .line_start_VC0_o    ( LINE_START_VC0_O           ),
     .line_end_VC0_o      ( LINE_END_VC0_O             ),
     .line_valid_VC0_o    ( LINE_VALID_VC0_O           ),
     .data_out_VC0        ( DATA_VC0_O                 ),
     .frame_start_VC1_o   ( FRAME_START_VC1_O          ),
     .frame_end_VC1_o     ( FRAME_END_VC1_O            ),
     .frame_valid_VC1_o   ( FRAME_VALID_VC1_O          ),
     .line_start_VC1_o    ( LINE_START_VC1_O           ),
     .line_end_VC1_o      ( LINE_END_VC1_O             ),
     .line_valid_VC1_o    ( LINE_VALID_VC1_O           ),
     .data_out_VC1        ( DATA_VC1_O                 ),
     .frame_start_VC2_o   ( FRAME_START_VC2_O          ),
     .frame_end_VC2_o     ( FRAME_END_VC2_O            ),
     .frame_valid_VC2_o   ( FRAME_VALID_VC2_O          ),
     .line_start_VC2_o    ( LINE_START_VC2_O           ),
     .line_end_VC2_o      ( LINE_END_VC2_O             ),
     .line_valid_VC2_o    ( LINE_VALID_VC2_O           ),
     .data_out_VC2        ( DATA_VC2_O                 ),
     .frame_start_VC3_o   ( FRAME_START_VC3_O          ),
     .frame_end_VC3_o     ( FRAME_END_VC3_O            ),
     .frame_valid_VC3_o   ( FRAME_VALID_VC3_O          ),
     .line_start_VC3_o    ( LINE_START_VC3_O           ),
     .line_end_VC3_o      ( LINE_END_VC3_O             ),
     .line_valid_VC3_o    ( LINE_VALID_VC3_O           ),
     .data_out_VC3        ( DATA_VC3_O                 ),
     .frame_number_VC0_o  (                            ),
     .frame_number_VC1_o  (                            ),
     .frame_number_VC2_o  (                            ),
     .frame_number_VC3_o  (                            )
  );
endmodule/*****************************************************************************************************************************
--
--    File Name    : mipi_csi2_rx_embsync_detect.v 

--    Description  : This module implements detection of MIPI Sync code received from Sensor.


-- Targeted device : MICROCHIP-SoC                     
-- Author          : India Solutions Team

-- SVN Revision Information:
-- SVN $Revision: TBD
-- SVN $Date: TBD
--
--
--
-- COPYRIGHT 2018 BY MICROCHIP 
-- THE INFORMATION CONTAINED IN THIS DOCUMENT IS SUBJECT TO LICENSING RESTRICTIONS 
-- FROM MICROCHIP CORP.  IF YOU ARE NOT IN POSSESSION OF WRITTEN AUTHORIZATION FROM 
-- MICROCHIP FOR USE OF THIS FILE, THEN THE FILE SHOULD BE IMMEDIATELY DESTROYED AND 
-- NO BACK-UP OF THE FILE SHOULD BE MADE. 
-- 

--******************************************************************************************************************************/
module mipi_csi2_rx_embsync_detect  
	#(
    parameter g_LANE_WIDTH = 1                 // 1 --> 1 LANE , 2 --> 2 LANES , 4 --> 4 LANES , 8 --> 8 LANES
   ) 
   ( 
    // Input Ports
      input                RESET_N_I,          // System Reset
      input                CLOCK_I,            // Clock from Sensor   
      input  [ 7 : 0 ]     L0_DATA_I,          // HS Image Data from Lane 0
      input  [ 7 : 0 ]     L1_DATA_I,          // HS Image Data from Lane 1
      input  [ 7 : 0 ]     L2_DATA_I,          // HS Image Data from Lane 2
      input  [ 7 : 0 ]     L3_DATA_I,          // HS Image Data from Lane 3
      input  [ 7 : 0 ]     L4_DATA_I,          // HS Image Data from Lane 4
      input  [ 7 : 0 ]     L5_DATA_I,          // HS Image Data from Lane 5
      input  [ 7 : 0 ]     L6_DATA_I,          // HS Image Data from Lane 6
      input  [ 7 : 0 ]     L7_DATA_I,	         // HS Image Data from Lane 7
      input                L0_LP_DATA_N_I,     // LP signals from Lane 0
      input                L1_LP_DATA_N_I,     // LP signals from Lane 1
      input                L2_LP_DATA_N_I,     // LP signals from Lane 2
      input                L3_LP_DATA_N_I,     // LP signals from Lane 3
      input                L4_LP_DATA_N_I,     // LP signals from Lane 4
      input                L5_LP_DATA_N_I,     // LP signals from Lane 5
      input                L6_LP_DATA_N_I,     // LP signals from Lane 6
      input                L7_LP_DATA_N_I,		 // LP signals from Lane 7
    // Output Ports		  
      output     [ 7 : 0 ] L0_DATA_O,          // Byte Data from Lane 0 after alignment to SYNC Word
      output     [ 7 : 0 ] L1_DATA_O,          // Byte Data from Lane 1 after alignment to SYNC Word
      output     [ 7 : 0 ] L2_DATA_O,          // Byte Data from Lane 2 after alignment to SYNC Word
      output     [ 7 : 0 ] L3_DATA_O,          // Byte Data from Lane 3 after alignment to SYNC Word
      output     [ 7 : 0 ] L4_DATA_O,          // Byte Data from Lane 4 after alignment to SYNC Word
      output     [ 7 : 0 ] L5_DATA_O,          // Byte Data from Lane 5 after alignment to SYNC Word
      output     [ 7 : 0 ] L6_DATA_O,          // Byte Data from Lane 6 after alignment to SYNC Word
      output     [ 7 : 0 ] L7_DATA_O,          // Byte Data from Lane 7 after alignment to SYNC Word
      output reg           start_of_pckt       // Start of packet(Header) 
	);

  //--------------------------------------------------------------------
  // Parameters declaration
  //--------------------------------------------------------------------
  parameter ST_IDLE   = 3'd0;
  parameter ST_WAIT   = 3'd1;
  parameter ST_WCNT0  = 3'd2;
  parameter ST_WCNT1  = 3'd3;
  parameter ST_ACTIVE = 3'd4;
  
  // Lane - 0 SYNC states 
  parameter ST_IDLE0 = 2'd0;
  parameter ST_WAIT0 = 2'd1;
  parameter ST_RUN0  = 2'd2;

  // Lane - 1 SYNC states
  parameter ST_IDLE1 = 2'd0;
  parameter ST_WAIT1 = 2'd1;
  parameter ST_RUN1  = 2'd2;

  // Lane - 2 SYNC states 
  parameter ST_IDLE2 = 2'd0;
  parameter ST_WAIT2 = 2'd1;
  parameter ST_RUN2  = 2'd2;

  // Lane - 3 SYNC states 
  parameter ST_IDLE3 = 2'd0;
  parameter ST_WAIT3 = 2'd1;
  parameter ST_RUN3  = 2'd2;

  // Lane - 4 SYNC states 
  parameter ST_IDLE4 = 2'd0;
  parameter ST_WAIT4 = 2'd1;
  parameter ST_RUN4  = 2'd2;

  // Lane - 5 SYNC states 
  parameter ST_IDLE5 = 2'd0;
  parameter ST_WAIT5 = 2'd1;
  parameter ST_RUN5  = 2'd2;

  // Lane - 6 SYNC states  
  parameter ST_IDLE6 = 2'd0;
  parameter ST_WAIT6 = 2'd1;
  parameter ST_RUN6  = 2'd2;

  // Lane - 7 SYNC states 
  parameter ST_IDLE7 = 2'd0;
  parameter ST_WAIT7 = 2'd1;
  parameter ST_RUN7  = 2'd2;

  //--------------------------------------------------------------------
  // Nets and Register declarations
  //--------------------------------------------------------------------
  reg [1:0]  state_0;
  reg [1:0]  state_1;
  reg [1:0]  state_2;
  reg [1:0]  state_3;
  reg [1:0]  state_4;
  reg [1:0]  state_5;
  reg [1:0]  state_6;
  reg [1:0]  state_7;
  reg [2 :0] state_enb;
  reg [16:0] word_counter;
  reg [15:0] word_cnt_detect;
  reg        enable;
  reg        end_of_pckt;
  reg        sync_start0;
  reg        sync_start1;
  reg        sync_start2;
  reg        sync_start3;
  reg        sync_start4;
  reg        sync_start5;
  reg        sync_start6;
  reg        sync_start7;
  reg [7:0]  L0_data_in_reg0;
  reg [7:0]  L1_data_in_reg0;
  reg [7:0]  L2_data_in_reg0;
  reg [7:0]  L3_data_in_reg0;
	reg [7:0]  L4_data_in_reg0;
  reg [7:0]  L5_data_in_reg0;
  reg [7:0]  L6_data_in_reg0;
  reg [7:0]  L7_data_in_reg0;
  reg [7:0]  L0_data_in_reg1;
  reg [7:0]  L1_data_in_reg1;
  reg [7:0]  L2_data_in_reg1;
  reg [7:0]  L3_data_in_reg1;
	reg [7:0]  L4_data_in_reg1;
  reg [7:0]  L5_data_in_reg1;
  reg [7:0]  L6_data_in_reg1;
  reg [7:0]  L7_data_in_reg1;
  reg [7:0]  L0_data_in_reg2;
  reg [7:0]  L1_data_in_reg2;
  reg [7:0]  L2_data_in_reg2;
  reg [7:0]  L3_data_in_reg2;
	reg [7:0]  L4_data_in_reg2;
  reg [7:0]  L5_data_in_reg2;
  reg [7:0]  L6_data_in_reg2;
  reg [7:0]  L7_data_in_reg2;
  reg [7:0]  L0_data_in_reg3;
  reg [7:0]  L1_data_in_reg3;
  reg [7:0]  L2_data_in_reg3;
  reg [7:0]  L3_data_in_reg3;
	reg [7:0]  L4_data_in_reg3;
  reg [7:0]  L5_data_in_reg3;
  reg [7:0]  L6_data_in_reg3;
  reg [7:0]  L7_data_in_reg3;
  reg [7:0]  L0_data_in_reg4;
  reg [7:0]  L1_data_in_reg4;
  reg [7:0]  L2_data_in_reg4;
  reg [7:0]  L3_data_in_reg4;
	reg [7:0]  L4_data_in_reg4;
  reg [7:0]  L5_data_in_reg4;
  reg [7:0]  L6_data_in_reg4;
  reg [7:0]  L7_data_in_reg4;	 
  reg [7:0]  L0_data_in_reg5;
  reg [7:0]  L1_data_in_reg5;
  reg [7:0]  L2_data_in_reg5;
  reg [7:0]  L3_data_in_reg5;
	reg [7:0]  L4_data_in_reg5;
  reg [7:0]  L5_data_in_reg5;
  reg [7:0]  L6_data_in_reg5;
  reg [7:0]  L7_data_in_reg5;
  reg [7:0]  L0_data_in_reg6;
  reg [7:0]  L1_data_in_reg6;
  reg [7:0]  L2_data_in_reg6;
  reg [7:0]  L3_data_in_reg6;
	reg [7:0]  L4_data_in_reg6;
  reg [7:0]  L5_data_in_reg6;
  reg [7:0]  L6_data_in_reg6;
  reg [7:0]  L7_data_in_reg6;
  reg [2:0]  L0_bit_adjust;
  reg [2:0]  L1_bit_adjust;
  reg [2:0]  L2_bit_adjust;
  reg [2:0]  L3_bit_adjust;
  reg [2:0]  L4_bit_adjust;
  reg [2:0]  L5_bit_adjust;
  reg [2:0]  L6_bit_adjust;
  reg [2:0]  L7_bit_adjust;
  reg [7:0]  L0_data_out;
  reg [7:0]  L1_data_out;
  reg [7:0]  L2_data_out;
  reg [7:0]  L3_data_out;
	reg [7:0]  L4_data_out;
  reg [7:0]  L5_data_out;
  reg [7:0]  L6_data_out;
  reg [7:0]  L7_data_out;
  reg        L0_sync_detect;
  reg        L1_sync_detect;
  reg        L2_sync_detect;
  reg        L3_sync_detect;
	reg        L4_sync_detect;
  reg        L5_sync_detect;
  reg        L6_sync_detect;
  reg        L7_sync_detect;
  reg [7:0]  q_in0_0, q_in0_1, q_in0_2, q_in0_3, q_in0_4, q_in0_5, q_in0_6, q_in0_7;
  reg [7:0]  q_in1_0, q_in1_1, q_in1_2, q_in1_3, q_in1_4, q_in1_5, q_in1_6, q_in1_7;
  reg [7:0]  q_in2_0, q_in2_1, q_in2_2, q_in2_3, q_in2_4, q_in2_5, q_in2_6, q_in2_7;
  reg [7:0]  q_in3_0, q_in3_1, q_in3_2, q_in3_3, q_in3_4, q_in3_5, q_in3_6, q_in3_7;
  reg [7:0]  q_in4_0, q_in4_1, q_in4_2, q_in4_3, q_in4_4, q_in4_5, q_in4_6, q_in4_7;
  reg [7:0]  q_in5_0, q_in5_1, q_in5_2, q_in5_3, q_in5_4, q_in5_5, q_in5_6, q_in5_7;
  reg [7:0]  q_in6_0, q_in6_1, q_in6_2, q_in6_3, q_in6_4, q_in6_5, q_in6_6, q_in6_7;
  reg [7:0]  q_in7_0, q_in7_1, q_in7_2, q_in7_3, q_in7_4, q_in7_5, q_in7_6, q_in7_7;
  reg        sync0, sync1, sync2, sync3, sync4, sync5, sync6, sync7;
  reg        sync0_reg, sync1_reg, sync2_reg, sync3_reg;
  reg        sync4_reg, sync5_reg, sync6_reg, sync7_reg;
  reg        sync_detect_all_lanes;
  reg [10:0] q_sync_detect_all_lanes;
  reg [15:0] L0_LP_DATA_N_reg;
  reg [15:0] L1_LP_DATA_N_reg;
  reg [15:0] L2_LP_DATA_N_reg;
  reg [15:0] L3_LP_DATA_N_reg;
  reg [15:0] L4_LP_DATA_N_reg;
  reg [15:0] L5_LP_DATA_N_reg;
  reg [15:0] L6_LP_DATA_N_reg;
  reg [15:0] L7_LP_DATA_N_reg;
  reg        rstn_packet_reg;

  wire [7:0]  L0_data_out_r;
  wire [7:0]  L1_data_out_r;
  wire [7:0]  L2_data_out_r;
  wire [7:0]  L3_data_out_r;
	wire [7:0]  L4_data_out_r;
  wire [7:0]  L5_data_out_r;
  wire [7:0]  L6_data_out_r;
  wire [7:0]  L7_data_out_r;       // reversal
  wire        rstn_IN_POST_INV0_0; // Internal reset
  wire        rstn_IN_POST_INV1_0;
  wire        rstn_IN_POST_INV2_0;
  wire        rstn_IN_POST_INV3_0;
  wire        rstn_IN_POST_INV4_0;
  wire        rstn_IN_POST_INV5_0;
  wire        rstn_IN_POST_INV6_0;
  wire        rstn_IN_POST_INV7_0;
  wire        rstn_packet;
  wire        LP_start;
  wire        LP_valid;
  reg         L0_LP_DATA_N_q;
  reg         LP_valid_q;


//-------------------------------------------------------------------------------
// Continuous Assignments
//-------------------------------------------------------------------------------

assign rstn_IN_POST_INV0_0 = ! (L0_LP_DATA_N_reg[7] && L0_LP_DATA_N_I); // Internal Reset
assign rstn_IN_POST_INV1_0 = ! (L1_LP_DATA_N_reg[7] && L1_LP_DATA_N_I);
assign rstn_IN_POST_INV2_0 = ! (L2_LP_DATA_N_reg[7] && L2_LP_DATA_N_I);
assign rstn_IN_POST_INV3_0 = ! (L3_LP_DATA_N_reg[7] && L3_LP_DATA_N_I);
assign rstn_IN_POST_INV4_0 = ! (L4_LP_DATA_N_reg[7] && L4_LP_DATA_N_I);
assign rstn_IN_POST_INV5_0 = ! (L5_LP_DATA_N_reg[7] && L5_LP_DATA_N_I);
assign rstn_IN_POST_INV6_0 = ! (L6_LP_DATA_N_reg[7] && L6_LP_DATA_N_I);
assign rstn_IN_POST_INV7_0 = ! (L7_LP_DATA_N_reg[7] && L7_LP_DATA_N_I);

assign rstn_packet         = end_of_pckt ? 1'b0 : !L0_LP_DATA_N_I ? 1'b1 : rstn_packet_reg;
//assign LP_start            = (!L0_LP_DATA_N_I && L0_LP_DATA_N_q);
assign LP_start            = (!L0_LP_DATA_N_reg[2] && L0_LP_DATA_N_reg[3]);
assign LP_valid            = (end_of_pckt) ? 1'b0 : LP_start ? 1'b1 : LP_valid_q;

//-------------------------------------------------------------------------------
// Input Shift Registers
//-------------------------------------------------------------------------------
always @(posedge CLOCK_I or negedge RESET_N_I)
begin
  if(!RESET_N_I) 
  begin
    L0_LP_DATA_N_reg <= 16'hFFFF;
    L1_LP_DATA_N_reg <= 16'hFFFF;
    L2_LP_DATA_N_reg <= 16'hFFFF;
    L3_LP_DATA_N_reg <= 16'hFFFF;
    L4_LP_DATA_N_reg <= 16'hFFFF;
    L5_LP_DATA_N_reg <= 16'hFFFF;
    L6_LP_DATA_N_reg <= 16'hFFFF;
    L7_LP_DATA_N_reg <= 16'hFFFF;
    rstn_packet_reg  <= 1'b0;
    L0_LP_DATA_N_q   <= 1'b0;
    LP_valid_q       <= 1'b0;
  end
  else 
  begin
    L0_LP_DATA_N_reg <= {L0_LP_DATA_N_reg[14:0],L0_LP_DATA_N_I};
    L1_LP_DATA_N_reg <= {L1_LP_DATA_N_reg[14:0],L1_LP_DATA_N_I};
    L2_LP_DATA_N_reg <= {L2_LP_DATA_N_reg[14:0],L2_LP_DATA_N_I};
    L3_LP_DATA_N_reg <= {L3_LP_DATA_N_reg[14:0],L3_LP_DATA_N_I};
    L4_LP_DATA_N_reg <= {L4_LP_DATA_N_reg[14:0],L4_LP_DATA_N_I};
    L5_LP_DATA_N_reg <= {L5_LP_DATA_N_reg[14:0],L5_LP_DATA_N_I};
    L6_LP_DATA_N_reg <= {L6_LP_DATA_N_reg[14:0],L6_LP_DATA_N_I};
    L7_LP_DATA_N_reg <= {L7_LP_DATA_N_reg[14:0],L7_LP_DATA_N_I};
    rstn_packet_reg  <= rstn_packet;
    L0_LP_DATA_N_q   <= L0_LP_DATA_N_I;
    LP_valid_q       <= LP_valid;
  end
end

 
  //--------------------------------------------------------------------------------------------------------------------------------
  // FSM for 1,2,4 and 8 Lane -- when enable 0 : B8 header detect , when 1 : Wont detect B8 header while payload
  //--------------------------------------------------------------------------------------------------------------------------------          
    always @(posedge CLOCK_I or negedge RESET_N_I)
    begin
      if(!RESET_N_I)
      begin
        state_enb       <= 0;
        enable          <= 0;
        word_counter    <= 0;
        word_cnt_detect <= 16'd0;
        end_of_pckt     <= 1'b0;
      end
      else if(!rstn_packet)
      begin
        state_enb       <= 0;
        enable          <= 0;
        word_counter    <= 0;
        word_cnt_detect <= 16'd0;
        end_of_pckt     <= 1'b0;
      end
      else
      begin
        if (g_LANE_WIDTH == 1)
        begin
          case(state_enb)
            ST_IDLE :
            begin 
              if(L0_sync_detect)
              begin
                state_enb       <= ST_WAIT;
                enable          <= 1'b1;
                word_counter    <= 0;
                word_cnt_detect <= 0; 
                end_of_pckt     <= 1'b0;
              end
              else
              begin
                state_enb       <= ST_IDLE;
                enable          <= 1'b0; 
                word_counter    <= 0;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end
            end
              
            ST_WAIT:
            begin
              if(start_of_pckt)
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= word_cnt_detect; 
                end_of_pckt     <= 1'b0;
              end
              else if(q_in0_2 == 8'hb8)
              begin
                if((q_in0_1 == 8'h00) || (q_in0_1 == 8'h01) )
                begin
                  state_enb       <= ST_WAIT;
                  enable          <= enable; 
                  word_counter    <= word_counter;
                  word_cnt_detect <= 16'd0; 
                  end_of_pckt     <= 1'b0; 
                end
                else if((q_in0_1 == 8'h40) || (q_in0_1 == 8'h41) )
                begin
                  state_enb       <= ST_WAIT;
                  enable          <= enable; 
                  word_counter    <= word_counter;
                  word_cnt_detect <= 16'd0; 
                  end_of_pckt     <= 1'b0; 
                end
                else if((q_in0_1 == 8'h80) || (q_in0_1 == 8'h81) )
                begin
                  state_enb       <= ST_WAIT;
                  enable          <= enable; 
                  word_counter    <= word_counter;
                  word_cnt_detect <= 16'd0; 
                  end_of_pckt     <= 1'b0; 
                end
                else if((q_in0_1 == 8'hC0) || (q_in0_1 == 8'hC1) )
                begin
                  state_enb       <= ST_WAIT;
                  enable          <= enable; 
                  word_counter    <= word_counter;
                  word_cnt_detect <= 16'd0; 
                  end_of_pckt     <= 1'b0; 
                end
                else
                begin
                  state_enb       <= ST_WAIT;
                  enable          <= enable; 
                  word_counter    <= word_counter;
                  word_cnt_detect <= {L0_data_out_r,q_in0_0}; 
                  end_of_pckt     <= 1'b0;
                end
              end
              else
              begin
                state_enb       <= ST_WAIT;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= word_cnt_detect; 
                end_of_pckt     <= 1'b0;
              end
            end

            ST_ACTIVE:
            begin
              if(end_of_pckt)
              begin
                state_enb       <= ST_IDLE;
                enable          <= 1'b0;
                word_counter    <= 0;
                word_cnt_detect <= word_cnt_detect; 
                end_of_pckt     <= 1'b0;
              end
              else
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable;
                word_counter    <= word_counter + 1'b1;
                word_cnt_detect <= word_cnt_detect; 
                end_of_pckt     <= (word_counter == (word_cnt_detect + 3'd6)) ? 1'b1 : 1'b0;
              end
            end
            
            default:
            begin
              state_enb       <= ST_IDLE;
              enable          <= 1'b0;
              word_counter    <= 0;
              word_cnt_detect <= 0;
              end_of_pckt     <= 1'b0;
            end
          endcase
        end
        
        else if (g_LANE_WIDTH == 2)
        begin
          case(state_enb)
            ST_IDLE :
            begin
              if(L0_sync_detect & L1_sync_detect)
              begin
                state_enb       <= ST_WAIT;
                enable          <= 1'b1;
                word_counter    <= 0;
                word_cnt_detect <= 0; 
                end_of_pckt     <= 1'b0;
              end
              else
              begin
                state_enb       <= ST_IDLE;
                enable          <= 1'b0; 
                word_counter    <= 0;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end
            end
            
            ST_WAIT:
            begin
              if(start_of_pckt)
              begin
                state_enb       <= ST_WCNT0;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= word_cnt_detect; 
                end_of_pckt     <= 1'b0;
              end
              else
              begin
                state_enb       <= ST_WAIT;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= word_cnt_detect; 
                end_of_pckt     <= 1'b0;
              end
            end

            ST_WCNT0:
            begin
              if((L0_DATA_O == 8'h00) || (L0_DATA_O == 8'h01))
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end
              else if((L0_DATA_O == 8'h40) || (L0_DATA_O == 8'h41))
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end
              else if((L0_DATA_O == 8'h80) || (L0_DATA_O == 8'h81))
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end
              else if((L0_DATA_O == 8'hC0) || (L0_DATA_O == 8'hC1))
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end                            
              else
              begin
                state_enb       <= ST_WCNT1;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= {8'd0,L1_DATA_O}; 
                end_of_pckt     <= 1'b0;
              end
            end

            ST_WCNT1:
            begin
              state_enb       <= ST_ACTIVE;
              enable          <= enable; 
              word_counter    <= word_counter;
              word_cnt_detect <= {L0_DATA_O,word_cnt_detect[7:0]}; 
              end_of_pckt     <= 1'b0;
            end

            ST_ACTIVE:
            begin
              if(end_of_pckt)
              begin
                state_enb       <= ST_IDLE;
                enable          <= 1'b0;
                word_counter    <= 0;
                word_cnt_detect <= word_cnt_detect; 
                end_of_pckt     <= 1'b0;
              end
              else
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable;
                word_counter    <= word_counter + 2;
                word_cnt_detect <= word_cnt_detect; 
                //end_of_pckt     <= (word_counter == (word_cnt_detect + 3'd4)) ? 1'b1 : 1'b0;
                end_of_pckt     <= (word_counter[15:0] >= (word_cnt_detect)) ? 1'b1 : 1'b0;
              end
            end
            
            default:
            begin
              state_enb       <= ST_IDLE;
              enable          <= 1'b0;
              word_counter    <= 0;
              word_cnt_detect <= 0;
              end_of_pckt     <= 1'b0;
            end
          endcase
        end
        
        else if (g_LANE_WIDTH == 4)
        begin
          case(state_enb)
            ST_IDLE :
            begin
              if(L0_sync_detect & L1_sync_detect & L2_sync_detect & L3_sync_detect)
              begin
                state_enb       <= ST_WAIT;
                enable          <= 1'b1;
                word_counter    <= 0;
                word_cnt_detect <= 0; 
                end_of_pckt     <= 1'b0;
              end
              else
              begin
                state_enb       <= ST_IDLE;
                enable          <= 1'b0; 
                word_counter    <= 0;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end
            end
            
            ST_WAIT:
            begin
              if(start_of_pckt)
              begin
                state_enb       <= ST_WCNT0;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= word_cnt_detect; 
                end_of_pckt     <= 1'b0;
              end
              else
              begin
                state_enb       <= ST_WAIT;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= word_cnt_detect; 
                end_of_pckt     <= 1'b0;
              end
            end

            ST_WCNT0:
            begin
              if((L0_DATA_O == 8'h00) || (L0_DATA_O == 8'h01))
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end
              else if((L0_DATA_O == 8'h40) || (L0_DATA_O == 8'h41))
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end
              else if((L0_DATA_O == 8'h80) || (L0_DATA_O == 8'h81))
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end
              else if((L0_DATA_O == 8'hC0) || (L0_DATA_O == 8'hC1))
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end
              else
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= {L2_DATA_O,L1_DATA_O}; 
                end_of_pckt     <= 1'b0;
              end
            end

            ST_ACTIVE:
            begin
              if(end_of_pckt)
              begin
                state_enb       <= ST_IDLE;
                enable          <= 1'b0;
                word_counter    <= 0;
                word_cnt_detect <= word_cnt_detect; 
                end_of_pckt     <= 1'b0;
              end
              else
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable;
                word_counter    <= word_counter + 4;
                word_cnt_detect <= word_cnt_detect; 
                //end_of_pckt     <= (word_counter == (word_cnt_detect)) ? 1'b1 : 1'b0;
                end_of_pckt     <= (word_counter[15:0] >= (word_cnt_detect)) ? 1'b1 : 1'b0;
              end
            end
            
            default:
            begin
              state_enb       <= ST_IDLE;
              enable          <= 1'b0;
              word_counter    <= 0;
              word_cnt_detect <= 0;
              end_of_pckt     <= 1'b0;
            end
          endcase
        end

        else if (g_LANE_WIDTH == 8)
        begin
          case(state_enb)
            ST_IDLE :
            begin
              if(L0_sync_detect & L1_sync_detect & L2_sync_detect & L3_sync_detect )
              begin
                state_enb       <= ST_WAIT;
                enable          <= 1'b1;
                word_counter    <= 0;
                word_cnt_detect <= 0; 
                end_of_pckt     <= 1'b0;
              end
              else
              begin
                state_enb       <= ST_IDLE;
                enable          <= 1'b0; 
                word_counter    <= 0;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end
            end
            
            ST_WAIT:
            begin
              if(start_of_pckt)
              begin
                state_enb       <= ST_WCNT0;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= word_cnt_detect; 
                end_of_pckt     <= 1'b0;
              end
              else
              begin
                state_enb       <= ST_WAIT;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= word_cnt_detect; 
                end_of_pckt     <= 1'b0;
              end
            end

            ST_WCNT0:
            begin
              if((L0_DATA_O == 8'h00) || (L0_DATA_O == 8'h01))
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end
              else if((L0_DATA_O == 8'h40) || (L0_DATA_O == 8'h41))
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end
              else if((L0_DATA_O == 8'h80) || (L0_DATA_O == 8'h81))
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end
              else if((L0_DATA_O == 8'hC0) || (L0_DATA_O == 8'hC1))
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= 16'd0; 
                end_of_pckt     <= 1'b0;
              end
              else
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable; 
                word_counter    <= word_counter;
                word_cnt_detect <= {L2_DATA_O,L1_DATA_O}; 
                end_of_pckt     <= 1'b0;
              end
            end

            ST_ACTIVE:
            begin
              if(end_of_pckt)
              begin
                state_enb       <= ST_IDLE;
                enable          <= 1'b0;
                word_counter    <= 0;
                word_cnt_detect <= word_cnt_detect; 
                end_of_pckt     <= 1'b0;
              end
              else
              begin
                state_enb       <= ST_ACTIVE;
                enable          <= enable;
                word_counter    <= word_counter + 8;
                word_cnt_detect <= word_cnt_detect; 
                //end_of_pckt     <= (word_counter == (word_cnt_detect)) ? 1'b1 : 1'b0;
                end_of_pckt     <= (word_counter[15:0] >= (word_cnt_detect)) ? 1'b1 : 1'b0;
              end
            end
            
            default:
            begin
              state_enb       <= ST_IDLE;
              enable          <= 1'b0;
              word_counter    <= 0;
              word_cnt_detect <= 0;
              end_of_pckt     <= 1'b0;
            end
          endcase
        end
        
        else
        begin
          state_enb       <= ST_IDLE;
          enable          <= 1'b0;
          word_counter    <= 0;
          word_cnt_detect <= 16'd0;
          end_of_pckt     <= 1'b0;
        end
      end
    end


  //--------------------------------------------------------------------
  // SYNC Detection Logic
  //--------------------------------------------------------------------
  generate if (g_LANE_WIDTH > 0)
  begin
  //--------------------------------------------------------------------
  // FSM for SYNC Enable start Logic -- Lane0
  //--------------------------------------------------------------------  
  always@(posedge CLOCK_I or negedge RESET_N_I)
  begin
    if (!RESET_N_I)
    begin
      state_0     <= 2'd0;
      sync_start0 <= 1'b0;
    end
    else if (!rstn_packet)
    begin
      state_0     <= 2'd0;
      sync_start0 <= 1'b0;
    end
    else
    begin
      case(state_0)
        ST_IDLE0:
        begin
          state_0     <= (enable) ? ST_WAIT0 : 0;
          sync_start0 <= 1'b0;
        end

        ST_WAIT0:
        begin
          if(q_in0_2 == 8'hB8)
          begin
            state_0     <= ST_RUN0;
            sync_start0 <= 1'b1;
          end
          else
          begin
            state_0     <= ST_WAIT0;
            sync_start0 <= 1'b0;
          end
        end

        ST_RUN0:
        begin
          if(end_of_pckt)
          begin
            state_0     <= ST_IDLE0;
            sync_start0 <= 1'b0;
          end
          else
          begin
            state_0     <= ST_RUN0;
            sync_start0 <= sync_start0;
          end
        end
        
        default:
        begin
          state_0     <= ST_IDLE0;
          sync_start0 <= 1'b0;
        end
      endcase
    end
  end
    // 1 LANE , Byte reversal 
    always@(posedge CLOCK_I or negedge RESET_N_I)
    begin
      if (!RESET_N_I)
      begin
        L0_data_in_reg0 <= 0;
        L0_data_in_reg1 <= 0;
        L0_data_in_reg2 <= 0;
        L0_data_in_reg3 <= 0;
        L0_data_in_reg4 <= 0;
        L0_data_in_reg5 <= 0;
        L0_data_in_reg6 <= 0;
      end
      else if (!rstn_IN_POST_INV0_0)
      begin
        L0_data_in_reg0 <= 0;
        L0_data_in_reg1 <= 0;
        L0_data_in_reg2 <= 0;
        L0_data_in_reg3 <= 0;
        L0_data_in_reg4 <= 0;
        L0_data_in_reg5 <= 0;
        L0_data_in_reg6 <= 0;
      end  
      else
      begin
        L0_data_in_reg0 <= { L0_DATA_I[0], L0_DATA_I[1], L0_DATA_I[2], L0_DATA_I[3], L0_DATA_I[4], L0_DATA_I[5], L0_DATA_I[6], L0_DATA_I[7] };
        L0_data_in_reg1 <= L0_data_in_reg0[7 : 0];
        L0_data_in_reg2 <= L0_data_in_reg1;
        L0_data_in_reg3 <= L0_data_in_reg2;
        L0_data_in_reg4 <= L0_data_in_reg3;
        L0_data_in_reg5 <= L0_data_in_reg4;
        L0_data_in_reg6 <= L0_data_in_reg5;
      end
    end

  //--------------------------------------------------------------------
  // SYNC Detection and Locking to the bit adjustment
  //--------------------------------------------------------------------    
    always@(posedge CLOCK_I or negedge RESET_N_I)
      begin
        if (!RESET_N_I)
        begin
          L0_bit_adjust  <= 0;
          L0_sync_detect <= 0;
        end
        else if (!rstn_IN_POST_INV0_0)
        begin
          L0_bit_adjust  <= 0;
          L0_sync_detect <= 0;
        end
        else if (end_of_pckt)
        begin
          L0_bit_adjust  <= 0;
          L0_sync_detect <= 0;
        end
        else if(!enable && LP_valid)
        begin
          if ((L0_data_in_reg2==8'h00)&&(L0_data_in_reg1==8'b00000000)&&(L0_data_in_reg0[7:0]==8'b00011101) )
          begin
            L0_bit_adjust  <= 0;
            L0_sync_detect <= 1;
          end
          else
            if ((L0_data_in_reg2==8'h00)&&(L0_data_in_reg1==8'b00000000)&&(L0_data_in_reg0[7:1]==7'b0011101))
            begin
              L0_bit_adjust  <= 1;
              L0_sync_detect <= 1;
            end
            else
            if ((L0_data_in_reg2==8'h00)&&(L0_data_in_reg1==8'b00000000)&&(L0_data_in_reg0[7:2]==6'b011101 ))
            begin
              L0_bit_adjust  <= 2;
              L0_sync_detect <= 1;
            end
            else
            if ((L0_data_in_reg2==8'h00)&&(L0_data_in_reg1==8'b00000000)&&(L0_data_in_reg0[7:3]==5'b11101  ))
            begin
              L0_bit_adjust  <= 3;
              L0_sync_detect <= 1;
            end
            else
            if ((L0_data_in_reg2==8'h00)&&(L0_data_in_reg1==8'b00000001)&&(L0_data_in_reg0[7:4]==4'b1101   )) 
            begin
              L0_bit_adjust  <= 4;
              L0_sync_detect <= 1;
            end
            else
            if ((L0_data_in_reg2==8'h00)&&(L0_data_in_reg1==8'b00000011)&&(L0_data_in_reg0[7:5]==3'b101   ))
            begin
              L0_bit_adjust  <= 5;
              L0_sync_detect <= 1;
            end
            else
            if ((L0_data_in_reg2==8'h00)&&(L0_data_in_reg1==8'b00000111)&&(L0_data_in_reg0[7:6]==2'b01   ))
            begin
              L0_bit_adjust  <= 6;
              L0_sync_detect <= 1;
            end
            else
            if ((L0_data_in_reg2==8'h00)&&(L0_data_in_reg1==8'b00001110)&&(L0_data_in_reg0[7:7]==1'b1   ))
            begin
              L0_bit_adjust  <= 7;
              L0_sync_detect <= 1;
            end
            else
            begin
              L0_bit_adjust  <= L0_bit_adjust;
              L0_sync_detect <= L0_sync_detect;
            end
          end
          else
          begin
            L0_bit_adjust  <= L0_bit_adjust;
            L0_sync_detect <= L0_sync_detect;
          end
      end

  //--------------------------------------------------------------------
  // OUTPUT after sync detected
  //-------------------------------------------------------------------- 
    always@(posedge CLOCK_I or negedge RESET_N_I)
    begin
      if (!RESET_N_I)
        L0_data_out <= 0;
      else if (!rstn_IN_POST_INV0_0)
        L0_data_out <= 0;  
      else if (L0_sync_detect)
        case (L0_bit_adjust)
          0:
            L0_data_out <= L0_data_in_reg6;
          1:
            L0_data_out <= {L0_data_in_reg6[0],  L0_data_in_reg5[7:1]};
          2:
            L0_data_out <= {L0_data_in_reg6[1:0],L0_data_in_reg5[7:2]};
          3:
            L0_data_out <= {L0_data_in_reg6[2:0],L0_data_in_reg5[7:3]};
          4:
            L0_data_out <= {L0_data_in_reg6[3:0],L0_data_in_reg5[7:4]};
          5:
            L0_data_out <= {L0_data_in_reg6[4:0],L0_data_in_reg5[7:5]};
          6:
            L0_data_out <= {L0_data_in_reg6[5:0],L0_data_in_reg5[7:6]};
          7:
            L0_data_out <= {L0_data_in_reg6[6:0],L0_data_in_reg5[7:7]};
          default:
            L0_data_out <= 0;
        endcase
      else
        L0_data_out <= 0;
    end
    assign L0_data_out_r = { L0_data_out[0], L0_data_out[1], L0_data_out[2], L0_data_out[3], L0_data_out[4], L0_data_out[5], L0_data_out[6], L0_data_out[7] };
  end
  endgenerate

  generate
    if (g_LANE_WIDTH > 1)
      begin
  //--------------------------------------------------------------------
  // FSM for SYNC Enable start Logic -- Lane1
  //--------------------------------------------------------------------  
  always@(posedge CLOCK_I or negedge RESET_N_I)
  begin
    if (!RESET_N_I)
    begin
      state_1     <= 2'd0;
      sync_start1 <= 1'b0;
    end
    else if (!rstn_packet)
    begin
      state_1     <= 2'd0;
      sync_start1 <= 1'b0;
    end
    else
    begin
      case(state_1)
        ST_IDLE1:
        begin
          state_1     <= (enable) ? ST_WAIT1 : 0;
          sync_start1 <= 1'b0;
        end

        ST_WAIT1:
        begin
          if(q_in1_2 == 8'hB8)
          begin
            state_1     <= ST_RUN1;
            sync_start1 <= 1'b1;
          end
          else
          begin
            state_1     <= ST_WAIT1;
            sync_start1 <= 1'b0;
          end
        end

        ST_RUN1:
        begin
          if(end_of_pckt)
          begin
            state_1     <= ST_IDLE1;
            sync_start1 <= 1'b0;
          end
          else
          begin
            state_1     <= ST_RUN1;
            sync_start1 <= sync_start1;
          end
        end
        
        default:
        begin
          state_1     <= ST_IDLE1;
          sync_start1 <= 1'b0;
        end
      endcase
    end
  end
        // 2 LANE, Byte reversal 
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              begin
                L1_data_in_reg0 <= 0;
                L1_data_in_reg1 <= 0;
                L1_data_in_reg2 <= 0;
                L1_data_in_reg3 <= 0;
                L1_data_in_reg4 <= 0;
                L1_data_in_reg5 <= 0;
                L1_data_in_reg6 <= 0;
              end
            else if (!rstn_IN_POST_INV1_0)
              begin
                L1_data_in_reg0 <= 0;
                L1_data_in_reg1 <= 0;
                L1_data_in_reg2 <= 0;
                L1_data_in_reg3 <= 0;
                L1_data_in_reg4 <= 0;
                L1_data_in_reg5 <= 0;
                L1_data_in_reg6 <= 0;
              end  
            else
              begin
                L1_data_in_reg0 <= { L1_DATA_I[0], L1_DATA_I[1], L1_DATA_I[2], L1_DATA_I[3], L1_DATA_I[4], L1_DATA_I[5], L1_DATA_I[6], L1_DATA_I[7] };
                L1_data_in_reg1 <= L1_data_in_reg0[7 : 0];
                L1_data_in_reg2 <= L1_data_in_reg1;
                L1_data_in_reg3 <= L1_data_in_reg2;
                L1_data_in_reg4 <= L1_data_in_reg3;
                L1_data_in_reg5 <= L1_data_in_reg4;
                L1_data_in_reg6 <= L1_data_in_reg5;
              end
          end

  //--------------------------------------------------------------------
  // SYNC Detection and Locking to the bit adjustment
  //--------------------------------------------------------------------
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              begin
                L1_bit_adjust <= 0;
                L1_sync_detect <= 0;
              end
            else if (!rstn_IN_POST_INV1_0)
              begin
                L1_bit_adjust <= 0;
                L1_sync_detect <= 0;
              end  
            else if (end_of_pckt)
              begin
                L1_bit_adjust <= 0;
                L1_sync_detect <= 0;
              end
             else if (!enable && LP_valid)
             begin 
                if ((L1_data_in_reg2==8'h00)&&(L1_data_in_reg1==8'b00000000)&&(L1_data_in_reg0[7:0]==8'b00011101))
                  begin
                    L1_bit_adjust <= 0;
                    L1_sync_detect <= 1;
                  end
                else
                  if ((L1_data_in_reg2==8'h00)&&(L1_data_in_reg1==8'b00000000)&&(L1_data_in_reg0[7:1]==7'b0011101))
                    begin
                      L1_bit_adjust <= 1;
                      L1_sync_detect <= 1;
                    end
                  else
                    if ((L1_data_in_reg2==8'h00)&&(L1_data_in_reg1==8'b00000000)&&(L1_data_in_reg0[7:2]==6'b011101 ))
                       begin
                        L1_bit_adjust <= 2;
                        L1_sync_detect <= 1;
                      end
                    else
                       if ((L1_data_in_reg2==8'h00)&&(L1_data_in_reg1==8'b00000000)&&(L1_data_in_reg0[7:3]==5'b11101  ))
                        begin
                          L1_bit_adjust <= 3;
                          L1_sync_detect <= 1;
                        end
                      else
                        if ((L1_data_in_reg2==8'h00)&&(L1_data_in_reg1==8'b00000001)&&(L1_data_in_reg0[7:4]==4'b1101   )) 
                          begin
                            L1_bit_adjust <= 4;
                            L1_sync_detect <= 1;
                          end
                        else
                          if ((L1_data_in_reg2==8'h00)&&(L1_data_in_reg1==8'b00000011)&&(L1_data_in_reg0[7:5]==3'b101   ))
                            begin
                              L1_bit_adjust <= 5;
                              L1_sync_detect <= 1;
                            end
                          else
                            if ((L1_data_in_reg2==8'h00)&&(L1_data_in_reg1==8'b00000111)&&(L1_data_in_reg0[7:6]==2'b01   ))
                              begin
                                L1_bit_adjust <= 6;
                                L1_sync_detect <= 1;
                              end
                            else
                              if ((L1_data_in_reg2==8'h00)&&(L1_data_in_reg1==8'b00001110)&&(L1_data_in_reg0[7:7]==1'b1   ))
                                begin
                                  L1_bit_adjust <= 7;
                                  L1_sync_detect <= 1;
                                end
                              else
                                begin
                                  L1_bit_adjust <= L1_bit_adjust;
                                  L1_sync_detect <= L1_sync_detect;
                                end
             end
             else
              begin
                L1_bit_adjust  <= L1_bit_adjust;
                L1_sync_detect <= L1_sync_detect;
              end
          end

  //--------------------------------------------------------------------
  // OUTPUT after sync detected
  //--------------------------------------------------------------------          
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              L1_data_out <= 0;
            else if (!rstn_IN_POST_INV1_0)
              L1_data_out <= 0;
            else
              if (L1_sync_detect)
                case (L1_bit_adjust)
                  0:
                    L1_data_out <= L1_data_in_reg6;
                  1:
                    L1_data_out <= {L1_data_in_reg6[0],  L1_data_in_reg5[7:1]};
                  2:
                    L1_data_out <= {L1_data_in_reg6[1:0],L1_data_in_reg5[7:2]};
                  3:
                    L1_data_out <= {L1_data_in_reg6[2:0],L1_data_in_reg5[7:3]};
                  4:
                    L1_data_out <= {L1_data_in_reg6[3:0],L1_data_in_reg5[7:4]};
                  5:
                    L1_data_out <= {L1_data_in_reg6[4:0],L1_data_in_reg5[7:5]};
                  6:
                    L1_data_out <= {L1_data_in_reg6[5:0],L1_data_in_reg5[7:6]};
                  7:
                    L1_data_out <= {L1_data_in_reg6[6:0],L1_data_in_reg5[7:7]};
                  default:
                    L1_data_out <= 0;
                endcase
              else
                L1_data_out <= 0;
          end
        
        assign L1_data_out_r = { L1_data_out[0], L1_data_out[1], L1_data_out[2], L1_data_out[3], L1_data_out[4], L1_data_out[5], L1_data_out[6], L1_data_out[7] };
      end
  endgenerate
  generate
    if (g_LANE_WIDTH > 2)
      begin
        //--------------------------------------------------------------------
  // FSM for SYNC Enable start Logic -- Lane2
  //--------------------------------------------------------------------  
  always@(posedge CLOCK_I or negedge RESET_N_I)
  begin
    if (!RESET_N_I)
    begin
      state_2     <= 2'd0;
      sync_start2 <= 1'b0;
    end
    else if (!rstn_packet)
    begin
      state_2     <= 2'd0;
      sync_start2 <= 1'b0;
    end
    else
    begin
      case(state_2)
        ST_IDLE2:
        begin
          state_2     <= (enable) ? ST_WAIT2 : 0;
          sync_start2 <= 1'b0;
        end

        ST_WAIT2:
        begin
          if(q_in2_2 == 8'hB8)
          begin
            state_2     <= ST_RUN2;
            sync_start2 <= 1'b1;
          end
          else
          begin
            state_2     <= ST_WAIT2;
            sync_start2 <= 1'b0;
          end
        end

        ST_RUN2:
        begin
          if(end_of_pckt)
          begin
            state_2     <= ST_IDLE2;
            sync_start2 <= 1'b0;
          end
          else
          begin
            state_2     <= ST_RUN2;
            sync_start2 <= sync_start2;
          end
        end
        
        default:
        begin
          state_2     <= ST_IDLE2;
          sync_start2 <= 1'b0;
        end
      endcase
    end
  end

  // 3 LANE , Byte Reversal
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              begin
                L2_data_in_reg0 <= 0;
                L2_data_in_reg1 <= 0;
                L2_data_in_reg2 <= 0;
                L2_data_in_reg3 <= 0;
                L2_data_in_reg4 <= 0;
                L2_data_in_reg5 <= 0;
                L2_data_in_reg6 <= 0;
              end
            else if (!rstn_IN_POST_INV2_0)
              begin
                L2_data_in_reg0 <= 0;
                L2_data_in_reg1 <= 0;
                L2_data_in_reg2 <= 0;
                L2_data_in_reg3 <= 0;
                L2_data_in_reg4 <= 0;
                L2_data_in_reg5 <= 0;
                L2_data_in_reg6 <= 0;
              end  
            else
              begin
                L2_data_in_reg0 <= { L2_DATA_I[0], L2_DATA_I[1], L2_DATA_I[2], L2_DATA_I[3], L2_DATA_I[4], L2_DATA_I[5], L2_DATA_I[6], L2_DATA_I[7] };
                L2_data_in_reg1 <= L2_data_in_reg0[7 : 0];
                L2_data_in_reg2 <= L2_data_in_reg1;
                L2_data_in_reg3 <= L2_data_in_reg2;
                L2_data_in_reg4 <= L2_data_in_reg3;
                L2_data_in_reg5 <= L2_data_in_reg4;
                L2_data_in_reg6 <= L2_data_in_reg5;
              end
          end
  //--------------------------------------------------------------------
  // SYNC Detection and Locking to the bit adjustment
  //--------------------------------------------------------------------
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              begin
                L2_bit_adjust <= 0;
                L2_sync_detect <= 0;
              end
            else if (!rstn_IN_POST_INV2_0)
              begin
                L2_bit_adjust <= 0;
                L2_sync_detect <= 0;
              end  
            else if (end_of_pckt)
              begin
                L2_bit_adjust <= 0;
                L2_sync_detect <= 0;
              end  
            else if (!enable && LP_valid)
             begin 
                if ((L2_data_in_reg2==8'h00)&&(L2_data_in_reg1==8'b00000000)&&(L2_data_in_reg0[7:0]==8'b00011101))
                  begin
                    L2_bit_adjust <= 0;
                    L2_sync_detect <= 1;
                  end
                else
                  if ((L2_data_in_reg2==8'h00)&&(L2_data_in_reg1==8'b00000000)&&(L2_data_in_reg0[7:1]==7'b0011101))
                    begin
                      L2_bit_adjust <= 1;
                      L2_sync_detect <= 1;
                    end
                  else
                    if ((L2_data_in_reg2==8'h00)&&(L2_data_in_reg1==8'b00000000)&&(L2_data_in_reg0[7:2]==6'b011101 ))
                      begin
                        L2_bit_adjust <= 2;
                        L2_sync_detect <= 1;
                      end
                    else
                       if ((L2_data_in_reg2==8'h00)&&(L2_data_in_reg1==8'b00000000)&&(L2_data_in_reg0[7:3]==5'b11101  ))
                        begin
                          L2_bit_adjust <= 3;
                          L2_sync_detect <= 1;
                        end
                      else
                        if ((L2_data_in_reg2==8'h00)&&(L2_data_in_reg1==8'b00000001)&&(L2_data_in_reg0[7:4]==4'b1101   )) 
                          begin
                            L2_bit_adjust <= 4;
                            L2_sync_detect <= 1;
                          end
                        else
                          if ((L2_data_in_reg2==8'h00)&&(L2_data_in_reg1==8'b00000011)&&(L2_data_in_reg0[7:5]==3'b101   ))
                            begin
                              L2_bit_adjust <= 5;
                              L2_sync_detect <= 1;
                            end
                          else
                            if ((L2_data_in_reg2==8'h00)&&(L2_data_in_reg1==8'b00000111)&&(L2_data_in_reg0[7:6]==2'b01   ))
                              begin
                                L2_bit_adjust <= 6;
                                L2_sync_detect <= 1;
                              end
                            else
                              if ((L2_data_in_reg2==8'h00)&&(L2_data_in_reg1==8'b00001110)&&(L2_data_in_reg0[7:7]==1'b1   ))
                                begin
                                  L2_bit_adjust <= 7;
                                  L2_sync_detect <= 1;
                                end
                              else
                                begin
                                  L2_bit_adjust <= L2_bit_adjust;
                                  L2_sync_detect <= L2_sync_detect;
                                end
          end
          else
          begin
            L2_bit_adjust <= L2_bit_adjust;
            L2_sync_detect <= L2_sync_detect;
          end
        end

  //--------------------------------------------------------------------
  // OUTPUT after sync detected
  //--------------------------------------------------------------------
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              L2_data_out <= 0;
            else if (!rstn_IN_POST_INV2_0)
              L2_data_out <= 0;  
            else
              if (L2_sync_detect)
                case (L2_bit_adjust)
                  0:
                    L2_data_out <= L2_data_in_reg6;
                  1:
                    L2_data_out <= {L2_data_in_reg6[0],  L2_data_in_reg5[7:1]};
                  2:
                    L2_data_out <= {L2_data_in_reg6[1:0],L2_data_in_reg5[7:2]};
                  3:
                    L2_data_out <= {L2_data_in_reg6[2:0],L2_data_in_reg5[7:3]};
                  4:
                    L2_data_out <= {L2_data_in_reg6[3:0],L2_data_in_reg5[7:4]};
                  5:
                    L2_data_out <= {L2_data_in_reg6[4:0],L2_data_in_reg5[7:5]};
                  6:
                    L2_data_out <= {L2_data_in_reg6[5:0],L2_data_in_reg5[7:6]};
                  7:
                    L2_data_out <= {L2_data_in_reg6[6:0],L2_data_in_reg5[7:7]};
                  default:
                    L2_data_out <= 0;
                endcase
              else
                L2_data_out <= 0;
          end
  
        assign L2_data_out_r = { L2_data_out[0], L2_data_out[1], L2_data_out[2], L2_data_out[3], L2_data_out[4], L2_data_out[5], L2_data_out[6], L2_data_out[7] };
      end
  endgenerate
  
  
  generate
    if (g_LANE_WIDTH > 3)
      begin
  //--------------------------------------------------------------------
  // FSM for SYNC Enable start Logic -- Lane3
  //--------------------------------------------------------------------  
  always@(posedge CLOCK_I or negedge RESET_N_I)
  begin
    if (!RESET_N_I)
    begin
      state_3     <= 2'd0;
      sync_start3 <= 1'b0;
    end
    else if (!rstn_packet)
    begin
      state_3     <= 2'd0;
      sync_start3 <= 1'b0;
    end
    else
    begin
      case(state_3)
        ST_IDLE3:
        begin
          state_3     <= (enable) ? ST_WAIT3 : 0;
          sync_start3 <= 1'b0;
        end

        ST_WAIT3:
        begin
          if(q_in3_2 == 8'hB8)
          begin
            state_3     <= ST_RUN3;
            sync_start3 <= 1'b1;
          end
          else
          begin
            state_3     <= ST_WAIT3;
            sync_start3 <= 1'b0;
          end
        end

        ST_RUN3:
        begin
          if(end_of_pckt)
          begin
            state_3     <= ST_IDLE3;
            sync_start3 <= 1'b0;
          end
          else
          begin
            state_3     <= ST_RUN3;
            sync_start3 <= sync_start3;
          end
        end
        
        default:
        begin
          state_3     <= ST_IDLE3;
          sync_start3 <= 1'b0;
        end
      endcase
    end
  end
  // Lane4, Byte Reversal
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              begin
                L3_data_in_reg0 <= 0;
                L3_data_in_reg1 <= 0;
                L3_data_in_reg2 <= 0;
                L3_data_in_reg3 <= 0;
                L3_data_in_reg4 <= 0;
                L3_data_in_reg5 <= 0;
                L3_data_in_reg6 <= 0;
              end
            else if (!rstn_IN_POST_INV3_0)
              begin
                L3_data_in_reg0 <= 0;
                L3_data_in_reg1 <= 0;
                L3_data_in_reg2 <= 0;
                L3_data_in_reg3 <= 0;
                L3_data_in_reg4 <= 0;
                L3_data_in_reg5 <= 0;
                L3_data_in_reg6 <= 0;
              end  
            else
              begin
                L3_data_in_reg0 <= { L3_DATA_I[0], L3_DATA_I[1], L3_DATA_I[2], L3_DATA_I[3], L3_DATA_I[4], L3_DATA_I[5], L3_DATA_I[6], L3_DATA_I[7] };
                L3_data_in_reg1 <= L3_data_in_reg0[7 : 0];
                L3_data_in_reg2 <= L3_data_in_reg1;
                L3_data_in_reg3 <= L3_data_in_reg2;
                L3_data_in_reg4 <= L3_data_in_reg3;
                L3_data_in_reg5 <= L3_data_in_reg4;
                L3_data_in_reg6 <= L3_data_in_reg5;
              end
          end

  //--------------------------------------------------------------------
  // SYNC Detection and Locking to the bit adjustment
  //--------------------------------------------------------------------
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              begin
                L3_bit_adjust <= 0;
                L3_sync_detect <= 0;
              end
              else if (!rstn_IN_POST_INV3_0)
              begin
                L3_bit_adjust <= 0;
                L3_sync_detect <= 0;
              end 
           else if (end_of_pckt)
              begin
                L3_bit_adjust <= 0;
                L3_sync_detect <= 0;
              end
            else if(!enable && LP_valid)
            begin
                if ((L3_data_in_reg2==8'h00)&&(L3_data_in_reg1==8'b00000000)&&(L3_data_in_reg0[7:0]==8'b00011101))
                  begin
                    L3_bit_adjust <= 0;
                    L3_sync_detect <= 1;
                  end
                else
                  if ((L3_data_in_reg2==8'h00)&&(L3_data_in_reg1==8'b00000000)&&(L3_data_in_reg0[7:1]==7'b0011101))
                    begin
                      L3_bit_adjust <= 1;
                      L3_sync_detect <= 1;
                    end
                  else
                    if ((L3_data_in_reg2==8'h00)&&(L3_data_in_reg1==8'b00000000)&&(L3_data_in_reg0[7:2]==6'b011101 ))
                       begin
                        L3_bit_adjust <= 2;
                        L3_sync_detect <= 1;
                      end
                    else
                       if ((L3_data_in_reg2==8'h00)&&(L3_data_in_reg1==8'b00000000)&&(L3_data_in_reg0[7:3]==5'b11101  ))
                        begin
                          L3_bit_adjust <= 3;
                          L3_sync_detect <= 1;
                        end
                      else
                        if ((L3_data_in_reg2==8'h00)&&(L3_data_in_reg1==8'b00000001)&&(L3_data_in_reg0[7:4]==4'b1101   )) 
                          begin
                            L3_bit_adjust <= 4;
                            L3_sync_detect <= 1;
                          end
                        else
                          if ((L3_data_in_reg2==8'h00)&&(L3_data_in_reg1==8'b00000011)&&(L3_data_in_reg0[7:5]==3'b101   ))
                            begin
                              L3_bit_adjust <= 5;
                              L3_sync_detect <= 1;
                            end
                          else
                            if ((L3_data_in_reg2==8'h00)&&(L3_data_in_reg1==8'b00000111)&&(L3_data_in_reg0[7:6]==2'b01   ))
                              begin
                                L3_bit_adjust <= 6;
                                L3_sync_detect <= 1;
                              end
                            else
                              if ((L3_data_in_reg2==8'h00)&&(L3_data_in_reg1==8'b00001110)&&(L3_data_in_reg0[7:7]==1'b1   ))
                                begin
                                  L3_bit_adjust <= 7;
                                  L3_sync_detect <= 1;
                                end
                              else
                                begin
                                  L3_bit_adjust <= L3_bit_adjust;
                                  L3_sync_detect <= L3_sync_detect;
                                end
          end
          else
          begin
            L3_bit_adjust <= L3_bit_adjust;
            L3_sync_detect <= L3_sync_detect;
          end
        end

  //--------------------------------------------------------------------
  // OUTPUT after sync detected
  //--------------------------------------------------------------------
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              L3_data_out <= 0;
            else if (!rstn_IN_POST_INV3_0)
              L3_data_out <= 0;
            else
              if (L3_sync_detect)
                case (L3_bit_adjust)
                  0:
                    L3_data_out <= L3_data_in_reg6;
                  1:
                    L3_data_out <= {L3_data_in_reg6[0],  L3_data_in_reg5[7:1]};
                  2:
                    L3_data_out <= {L3_data_in_reg6[1:0],L3_data_in_reg5[7:2]};
                  3:
                    L3_data_out <= {L3_data_in_reg6[2:0],L3_data_in_reg5[7:3]};
                  4:
                    L3_data_out <= {L3_data_in_reg6[3:0],L3_data_in_reg5[7:4]};
                  5:
                    L3_data_out <= {L3_data_in_reg6[4:0],L3_data_in_reg5[7:5]};
                  6:
                    L3_data_out <= {L3_data_in_reg6[5:0],L3_data_in_reg5[7:6]};
                  7:
                    L3_data_out <= {L3_data_in_reg6[6:0],L3_data_in_reg5[7:7]};
                  default:
                    L3_data_out <= 0;
                endcase
              else
                L3_data_out <= 0;
          end
   
        assign L3_data_out_r = { L3_data_out[0], L3_data_out[1], L3_data_out[2], L3_data_out[3], L3_data_out[4], L3_data_out[5], L3_data_out[6], L3_data_out[7] };
      end
  endgenerate
  
  generate
    if (g_LANE_WIDTH > 4)
      begin
  //--------------------------------------------------------------------
  // FSM for SYNC Enable start Logic -- Lane4
  //--------------------------------------------------------------------  
  always@(posedge CLOCK_I or negedge RESET_N_I)
  begin
    if (!RESET_N_I)
    begin
      state_4     <= 2'd0;
      sync_start4 <= 1'b0;
    end
    else if (!rstn_packet)
    begin
      state_4     <= 2'd0;
      sync_start4 <= 1'b0;
    end
    else
    begin
      case(state_4)
        ST_IDLE4:
        begin
          state_4     <= (enable) ? ST_WAIT4 : 0;
          sync_start4 <= 1'b0;
        end

        ST_WAIT4:
        begin
          if(q_in4_2 == 8'hB8)
          begin
            state_4     <= ST_RUN4;
            sync_start4 <= 1'b1;
          end
          else
          begin
            state_4     <= ST_WAIT4;
            sync_start4 <= 1'b0;
          end
        end

        ST_RUN4:
        begin
          if(end_of_pckt)
          begin
            state_4     <= ST_IDLE4;
            sync_start4 <= 1'b0;
          end
          else
          begin
            state_4     <= ST_RUN4;
            sync_start4 <= sync_start4;
          end
        end
        
        default:
        begin
          state_4     <= ST_IDLE4;
          sync_start4 <= 1'b0;
        end
      endcase
    end
  end
  //  LANE5  , Byte Reversal
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              begin
                L4_data_in_reg0 <= 0;
                L4_data_in_reg1 <= 0;
                L4_data_in_reg2 <= 0;
                L4_data_in_reg3 <= 0;
                L4_data_in_reg4 <= 0;
                L4_data_in_reg5 <= 0;
                L4_data_in_reg6 <= 0;
              end
            else if (!rstn_IN_POST_INV4_0)
              begin
                L4_data_in_reg0 <= 0;
                L4_data_in_reg1 <= 0;
                L4_data_in_reg2 <= 0;
                L4_data_in_reg3 <= 0;
                L4_data_in_reg4 <= 0;
                L4_data_in_reg5 <= 0;
                L4_data_in_reg6 <= 0;
              end  
            else
              begin
                L4_data_in_reg0 <= { L4_DATA_I[0], L4_DATA_I[1], L4_DATA_I[2], L4_DATA_I[3], L4_DATA_I[4], L4_DATA_I[5], L4_DATA_I[6], L4_DATA_I[7] };
                L4_data_in_reg1 <= L4_data_in_reg0[7 : 0];
                L4_data_in_reg2 <= L4_data_in_reg1;
                L4_data_in_reg3 <= L4_data_in_reg2;
                L4_data_in_reg4 <= L4_data_in_reg3;
                L4_data_in_reg5 <= L4_data_in_reg4;
                L4_data_in_reg6 <= L4_data_in_reg5;
              end
          end

  //--------------------------------------------------------------------
  // SYNC Detection and Locking to the bit adjustment
  //--------------------------------------------------------------------
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              begin
                L4_bit_adjust <= 0;
                L4_sync_detect <= 0;
              end
              else if (!rstn_IN_POST_INV4_0)
              begin
                L4_bit_adjust <= 0;
                L4_sync_detect <= 0;
              end
            else if (end_of_pckt)
              begin
                L4_bit_adjust <= 0;
                L4_sync_detect <= 0;
              end 
            else if(!enable && LP_valid)
            begin
                if ((L4_data_in_reg2==8'h00)&&(L4_data_in_reg1==8'b00000000)&&(L4_data_in_reg0[7:0]==8'b00011101))
                  begin
                    L4_bit_adjust <= 0;
                    L4_sync_detect <= 1;
                  end
                else
                  if ((L4_data_in_reg2==8'h00)&&(L4_data_in_reg1==8'b00000000)&&(L4_data_in_reg0[7:1]==7'b0011101))
                    begin
                      L4_bit_adjust <= 1;
                      L4_sync_detect <= 1;
                    end
                  else
                    if ((L4_data_in_reg2==8'h00)&&(L4_data_in_reg1==8'b00000000)&&(L4_data_in_reg0[7:2]==6'b011101 ))
                       begin
                        L4_bit_adjust <= 2;
                        L4_sync_detect <= 1;
                      end
                    else
                       if ((L4_data_in_reg2==8'h00)&&(L4_data_in_reg1==8'b00000000)&&(L4_data_in_reg0[7:3]==5'b11101  ))
                        begin
                          L4_bit_adjust <= 3;
                          L4_sync_detect <= 1;
                        end
                      else
                        if ((L4_data_in_reg2==8'h00)&&(L4_data_in_reg1==8'b00000001)&&(L4_data_in_reg0[7:4]==4'b1101   )) 
                          begin
                            L4_bit_adjust <= 4;
                            L4_sync_detect <= 1;
                          end
                        else
                          if ((L4_data_in_reg2==8'h00)&&(L4_data_in_reg1==8'b00000011)&&(L4_data_in_reg0[7:5]==3'b101   ))
                            begin
                              L4_bit_adjust <= 5;
                              L4_sync_detect <= 1;
                            end
                          else
                            if ((L4_data_in_reg2==8'h00)&&(L4_data_in_reg1==8'b00000111)&&(L4_data_in_reg0[7:6]==2'b01   ))
                              begin
                                L4_bit_adjust <= 6;
                                L4_sync_detect <= 1;
                              end
                            else
                              if ((L4_data_in_reg2==8'h00)&&(L4_data_in_reg1==8'b00001110)&&(L4_data_in_reg0[7:7]==1'b1   ))
                                begin
                                  L4_bit_adjust <= 7;
                                  L4_sync_detect <= 1;
                                end
                              else
                                begin
                                  L4_bit_adjust <= L4_bit_adjust;
                                  L4_sync_detect <= L4_sync_detect;
                                end
          end
          else
          begin
            L4_bit_adjust <= L4_bit_adjust;
            L4_sync_detect <= L4_sync_detect;
          end
        end

  //--------------------------------------------------------------------
  // OUTPUT after sync detected
  //--------------------------------------------------------------------
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              L4_data_out <= 0;
            else if (!rstn_IN_POST_INV4_0)
              L4_data_out <= 0;
            else
              if (L4_sync_detect)
                case (L4_bit_adjust)
                  0:
                    L4_data_out <= L4_data_in_reg6;
                  1:
                    L4_data_out <= {L4_data_in_reg6[0],  L4_data_in_reg5[7:1]};
                  2:
                    L4_data_out <= {L4_data_in_reg6[1:0],L4_data_in_reg5[7:2]};
                  3:
                    L4_data_out <= {L4_data_in_reg6[2:0],L4_data_in_reg5[7:3]};
                  4:
                    L4_data_out <= {L4_data_in_reg6[3:0],L4_data_in_reg5[7:4]};
                  5:
                    L4_data_out <= {L4_data_in_reg6[4:0],L4_data_in_reg5[7:5]};
                  6:
                    L4_data_out <= {L4_data_in_reg6[5:0],L4_data_in_reg5[7:6]};
                  7:
                    L4_data_out <= {L4_data_in_reg6[6:0],L4_data_in_reg5[7:7]};
                  default:
                    L4_data_out <= 0;
                endcase
              else
                L4_data_out <= 0;
          end

        assign L4_data_out_r = { L4_data_out[0], L4_data_out[1], L4_data_out[2], L4_data_out[3], L4_data_out[4], L4_data_out[5], L4_data_out[6], L4_data_out[7] };
      end
  endgenerate
  
  
    
  generate
    if (g_LANE_WIDTH > 5)
      begin
        //--------------------------------------------------------------------
  // FSM for SYNC Enable start Logic -- Lane5
  //--------------------------------------------------------------------  
  always@(posedge CLOCK_I or negedge RESET_N_I)
  begin
    if (!RESET_N_I)
    begin
      state_5     <= 2'd0;
      sync_start5 <= 1'b0;
    end
    else if (!rstn_packet)
    begin
      state_5     <= 2'd0;
      sync_start5 <= 1'b0;
    end
    else
    begin
      case(state_5)
        ST_IDLE5:
        begin
          state_5     <= (enable) ? ST_WAIT5 : 0;
          sync_start5 <= 1'b0;
        end

        ST_WAIT5:
        begin
          if(q_in5_2 == 8'hB8)
          begin
            state_5     <= ST_RUN5;
            sync_start5 <= 1'b1;
          end
          else
          begin
            state_5     <= ST_WAIT5;
            sync_start5 <= 1'b0;
          end
        end

        ST_RUN5:
        begin
          if(end_of_pckt)
          begin
            state_5     <= ST_IDLE5;
            sync_start5 <= 1'b0;
          end
          else
          begin
            state_5     <= ST_RUN5;
            sync_start5 <= sync_start5;
          end
        end
        
        default:
        begin
          state_5     <= ST_IDLE5;
          sync_start5 <= 1'b0;
        end
      endcase
    end
  end
  // LANE6 ,byte reversal
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              begin
                L5_data_in_reg0 <= 0;
                L5_data_in_reg1 <= 0;
                L5_data_in_reg2 <= 0;
                L5_data_in_reg3 <= 0;
                L5_data_in_reg4 <= 0;
                L5_data_in_reg5 <= 0;
                L5_data_in_reg6 <= 0;
              end
            else if (!rstn_IN_POST_INV5_0)
              begin
                L5_data_in_reg0 <= 0;
                L5_data_in_reg1 <= 0;
                L5_data_in_reg2 <= 0;
                L5_data_in_reg3 <= 0;
                L5_data_in_reg4 <= 0;
                L5_data_in_reg5 <= 0;
                L5_data_in_reg6 <= 0;
              end  
            else
              begin
                L5_data_in_reg0 <= { L5_DATA_I[0], L5_DATA_I[1], L5_DATA_I[2], L5_DATA_I[3], L5_DATA_I[4], L5_DATA_I[5], L5_DATA_I[6], L5_DATA_I[7] };
                L5_data_in_reg1 <= L5_data_in_reg0[7 : 0];
                L5_data_in_reg2 <= L5_data_in_reg1;
                L5_data_in_reg3 <= L5_data_in_reg2;
                L5_data_in_reg4 <= L5_data_in_reg3;
                L5_data_in_reg5 <= L5_data_in_reg4;
                L5_data_in_reg6 <= L5_data_in_reg5;
              end
          end

  //--------------------------------------------------------------------
  // SYNC Detection and Locking to the bit adjustment
  //--------------------------------------------------------------------
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              begin
                L5_bit_adjust <= 0;
                L5_sync_detect <= 0;
              end
            else if (!rstn_IN_POST_INV5_0)
              begin
                L5_bit_adjust <= 0;
                L5_sync_detect <= 0;
              end  
            else if (end_of_pckt)
              begin
                L5_bit_adjust <= 0;
                L5_sync_detect <= 0;
              end
            else if(!enable && LP_valid)
            begin
                if ((L5_data_in_reg2==8'h00)&&(L5_data_in_reg1==8'b00000000)&&(L5_data_in_reg0[7:0]==8'b00011101))
                  begin
                    L5_bit_adjust <= 0;
                    L5_sync_detect <= 1;
                  end
                else
                  if ((L5_data_in_reg2==8'h00)&&(L5_data_in_reg1==8'b00000000)&&(L5_data_in_reg0[7:1]==7'b0011101))
                    begin
                      L5_bit_adjust <= 1;
                      L5_sync_detect <= 1;
                    end
                  else
                    if ((L5_data_in_reg2==8'h00)&&(L5_data_in_reg1==8'b00000000)&&(L5_data_in_reg0[7:2]==6'b011101 ))
                       begin
                        L5_bit_adjust <= 2;
                        L5_sync_detect <= 1;
                      end
                    else
                       if ((L5_data_in_reg2==8'h00)&&(L5_data_in_reg1==8'b00000000)&&(L5_data_in_reg0[7:3]==5'b11101  ))
                        begin
                          L5_bit_adjust <= 3;
                          L5_sync_detect <= 1;
                        end
                      else
                        if ((L5_data_in_reg2==8'h00)&&(L5_data_in_reg1==8'b00000001)&&(L5_data_in_reg0[7:4]==4'b1101   )) 
                          begin
                            L5_bit_adjust <= 4;
                            L5_sync_detect <= 1;
                          end
                        else
                          if ((L5_data_in_reg2==8'h00)&&(L5_data_in_reg1==8'b00000011)&&(L5_data_in_reg0[7:5]==3'b101   ))
                            begin
                              L5_bit_adjust <= 5;
                              L5_sync_detect <= 1;
                            end
                          else
                            if ((L5_data_in_reg2==8'h00)&&(L5_data_in_reg1==8'b00000111)&&(L5_data_in_reg0[7:6]==2'b01   ))
                              begin
                                L5_bit_adjust <= 6;
                                L5_sync_detect <= 1;
                              end
                            else
                              if ((L5_data_in_reg2==8'h00)&&(L5_data_in_reg1==8'b00001110)&&(L5_data_in_reg0[7:7]==1'b1   ))
                                begin
                                  L5_bit_adjust <= 7;
                                  L5_sync_detect <= 1;
                                end
                              else
                                begin
                                  L5_bit_adjust <= L5_bit_adjust;
                                  L5_sync_detect <= L5_sync_detect;
                                end
          end
          else
          begin
            L5_bit_adjust <= L5_bit_adjust;
            L5_sync_detect <= L5_sync_detect;
          end
        end

  //--------------------------------------------------------------------
  // OUTPUT after sync detected
  //--------------------------------------------------------------------
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              L5_data_out <= 0;
            else if (!rstn_IN_POST_INV5_0)
              L5_data_out <= 0;  
            else
              if (L5_sync_detect)
                case (L5_bit_adjust)
                  0:
                    L5_data_out <= L5_data_in_reg6;
                  1:
                    L5_data_out <= {L5_data_in_reg6[0],  L5_data_in_reg5[7:1]};
                  2:
                    L5_data_out <= {L5_data_in_reg6[1:0],L5_data_in_reg5[7:2]};
                  3:
                    L5_data_out <= {L5_data_in_reg6[2:0],L5_data_in_reg5[7:3]};
                  4:
                    L5_data_out <= {L5_data_in_reg6[3:0],L5_data_in_reg5[7:4]};
                  5:
                    L5_data_out <= {L5_data_in_reg6[4:0],L5_data_in_reg5[7:5]};
                  6:
                    L5_data_out <= {L5_data_in_reg6[5:0],L5_data_in_reg5[7:6]};
                  7:
                    L5_data_out <= {L5_data_in_reg6[6:0],L5_data_in_reg5[7:7]};
                  default:
                    L5_data_out <= 0;
                endcase
              else
                L5_data_out <= 0;
          end
     
        assign L5_data_out_r = { L5_data_out[0], L5_data_out[1], L5_data_out[2], L5_data_out[3], L5_data_out[4], L5_data_out[5], L5_data_out[6], L5_data_out[7] };
      end
  endgenerate
    
  generate
    if (g_LANE_WIDTH > 6)
      begin
  //--------------------------------------------------------------------
  // FSM for SYNC Enable start Logic -- Lane6
  //--------------------------------------------------------------------  
  always@(posedge CLOCK_I or negedge RESET_N_I)
  begin
    if (!RESET_N_I)
    begin
      state_6     <= 2'd0;
      sync_start6 <= 1'b0;
    end
    else if (!rstn_packet)
    begin
      state_6     <= 2'd0;
      sync_start6 <= 1'b0;
    end
    else
    begin
      case(state_6)
        ST_IDLE6:
        begin
          state_6     <= (enable) ? ST_WAIT6 : 0;
          sync_start6 <= 1'b0;
        end

        ST_WAIT6:
        begin
          if(q_in6_2 == 8'hB8)
          begin
            state_6     <= ST_RUN6;
            sync_start6 <= 1'b1;
          end
          else
          begin
            state_6     <= ST_WAIT6;
            sync_start6 <= 1'b0;
          end
        end

        ST_RUN6:
        begin
          if(end_of_pckt)
          begin
            state_6     <= ST_IDLE6;
            sync_start6 <= 1'b0;
          end
          else
          begin
            state_6     <= ST_RUN6;
            sync_start6 <= sync_start6;
          end
        end
        
        default:
        begin
          state_6     <= ST_IDLE6;
          sync_start6 <= 1'b0;
        end
      endcase
    end
  end
  // LANE7, byte reversal
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              begin
                L6_data_in_reg0 <= 0;
                L6_data_in_reg1 <= 0;
                L6_data_in_reg2 <= 0;
                L6_data_in_reg3 <= 0;
                L6_data_in_reg4 <= 0;
                L6_data_in_reg5 <= 0;
                L6_data_in_reg6 <= 0;
              end
            else if (!rstn_IN_POST_INV6_0)
              begin
                L6_data_in_reg0 <= 0;
                L6_data_in_reg1 <= 0;
                L6_data_in_reg2 <= 0;
                L6_data_in_reg3 <= 0;
                L6_data_in_reg4 <= 0;
                L6_data_in_reg5 <= 0;
                L6_data_in_reg6 <= 0;
              end  
            else
              begin
                L6_data_in_reg0 <= { L6_DATA_I[0], L6_DATA_I[1], L6_DATA_I[2], L6_DATA_I[3], L6_DATA_I[4], L6_DATA_I[5], L6_DATA_I[6], L6_DATA_I[7] };
                L6_data_in_reg1 <= L6_data_in_reg0[7 : 0];
                L6_data_in_reg2 <= L6_data_in_reg1;
                L6_data_in_reg3 <= L6_data_in_reg2;
                L6_data_in_reg4 <= L6_data_in_reg3;
                L6_data_in_reg5 <= L6_data_in_reg4;
                L6_data_in_reg6 <= L6_data_in_reg5;
              end
          end

  //--------------------------------------------------------------------
  // SYNC Detection and Locking to the bit adjustment
  //--------------------------------------------------------------------
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              begin
                L6_bit_adjust <= 0;
                L6_sync_detect <= 0;
              end
            else if (!rstn_IN_POST_INV6_0)
              begin
                L6_bit_adjust <= 0;
                L6_sync_detect <= 0;
              end  
           else if (end_of_pckt)
              begin
                L6_bit_adjust <= 0;
                L6_sync_detect <= 0;
              end
           else if(!enable && LP_valid)
            begin 
                if ((L6_data_in_reg2==8'h00)&&(L6_data_in_reg1==8'b00000000)&&(L6_data_in_reg0[7:0]==8'b00011101))
                  begin
                    L6_bit_adjust <= 0;
                    L6_sync_detect <= 1;
                  end
                else
                  if ((L6_data_in_reg2==8'h00)&&(L6_data_in_reg1==8'b00000000)&&(L6_data_in_reg0[7:1]==7'b0011101))
                    begin
                      L6_bit_adjust <= 1;
                      L6_sync_detect <= 1;
                    end
                  else
                    if ((L6_data_in_reg2==8'h00)&&(L6_data_in_reg1==8'b00000000)&&(L6_data_in_reg0[7:2]==6'b011101 ))
                       begin
                        L6_bit_adjust <= 2;
                        L6_sync_detect <= 1;
                      end
                    else
                       if ((L6_data_in_reg2==8'h00)&&(L6_data_in_reg1==8'b00000000)&&(L6_data_in_reg0[7:3]==5'b11101  ))
                        begin
                          L6_bit_adjust <= 3;
                          L6_sync_detect <= 1;
                        end
                      else
                        if ((L6_data_in_reg2==8'h00)&&(L6_data_in_reg1==8'b00000001)&&(L6_data_in_reg0[7:4]==4'b1101   )) 
                          begin
                            L6_bit_adjust <= 4;
                            L6_sync_detect <= 1;
                          end
                        else
                          if ((L6_data_in_reg2==8'h00)&&(L6_data_in_reg1==8'b00000011)&&(L6_data_in_reg0[7:5]==3'b101   ))
                            begin
                              L6_bit_adjust <= 5;
                              L6_sync_detect <= 1;
                            end
                          else
                            if ((L6_data_in_reg2==8'h00)&&(L6_data_in_reg1==8'b00000111)&&(L6_data_in_reg0[7:6]==2'b01   ))
                              begin
                                L6_bit_adjust <= 6;
                                L6_sync_detect <= 1;
                              end
                            else
                              if ((L6_data_in_reg2==8'h00)&&(L6_data_in_reg1==8'b00001110)&&(L6_data_in_reg0[7:7]==1'b1   ))
                                begin
                                  L6_bit_adjust <= 7;
                                  L6_sync_detect <= 1;
                                end
                              else
                                begin
                                  L6_bit_adjust <= L6_bit_adjust;
                                  L6_sync_detect <= L6_sync_detect;
                                end
          end
          else
            begin
              L6_bit_adjust <= L6_bit_adjust;
              L6_sync_detect <= L6_sync_detect;
            end
          end
 
  //--------------------------------------------------------------------
  // OUTPUT after sync detected
  //--------------------------------------------------------------------
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              L6_data_out <= 0;
            else if (!rstn_IN_POST_INV6_0)
              L6_data_out <= 0;  
            else
              if (L6_sync_detect)
                case (L6_bit_adjust)
                  0:
                    L6_data_out <= L6_data_in_reg6;
                  1:
                    L6_data_out <= {L6_data_in_reg6[0],  L6_data_in_reg5[7:1]};
                  2:
                    L6_data_out <= {L6_data_in_reg6[1:0],L6_data_in_reg5[7:2]};
                  3:
                    L6_data_out <= {L6_data_in_reg6[2:0],L6_data_in_reg5[7:3]};
                  4:
                    L6_data_out <= {L6_data_in_reg6[3:0],L6_data_in_reg5[7:4]};
                  5:
                    L6_data_out <= {L6_data_in_reg6[4:0],L6_data_in_reg5[7:5]};
                  6:
                    L6_data_out <= {L6_data_in_reg6[5:0],L6_data_in_reg5[7:6]};
                  7:
                    L6_data_out <= {L6_data_in_reg6[6:0],L6_data_in_reg5[7:7]};
                  default:
                    L6_data_out <= 0;
                endcase
              else
                L6_data_out <= 0;
          end
   
        assign L6_data_out_r = { L6_data_out[0], L6_data_out[1], L6_data_out[2], L6_data_out[3], L6_data_out[4], L6_data_out[5], L6_data_out[6], L6_data_out[7] };
      end
  endgenerate
  
  generate
    if (g_LANE_WIDTH > 7)
      begin
  //--------------------------------------------------------------------
  // FSM for SYNC Enable start Logic -- Lane7
  //--------------------------------------------------------------------  
  always@(posedge CLOCK_I or negedge RESET_N_I)
  begin
    if (!RESET_N_I)
    begin
      state_7     <= 2'd0;
      sync_start7 <= 1'b0;
    end
    else if (!rstn_packet)
    begin
      state_7     <= 2'd0;
      sync_start7 <= 1'b0;
    end
    else
    begin
      case(state_7)
        ST_IDLE7:
        begin
          state_7     <= (enable) ? ST_WAIT7 : 0;
          sync_start7 <= 1'b0;
        end

        ST_WAIT7:
        begin
          if(q_in7_2 == 8'hB8)
          begin
            state_7     <= ST_RUN7;
            sync_start7 <= 1'b1;
          end
          else
          begin
            state_7     <= ST_WAIT7;
            sync_start7 <= 1'b0;
          end
        end

        ST_RUN7:
        begin
          if(end_of_pckt)
          begin
            state_7     <= ST_IDLE7;
            sync_start7 <= 1'b0;
          end
          else
          begin
            state_7     <= ST_RUN7;
            sync_start7 <= sync_start7;
          end
        end
        
        default:
        begin
          state_7     <= ST_IDLE7;
          sync_start7 <= 1'b0;
        end
      endcase
    end
  end

  //--------------------------------------------------------------------
  // LANE8 ,byte reversal
  //--------------------------------------------------------------------
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              begin
                L7_data_in_reg0 <= 0;
                L7_data_in_reg1 <= 0;
                L7_data_in_reg2 <= 0;
                L7_data_in_reg3 <= 0;
                L7_data_in_reg4 <= 0;
                L7_data_in_reg5 <= 0;
                L7_data_in_reg6 <= 0;
              end
            else if (!rstn_IN_POST_INV7_0)
              begin
                L7_data_in_reg0 <= 0;
                L7_data_in_reg1 <= 0;
                L7_data_in_reg2 <= 0;
                L7_data_in_reg3 <= 0;
                L7_data_in_reg4 <= 0;
                L7_data_in_reg5 <= 0;
                L7_data_in_reg6 <= 0;
              end  
            else
              begin
                L7_data_in_reg0 <= { L7_DATA_I[0], L7_DATA_I[1], L7_DATA_I[2], L7_DATA_I[3], L7_DATA_I[4], L7_DATA_I[5], L7_DATA_I[6], L7_DATA_I[7] };
                L7_data_in_reg1 <= L7_data_in_reg0[7 : 0];
                L7_data_in_reg2 <= L7_data_in_reg1;
                L7_data_in_reg3 <= L7_data_in_reg2;
                L7_data_in_reg4 <= L7_data_in_reg3;
                L7_data_in_reg5 <= L7_data_in_reg4;
                L7_data_in_reg6 <= L7_data_in_reg5;
              end
          end

  //--------------------------------------------------------------------
  // SYNC Detection and Locking to the bit adjustment
  //--------------------------------------------------------------------
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              begin
                L7_bit_adjust <= 0;
                L7_sync_detect <= 0;
              end
             else if (!rstn_IN_POST_INV7_0)
              begin
                L7_bit_adjust <= 0;
                L7_sync_detect <= 0;
              end  
            else if (end_of_pckt)
              begin
                L7_bit_adjust <= 0;
                L7_sync_detect <= 0;
              end
            else if(!enable && LP_valid)
            begin 
                if ((L7_data_in_reg2==8'h00)&&(L7_data_in_reg1==8'b00000000)&&(L7_data_in_reg0[7:0]==8'b00011101))
                  begin
                    L7_bit_adjust <= 0;
                    L7_sync_detect <= 1;
                  end
                else
                  if ((L7_data_in_reg2==8'h00)&&(L7_data_in_reg1==8'b00000000)&&(L7_data_in_reg0[7:1]==7'b0011101))
                    begin
                      L7_bit_adjust <= 1;
                      L7_sync_detect <= 1;
                    end
                  else
                    if ((L7_data_in_reg2==8'h00)&&(L7_data_in_reg1==8'b00000000)&&(L7_data_in_reg0[7:2]==6'b011101 ))
                       begin
                        L7_bit_adjust <= 2;
                        L7_sync_detect <= 1;
                      end
                    else
                       if ((L7_data_in_reg2==8'h00)&&(L7_data_in_reg1==8'b00000000)&&(L7_data_in_reg0[7:3]==5'b11101  ))
                        begin
                          L7_bit_adjust <= 3;
                          L7_sync_detect <= 1;
                        end
                      else
                        if ((L7_data_in_reg2==8'h00)&&(L7_data_in_reg1==8'b00000001)&&(L7_data_in_reg0[7:4]==4'b1101   )) 
                          begin
                            L7_bit_adjust <= 4;
                            L7_sync_detect <= 1;
                          end
                        else
                          if ((L7_data_in_reg2==8'h00)&&(L7_data_in_reg1==8'b00000011)&&(L7_data_in_reg0[7:5]==3'b101   ))
                            begin
                              L7_bit_adjust <= 5;
                              L7_sync_detect <= 1;
                            end
                          else
                            if ((L7_data_in_reg2==8'h00)&&(L7_data_in_reg1==8'b00000111)&&(L7_data_in_reg0[7:6]==2'b01   ))
                              begin
                                L7_bit_adjust <= 6;
                                L7_sync_detect <= 1;
                              end
                            else
                              if ((L7_data_in_reg2==8'h00)&&(L7_data_in_reg1==8'b00001110)&&(L7_data_in_reg0[7:7]==1'b1   ))
                                begin
                                  L7_bit_adjust <= 7;
                                  L7_sync_detect <= 1;
                                end
                              else
                                begin
                                  L7_bit_adjust <= L7_bit_adjust;
                                  L7_sync_detect <= L7_sync_detect;
                                end
          end
           else
            begin
              L7_bit_adjust <= L7_bit_adjust;
              L7_sync_detect <= L7_sync_detect;
            end
          end

  //--------------------------------------------------------------------
  // OUTPUT after sync detected
  //--------------------------------------------------------------------
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              L7_data_out <= 0;
            else if (!rstn_IN_POST_INV7_0)
              L7_data_out <= 0;  
            else
              if (L7_sync_detect)
                case (L7_bit_adjust)
                  0:
                    L7_data_out <= L7_data_in_reg6;
                  1:
                    L7_data_out <= {L7_data_in_reg6[0],  L7_data_in_reg5[7:1]};
                  2:
                    L7_data_out <= {L7_data_in_reg6[1:0],L7_data_in_reg5[7:2]};
                  3:
                    L7_data_out <= {L7_data_in_reg6[2:0],L7_data_in_reg5[7:3]};
                  4:
                    L7_data_out <= {L7_data_in_reg6[3:0],L7_data_in_reg5[7:4]};
                  5:
                    L7_data_out <= {L7_data_in_reg6[4:0],L7_data_in_reg5[7:5]};
                  6:
                    L7_data_out <= {L7_data_in_reg6[5:0],L7_data_in_reg5[7:6]};
                  7:
                    L7_data_out <= {L7_data_in_reg6[6:0],L7_data_in_reg5[7:7]};
                  default:
                    L7_data_out <= 0;
                endcase
              else
                L7_data_out <= 0;
          end

        assign L7_data_out_r = { L7_data_out[0], L7_data_out[1], L7_data_out[2], L7_data_out[3], L7_data_out[4], L7_data_out[5], L7_data_out[6], L7_data_out[7] };
      end
  endgenerate

  //--------------------------------------------------------------------
  // Registering Sync_detect signal of all the lanes.
  //--------------------------------------------------------------------
generate
     if (g_LANE_WIDTH >= 1) begin
        always @(posedge CLOCK_I or negedge RESET_N_I) begin
          if(!RESET_N_I) 
          begin
            q_in0_0 <= 0; 
            q_in0_1 <= 0; 
            q_in0_2 <= 0; 
            q_in0_3 <= 0;
            q_in0_4 <= 0;
            q_in0_5 <= 0;
            q_in0_6 <= 0;
            q_in0_7 <= 0; 
            sync0   <= 0; 
            sync0_reg <= 0; 
          end
          else 
          begin
            q_in0_0 <= L0_data_out_r;
			      q_in0_1 <= q_in0_0;
			      q_in0_2 <= q_in0_1;
			      q_in0_3 <= q_in0_2;
            q_in0_4 <= q_in0_3;
            q_in0_5 <= q_in0_4;
            q_in0_6 <= q_in0_5;
            q_in0_7 <= q_in0_6; 
            sync0   <= end_of_pckt ? 0 : (!(|q_in0_2) && !(|q_in0_1) && (q_in0_0==8'hB8) & !sync_start0)? 0:(!(|q_in0_2) && (q_in0_1==8'hB8) & !sync_start0)? 1 : sync0; 
            sync0_reg <= sync0; 
          end
        end
     end
     if (g_LANE_WIDTH >= 2) begin
       always @(posedge CLOCK_I or negedge RESET_N_I) begin
         if(!RESET_N_I) 
         begin
           q_in1_0 <= 0; 
			     q_in1_1 <= 0; 
			     q_in1_2 <= 0; 
			     q_in1_3 <= 0;
           q_in1_4 <= 0;
           q_in1_5 <= 0;
           q_in1_6 <= 0;
           q_in1_7 <= 0; 
           sync1   <= 0;  
           sync1_reg <= 0;
         end
         else 
         begin
           q_in1_0 <= L1_data_out_r; 
			     q_in1_1 <= q_in1_0; 
			     q_in1_2 <= q_in1_1; 
			     q_in1_3 <= q_in1_2;
           q_in1_4 <= q_in1_3;
           q_in1_5 <= q_in1_4;
           q_in1_6 <= q_in1_5;
           q_in1_7 <= q_in1_6; 
           sync1   <= end_of_pckt ? 0 : (!(|q_in1_2) && !(|q_in1_1) && (q_in1_0==8'hB8)& !sync_start1)? 0 : (!(|q_in1_2) && (q_in1_1==8'hB8) & !sync_start1)? 1 : sync1; 
           sync1_reg <= sync1;
         end
       end
    end
    if (g_LANE_WIDTH >= 3) begin
       always @(posedge CLOCK_I or negedge RESET_N_I) begin
           if(!RESET_N_I) 
           begin
             q_in2_0 <= 0;
			       q_in2_1 <= 0;
			       q_in2_2 <= 0;
			       q_in2_3 <= 0;
             q_in2_4 <= 0;
             q_in2_5 <= 0;
             q_in2_6 <= 0;
             q_in2_7 <= 0; 
             sync2   <= 0; 
             sync2_reg <= 0;
           end
           else 
           begin
             q_in2_0 <= L2_data_out_r;
			       q_in2_1 <= q_in2_0;
			       q_in2_2 <= q_in2_1;
			       q_in2_3 <= q_in2_2;
             q_in2_4 <= q_in2_3;
             q_in2_5 <= q_in2_4;
             q_in2_6 <= q_in2_5;
             q_in2_7 <= q_in2_6; 
            sync2    <=  end_of_pckt ? 0 : (!(|q_in2_2) && !(|q_in2_1) && (q_in2_0==8'hB8)& !sync_start2)? 0:(!(|q_in2_2) && (q_in2_1==8'hB8) & !sync_start2)? 1 : sync2; 
            sync2_reg <= sync2;
           end
       end
    end
    if (g_LANE_WIDTH >= 4) begin
       always @(posedge CLOCK_I or negedge RESET_N_I) begin
           if(!RESET_N_I) 
           begin
             q_in3_0 <= 0; 
			       q_in3_1 <= 0; 
			       q_in3_2 <= 0; 
			       q_in3_3 <= 0;
             q_in3_4 <= 0;
             q_in3_5 <= 0;
             q_in3_6 <= 0;
             q_in3_7 <= 0; 
             sync3   <= 0; 
             sync3_reg <= 0;
           end
           else 
           begin
             q_in3_0 <= L3_data_out_r; 
			       q_in3_1 <= q_in3_0; 
			       q_in3_2 <= q_in3_1; 
			       q_in3_3 <= q_in3_2;
             q_in3_4 <= q_in3_3;
             q_in3_5 <= q_in3_4;
             q_in3_6 <= q_in3_5;
             q_in3_7 <= q_in3_6; 
            sync3    <= end_of_pckt ? 0 : (!(|q_in3_2) && !(|q_in3_1) && (q_in3_0==8'hB8)& !sync_start3)? 0:(!(|q_in3_2) && (q_in3_1==8'hB8) & !sync_start3)? 1 : sync3; 
            sync3_reg <= sync3;
           end
       end
   end
   if (g_LANE_WIDTH >= 5) begin
       always @(posedge CLOCK_I or negedge RESET_N_I) begin
           if(!RESET_N_I) 
           begin
             q_in4_0 <= 0; 
			       q_in4_1 <= 0; 
			       q_in4_2 <= 0; 
			       q_in4_3 <= 0;
             q_in4_4 <= 0;
             q_in4_5 <= 0;
             q_in4_6 <= 0;
             q_in4_7 <= 0; 
             sync4   <= 0; 
             sync4_reg <= 0;
           end
           else 
           begin
             q_in4_0 <= L4_data_out_r; 
			       q_in4_1 <= q_in4_0; 
			       q_in4_2 <= q_in4_1; 
			       q_in4_3 <= q_in4_2;
             q_in4_4 <= q_in4_3;
             q_in4_5 <= q_in4_4;
             q_in4_6 <= q_in4_5;
             q_in4_7 <= q_in4_6; 
             sync4    <= end_of_pckt ? 0 : (!(|q_in4_2) && !(|q_in4_1) && (q_in4_0==8'hB8)& !sync_start4)? 0:(!(|q_in4_2) && (q_in4_1==8'hB8) & !sync_start4)? 1 : sync4; 
             sync4_reg <= sync4;
           end
       end
   end
   if (g_LANE_WIDTH >= 6) begin
       always @(posedge CLOCK_I or negedge RESET_N_I) begin
           if(!RESET_N_I) 
           begin
             q_in5_0 <= 0; 
			       q_in5_1 <= 0; 
			       q_in5_2 <= 0; 
			       q_in5_3 <= 0;
             q_in5_4 <= 0;
             q_in5_5 <= 0;
             q_in5_6 <= 0;
             q_in5_7 <= 0; 
             sync5   <= 0;
             sync5_reg <= 0;
           end
           else 
           begin
             q_in5_0 <= L5_data_out_r; 
			       q_in5_1 <= q_in5_0; 
			       q_in5_2 <= q_in5_1; 
			       q_in5_3 <= q_in5_2;
             q_in5_4 <= q_in5_3;
             q_in5_5 <= q_in5_4;
             q_in5_6 <= q_in5_5;
             q_in5_7 <= q_in5_6; 
            sync5    <= end_of_pckt ? 0 : ( !(|q_in5_2) && !(|q_in5_1) && (q_in5_0==8'hB8)& !sync_start5)? 0:( !(|q_in5_2) && (q_in5_1==8'hB8) & !sync_start5)? 1 : sync5; 
            sync5_reg <= sync5;
           end
       end
   end
   if (g_LANE_WIDTH >= 7) begin
       always @(posedge CLOCK_I or negedge RESET_N_I) begin
           if(!RESET_N_I) 
           begin
             q_in6_0 <= 0; 
			       q_in6_1 <= 0; 
			       q_in6_2 <= 0; 
			       q_in6_3 <= 0;
             q_in6_4 <= 0;
             q_in6_5 <= 0;
             q_in6_6 <= 0;
             q_in6_7 <= 0; 
             sync6   <= 0;
             sync6_reg   <= 0;
           end
           else 
           begin
             q_in6_0 <= L6_data_out_r; 
			       q_in6_1 <= q_in6_0; 
			       q_in6_2 <= q_in6_1; 
			       q_in6_3 <= q_in6_2;
             q_in6_4 <= q_in6_3;
             q_in6_5 <= q_in6_4;
             q_in6_6 <= q_in6_5;
             q_in6_7 <= q_in6_6; 
            sync6    <= end_of_pckt ? 0 : ( !(|q_in6_2) && !(|q_in6_1) && (q_in6_0==8'hB8)& !sync_start6)? 0:(!(|q_in6_2) && (q_in6_1==8'hB8) & !sync_start6)? 1 : sync6; 
            sync6_reg <= sync6;
           end
       end
   end
   if (g_LANE_WIDTH >= 8) 
   begin
       always @(posedge CLOCK_I or negedge RESET_N_I) 
       begin
           if(!RESET_N_I) 
           begin
             q_in7_0 <= 0; 
			       q_in7_1 <= 0; 
			       q_in7_2 <= 0; 
			       q_in7_3 <= 0;
             q_in7_4 <= 0;
             q_in7_5 <= 0;
             q_in7_6 <= 0;
             q_in7_7 <= 0; 
             sync7   <= 0;
             sync7_reg   <= 0;
           end
           else 
           begin
             q_in7_0 <= L7_data_out_r; 
			       q_in7_1 <= q_in7_0; 
			       q_in7_2 <= q_in7_1; 
			       q_in7_3 <= q_in7_2;
             q_in7_4 <= q_in7_3;
             q_in7_5 <= q_in7_4;
             q_in7_6 <= q_in7_5;
             q_in7_7 <= q_in7_6; 
             sync7    <= end_of_pckt ? 0 : (!(|q_in7_2) && !(|q_in7_1) && (q_in7_0==8'hB8)& !sync_start7)? 0:( !(|q_in7_2) && (q_in7_1==8'hB8) & !sync_start7)? 1 : sync7; 
             sync7_reg <= sync7;
          end
       end
   end
   
endgenerate

  //--------------------------------------------------------------------
  // Sync Detect for all Lanes
  //--------------------------------------------------------------------
  generate
    if (g_LANE_WIDTH == 1)
      begin
        always
          @(posedge CLOCK_I or
            negedge RESET_N_I)
          begin
            if (!RESET_N_I)
              sync_detect_all_lanes <= 0;
            else
              sync_detect_all_lanes <= (sync0_reg) ? 1 : 0;
          end
      end
    else
      if (g_LANE_WIDTH == 2)
        begin
          always
            @(posedge CLOCK_I or
              negedge RESET_N_I)
            begin
              if (!RESET_N_I)
                sync_detect_all_lanes <= 0;
              else
                sync_detect_all_lanes <= (sync0_reg && sync1_reg) ? 1 : 0;
            end
        end
      else
        if (g_LANE_WIDTH == 4)
          begin
            always
              @(posedge CLOCK_I or
                negedge RESET_N_I)
              begin
                if (!RESET_N_I)
                  sync_detect_all_lanes <= 0;
                else
                  sync_detect_all_lanes <= (sync0_reg && sync1_reg && sync2_reg && sync3_reg) ? 1 : 0;
              end
          end
	 else
      if (g_LANE_WIDTH == 8)
        begin
          always
            @(posedge CLOCK_I or
              negedge RESET_N_I)
            begin
              if (!RESET_N_I)
                sync_detect_all_lanes <= 0;
              else
                sync_detect_all_lanes <= (sync0_reg && sync1_reg && sync2_reg && sync3_reg ) ? 1 : 0;
            end
        end  
  endgenerate

  //--------------------------------------------------------------------
  // FIFO read signal generation
  //--------------------------------------------------------------------
  always
    @(posedge CLOCK_I or
      negedge RESET_N_I)
    begin
      if (!RESET_N_I)
        begin
          q_sync_detect_all_lanes <= 0;
          start_of_pckt           <= 0;
        end
      else
        begin
          q_sync_detect_all_lanes[10 : 0] <= { q_sync_detect_all_lanes[9 : 0], sync_detect_all_lanes };
          start_of_pckt                   <= (q_sync_detect_all_lanes[3] & !q_sync_detect_all_lanes[4])? 1'b1 : 1'b0;
        end
    end

  //--------------------------------------------------------------------
  // 8 FIFO Buffers to store the 8 lanes data and read when all lanes have the SYNC
  //--------------------------------------------------------------------    
  generate
    if (g_LANE_WIDTH >= 1)
      begin
        mipi_csi2_rx_cdcfifo #(
                      .ADDR_WIDTH ( 8 ), 
                      .DATA_WIDTH ( 8 )
                    ) U0
                    (
                      .k_lim   ( 8'h064                     ),
                      .wrrstn  ( sync0_reg                  ),
                      .wrclk   ( CLOCK_I                    ),
                      .wrreq   ( sync0_reg                  ),
                      .wrdata  ( q_in0_3                    ),
                      .wrfull  (                            ),
                      .wrusedw (                            ),
                      .rdrstn  ( q_sync_detect_all_lanes[0] ),
                      .rdclk   ( CLOCK_I                    ),
                      .rdreq   ( q_sync_detect_all_lanes[3] ),
                      .rddata  ( L0_DATA_O                  ),
                      .rdempty (                            ),
                      .rdusedw (                            )
                    );
      end
    if (g_LANE_WIDTH >= 2)
      begin
        mipi_csi2_rx_cdcfifo #(
                      .ADDR_WIDTH ( 8 ), 
                      .DATA_WIDTH ( 8 )
                    ) U1
                    (
                      .k_lim   ( 8'h064                     ),
                      .wrrstn  ( sync1_reg                  ),
                      .wrclk   ( CLOCK_I                    ),
                      .wrreq   ( sync1_reg                  ),
                      .wrdata  ( q_in1_3                    ),
                      .wrfull  (                            ),
                      .wrusedw (                            ),
                      .rdrstn  ( q_sync_detect_all_lanes[0] ),
                      .rdclk   ( CLOCK_I                    ),
                      .rdreq   ( q_sync_detect_all_lanes[3] ),
                      .rddata  ( L1_DATA_O                  ),
                      .rdempty (                            ),
                      .rdusedw (                            )
                    );
      end
    if (g_LANE_WIDTH >= 3)
      begin
        mipi_csi2_rx_cdcfifo #(
                      .ADDR_WIDTH ( 8 ), 
                      .DATA_WIDTH ( 8 )
                      ) U2
                      (
                        .k_lim   ( 8'h064                     ),
                        .wrrstn  ( sync2_reg                  ),
                        .wrclk   ( CLOCK_I                    ),
                        .wrreq   ( sync2_reg                  ),
                        .wrdata  ( q_in2_3                    ),
                        .wrfull  (                            ),
                        .wrusedw (                            ),
                        .rdrstn  ( q_sync_detect_all_lanes[0] ),
                        .rdclk   ( CLOCK_I                    ),
                        .rdreq   ( q_sync_detect_all_lanes[3] ),
                        .rddata  ( L2_DATA_O                  ),
                        .rdempty (                            ),
                        .rdusedw (                            )
                      );
      end
    if (g_LANE_WIDTH >= 4)
      begin
        mipi_csi2_rx_cdcfifo #(
                      .ADDR_WIDTH ( 8 ), 
                      .DATA_WIDTH ( 8 )
                      ) U3
                      (
                        .k_lim   ( 8'h064                     ),
                        .wrrstn  ( sync3_reg                  ),
                        .wrclk   ( CLOCK_I                    ),
                        .wrreq   ( sync3_reg                  ),
                        .wrdata  ( q_in3_3                    ),
                        .wrfull  (                            ),
                        .wrusedw (                            ),
                        .rdrstn  ( q_sync_detect_all_lanes[0] ),
                        .rdclk   ( CLOCK_I                    ),
                        .rdreq   ( q_sync_detect_all_lanes[3] ),
                        .rddata  ( L3_DATA_O                  ),
                        .rdempty (                            ),
                        .rdusedw (                            )
                      );
      end
	if (g_LANE_WIDTH >= 5)
      begin
        mipi_csi2_rx_cdcfifo #(
                      .ADDR_WIDTH ( 8 ), 
                      .DATA_WIDTH ( 8 )
                      ) U4
                      (
                        .k_lim   (8'h064                     ),
                        .wrrstn  (sync4_reg                  ),
                        .wrclk   (CLOCK_I                    ),
                        .wrreq   (sync4_reg                  ),
                        .wrdata  (q_in4_3                    ),
                        .wrfull  (                           ),
                        .wrusedw (                           ),
                        .rdrstn  (q_sync_detect_all_lanes[0] ),
                        .rdclk   (CLOCK_I                    ),
                        .rdreq   (q_sync_detect_all_lanes[3] ),
                        .rddata  (L4_DATA_O                  ),
                        .rdempty (                           ),
                        .rdusedw (                           )
                      );
      end  
	if (g_LANE_WIDTH >= 6)
      begin
        mipi_csi2_rx_cdcfifo #(    
                      .ADDR_WIDTH ( 8 ), 
                      .DATA_WIDTH ( 8 )
                      ) U5
                      (
                        .k_lim   ( 8'h064                     ),
                        .wrrstn  ( sync5_reg                  ),
                        .wrclk   ( CLOCK_I                    ),
                        .wrreq   ( sync5_reg                  ),
                        .wrdata  ( q_in5_3                    ),
                        .wrfull  (                            ),
                        .wrusedw (                            ),
                        .rdrstn  ( q_sync_detect_all_lanes[0] ),
                        .rdclk   ( CLOCK_I                    ),
                        .rdreq   ( q_sync_detect_all_lanes[3] ),
                        .rddata  ( L5_DATA_O                  ),
                        .rdempty (                            ),
                        .rdusedw (                            )
                      );
      end 
     
	if (g_LANE_WIDTH >= 7)
      begin
        mipi_csi2_rx_cdcfifo #(
                      .ADDR_WIDTH ( 8 ), 
                      .DATA_WIDTH ( 8 )
                      ) U6
                      (
                        .k_lim   ( 8'h064                     ),
                        .wrrstn  ( sync6_reg                  ),
                        .wrclk   ( CLOCK_I                    ),
                        .wrreq   ( sync6_reg                  ),
                        .wrdata  ( q_in6_3                    ),
                        .wrfull  (                            ),
                        .wrusedw (                            ),
                        .rdrstn  ( q_sync_detect_all_lanes[0] ),
                        .rdclk   ( CLOCK_I                    ),
                        .rdreq   ( q_sync_detect_all_lanes[3] ),
                        .rddata  ( L6_DATA_O                  ),
                        .rdempty (                            ),
                        .rdusedw (                            )
                      );
      end 
    
    if (g_LANE_WIDTH >= 8)
      begin
        mipi_csi2_rx_cdcfifo #(
                      .ADDR_WIDTH ( 8 ), 
                      .DATA_WIDTH ( 8 )
                      ) U7
                      (
                        .k_lim   ( 8'h064                     ),
                        .wrrstn  ( sync7_reg                  ),
                        .wrclk   ( CLOCK_I                    ),
                        .wrreq   ( sync7_reg                  ),
                        .wrdata  ( q_in7_3                    ),
                        .wrfull  (                            ),
                        .wrusedw (                            ),
                        .rdrstn  ( q_sync_detect_all_lanes[0] ),
                        .rdclk   ( CLOCK_I                    ),
                        .rdreq   ( q_sync_detect_all_lanes[3] ),
                        .rddata  ( L7_DATA_O                  ),
                        .rdempty (                            ),
                        .rdusedw (                            )
                      );
      end    
	
  endgenerate
endmodule/*****************************************************************************************************************************
--
--    File Name    : mipi_csi2_rxdecoder.v 

--    Description  : This module implements High Speed Data decoding of MIPI CSI-2 interface.


-- Targeted device : MICROCHIP-SoC                     
-- Author          : India Solutions Team

-- SVN Revision Information:
-- SVN $Revision: TBD
-- SVN $Date: TBD
--
--
--
-- COPYRIGHT 2022 BY MICROCHIP 
-- THE INFORMATION CONTAINED IN THIS DOCUMENT IS SUBJECT TO LICENSING RESTRICTIONS 
-- FROM MICROCHIP CORP.  IF YOU ARE NOT IN POSSESSION OF WRITTEN AUTHORIZATION FROM 
-- MICROCHIP FOR USE OF THIS FILE, THEN THE FILE SHOULD BE IMMEDIATELY DESTROYED AND 
-- NO BACK-UP OF THE FILE SHOULD BE MADE. 
-- 

--******************************************************************************************************************************/
module mipi_csi2_rxdecoder  
#(
    parameter g_DATAWIDTH         = 8,     // Width of input/output data 
    parameter g_INPUT_DATA_INVERT = 0,     // Choose to invert the incoming input data --  1 : implies invert the incoming data , 0: do not invert the incoming data
    parameter g_LANE_WIDTH        = 4,     // 1: 1 LANE_ONE_1 ,2: 2 LANES,4: 4 LANES
    parameter g_NUM_OF_PIXELS     = 1,     // Number of pixels to output //1: 1Pixel //4: 4Pixels
    parameter g_FIFO_SIZE         = 12,    // Fifo Address width in Byte2pixel conversion module
    parameter g_NO_OF_VC          = 2      // Virtual channel 1 : 1VC , 2: Enable upto 2 VCs
 )
 (
 // Input Ports
   input                                              CAM_CLOCK_I,           // Pixel Clock from sensor
   input                                              READ_CLOCK_I,          // Read clock 
   input                                              RESET_n_I,             // System Reset
   input  wire [7 : 0]                                ChannelA_i,            // Image Data from Lane 1
   input  wire [7 : 0]                                ChannelB_i,            // Image Data from Lane 2
   input  wire [7 : 0]                                ChannelC_i,            // Image Data from Lane 3
   input  wire [7 : 0]                                ChannelD_i,            // Image Data from Lane 4
   input  wire [7 : 0]                                ChannelE_i,            // Image Data from Lane 5
   input  wire [7 : 0]                                ChannelF_i,            // Image Data from Lane 6
   input  wire [7 : 0]                                ChannelG_i,            // Image Data from Lane 7
   input  wire [7 : 0]                                ChannelH_i, 	         // Image Data from Lane 8
   input                                              start_of_pckt_i,
 // Output Ports
   output wire [g_DATAWIDTH *g_NUM_OF_PIXELS - 1 : 0] data_out_VC0,          // Image Pixel Data output from Sensor interface VC0
   output wire [g_DATAWIDTH *g_NUM_OF_PIXELS - 1 : 0] data_out_VC1,          // Image Pixel Data output from Sensor interface VC1
   output wire [g_DATAWIDTH *g_NUM_OF_PIXELS - 1 : 0] data_out_VC2,          // Image Pixel Data output from Sensor interface VC2
   output wire [g_DATAWIDTH *g_NUM_OF_PIXELS - 1 : 0] data_out_VC3,          // Image Pixel Data output from Sensor interface VC3
   output reg  [7:0]                                  data_type_o,           // MIPI Data Type
   output reg  [1:0]                                  virtual_channel_o,     // Virtual Channel Number (2-bits)
   output reg                                         ecc_error_o, 	         // MIPI Packet Error Correction Code
   output reg                                         crc_error_o, 	         // MIPI Packet Error Correction Code
   output reg  [15 : 0]                               word_count_o,          // Output Horizontal Resolution

   output reg                                         frame_start_VC0_o,     // Image Frame start pulse
   output reg                                         frame_end_VC0_o,       // Image Frame End pulse
   output reg                                         frame_valid_VC0_o,     // Image Active frame Valid pulse
   output wire                                        line_start_VC0_o,      // Image Line start pulse
   output wire                                        line_end_VC0_o,        // Image Line End pulse
   output wire                                        line_valid_VC0_o,      // Image data pixel Valid

   output reg                                         frame_start_VC1_o,     // Image Frame start pulse
   output reg                                         frame_end_VC1_o,       // Image Frame End pulse
   output reg                                         frame_valid_VC1_o,     // Image Active frame Valid pulse
   output wire                                        line_start_VC1_o,      // Image Line start pulse
   output wire                                        line_end_VC1_o,        // Image Line End pulse
   output wire                                        line_valid_VC1_o,      // Image data pixel Valid

   output reg                                         frame_start_VC2_o,     // Image Frame start pulse
   output reg                                         frame_end_VC2_o,       // Image Frame End pulse
   output reg                                         frame_valid_VC2_o,     // Image Active frame Valid pulse
   output wire                                        line_start_VC2_o,      // Image Line start pulse
   output wire                                        line_end_VC2_o,        // Image Line End pulse
   output wire                                        line_valid_VC2_o,      // Image data pixel Valid

   output reg                                         frame_start_VC3_o,     // Image Frame start pulse
   output reg                                         frame_end_VC3_o,       // Image Frame End pulse
   output reg                                         frame_valid_VC3_o,     // Image Active frame Valid pulse
   output wire                                        line_start_VC3_o,      // Image Line start pulse
   output wire                                        line_end_VC3_o,        // Image Line End pulse
   output wire                                        line_valid_VC3_o,      // Image data pixel Valid

   output reg [15 : 0]                                frame_number_VC0_o,    // Frame number - vc0
   output reg [15 : 0]                                frame_number_VC1_o,    // Frame number - vc1
   output reg [15 : 0]                                frame_number_VC2_o,    // Frame number - vc2
   output reg [15 : 0]                                frame_number_VC3_o     // Frame number - vc3
 );

 // ----------------------------------------------
 // Parameters Declaration
 // ----------------------------------------------

  parameter SHIFT_REG_WIDTH = 16;
  parameter g_FSH_VC0       = 16'hb800;
  parameter g_FEH_VC0       = 16'hb801;  
  parameter g_LSH_VC0       = (g_DATAWIDTH == 24) ? 16'hb824 : (g_DATAWIDTH == 16) ? 16'hb82e: (g_DATAWIDTH == 14) ? 16'hb82d: (g_DATAWIDTH == 10) ? 16'hb82b: (g_DATAWIDTH == 12) ? 16'hb82c : 16'hb82a ; 
  
  parameter g_FSH_VC1       = 16'hb840;
  parameter g_FEH_VC1       = 16'hb841;  
  parameter g_LSH_VC1       = (g_DATAWIDTH == 24) ? 16'hb864 : (g_DATAWIDTH == 16) ? 16'hb86e: (g_DATAWIDTH == 14) ? 16'hb86d: (g_DATAWIDTH == 10) ? 16'hb86b: (g_DATAWIDTH == 12) ? 16'hb86c : 16'hb86a ; 
  
  parameter g_FSH_VC2       = 16'hb880;
  parameter g_FEH_VC2       = 16'hb881;  
  parameter g_LSH_VC2       = (g_DATAWIDTH == 24) ? 16'hb8a4 : (g_DATAWIDTH == 16) ? 16'hb8ae: (g_DATAWIDTH == 14) ? 16'hb8ad: (g_DATAWIDTH == 10) ? 16'hb8ab: (g_DATAWIDTH == 12) ? 16'hb8ac : 16'hb8aa ; 

  parameter g_FSH_VC3       = 16'hb8C0;
  parameter g_FEH_VC3       = 16'hb8C1;  
  parameter g_LSH_VC3       = (g_DATAWIDTH == 24) ? 16'hb8e4 : (g_DATAWIDTH == 16) ? 16'hb8ee: (g_DATAWIDTH == 14) ? 16'hb8ed: (g_DATAWIDTH == 10) ? 16'hb8eb: (g_DATAWIDTH == 12) ? 16'hb8ec : 16'hb8ea ; 

  parameter g_USER_DT1_VC0  = 16'hb830 ;
  parameter g_USER_DT2_VC0  = 16'hb831 ;
  parameter g_USER_DT3_VC0  = 16'hb832 ;
  parameter g_USER_DT4_VC0  = 16'hb833 ;
  parameter g_USER_DT5_VC0  = 16'hb834 ;
  parameter g_USER_DT6_VC0  = 16'hb835 ;
  parameter g_USER_DT7_VC0  = 16'hb836 ;
  parameter g_USER_DT8_VC0  = 16'hb837 ;

  parameter g_USER_DT1_VC1  = 16'hb870 ;
  parameter g_USER_DT2_VC1  = 16'hb871 ;
  parameter g_USER_DT3_VC1  = 16'hb872 ;
  parameter g_USER_DT4_VC1  = 16'hb873 ;
  parameter g_USER_DT5_VC1  = 16'hb874 ;
  parameter g_USER_DT6_VC1  = 16'hb875 ;
  parameter g_USER_DT7_VC1  = 16'hb876 ;
  parameter g_USER_DT8_VC1  = 16'hb877 ;

  parameter g_USER_DT1_VC2  = 16'hb8B0 ;
  parameter g_USER_DT2_VC2  = 16'hb8B1 ;
  parameter g_USER_DT3_VC2  = 16'hb8B2 ;
  parameter g_USER_DT4_VC2  = 16'hb8B3 ;
  parameter g_USER_DT5_VC2  = 16'hb8B4 ;
  parameter g_USER_DT6_VC2  = 16'hb8B5 ;
  parameter g_USER_DT7_VC2  = 16'hb8B6 ;
  parameter g_USER_DT8_VC2  = 16'hb8B7 ;

  parameter g_USER_DT1_VC3  = 16'hb8F0 ;
  parameter g_USER_DT2_VC3  = 16'hb8F1 ;
  parameter g_USER_DT3_VC3  = 16'hb8F2 ;
  parameter g_USER_DT4_VC3  = 16'hb8F3 ;
  parameter g_USER_DT5_VC3  = 16'hb8F4 ;
  parameter g_USER_DT6_VC3  = 16'hb8F5 ;
  parameter g_USER_DT7_VC3  = 16'hb8F6 ;
  parameter g_USER_DT8_VC3  = 16'hb8F7 ;

  parameter IDLE_FS         = 0,
            FS1             = 1,
            FS2             = 2,
            FS3             = 3,
            SYNC_LANE0      = 4,
            WC_0            = 5,
            WC_1            = 6,
            LENGTH          = 7,
            PAYLOAD         = 8,
            LINE_END        = 9,
            LE1             = 10, 
            LE2             = 11, 
            FRAME_END       = 12, 
            FE1             = 13, 
            FE2             = 14, 
            FE3             = 15, 

            FS1_VC1         = 16,
            FS2_VC1         = 17,
            FS3_VC1         = 18,
            FRAME_END_VC1   = 19, 
            FE1_VC1         = 20, 
            FE2_VC1         = 21, 
            FE3_VC1         = 22, 

            FS1_VC2         = 23,
            FS2_VC2         = 24,
            FS3_VC2         = 25,
            FRAME_END_VC2   = 26, 
            FE1_VC2         = 27, 
            FE2_VC2         = 28, 
            FE3_VC2         = 29, 

            FS1_VC3         = 30,
            FS2_VC3         = 31,
            FS3_VC3         = 32,
            FRAME_END_VC3   = 33, 
            FE1_VC3         = 34, 
            FE2_VC3         = 35, 
            FE3_VC3         = 36; 

  parameter L1_SYNC_FRAME   = 0,
            L1_FS           = 1,
            L1_FS1          = 2,
            L1_SYNC_LINE    = 3,
            L1_WC_0         = 4,
            L1_WC_1         = 5,
            L1_PAYLOAD      = 6,
            L1_LE_CRC       = 7;
  parameter L4_SYNC_FRAME   = 0,
            L4_FS           = 1,
            L4_SYNC_LINE    = 2,
            L4_WC           = 3,
            L4_PAYLOAD      = 4,
            L4_LE_CRC       = 5;
  parameter L8_SYNC_FRAME   = 0 ,
            L8_FS           = 1,
            L8_SYNC_LINE    = 2,
            L8_WC           = 3,
            L8_PAYLOAD      = 4,
            L8_LE_CRC       = 5;  
 // ----------------------------------------------
 // Registers declarations       
 // ----------------------------------------------

  reg [g_LANE_WIDTH *8 - 1 : 0] serial_data, data_out_VC0_r,
                                data_out_VC1_r,data_out_VC2_r,
                                data_out_VC3_r,serial_data_reg;
  reg [SHIFT_REG_WIDTH - 1 : 0] shift_reg;
  reg                           pixel_valid_out_VC0;
  reg                           pixel_valid_out_VC1;
  reg                           pixel_valid_out_VC2;
  reg                           pixel_valid_out_VC3;
  reg [7 : 0]                   data_in_reverse_L0,
                                data_in_reverse_L1,
                                data_in_reverse_L2,
                                data_in_reverse_L3,
			                          data_in_reverse_L4,
			                          data_in_reverse_L5,
			                          data_in_reverse_L6,
			                          data_in_reverse_L7;
  reg [15 : 0]                  pixel_count;
  reg [7 : 0]                   fn_0;
  reg [7 : 0]                   fn_1;

  reg [7 : 0]                   fn_VC1_0;
  reg [7 : 0]                   fn_VC1_1;

  reg [7 : 0]                   fn_VC2_0;
  reg [7 : 0]                   fn_VC2_1;

  reg [7 : 0]                   fn_VC3_0;
  reg [7 : 0]                   fn_VC3_1;

  reg [7 : 0]                   fn_end_0;
  reg [7 : 0]                   fn_end_1;

  reg [7 : 0]                   fn_end_VC1_0;
  reg [7 : 0]                   fn_end_VC1_1;

  reg [7 : 0]                   fn_end_VC2_0;
  reg [7 : 0]                   fn_end_VC2_1;

  reg [7 : 0]                   fn_end_VC3_0;
  reg [7 : 0]                   fn_end_VC3_1;

  reg [7 : 0]                   wc1;
  reg [7 : 0]                   wc2;
  reg [5 : 0]                   dt_i;
  reg [5 : 0]                   state_FS;
  wire                          enable;
  wire                          fs,fe,f_out;
  wire                          fs_VC1,fe_VC1,f_out_VC1;
  wire                          fs_VC2,fe_VC2,f_out_VC2;
  wire                          fs_VC3,fe_VC3,f_out_VC3;
  reg                           fv_reg,
                                fv_reg1,
	                              fv_reg2;
  reg                           fv_reg_VC1,
                                fv_reg_VC1_1,
	                              fv_reg_VC1_2;       
  reg                           fv_reg_VC2,
                                fv_reg_VC2_1,
	                              fv_reg_VC2_2;    
  reg                           fv_reg_VC3,
                                fv_reg_VC3_1,
	                              fv_reg_VC3_2;                                                                                      
  wire [15:0]                   crc_out;     
  wire                          crc_out_en;              
  wire [5:0]                    data_type_reg0;           
  reg  [5:0]                    data_type_reg1;           
  reg  [5:0]                    data_type_reg2;     
  wire                          ecc_error_reg0;           
  reg                           ecc_error_reg1;           
  reg                           ecc_error_reg2;   
  reg                           ecc_error_ready; // ecc_error on Byte Clock  
  reg                           ecc_error_done;  // ecc_error on Pixel Clock  
  reg                           ecc_error_out;     
  wire [15 : 0]                 word_count_reg0;         
  reg  [15 : 0]                 word_count_reg1;         
  reg  [15 : 0]                 word_count_reg2;         
  reg  [15 : 0]                 word_count_out;    
  wire [1:0]                    virtual_channel_reg0;
  reg  [1:0]                    virtual_channel_reg1;
  reg  [1:0]                    virtual_channel_reg2;
  reg  [1:0]                    virtual_channel;
  reg                           frame_valid_out_VC0;
  reg                           frame_valid_out_VC1;
  reg                           frame_valid_out_VC2;
  reg                           frame_valid_out_VC3;
  reg                           sop;
  reg                           sop_reg;
  reg                           error_done_cclk_reg0;
  reg                           error_done_cclk_reg1;
  reg                           crc_err_done_clk_reg0;
  reg                           crc_err_done_clk_reg1;
  reg                           crc_reset;
  reg                           crc_enable;
  reg [63:0]                    crc_capture_data;
  reg [15:0]                    crc_received;
  reg [15:0]                    crc_calculated;
  reg [3:0]                     rxd_lanewidth;
  reg                           crc_check_en;
  wire                          crc_error;

  wire                          crc_error_reg0;           
  reg                           crc_error_reg1;           
  reg                           crc_error_reg2;   
  reg                           crc_error_ready; // ecc_error on Byte Clock  
  reg                           crc_error_done;  // ecc_error on Pixel Clock  

  


 // ----------------------------------------------
 // Continuous assignaments
 // ----------------------------------------------
	  
  assign enable               = 1'b0;
  assign data_type_reg0       = dt_i;
  assign ecc_error_reg0       = ecc_error_ready;
  assign crc_error_reg0       = crc_error_ready;
  assign word_count_reg0      = word_count_out;
  assign virtual_channel_reg0 = virtual_channel;
  assign crc_error            = (crc_check_en && (crc_received != crc_calculated)) ? 1'b1 : 1'b0; 
  
 // ----------------------------------------------
 // no of lanes register
 // ----------------------------------------------
  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      rxd_lanewidth  <= 4'd0;
      crc_check_en   <= 1'b0;
      crc_calculated <= 16'd0;
    end
    else
    begin
      rxd_lanewidth  <= g_LANE_WIDTH;
      crc_check_en   <= crc_out_en;
      crc_calculated <= {crc_out[0], crc_out[1], crc_out[2], crc_out[3], 
                                        crc_out[4], crc_out[5], crc_out[6], crc_out[7],
                                        crc_out[8], crc_out[9], crc_out[10], crc_out[11],
                                        crc_out[12], crc_out[13], crc_out[14], crc_out[15]};
    end
    end
 // ----------------------------------------------
 // Process to Reverse the Incoming data Lane0
 // ----------------------------------------------
  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      data_in_reverse_L0 <= 8'd0;
    end
    else
      if (!enable)
      begin
        if (g_INPUT_DATA_INVERT)
          data_in_reverse_L0 <= { ChannelA_i[0], ChannelA_i[1], ChannelA_i[2], ChannelA_i[3], ChannelA_i[4], ChannelA_i[5], ChannelA_i[6], ChannelA_i[7] };
        else
          data_in_reverse_L0 <= ChannelA_i;
      end
    end

 // ----------------------------------------------
 // Process to Reverse the Incoming data Lane1
 // ----------------------------------------------
  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
      data_in_reverse_L1 <= 8'd0;
    else
      if (!enable)
      begin
        if (g_INPUT_DATA_INVERT)
          data_in_reverse_L1 <= { ChannelB_i[0], ChannelB_i[1], ChannelB_i[2], ChannelB_i[3], ChannelB_i[4], ChannelB_i[5], ChannelB_i[6], ChannelB_i[7] };
        else
          data_in_reverse_L1 <= ChannelB_i;
      end
    end

 // ----------------------------------------------
 // Process to Reverse the Incoming data Lane2
 // ----------------------------------------------
  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      data_in_reverse_L2 <= 8'd0;
    end
    else
      if (!enable)
      begin
        if (g_INPUT_DATA_INVERT)
          data_in_reverse_L2 <= { ChannelC_i[0], ChannelC_i[1], ChannelC_i[2], ChannelC_i[3], ChannelC_i[4], ChannelC_i[5], ChannelC_i[6], ChannelC_i[7] };
        else
          data_in_reverse_L2 <= ChannelC_i;
      end
    end

 // ----------------------------------------------
 // Process to Reverse the Incoming data Lane3
 // ----------------------------------------------
  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
      data_in_reverse_L3 <= 8'd0;
    else
      if (!enable)
      begin
        if (g_INPUT_DATA_INVERT)
          data_in_reverse_L3 <= { ChannelD_i[0], ChannelD_i[1], ChannelD_i[2], ChannelD_i[3], ChannelD_i[4], ChannelD_i[5], ChannelD_i[6], ChannelD_i[7] };
        else
          data_in_reverse_L3 <= ChannelD_i;
      end
    end

 // ----------------------------------------------
 // Process to Reverse the Incoming data Lane4
 // ----------------------------------------------
  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
      data_in_reverse_L4 <= 8'd0;
    else
      if (!enable)
      begin
        if (g_INPUT_DATA_INVERT)
          data_in_reverse_L4 <= { ChannelE_i[0], ChannelE_i[1], ChannelE_i[2], ChannelE_i[3], ChannelE_i[4], ChannelE_i[5], ChannelE_i[6], ChannelE_i[7] };
        else
          data_in_reverse_L4 <= ChannelE_i;
      end
    end

 // ----------------------------------------------
 // Process to Reverse the Incoming data Lane 5
 // ----------------------------------------------
  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
      data_in_reverse_L5 <= 8'd0;
    else
      if (!enable)
      begin
        if (g_INPUT_DATA_INVERT)
          data_in_reverse_L5 <= { ChannelF_i[0], ChannelF_i[1], ChannelF_i[2], ChannelF_i[3], ChannelF_i[4], ChannelF_i[5], ChannelF_i[6], ChannelF_i[7] };
        else
          data_in_reverse_L5 <= ChannelF_i;
      end
    end

 // ----------------------------------------------
 // Process to Reverse the Incoming data Lane6
 // ----------------------------------------------
  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
      data_in_reverse_L6 <= 8'd0;
    else
      if (!enable)
      begin
        if (g_INPUT_DATA_INVERT)
          data_in_reverse_L6 <= { ChannelG_i[0], ChannelG_i[1], ChannelG_i[2], ChannelG_i[3], ChannelG_i[4], ChannelG_i[5], ChannelG_i[6], ChannelG_i[7] };
        else
          data_in_reverse_L6 <= ChannelG_i;
      end
    end

 // ----------------------------------------------
 // Process to Reverse the Incoming data Lane7
 // ----------------------------------------------
  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
      data_in_reverse_L7 <= 8'd0;
    else
      if (!enable)
      begin
        if (g_INPUT_DATA_INVERT)
          data_in_reverse_L7 <= { ChannelH_i[0], ChannelH_i[1], ChannelH_i[2], ChannelH_i[3], ChannelH_i[4], ChannelH_i[5], ChannelH_i[6], ChannelH_i[7] };
        else
          data_in_reverse_L7 <= ChannelH_i;
      end
    end	

 // ----------------------------------------------
 // Process to merge the data from different lanes 
 // ----------------------------------------------
  // ONE LANE
  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      serial_data[((g_LANE_WIDTH*8)-1) : 0] <= {(g_LANE_WIDTH*8){1'b0}};
    end
    else
    begin
      if (g_LANE_WIDTH == 1)
      begin
        serial_data[((g_LANE_WIDTH*8)-1) : 0]  <= data_in_reverse_L0;
      end
      else if (g_LANE_WIDTH == 2)
      begin
        serial_data[((g_LANE_WIDTH*8)-1) : 0]  <= { data_in_reverse_L1 ,data_in_reverse_L0};
      end
      else if (g_LANE_WIDTH == 4)
      begin
         serial_data[((g_LANE_WIDTH*8)-1) : 0] <= {data_in_reverse_L3, data_in_reverse_L2 ,data_in_reverse_L1 ,data_in_reverse_L0};
      end
      else if (g_LANE_WIDTH == 8)
      begin
        serial_data[((g_LANE_WIDTH*8)-1) : 0]  <= { data_in_reverse_L7, data_in_reverse_L6,data_in_reverse_L5, data_in_reverse_L4,data_in_reverse_L3, data_in_reverse_L2 ,data_in_reverse_L1 ,data_in_reverse_L0};
      end
      else 
      begin
         serial_data[((g_LANE_WIDTH*8)-1) : 0] <= {(g_LANE_WIDTH*8){1'b0}};
      end
    end
  end

 // ----------------------------------------------
 // EIGHT LANES serial data register
 // ----------------------------------------------
  generate if (g_LANE_WIDTH == 8)
  begin
	  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
    begin
      if (!RESET_n_I)
      begin
        serial_data_reg <= 64'b0;
      end
      else
        serial_data_reg <= serial_data;
    end	
  end        
  endgenerate   

 // ----------------------------------------------
 // Process to store 16-bit data
 // ----------------------------------------------
  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      shift_reg <= 16'b0;
    end
    else
      if (!enable)
      begin
        shift_reg <= { shift_reg[SHIFT_REG_WIDTH - 9 : 0], serial_data[7 : 0] };
      end
  end

 // ----------------------------------------------
 // FSM to Decode Incoming Packets -- 1Lane
 // ----------------------------------------------
  generate if (g_LANE_WIDTH == 1)
  begin
    always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
    begin
      if (!RESET_n_I)
      begin
        state_FS            <= IDLE_FS;
				frame_valid_out_VC0 <= 1'b0;
				frame_valid_out_VC1 <= 1'b0;
				frame_valid_out_VC2 <= 1'b0;
				frame_valid_out_VC3 <= 1'b0;
				dt_i                <= 0;
        virtual_channel     <= 2'd0;
				ecc_error_out       <= 0;
        pixel_valid_out_VC0 <= 1'b0;
        pixel_valid_out_VC1 <= 1'b0;
        pixel_valid_out_VC2 <= 1'b0;
        pixel_valid_out_VC3 <= 1'b0;
        pixel_count         <= 16'b0;
        fn_0                <= 8'd0;
        fn_1                <= 8'd0;
        fn_VC1_0            <= 8'd0;
        fn_VC1_1            <= 8'd0;
        fn_end_0            <= 8'd0;
        fn_end_1            <= 8'd0;
        fn_end_VC1_0        <= 8'd0;
        fn_end_VC1_1        <= 8'd0;
        frame_number_VC0_o  <= 16'd0;
        frame_number_VC1_o  <= 16'd0;
        frame_number_VC2_o  <= 16'd0;
        frame_number_VC3_o  <= 16'd0;
        wc1                 <= 8'd0;
        wc2                 <= 8'd0;
        word_count_out      <= 16'hFFFF;
        data_out_VC0_r      <= 0;
        data_out_VC1_r      <= 0;
        data_out_VC2_r      <= 0;
        data_out_VC3_r      <= 0;
        crc_capture_data    <= 64'd0;
        crc_reset           <= 1'b0;
        crc_enable          <= 1'b0;
        crc_received        <= 16'd0;
      end
      else
        if (!enable)
        begin
        case (state_FS)
          IDLE_FS:
          begin
            crc_capture_data    <= 64'd0;
            crc_reset           <= 1'b0;
            crc_enable          <= 1'b0;
            crc_received        <= 16'd0;
            if (shift_reg == g_FSH_VC0)
            begin
							frame_valid_out_VC0 <= 1'b1;
              dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
							state_FS            <= FS1;
            end
            else
              state_FS <= IDLE_FS;
          end

          FS1:
          begin
            state_FS  <= FS2;
            fn_0      <= shift_reg[7 : 0];
            crc_reset <= 1'b0;
          end

          FS2:
          begin
            state_FS  <= FS3;
            fn_1      <= shift_reg[7 : 0];
            crc_reset <= 1'b0;
          end
          
          FS3:
          begin
            state_FS            <= SYNC_LANE0;
            frame_number_VC0_o  <= { fn_1, fn_0 };
            ecc_error_out       <= ecc_error(({fn_1,fn_0}), (virtual_channel) , (dt_i) , (shift_reg[7:0])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
            crc_reset           <= 1'b0;
          end
          
          SYNC_LANE0:
          begin
						ecc_error_out <= 1'b0;
            crc_reset           <= sop_reg;
            crc_capture_data    <= 64'd0;
            crc_received        <= 16'd0;
            if (shift_reg == g_FSH_VC0)                      // Frame start - VC0
            begin
							frame_valid_out_VC0 <= 1'b1;
              dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
							state_FS            <= FS1;
            end

            else if (shift_reg == g_FSH_VC1)                  // Frame start - VC1
            begin
							frame_valid_out_VC1 <= 1'b1;
              dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
							state_FS            <= FS1_VC1;
            end

            else if (shift_reg == g_FSH_VC2)                  // Frame start - VC2
            begin
							frame_valid_out_VC2 <= 1'b1;
              dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
							state_FS            <= FS1_VC2;
            end

            else if (shift_reg == g_FSH_VC3)                  // Frame start - VC3
            begin
							frame_valid_out_VC3 <= 1'b1;
              dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
							state_FS            <= FS1_VC3;
            end

            else if (shift_reg == g_FEH_VC0)                  // Frame End VC0
            begin
              dt_i            <= shift_reg[5:0];
              virtual_channel <= shift_reg[7:6];
              state_FS        <= FRAME_END;
            end

            else if (shift_reg == g_FEH_VC1)                 // Frame End VC1
            begin
              dt_i            <= shift_reg[5:0];
              virtual_channel <= shift_reg[7:6];
              state_FS        <= FRAME_END_VC1;
            end

            else if (shift_reg == g_FEH_VC2)                 // Frame End VC2
            begin
              dt_i            <= shift_reg[5:0];
              virtual_channel <= shift_reg[7:6];
              state_FS        <= FRAME_END_VC2;
            end

            else if (shift_reg == g_FEH_VC3)                 // Frame End VC2
            begin
              dt_i            <= shift_reg[5:0];
              virtual_channel <= shift_reg[7:6];
              state_FS        <= FRAME_END_VC3;
            end

            else if (shift_reg == g_LSH_VC0)                 // Line start VC0
            begin
              pixel_valid_out_VC0 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if (shift_reg == g_LSH_VC1)                 // Line start VC1
            begin
              pixel_valid_out_VC1 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if (shift_reg == g_LSH_VC2)                 // Line start VC2
            begin
              pixel_valid_out_VC2 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if (shift_reg == g_LSH_VC3)                 // Line start VC3
            begin
              pixel_valid_out_VC3 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if ((shift_reg == g_USER_DT1_VC0 ) || (shift_reg == g_USER_DT2_VC0 ))  // User Data Types VC0
            begin
              pixel_valid_out_VC0 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if ((shift_reg == g_USER_DT3_VC0 ) || (shift_reg == g_USER_DT4_VC0 )) // User Data Types VC0
            begin
              pixel_valid_out_VC0 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if ((shift_reg == g_USER_DT5_VC0 ) || (shift_reg == g_USER_DT6_VC0 )) // User Data Types VC0
            begin
              pixel_valid_out_VC0 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if ((shift_reg == g_USER_DT7_VC0 ) || (shift_reg == g_USER_DT8_VC0 )) // User Data Types VC0
            begin
              pixel_valid_out_VC0 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end  

            else if ((shift_reg == g_USER_DT1_VC1 ) || (shift_reg == g_USER_DT2_VC1 )) // User Data Types VC1
            begin
              pixel_valid_out_VC1 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if ((shift_reg == g_USER_DT3_VC1 ) || (shift_reg == g_USER_DT4_VC1 )) // User Data Types VC1
            begin
              pixel_valid_out_VC1 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if ((shift_reg == g_USER_DT5_VC1 ) || (shift_reg == g_USER_DT6_VC1 )) // User Data Types VC1
            begin
              pixel_valid_out_VC1 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if ((shift_reg == g_USER_DT7_VC1 ) || (shift_reg == g_USER_DT8_VC1 )) // User Data Types VC1
            begin
              pixel_valid_out_VC1 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end  

            else if ((shift_reg == g_USER_DT1_VC2 ) || (shift_reg == g_USER_DT2_VC2 ))  // User Data Types VC2
            begin
              pixel_valid_out_VC2 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if ((shift_reg == g_USER_DT3_VC2 ) || (shift_reg == g_USER_DT4_VC2 )) // User Data Types VC2
            begin
              pixel_valid_out_VC2 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if ((shift_reg == g_USER_DT5_VC2 ) || (shift_reg == g_USER_DT6_VC2 )) // User Data Types VC2
            begin
              pixel_valid_out_VC2 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if ((shift_reg == g_USER_DT7_VC2 ) || (shift_reg == g_USER_DT8_VC2 )) // User Data Types VC2
            begin
              pixel_valid_out_VC2 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if ((shift_reg == g_USER_DT1_VC3 ) || (shift_reg == g_USER_DT3_VC3 ))  // User Data Types VC3
            begin
              pixel_valid_out_VC3 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if ((shift_reg == g_USER_DT3_VC3 ) || (shift_reg == g_USER_DT4_VC3 )) // User Data Types VC3
            begin
              pixel_valid_out_VC3 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if ((shift_reg == g_USER_DT5_VC3 ) || (shift_reg == g_USER_DT6_VC3 )) // User Data Types VC3
            begin
              pixel_valid_out_VC3 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end

            else if ((shift_reg == g_USER_DT7_VC3 ) || (shift_reg == g_USER_DT8_VC3 )) // User Data Types VC3
            begin
              pixel_valid_out_VC3 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
            end
            else if (shift_reg == 6'h12)          // Embedded data 
            begin
              pixel_valid_out_VC0 <= 0;
              pixel_valid_out_VC1 <= 0;
              pixel_valid_out_VC2 <= 0;
              pixel_valid_out_VC3 <= 0;
						  dt_i                <= shift_reg[5:0];
              virtual_channel     <= shift_reg[7:6];
              state_FS            <= WC_0;
						  frame_valid_out_VC0 <= frame_valid_out_VC0;
						  frame_valid_out_VC1 <= frame_valid_out_VC1;
						  frame_valid_out_VC2 <= frame_valid_out_VC2;
						  frame_valid_out_VC3 <= frame_valid_out_VC3;
            end
            else
            begin
              pixel_valid_out_VC0 <= 0;
              pixel_valid_out_VC1 <= 0;
              pixel_valid_out_VC2 <= 0;
              pixel_valid_out_VC3 <= 0;
              state_FS            <= SYNC_LANE0;
            end
          end

          WC_0:
          begin
            wc1       <= shift_reg[7 : 0];
            state_FS  <= WC_1;
            crc_reset <= 1'b0;
          end

          WC_1:
          begin
            wc2      <= shift_reg[7 : 0];
            state_FS <= LENGTH;
            crc_reset <= 1'b0;
          end
                    
          LENGTH:
          begin
            word_count_out   <= { wc2, wc1 };                        
					  ecc_error_out    <= ecc_error(({wc2, wc1}), (virtual_channel) , (dt_i) , (shift_reg[7:0])); // ecc_error({wordcount_received,vc_received,data_type_received,ecc_received})
            state_FS         <= PAYLOAD;
            crc_reset        <= 1'b0;
            crc_enable       <= 1'b1;
            crc_capture_data <= {56'd0,serial_data[7:0]};
          end

          PAYLOAD:
          begin
					  ecc_error_out    <= 1'b0;
            crc_reset        <= 1'b0;
            crc_enable       <= (pixel_count >= word_count_out-1) ? 1'b0 : 1'b1;
            crc_capture_data <= (pixel_count >= word_count_out-1) ?  'd0: {56'd0,serial_data[7:0]};
            if (pixel_count < word_count_out)
            begin
              pixel_count         <= pixel_count + 1;
              pixel_valid_out_VC0 <= (virtual_channel == 2'd0) ? 1 : 0;
              pixel_valid_out_VC1 <= (virtual_channel == 2'd1) ? 1 : 0;
              pixel_valid_out_VC2 <= (virtual_channel == 2'd2) ? 1 : 0;
              pixel_valid_out_VC3 <= (virtual_channel == 2'd3) ? 1 : 0;
              
              data_out_VC0_r      <= (virtual_channel == 2'd0) ? shift_reg[7 : 0] : 0;
              data_out_VC1_r      <= (virtual_channel == 2'd1) ? shift_reg[7 : 0] : 0;
              data_out_VC2_r      <= (virtual_channel == 2'd2) ? shift_reg[7 : 0] : 0;
              data_out_VC3_r      <= (virtual_channel == 2'd3) ? shift_reg[7 : 0] : 0;
              state_FS            <= PAYLOAD;
              crc_received        <= serial_data[7:0] ;
            end
            else
            begin
              pixel_count         <= 0;
              pixel_valid_out_VC0 <= 0;
              pixel_valid_out_VC1 <= 0;
              pixel_valid_out_VC2 <= 0;
              pixel_valid_out_VC3 <= 0;
              data_out_VC0_r      <= 0;
              data_out_VC1_r      <= 0;
              data_out_VC2_r      <= 0;
              data_out_VC3_r      <= 0;
              state_FS            <= LINE_END;
              crc_received[7:0]   <= crc_received[7:0];
              crc_received[15:8]  <= serial_data[7:0];
            end
          end

          LINE_END:
          begin
           state_FS <= LE1;
           
           crc_capture_data    <= 64'd0;
           crc_reset           <= 1'b0;
           crc_enable          <= 1'b0;
          end

          LE1:
          begin
            state_FS <= LE2;
            crc_reset           <= 1'b0;
            crc_enable          <= 1'b0;
            crc_received        <= 0;
          end
                    
          LE2:
          begin
            state_FS  <= SYNC_LANE0;
            crc_reset <= 1'b0;
          end

          FRAME_END:
          begin
            state_FS  <= FE1;
            fn_end_0  <= shift_reg[7 : 0];
            crc_reset <= 1'b0;
          end
                    
          FE1:
          begin
            state_FS  <= FE2;
            fn_end_1  <= shift_reg[7 : 0];
            crc_reset <= 1'b0;
          end
                    
          FE2:
          begin
            ecc_error_out       <= ecc_error(({fn_end_1,fn_end_0}), (virtual_channel) , (6'h01) , (shift_reg[7:0])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
            state_FS            <= FE3;
            frame_valid_out_VC0 <= 1'b0;
            crc_reset           <= 1'b0;
          end

          FE3:
          begin
            state_FS      <= SYNC_LANE0;
					  ecc_error_out <= 1'b0;
            frame_valid_out_VC0 <= 1'b0;
            crc_reset           <= 1'b0;
          end

          FS1_VC1:
          begin
            state_FS <= FS2_VC1;
            fn_VC1_0 <= shift_reg[7 : 0];
            crc_reset           <= 1'b0;
          end

          FS2_VC1:
          begin
            state_FS <= FS3_VC1;
            fn_VC1_1 <= shift_reg[7 : 0];
            crc_reset           <= 1'b0;
          end
          
          FS3_VC1:
          begin
            state_FS           <= SYNC_LANE0;
            frame_number_VC1_o <= { fn_VC1_1, fn_VC1_0 };
            ecc_error_out      <= ecc_error(({fn_VC1_1,fn_VC1_0}), virtual_channel , (dt_i) , (shift_reg[7:0])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
            crc_reset           <= 1'b0;
          end

          FRAME_END_VC1:
          begin
            state_FS     <= FE1_VC1;
            fn_end_VC1_0 <= shift_reg[7 : 0];
            crc_reset           <= 1'b0;
          end
                    
          FE1_VC1:
          begin
            state_FS     <= FE2_VC1;
            fn_end_VC1_1 <= shift_reg[7 : 0];
            crc_reset           <= 1'b0;
          end
                    
          FE2_VC1:
          begin
            ecc_error_out       <= ecc_error(({fn_end_VC1_1,fn_end_VC1_0}), (virtual_channel) , (6'h01) , (shift_reg[7:0])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
            state_FS            <= FE3_VC1;
            frame_valid_out_VC1 <= 1'b0;
            crc_reset           <= 1'b0;
          end

          FE3_VC1:
          begin
            state_FS            <= SYNC_LANE0;
					  ecc_error_out       <= 1'b0;
            frame_valid_out_VC1 <= 1'b0;
            crc_reset           <= 1'b0;
          end

//vc2
          FS1_VC2:
          begin
            state_FS  <= FS2_VC2;
            fn_VC2_0  <= shift_reg[7 : 0];
            crc_reset <= 1'b0;
          end

          FS2_VC2:
          begin
            state_FS <= FS3_VC2;
            fn_VC2_1 <= shift_reg[7 : 0];
            crc_reset <= 1'b0;
          end
          
          FS3_VC2:
          begin
            state_FS           <= SYNC_LANE0;
            frame_number_VC2_o <= { fn_VC2_1, fn_VC2_0 };
            ecc_error_out      <= ecc_error(({fn_VC2_1,fn_VC2_0}), virtual_channel , (dt_i) , (shift_reg[7:0])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
            crc_reset           <= 1'b0;
          end

          FRAME_END_VC2:
          begin
            state_FS     <= FE1_VC2;
            fn_end_VC2_0 <= shift_reg[7 : 0];
            crc_reset    <= 1'b0;
          end
                    
          FE1_VC2:
          begin
            state_FS     <= FE2_VC2;
            fn_end_VC2_1 <= shift_reg[7 : 0];
            crc_reset    <= 1'b0;
          end
                    
          FE2_VC2:
          begin
            ecc_error_out       <= ecc_error(({fn_end_VC2_1,fn_end_VC2_0}), (virtual_channel) , (6'h01) , (shift_reg[7:0])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
            state_FS            <= FE3_VC2;
            frame_valid_out_VC2 <= 1'b0;
            crc_reset           <= 1'b0;
          end

          FE3_VC2:
          begin
            state_FS            <= SYNC_LANE0;
					  ecc_error_out       <= 1'b0;
            frame_valid_out_VC2 <= 1'b0;
            crc_reset           <= 1'b0;
          end

//vc3
          FS1_VC3:
          begin
            state_FS  <= FS2_VC3;
            fn_VC3_0  <= shift_reg[7 : 0];
            crc_reset <= 1'b0;
          end

          FS2_VC3:
          begin
            state_FS  <= FS3_VC3;
            fn_VC3_1  <= shift_reg[7 : 0];
            crc_reset <= 1'b0;
          end
          
          FS3_VC3:
          begin
            state_FS           <= SYNC_LANE0;
            frame_number_VC3_o <= { fn_VC3_1, fn_VC3_0 };
            ecc_error_out      <= ecc_error(({fn_VC3_1,fn_VC3_0}), virtual_channel , (dt_i) , (shift_reg[7:0])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
            crc_reset           <= 1'b0;
          end

          FRAME_END_VC3:
          begin
            state_FS     <= FE1_VC3;
            fn_end_VC3_0 <= shift_reg[7 : 0];
            crc_reset    <= 1'b0;
          end
                    
          FE1_VC3:
          begin
            state_FS     <= FE2_VC3;
            fn_end_VC3_1 <= shift_reg[7 : 0];
            crc_reset    <= 1'b0;
          end
                    
          FE2_VC3:
          begin
            ecc_error_out       <= ecc_error(({fn_end_VC3_1,fn_end_VC3_0}), (virtual_channel) , (6'h01) , (shift_reg[7:0])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
            state_FS            <= FE3_VC3;
            frame_valid_out_VC3 <= 1'b0;
            crc_reset           <= 1'b0;
          end

          FE3_VC3:
          begin
            state_FS            <= SYNC_LANE0;
					  ecc_error_out       <= 1'b0;
            frame_valid_out_VC3 <= 1'b0;
            crc_reset           <= 1'b0;
          end

          default:
          begin
            state_FS            <= IDLE_FS;
            frame_valid_out_VC0 <= 1'b0;
				    frame_valid_out_VC1 <= 1'b0;
				    frame_valid_out_VC2 <= 1'b0;
				    frame_valid_out_VC3 <= 1'b0;
				    dt_i                <= 0;
            virtual_channel     <= 2'd0;
				    ecc_error_out       <= 0;
            pixel_valid_out_VC0 <= 1'b0;
            pixel_valid_out_VC1 <= 1'b0;
            pixel_valid_out_VC2 <= 1'b0;
            pixel_valid_out_VC3 <= 1'b0;
            pixel_count         <= 16'b0;
            fn_0                <= 8'd0;
            fn_1                <= 8'd0;
            fn_VC1_0            <= 8'd0;
            fn_VC1_1            <= 8'd0;
            fn_VC2_0            <= 8'd0;
            fn_VC2_1            <= 8'd0;
            fn_VC3_0            <= 8'd0;
            fn_VC3_1            <= 8'd0;
            fn_end_0            <= 8'd0;
            fn_end_1            <= 8'd0;
            fn_end_VC1_0        <= 8'd0;
            fn_end_VC1_1        <= 8'd0;
            fn_end_VC2_0        <= 8'd0;
            fn_end_VC2_1        <= 8'd0;
            fn_end_VC3_0        <= 8'd0;
            fn_end_VC3_1        <= 8'd0;
            frame_number_VC0_o  <= 16'd0;
            frame_number_VC1_o  <= 16'd0;
            frame_number_VC2_o  <= 16'd0;
            frame_number_VC3_o  <= 16'd0;
            wc1                 <= 8'd0;
            wc2                 <= 8'd0;
            word_count_out      <= 16'hFFFF;
            data_out_VC0_r      <= 0;
            data_out_VC1_r      <= 0;
            data_out_VC2_r      <= 0;
            data_out_VC3_r      <= 0;
            crc_capture_data    <= 64'd0;
            crc_reset           <= 1'b0;
            crc_enable          <= 1'b0;
            crc_received        <= 16'd0;
          end
        endcase
        end
      end
    end

 // ----------------------------------------------
 // State Machine for 2lanes Packet Decoding
 // ----------------------------------------------
    else
      if (g_LANE_WIDTH == 2)
      begin
        always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
        begin
          if (!RESET_n_I)
          begin
            state_FS            <= L1_SYNC_FRAME;
            ecc_error_out       <= 0;
				    frame_valid_out_VC0 <= 1'b0;
				    frame_valid_out_VC1 <= 1'b0;
				    frame_valid_out_VC2 <= 1'b0;
				    frame_valid_out_VC3 <= 1'b0;
            pixel_valid_out_VC0 <= 1'b0;
            pixel_valid_out_VC1 <= 1'b0;
            pixel_valid_out_VC2 <= 1'b0;
            pixel_valid_out_VC3 <= 1'b0;
            pixel_count         <= 16'b0;
            fn_1                <= 8'd0;
            fn_0                <= 8'd0;
            fn_end_1            <= 8'd0;
            fn_end_0            <= 8'd0;
            dt_i                <= 6'd0;
            virtual_channel     <= 2'd0;
            frame_number_VC0_o  <= 16'd0;
            frame_number_VC1_o  <= 16'd0;
            frame_number_VC2_o  <= 16'd0;
            frame_number_VC3_o  <= 16'd0;
            wc1                 <= 8'd0;
            wc2                 <= 8'd0;
            word_count_out      <= 16'hFFFF;
            data_out_VC0_r      <= 0;
            data_out_VC1_r      <= 0;
            data_out_VC2_r      <= 0;
            data_out_VC3_r      <= 0;
            crc_capture_data    <= 64'd0;
            crc_reset           <= 1'b0;
            crc_enable          <= 1'b0;
            crc_received        <= 16'd0;
          end
          else
            case (state_FS)
              L1_SYNC_FRAME:  //0
              begin
                crc_capture_data    <= 64'd0;
                crc_reset           <= 1'b0;
                crc_enable          <= 1'b0;
                crc_received        <= 16'd0;
                  if ((serial_data == 16'hB8B8) && sop_reg) // SYNC Detected
                    state_FS <= L1_FS;
                  else
                    state_FS <= L1_SYNC_FRAME;
              end

              L1_FS:  //1
                if (serial_data[5 : 0] == 6'h00)
                begin
						      frame_valid_out_VC0 <= 1'b1;
                  dt_i                <= serial_data[5 : 0];
                  virtual_channel     <= serial_data[7 : 6];
                  fn_0                <= serial_data[15 : 8];                        
                  state_FS            <= L1_FS1;
                end
                else
                  state_FS <= L1_SYNC_FRAME;
                  
              L1_FS1:  //2
              begin
                state_FS            <= L1_SYNC_LINE;
                frame_number_VC0_o  <= { serial_data[7 : 0], fn_0 };
                frame_number_VC1_o  <= { serial_data[7 : 0], fn_0 };
                frame_number_VC2_o  <= { serial_data[7 : 0], fn_0 };
                frame_number_VC3_o  <= { serial_data[7 : 0], fn_0 };
                ecc_error_out       <= ecc_error(({ serial_data[7 : 0],fn_0}), (virtual_channel) , dt_i , (serial_data[15:8])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
              end

              L1_SYNC_LINE: //3
              begin
					      ecc_error_out       <= 1'b0;
                crc_reset           <= sop_reg;
                crc_capture_data    <= 64'd0;
                crc_received        <= 16'd0;
                if ((serial_data == 16'hB8B8) && sop_reg) // SYNC Detected for Line, Line short Packets not considered
                  state_FS <= L1_WC_0;
                else
                  state_FS    <= L1_SYNC_LINE;
                  pixel_count <= 0;
              end

              L1_WC_0: //4
              begin
                crc_reset           <= 1'b0;
                crc_enable          <= 1'b0;
                crc_received        <= 16'd0;
                if (serial_data[7 : 0] == 8'h01)             // Frame end -VC0
                begin
                  dt_i                <= serial_data[5 : 0];
                  virtual_channel     <= serial_data[7:6];
                  state_FS            <= L1_FS1;
						      frame_valid_out_VC0 <= 1'b0;
                end
                else if (serial_data[7 : 0] == 8'h41)         // Frame end -VC1
                begin
                  dt_i                <= serial_data[5 : 0];
                  virtual_channel     <= serial_data[7:6];
                  state_FS            <= L1_FS1;
						      frame_valid_out_VC1 <= 1'b0;
                end
                else if (serial_data[7 : 0] == 8'h81)         // Frame end -VC2
                begin
                  dt_i                <= serial_data[5 : 0];
                  virtual_channel     <= serial_data[7:6];
                  state_FS            <= L1_FS1;
						      frame_valid_out_VC2 <= 1'b0;
                end
                else if (serial_data[7 : 0] == 8'hC1)         // Frame end -VC3
                begin
                  dt_i                <= serial_data[5 : 0];
                  virtual_channel     <= serial_data[7:6];
                  state_FS            <= L1_FS1;
						      frame_valid_out_VC3 <= 1'b0;
                end                                
                else if (serial_data[7 : 0] == 8'h00)          // Frame start -VC0
                begin
                  dt_i                <= serial_data[5 : 0];
                  virtual_channel     <= serial_data[7:6];
                  fn_0                <= serial_data[15 : 8];                        
                  state_FS            <= L1_FS1;
						      frame_valid_out_VC0 <= 1'b1;
                end
                else if (serial_data[7 : 0] == 8'h40)         // Frame start -VC1
                begin
                  dt_i                <= serial_data[5 : 0];
                  virtual_channel     <= serial_data[7:6];
                  fn_0                <= serial_data[15 : 8];                        
                  state_FS            <= L1_FS1;
						      frame_valid_out_VC1 <= 1'b1;
                end
                else if (serial_data[7 : 0] == 8'h80)         // Frame start -VC2
                begin
                  dt_i                <= serial_data[5 : 0];
                  virtual_channel     <= serial_data[7:6];
                  fn_0                <= serial_data[15 : 8];                        
                  state_FS            <= L1_FS1;
						      frame_valid_out_VC2 <= 1'b1;
                end
                else if (serial_data[7 : 0] == 8'hC0)         // Frame start -VC3
                begin
                  dt_i                <= serial_data[5 : 0];
                  virtual_channel     <= serial_data[7:6];
                  fn_0                <= serial_data[15 : 8];                        
                  state_FS            <= L1_FS1;
						      frame_valid_out_VC3 <= 1'b1;
                end                                
                else if (serial_data[5 : 0] == 6'h12)          // Embedded data 
                begin
                  dt_i                <= serial_data[5 : 0];
                  virtual_channel     <= serial_data[7:6];
                  state_FS            <= L1_WC_1;
						      frame_valid_out_VC0 <= frame_valid_out_VC0;
						      frame_valid_out_VC1 <= frame_valid_out_VC1;
						      frame_valid_out_VC2 <= frame_valid_out_VC2;
						      frame_valid_out_VC3 <= frame_valid_out_VC3;
                end
                else
                begin
                  dt_i            <= serial_data[5:0];
                  virtual_channel <= serial_data[7:6];
                  wc1             <= serial_data[15 : 8];
                  state_FS        <= L1_WC_1;
                end
              end

              L1_WC_1:  //5
              begin
                word_count_out <= { serial_data[7 : 0], wc1 };
                ecc_error_out  <= ecc_error(({ serial_data[7 : 0],wc1}), (virtual_channel) , (dt_i) , (serial_data[15:8])); // ecc_error({wordcount_received,vc_received,data_type_received,ecc_received})
                state_FS       <= L1_PAYLOAD;
              end

              L1_PAYLOAD:  //6
              begin
					      ecc_error_out  <= 1'b0;
                pixel_count    <= pixel_count + 2;
                data_out_VC0_r <= (virtual_channel == 2'd0) ? serial_data : 0;
                data_out_VC1_r <= (virtual_channel == 2'd1) ? serial_data : 0;
                data_out_VC2_r <= (virtual_channel == 2'd2) ? serial_data : 0;
                data_out_VC3_r <= (virtual_channel == 2'd3) ? serial_data : 0;
                crc_reset      <= 1'b0;
                //if (pixel_count < (word_count_out-1)) 
                if (pixel_count < (word_count_out)) 
                begin
                  state_FS            <= L1_PAYLOAD;
                  pixel_valid_out_VC0 <= (virtual_channel == 2'd0) ? 1 : 0;
                  pixel_valid_out_VC1 <= (virtual_channel == 2'd1) ? 1 : 0;
                  pixel_valid_out_VC2 <= (virtual_channel == 2'd2) ? 1 : 0;
                  pixel_valid_out_VC3 <= (virtual_channel == 2'd3) ? 1 : 0;
                  crc_enable          <= 1'b1;
                  crc_capture_data    <= {48'd0,serial_data[15:0]};
                  crc_received        <= 16'd0;
						    end
                else 
                begin
                  state_FS            <= L1_LE_CRC;
						      pixel_valid_out_VC0 <= 0;
						      pixel_valid_out_VC1 <= 0;
						      pixel_valid_out_VC2 <= 0;
						      pixel_valid_out_VC3 <= 0;
                  crc_enable          <= 1'b0;
                  crc_capture_data    <= 0;
                  crc_received        <= serial_data[15:0];
						    end
              end

              L1_LE_CRC:  //7
              begin // CRC 
                state_FS            <= L1_SYNC_LINE;
                pixel_valid_out_VC0 <= 0;
                pixel_valid_out_VC1 <= 0;
                data_out_VC0_r      <= 0;
                data_out_VC1_r      <= 0;
                data_out_VC2_r      <= 0;
                data_out_VC3_r      <= 0;
                crc_reset           <= 1'b0;
                crc_enable          <= 1'b0;
              end

              default:
              begin
                state_FS            <= L1_SYNC_FRAME;
					      dt_i                <= 0;
                virtual_channel     <= 2'd0;
					      ecc_error_out       <= 1'b0;
                pixel_valid_out_VC0 <= 1'b0;
                pixel_valid_out_VC1 <= 1'b0;
                pixel_valid_out_VC2 <= 1'b0;
                pixel_valid_out_VC3 <= 1'b0;
                frame_valid_out_VC0 <= 1'b0;
                frame_valid_out_VC1 <= 1'b0;
                frame_valid_out_VC2 <= 1'b0;
                frame_valid_out_VC3 <= 1'b0;
                pixel_count         <= 16'b0;
                fn_1                <= 8'd0;
                fn_0                <= 8'd0;
                fn_end_0            <= 8'd0;
                fn_end_1            <= 8'd0;
                frame_number_VC0_o  <= 16'd0;
                frame_number_VC1_o  <= 16'd0;
                frame_number_VC2_o  <= 16'd0;
                frame_number_VC3_o  <= 16'd0;
                wc1                 <= 8'd0;
                wc2                 <= 8'd0;
                word_count_out      <= 16'hFFFF;
                data_out_VC0_r      <= 0;
                data_out_VC1_r      <= 0;
                data_out_VC2_r      <= 0;
                data_out_VC3_r      <= 0;
                crc_capture_data    <= 64'd0;
                crc_reset           <= 1'b0;
                crc_enable          <= 1'b0;
                crc_received        <= 16'd0;
              end
            endcase
          end
        end

 // ----------------------------------------------
 // State Machine for 4lanes   Packet Decoding
 // ----------------------------------------------
      else
        if (g_LANE_WIDTH == 4)
        begin
          always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
          begin
            if (!RESET_n_I)
            begin
              state_FS            <= L4_SYNC_FRAME;
					    frame_valid_out_VC0 <= 1'b0;
					    frame_valid_out_VC1 <= 1'b0;
					    frame_valid_out_VC2 <= 1'b0;
					    frame_valid_out_VC3 <= 1'b0;
              pixel_valid_out_VC0 <= 1'b0;
              pixel_valid_out_VC1 <= 1'b0;
              pixel_valid_out_VC2 <= 1'b0;
              pixel_valid_out_VC3 <= 1'b0;
              pixel_count         <= 16'b0;
              fn_1                <= 8'd0;
              fn_0                <= 8'd0;
              fn_end_1            <= 8'd0;
              fn_end_0            <= 8'd0;
              dt_i                <= 6'd0;
              virtual_channel     <= 2'd0;
              frame_number_VC0_o  <= 16'd0;
              frame_number_VC1_o  <= 16'd0;
              frame_number_VC2_o  <= 16'd0;
              frame_number_VC3_o  <= 16'd0;
              wc1                 <= 8'd0;
              wc2                 <= 8'd0;
              word_count_out      <= 16'hFFFF;
              data_out_VC0_r      <= 0;
              data_out_VC1_r      <= 0;
              data_out_VC2_r      <= 0;
              data_out_VC3_r      <= 0;
					    ecc_error_out       <= 1'b0;
              crc_capture_data    <= 64'd0;
              crc_reset           <= 1'b0;
              crc_enable          <= 1'b0;
              crc_received        <= 16'd0;
            end
            else
              case (state_FS)
                L4_SYNC_FRAME:
                begin
						      ecc_error_out <= 1'b0;
                  crc_capture_data    <= 64'd0;
                  crc_reset           <= 1'b0;
                  crc_enable          <= 1'b0;
                  crc_received        <= 16'd0;
                  if ((serial_data == 32'hB8B8B8B8) && sop_reg) // SYNC Detected for Frame Start
                    state_FS <= L4_FS;
                  else 
                  begin
                    state_FS            <= L4_SYNC_FRAME;
						        frame_valid_out_VC0 <= 1'b0;
						        frame_valid_out_VC1 <= 1'b0;
						        frame_valid_out_VC2 <= 1'b0;
						        frame_valid_out_VC3 <= 1'b0;
						      end
                end

                L4_FS:
                  if (serial_data[7 : 0] == 8'h00)
                  begin
						        frame_valid_out_VC0 <= 1'b1;
                    frame_number_VC0_o  <= serial_data[23 : 8];
						        fn_0                <= serial_data[15 : 8];
                    dt_i                <= serial_data[5:0];
                    virtual_channel     <= serial_data[7:6];
						        fn_1                <= serial_data[23:16];
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) ,(serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                    state_FS            <= L4_SYNC_LINE;
                  end
                  else
                    state_FS <= L4_SYNC_FRAME;

                L4_SYNC_LINE:
                begin
                  crc_reset           <= sop_reg;
                  crc_capture_data    <= 64'd0;
                  crc_received        <= 16'd0;
                  if ((serial_data == 32'hB8B8B8B8) && sop_reg) // SYNC Detected for Line, Line short Packets are not considered
                    state_FS <= L4_WC;
                  else
                    state_FS      <= L4_SYNC_LINE;
                    pixel_count   <= 0;
						        ecc_error_out <= 0;
                end
                    
                L4_WC:
                begin
                  crc_reset           <= 1'b0;
                  crc_enable          <= 1'b0;
                  crc_received        <= 16'd0;
                  if (serial_data[7 : 0] == 8'h01)
                  begin
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) ,(serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
						        fn_end_0            <= serial_data[15 : 8];
						        fn_end_1            <= serial_data[23:16];
                    dt_i                <= serial_data[5:0];
                    virtual_channel     <= serial_data[7:6];
						        state_FS            <= L4_SYNC_LINE;
						        frame_valid_out_VC0 <= 1'b0;
                  end
                  else if (serial_data[7 : 0] == 8'h41)
                  begin
                    
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) ,(serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
						        fn_end_0            <= serial_data[15 : 8];
						        fn_end_1            <= serial_data[23:16];
                    dt_i                <= serial_data[5:0];
                    virtual_channel     <= serial_data[7:6];
						        state_FS            <= L4_SYNC_LINE;
						        frame_valid_out_VC1 <= 1'b0;
                  end
                  else if (serial_data[7 : 0] == 8'h81)
                  begin
                    
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) ,(serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
						        fn_end_0            <= serial_data[15 : 8];
						        fn_end_1            <= serial_data[23:16];
                    dt_i                <= serial_data[5:0];
                    virtual_channel     <= serial_data[7:6];
						        state_FS            <= L4_SYNC_LINE;
						        frame_valid_out_VC2 <= 1'b0;
                  end
                  else if (serial_data[7 : 0] == 8'hC1)
                  begin
                    
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) ,(serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
						        fn_end_0            <= serial_data[15 : 8];
						        fn_end_1            <= serial_data[23:16];
                    dt_i                <= serial_data[5:0];
                    virtual_channel     <= serial_data[7:6];
						        state_FS            <= L4_SYNC_LINE;
						        frame_valid_out_VC3 <= 1'b0;
                  end
                  else if (serial_data[7 : 0] == 8'h00)
                  begin
						        frame_valid_out_VC0 <= 1'b1;
                    frame_number_VC0_o  <= serial_data[23 : 8];
						        fn_0                <= serial_data[15 : 8];
                    dt_i                <= serial_data[5:0];
                    virtual_channel     <= serial_data[7:6];
						        fn_1                <= serial_data[23:16];
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) ,(serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                    state_FS            <= L4_SYNC_LINE;
                  end
                  else if (serial_data[7 : 0] == 8'h40)
                  begin
						        frame_valid_out_VC1 <= 1'b1;
                    frame_number_VC1_o  <= serial_data[23 : 8];
						        fn_0                <= serial_data[15 : 8];
                    dt_i                <= serial_data[5:0];
                    virtual_channel     <= serial_data[7:6];
						        fn_1                <= serial_data[23:16];
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) ,(serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                    state_FS            <= L4_SYNC_LINE;
                  end
                  else if (serial_data[7 : 0] == 8'h80)
                  begin
						        frame_valid_out_VC2 <= 1'b1;
                    frame_number_VC2_o  <= serial_data[23 : 8];
						        fn_0                <= serial_data[15 : 8];
                    dt_i                <= serial_data[5:0];
                    virtual_channel     <= serial_data[7:6];
						        fn_1                <= serial_data[23:16];
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) ,(serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                    state_FS            <= L4_SYNC_LINE;
                  end
                  else if (serial_data[7 : 0] == 8'hC0)
                  begin
						        frame_valid_out_VC3 <= 1'b1;
                    frame_number_VC3_o  <= serial_data[23 : 8];
						        fn_0                <= serial_data[15 : 8];
                    dt_i                <= serial_data[5:0];
                    virtual_channel     <= serial_data[7:6];
						        fn_1                <= serial_data[23:16];
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) ,(serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                    state_FS            <= L4_SYNC_LINE;
                  end
                  else if (serial_data[5 : 0] == 6'h12) //Embedded data 
                  begin
                    
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[31:30]) , (serial_data[7:0]) , (serial_data[29:24]));
						        fn_end_0            <= serial_data[15 : 8];
						        fn_end_1            <= serial_data[23:16];
                    dt_i                <= serial_data[5:0];
                    virtual_channel     <= serial_data[7:6];
						        state_FS            <= L4_PAYLOAD;
                    word_count_out      <= serial_data[23 : 8];
						        frame_valid_out_VC0 <= frame_valid_out_VC0;
						        frame_valid_out_VC1 <= frame_valid_out_VC1;
						        frame_valid_out_VC2 <= frame_valid_out_VC2;
						        frame_valid_out_VC3 <= frame_valid_out_VC3;
                  end
                  else
                  begin
                    dt_i            <= serial_data[5:0];
                    virtual_channel <= serial_data[7:6];
                    word_count_out  <= serial_data[23 : 8];
                    ecc_error_out   <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) ,(serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                    state_FS        <= L4_PAYLOAD;
                  end
                end

                    L4_PAYLOAD:
                    begin
                      crc_reset        <= 1'b0;
					            ecc_error_out    <= 1'b0;
                      pixel_count      <= pixel_count + 4;
                      data_out_VC0_r   <= (virtual_channel == 2'd0) ? serial_data : 0;
                      data_out_VC1_r   <= (virtual_channel == 2'd1) ? serial_data : 0;
                      data_out_VC2_r   <= (virtual_channel == 2'd2) ? serial_data : 0;
                      data_out_VC3_r   <= (virtual_channel == 2'd3) ? serial_data : 0;
                      if (pixel_count < (word_count_out))
                      begin
                        state_FS            <= L4_PAYLOAD;
                        pixel_valid_out_VC0 <= (virtual_channel == 2'd0) ? 1 : 0;
                        pixel_valid_out_VC1 <= (virtual_channel == 2'd1) ? 1 : 0;
                        pixel_valid_out_VC2 <= (virtual_channel == 2'd2) ? 1 : 0;
                        pixel_valid_out_VC3 <= (virtual_channel == 2'd3) ? 1 : 0;
                        crc_enable          <= 1'b1;
                        crc_capture_data    <= {32'd0,serial_data};
                        crc_received        <= 16'd0;
                      end
                      else begin
                        state_FS            <= L4_LE_CRC;
                        pixel_valid_out_VC0 <= 0;
                        pixel_valid_out_VC1 <= 0;
                        pixel_valid_out_VC2 <= 0;
                        pixel_valid_out_VC3 <= 0;
                        crc_enable          <= 1'b0;
                        crc_capture_data    <= 0;
                        crc_received        <= serial_data[15:0];
                      end
                    end

                    L4_LE_CRC:
                    begin // CRC 
                      state_FS            <= L4_SYNC_LINE;
                      crc_reset           <= 1'b0;
                      crc_enable          <= 1'b0;
						          ecc_error_out       <= 1'b0;
                      pixel_valid_out_VC0 <= 0;
                      pixel_valid_out_VC1 <= 0;
                      pixel_valid_out_VC2 <= 0;
                      pixel_valid_out_VC3 <= 0;
                      data_out_VC0_r      <= 0;
                      data_out_VC1_r      <= 0;
                      data_out_VC2_r      <= 0;
                      data_out_VC3_r      <= 0;
                      crc_capture_data    <= 0;
                    end

                    default:
                    begin
                      state_FS            <= L4_SYNC_FRAME;
                      dt_i                <= 6'd0;
                      virtual_channel     <= 2'd0;
                      ecc_error_out       <= 1'b0;
                      pixel_valid_out_VC0 <= 1'b0;
                      pixel_valid_out_VC1 <= 1'b0;
                      pixel_valid_out_VC2 <= 1'b0;
                      pixel_valid_out_VC3 <= 1'b0;
                      pixel_count         <= 16'b0;
                      fn_1                <= 8'd0;
                      fn_0                <= 8'd0;
                      fn_end_0            <= 8'd0;
                      fn_end_1            <= 8'd0;
                      frame_number_VC0_o  <= 16'd0;
                      frame_number_VC1_o  <= 16'd0;
                      frame_number_VC2_o  <= 16'd0;
                      frame_number_VC3_o  <= 16'd0;
                      wc1                 <= 8'd0;
                      wc2                 <= 8'd0;
                      word_count_out      <= 16'hFFFF;
                      data_out_VC0_r      <= 0;
                      data_out_VC1_r      <= 0;
                      data_out_VC2_r      <= 0;
                      data_out_VC3_r      <= 0;
						          frame_valid_out_VC0 <= 1'b0;
						          frame_valid_out_VC1 <= 1'b0;
						          frame_valid_out_VC2 <= 1'b0;
						          frame_valid_out_VC3 <= 1'b0;
                      crc_capture_data    <= 64'd0;
                      crc_reset           <= 1'b0;
                      crc_enable          <= 1'b0;
                      crc_received        <= 16'd0;
                    end
                  endcase
              end
          end
 
 // ----------------------------------------------
 // State Machine for 8lanes   Packet Decoding
 // ----------------------------------------------
      else
        if (g_LANE_WIDTH == 8)
        begin
          always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
          begin
            if (!RESET_n_I)
            begin
              state_FS            <= L8_SYNC_FRAME;
					    frame_valid_out_VC0 <= 1'b0;
					    frame_valid_out_VC1 <= 1'b0;
					    frame_valid_out_VC2 <= 1'b0;
					    frame_valid_out_VC3 <= 1'b0;
              pixel_valid_out_VC0 <= 1'b0;
              pixel_valid_out_VC1 <= 1'b0;
              pixel_valid_out_VC2 <= 1'b0;
              pixel_valid_out_VC3 <= 1'b0;
              pixel_count         <= 16'b0;
              fn_1                <= 8'd0;
              fn_0                <= 8'd0;
              fn_end_1            <= 8'd0;
              fn_end_0            <= 8'd0;
              dt_i                <= 0;
              virtual_channel     <= 2'd0;
              ecc_error_out       <= 0;
              frame_number_VC0_o  <= 16'd0;
              frame_number_VC1_o  <= 16'd0;
              frame_number_VC2_o  <= 16'd0;
              frame_number_VC3_o  <= 16'd0;
              wc1                 <= 8'd0;
              wc2                 <= 8'd0;
              word_count_out      <= 16'hFFFF;
              data_out_VC0_r      <= 0;
              data_out_VC1_r      <= 0;
              data_out_VC2_r      <= 0;
              data_out_VC3_r      <= 0;
              crc_capture_data    <= 64'd0;
              crc_reset           <= 1'b0;
              crc_enable          <= 1'b0;
              crc_received        <= 16'd0;
            end
            else
              case (state_FS)
                L8_SYNC_FRAME:
                begin
                if ((serial_data[31:0] == 32'hB8B8B8B8) && sop_reg) // SYNC Detected for Frame Start
                    state_FS <= L8_FS;
                  else 
                  begin
                    state_FS            <= L8_SYNC_FRAME;
						        frame_valid_out_VC0 <= 1'b0;
						        frame_valid_out_VC1 <= 1'b0;
						      end
                end

                L8_FS:
                  if (serial_data[7 : 0] == 8'h00)
                  begin
						        frame_valid_out_VC0 <= 1'b1;
                    frame_number_VC0_o  <= serial_data[23 : 8];
                    dt_i                <= serial_data[5:0];
                    virtual_channel     <= serial_data[7:6];
                    word_count_out      <= serial_data[23 : 8];
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) , (serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                    fn_0                <= serial_data[15 : 8];
						        fn_1                <= serial_data[23:16];
						        state_FS            <= L8_SYNC_LINE;
                  end
                  else
                    state_FS <= L8_FS;

					      L8_SYNC_LINE:
                begin
					      	ecc_error_out       <= 0;
   				      	pixel_count         <= 0;
                  crc_reset           <= sop_reg;
                  crc_capture_data    <= 64'd0;
                  crc_received        <= 16'd0;
					        if  ((serial_data[31 : 0] == 32'hB8B8B8B8) && sop_reg)
					      	  state_FS <= L8_WC;
					      	else
                    state_FS <= L8_SYNC_LINE;
                  end
					
                L8_WC :
                begin
                 crc_reset           <= 1'b0;
                 crc_enable          <= 1'b0;
                 crc_received        <= 16'd0;
                 if (serial_data[7 : 0] == 8'h01) //Vc0 FE
                   begin
                   ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) , (serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                   dt_i                <= serial_data[5:0];
                   virtual_channel     <= serial_data[7:6];
                   word_count_out      <= serial_data[23 : 8];
					         fn_end_0            <= serial_data[15 : 8];
					         fn_end_1            <= serial_data[23:16];
                   state_FS            <= L8_SYNC_LINE;
					         frame_valid_out_VC0 <= 1'b0;
                 end
                 else if (serial_data[7 : 0] == 8'h41) //Vc1 FE
                 begin
                   ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) , (serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                   dt_i                <= serial_data[5:0];
                   virtual_channel     <= serial_data[7:6];
                   word_count_out      <= serial_data[23 : 8];
					         fn_end_0            <= serial_data[15 : 8];
					         fn_end_1            <= serial_data[23:16];
                   state_FS            <= L8_SYNC_LINE;
					         frame_valid_out_VC1 <= 1'b0;
                 end
                 else if (serial_data[7 : 0] == 8'h81) //Vc2 FE
                 begin
                   ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) , (serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                   dt_i                <= serial_data[5:0];
                   virtual_channel     <= serial_data[7:6];
                   word_count_out      <= serial_data[23 : 8];
					         fn_end_0            <= serial_data[15 : 8];
					         fn_end_1            <= serial_data[23:16];
                   state_FS            <= L8_SYNC_LINE;
					         frame_valid_out_VC2 <= 1'b0;
                 end       
                 else if (serial_data[7 : 0] == 8'hC1) //Vc3 FE
                 begin
                   ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) , (serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                   dt_i                <= serial_data[5:0];
                   virtual_channel     <= serial_data[7:6];
                   word_count_out      <= serial_data[23 : 8];
					         fn_end_0            <= serial_data[15 : 8];
					         fn_end_1            <= serial_data[23:16];
                   state_FS            <= L8_SYNC_LINE;
					         frame_valid_out_VC3 <= 1'b0;
                 end          
                 else if (serial_data[7 : 0] == 8'h00)//Vc0 FS
                 begin
						        frame_valid_out_VC0 <= 1'b1;
                    frame_number_VC0_o  <= serial_data[23 : 8];
                    dt_i                <= serial_data[5:0];
                    virtual_channel     <= serial_data[7:6];
                    word_count_out      <= serial_data[23 : 8];
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) , (serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                    fn_0                <= serial_data[15 : 8];
						        fn_1                <= serial_data[23:16];
						        state_FS            <= L8_SYNC_LINE;
                 end
                 else if (serial_data[7 : 0] == 8'h40)//Vc1 FS
                 begin
						        frame_valid_out_VC1 <= 1'b1;
                    frame_number_VC1_o  <= serial_data[23 : 8];
                    dt_i                <= serial_data[5:0];
                    virtual_channel     <= serial_data[7:6];
                    word_count_out      <= serial_data[23 : 8];
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) , (serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                    fn_0                <= serial_data[15 : 8];
						        fn_1                <= serial_data[23:16];
						        state_FS            <= L8_SYNC_LINE;
                 end
                 else if (serial_data[7 : 0] == 8'h80)//Vc2 FS
                 begin
						        frame_valid_out_VC2 <= 1'b1;
                    frame_number_VC2_o  <= serial_data[23 : 8];
                    dt_i                <= serial_data[5:0];
                    virtual_channel     <= serial_data[7:6];
                    word_count_out      <= serial_data[23 : 8];
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) , (serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                    fn_0                <= serial_data[15 : 8];
						        fn_1                <= serial_data[23:16];
						        state_FS            <= L8_SYNC_LINE;
                 end
                 else if (serial_data[7 : 0] == 8'hC0)//Vc3 FS
                 begin
						        frame_valid_out_VC3 <= 1'b1;
                    frame_number_VC3_o  <= serial_data[23 : 8];
                    dt_i                <= serial_data[5:0];
                    virtual_channel     <= serial_data[7:6];
                    word_count_out      <= serial_data[23 : 8];
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) , (serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                    fn_0                <= serial_data[15 : 8];
						        fn_1                <= serial_data[23:16];
						        state_FS            <= L8_SYNC_LINE;
                 end                                  
                 else if (serial_data[5 : 0] == 6'h12) // Embedded data
                 begin
                   ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[31:30]) , (serial_data[7:0]) , (serial_data[29:24]));
                   dt_i                <= serial_data[5:0];
                   virtual_channel     <= serial_data[7:6];
                   word_count_out      <= serial_data[23 : 8];
					         fn_end_0            <= serial_data[15 : 8];
					         fn_end_1            <= serial_data[23:16];
                   state_FS            <= L8_PAYLOAD;
					         frame_valid_out_VC0 <= frame_valid_out_VC0;
					         frame_valid_out_VC1 <= frame_valid_out_VC1;
					         frame_valid_out_VC2 <= frame_valid_out_VC2;
					         frame_valid_out_VC3 <= frame_valid_out_VC3;
                 end
                 else
                 begin
                    dt_i                 <= serial_data[5:0];
                    virtual_channel      <= serial_data[7:6];
                    word_count_out       <= serial_data[23 : 8];
                    ecc_error_out       <= ecc_error(( serial_data[23:8]), (serial_data[7:6]) , (serial_data[5:0]) , (serial_data[31:24])); // ecc_error({framenumber_received,vc_received,data_type_received,ecc_received})
                    state_FS             <= L8_PAYLOAD;
                 end
                end
      
                L8_PAYLOAD:
                begin
					        ecc_error_out       <= 0;
                  pixel_count         <= pixel_count + 8;
                  data_out_VC0_r      <= (virtual_channel == 2'd0) ? serial_data_reg : 0;
                  data_out_VC1_r      <= (virtual_channel == 2'd1) ? serial_data_reg : 0;
                  data_out_VC2_r      <= (virtual_channel == 2'd2) ? serial_data_reg : 0;
                  data_out_VC3_r      <= (virtual_channel == 2'd3) ? serial_data_reg : 0;
                  crc_reset           <= 1'b0;
                  if (pixel_count < (word_count_out)) 
                  begin
                    state_FS            <= L8_PAYLOAD;
                    pixel_valid_out_VC0 <= (virtual_channel == 2'd0) ? 1 : 0;
                    pixel_valid_out_VC1 <= (virtual_channel == 2'd1) ? 1 : 0;
                    pixel_valid_out_VC2 <= (virtual_channel == 2'd2) ? 1 : 0;
                    pixel_valid_out_VC3 <= (virtual_channel == 2'd3) ? 1 : 0;
                    crc_enable          <= 1'b1;
                    crc_capture_data    <= {serial_data[31:0],serial_data_reg[63:32]};
                    crc_received        <= 16'd0;
                  end
                  else 
                  begin
                    state_FS            <= L8_LE_CRC;
                    pixel_valid_out_VC0 <= 0;
                    pixel_valid_out_VC1 <= 0;
                    pixel_valid_out_VC2 <= 0;
                    pixel_valid_out_VC3 <= 0;
                    crc_enable          <= 1'b0;
                    crc_capture_data    <= 0;
                    crc_received        <= serial_data_reg[47:32];
                  end
                end
        
                L8_LE_CRC:
                begin // CRC 
                  state_FS            <= L8_SYNC_LINE;
                  pixel_valid_out_VC0 <= 0;
                  pixel_valid_out_VC1 <= 0;
                  data_out_VC0_r      <= 0;
                  data_out_VC1_r      <= 0;
                  data_out_VC2_r      <= 0;
                  data_out_VC3_r      <= 0;
				          ecc_error_out       <= 0;
                end
                
                default:
                begin
                  state_FS            <= L8_SYNC_FRAME;
                  ecc_error_out       <= 1'b0;
                  dt_i                <= 6'd0;
                  virtual_channel     <= 2'd0;
                  pixel_valid_out_VC0 <= 1'b0;
                  pixel_valid_out_VC1 <= 1'b0;
                  pixel_valid_out_VC2 <= 1'b0;
                  pixel_valid_out_VC3 <= 1'b0;
                  pixel_count         <= 16'b0;
                  fn_1                <= 8'd0;
                  fn_0                <= 8'd0;
                  frame_number_VC0_o  <= 16'd0;
                  frame_number_VC1_o  <= 16'd0;
                  frame_number_VC2_o  <= 16'd0;
                  frame_number_VC3_o  <= 16'd0;
                  wc1                 <= 8'd0;
                  wc2                 <= 8'd0;
                  word_count_out      <= 16'hFFFF;
                  data_out_VC0_r      <= 0;
                  data_out_VC1_r      <= 0;
                  data_out_VC2_r      <= 0;
                  data_out_VC3_r      <= 0;
				          frame_valid_out_VC0 <= 1'b0;
				          frame_valid_out_VC1 <= 1'b0;
				          frame_valid_out_VC2 <= 1'b0;
				          frame_valid_out_VC3 <= 1'b0;
                  crc_capture_data    <= 64'd0;
                  crc_reset           <= 1'b0;
                  crc_enable          <= 1'b0;
                  crc_received        <= 16'd0;
                end
              endcase
      end
    end
  endgenerate

 

 generate 

if(g_NO_OF_VC > 3)
 begin 
  // ----------------------------------------------
  // Byte to Pixel Conversion Instantiation  -- VC3  
  // ----------------------------------------------
mipi_csi2_rx_byte2pixel_conversion #(
                        .g_DATAWIDTH       ( g_DATAWIDTH       ), 
                        .g_LANE_WIDTH      ( g_LANE_WIDTH      ),
                        .g_NUM_OF_PIXELS   ( g_NUM_OF_PIXELS   ),
                        .g_FIFO_SIZE       ( g_FIFO_SIZE       ) 
                        ) b2p_VC3
                        (
                          .CAM_CLOCK_I  ( CAM_CLOCK_I         ),
                          .READ_CLOCK_I ( READ_CLOCK_I        ),
                          .RESET_n_I    ( RESET_n_I           ),
                          .byte_data_i  ( data_out_VC3_r      ),
                          .byte_en_i    ( pixel_valid_out_VC3 ),
                          .b2p_fv_i     ( frame_valid_out_VC3 ),
                          .pixel_data_o ( data_out_VC3        ),
                          .line_valid_o ( line_valid_VC3_o    ),
                          .line_start_o ( line_start_VC3_o    ),
                          .line_end_o   ( line_end_VC3_o      )
                        );    
 end

 if(g_NO_OF_VC > 2)
 begin 
  // ----------------------------------------------
  // Byte to Pixel Conversion Instantiation  -- VC2  
  // ----------------------------------------------
mipi_csi2_rx_byte2pixel_conversion #(
                        .g_DATAWIDTH       ( g_DATAWIDTH       ), 
                        .g_LANE_WIDTH      ( g_LANE_WIDTH      ),
                        .g_NUM_OF_PIXELS   ( g_NUM_OF_PIXELS   ),
                        .g_FIFO_SIZE       ( g_FIFO_SIZE       ) 
                        ) b2p_VC2
                        (
                          .CAM_CLOCK_I  ( CAM_CLOCK_I         ),
                          .READ_CLOCK_I ( READ_CLOCK_I        ),
                          .RESET_n_I    ( RESET_n_I           ),
                          .byte_data_i  ( data_out_VC2_r      ),
                          .byte_en_i    ( pixel_valid_out_VC2 ),
                          .b2p_fv_i     ( frame_valid_out_VC2 ),
                          .pixel_data_o ( data_out_VC2        ),
                          .line_valid_o ( line_valid_VC2_o    ),
                          .line_start_o ( line_start_VC2_o    ),
                          .line_end_o   ( line_end_VC2_o      )
                        );    
 end

 if(g_NO_OF_VC > 1)
 begin 
  // ----------------------------------------------
  // Byte to Pixel Conversion Instantiation  -- VC1  
  // ----------------------------------------------
mipi_csi2_rx_byte2pixel_conversion #(
                        .g_DATAWIDTH       ( g_DATAWIDTH       ), 
                        .g_LANE_WIDTH      ( g_LANE_WIDTH      ),
                        .g_NUM_OF_PIXELS   ( g_NUM_OF_PIXELS   ),
                        .g_FIFO_SIZE       ( g_FIFO_SIZE       ) 
                        ) b2p_VC1
                        (
                          .CAM_CLOCK_I  ( CAM_CLOCK_I         ),
                          .READ_CLOCK_I ( READ_CLOCK_I        ),
                          .RESET_n_I    ( RESET_n_I           ),
                          .byte_data_i  ( data_out_VC1_r      ),
                          .byte_en_i    ( pixel_valid_out_VC1 ),
                          .b2p_fv_i     ( frame_valid_out_VC1 ),
                          .pixel_data_o ( data_out_VC1        ),
                          .line_valid_o ( line_valid_VC1_o    ),
                          .line_start_o ( line_start_VC1_o    ),
                          .line_end_o   ( line_end_VC1_o      )
                        );    
 end

 if(g_NO_OF_VC >= 1)
 begin
 // ----------------------------------------------
 // Byte to Pixel Conversion Instantiation  -- VC0
 // ----------------------------------------------
mipi_csi2_rx_byte2pixel_conversion #(
                        .g_DATAWIDTH       ( g_DATAWIDTH       ), 
                        .g_LANE_WIDTH      ( g_LANE_WIDTH      ),
                        .g_NUM_OF_PIXELS   ( g_NUM_OF_PIXELS   ),
                        .g_FIFO_SIZE       ( g_FIFO_SIZE       ) 
                        ) b2p_VC0
                        (
                          .CAM_CLOCK_I  ( CAM_CLOCK_I         ),
                          .READ_CLOCK_I ( READ_CLOCK_I        ),
                          .RESET_n_I    ( RESET_n_I           ),
                          .byte_data_i  ( data_out_VC0_r      ),
                          .byte_en_i    ( pixel_valid_out_VC0 ),
                          .b2p_fv_i     ( frame_valid_out_VC0 ),
                          .pixel_data_o ( data_out_VC0        ),
                          .line_valid_o ( line_valid_VC0_o    ),
                          .line_start_o ( line_start_VC0_o    ),
                          .line_end_o   ( line_end_VC0_o      )
                        );
 end
 endgenerate                    

 
 // ----------------------------------------------
 // Registers for generating outputs
 // ----------------------------------------------
 // Frame Start registers
 always@(posedge READ_CLOCK_I or negedge RESET_n_I)
  if (!RESET_n_I)
  begin
    fv_reg       <= 0;
    fv_reg1      <= 0;
    fv_reg2      <= 0;
    
    fv_reg_VC1   <= 0;
    fv_reg_VC1_1 <= 0;
    fv_reg_VC1_2 <= 0;
    
    fv_reg_VC2   <= 0;
    fv_reg_VC2_1 <= 0;
    fv_reg_VC2_2 <= 0;
    
    fv_reg_VC3   <= 0;
    fv_reg_VC3_1 <= 0;
    fv_reg_VC3_2 <= 0;
  end
  else
  begin
    fv_reg       <= frame_valid_out_VC0;
    fv_reg1      <= fv_reg;
    fv_reg2      <= fv_reg1;

    fv_reg_VC1   <= frame_valid_out_VC1;
    fv_reg_VC1_1 <= fv_reg_VC1;
    fv_reg_VC1_2 <= fv_reg_VC1_1;

    fv_reg_VC2   <= frame_valid_out_VC2;
    fv_reg_VC2_1 <= fv_reg_VC2;
    fv_reg_VC2_2 <= fv_reg_VC2_1;

    fv_reg_VC3   <= frame_valid_out_VC3;
    fv_reg_VC3_1 <= fv_reg_VC3;
    fv_reg_VC3_2 <= fv_reg_VC3_1;
  end
       
  assign fs    = fv_reg1 & !fv_reg2;
  assign fe    = !fv_reg1 & fv_reg2;
  assign f_out = (fv_reg1 || fv_reg2);

  assign fs_VC1    = fv_reg_VC1_1 & !fv_reg_VC1_2;
  assign fe_VC1    = !fv_reg_VC1_1 & fv_reg_VC1_2;
  assign f_out_VC1 = (fv_reg_VC1_1 || fv_reg_VC1_2);

  assign fs_VC2    = fv_reg_VC2_1 & !fv_reg_VC2_2;
  assign fe_VC2    = !fv_reg_VC2_1 & fv_reg_VC2_2;
  assign f_out_VC2 = (fv_reg_VC2_1 || fv_reg_VC2_2);  

  assign fs_VC3    = fv_reg_VC3_1 & !fv_reg_VC3_2;
  assign fe_VC3    = !fv_reg_VC3_1 & fv_reg_VC3_2;
  assign f_out_VC3 = (fv_reg_VC3_1 || fv_reg_VC3_2);  

 // ----------------------------------------------
 // Registering the output Frame_start_o 
 // ----------------------------------------------
  always@(posedge READ_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      frame_start_VC0_o <= 1'd0;
      frame_start_VC1_o <= 1'd0;
      frame_start_VC2_o <= 1'd0;
      frame_start_VC3_o <= 1'd0;
    end
    else
    begin
      frame_start_VC0_o <= fs;
      frame_start_VC1_o <= fs_VC1;
      frame_start_VC2_o <= fs_VC2;
      frame_start_VC3_o <= fs_VC3;
    end
  end

 // ----------------------------------------------
 // Registering the output Frame_end_o
 // ----------------------------------------------
  always@(posedge READ_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      frame_end_VC0_o <= 1'd0;
      frame_end_VC1_o <= 1'd0;
      frame_end_VC2_o <= 1'd0;
      frame_end_VC3_o <= 1'd0;
    end
    else
    begin
      frame_end_VC0_o <= fe;
      frame_end_VC1_o <= fe_VC1;
      frame_end_VC2_o <= fe_VC2;
      frame_end_VC3_o <= fe_VC3;
    end
  end

 // ----------------------------------------------
 // Registering the output Frame_valid_o
 // ----------------------------------------------
  always@(posedge READ_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      frame_valid_VC0_o <= 1'd0;
      frame_valid_VC1_o <= 1'd0;
      frame_valid_VC2_o <= 1'd0;
      frame_valid_VC3_o <= 1'd0;
    end
    else
    begin
      frame_valid_VC0_o <= f_out;
      frame_valid_VC1_o <= f_out_VC1;
      frame_valid_VC2_o <= f_out_VC2;
      frame_valid_VC3_o <= f_out_VC3;
    end
  end
       
 // ----------------------------------------------
 // Synchronization and Output for  Data_Type
 // ----------------------------------------------
  always @(posedge READ_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      data_type_reg1 <= 6'd0;
      data_type_reg2 <= 6'd0;
      data_type_o    <= 8'd0;
    end
    else
    begin
      data_type_reg1 <= data_type_reg0;
      data_type_reg2 <= data_type_reg1;
      data_type_o    <= {2'd0,data_type_reg2};
    end
  end

 // ----------------------------------------------
 // ECC_ERROR_READY Handshaking signal
 // ----------------------------------------------
  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      ecc_error_ready      <= 1'b0;
      error_done_cclk_reg0 <= 1'b0;
      error_done_cclk_reg1 <= 1'b0;
    end
    else
    begin
      ecc_error_ready      <= ( error_done_cclk_reg1 ) ? 1'b0 : (ecc_error_out) ? 1'b1 : ecc_error_ready;
      error_done_cclk_reg0 <= ecc_error_reg1;
      error_done_cclk_reg1 <= error_done_cclk_reg0;
    end
  end


 // ----------------------------------------------
 // Synchronization and Output for ECC_Error
 // ----------------------------------------------
  always @(posedge READ_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      ecc_error_done <= 1'b0;
      ecc_error_reg1 <= 1'b0;
      ecc_error_reg2 <= 1'b0;
      ecc_error_o    <= 1'b0;
    end
    else
    begin
      ecc_error_done <= ecc_error_reg0 ? 1'b1 : 1'b0;
      ecc_error_reg1 <= ecc_error_done;
      ecc_error_reg2 <= ecc_error_reg1;
      ecc_error_o    <= ecc_error_reg2;
    end
  end 

 // ----------------------------------------------
 // Synchronization and Output for Word_count
 // ----------------------------------------------
  always @(posedge READ_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      word_count_reg1 <= 16'd0;
      word_count_reg2 <= 16'd0;
      word_count_o    <= 16'd0;
    end
    else
    begin
      word_count_reg1 <= word_count_reg0;
      word_count_reg2 <= word_count_reg1;
      word_count_o    <= word_count_reg2;
    end
  end  

 // ----------------------------------------------
 // Synchronization and Output for Virtual Channel Number
 // ----------------------------------------------
  always @(posedge READ_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      virtual_channel_reg1 <= 2'd0;
      virtual_channel_reg2 <= 2'd0;
      virtual_channel_o    <= 2'd0;
    end
    else
    begin
      virtual_channel_reg1 <= virtual_channel_reg0;
      virtual_channel_reg2 <= virtual_channel_reg1;
      virtual_channel_o    <= virtual_channel_reg2;
    end
  end   

 // ----------------------------------------------
 // Start of Packet (Header) signal
 // ----------------------------------------------
  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      sop     <= 1'b0;
      sop_reg <= 1'b0;
    end
    else
    begin
      sop     <= start_of_pckt_i;
      sop_reg <= sop;
    end
  end

 // ----------------------------------------------
 // CRC_ERROR_READY Handshaking signal
 // ----------------------------------------------
  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      crc_error_ready       <= 1'b0;
      crc_err_done_clk_reg0 <= 1'b0;
      crc_err_done_clk_reg1 <= 1'b0;
    end
    else
    begin
      crc_error_ready       <= ( crc_err_done_clk_reg1 ) ? 1'b0 : (crc_error) ? 1'b1 : crc_error_ready;
      crc_err_done_clk_reg0 <= crc_error_reg1;
      crc_err_done_clk_reg1 <= crc_err_done_clk_reg0;
    end
  end


 // ----------------------------------------------
 // Synchronization and Output for CRC_Error
 // ----------------------------------------------
  always @(posedge READ_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
    begin
      crc_error_done <= 1'b0;
      crc_error_reg1 <= 1'b0;
      crc_error_reg2 <= 1'b0;
      crc_error_o    <= 1'b0;
    end
    else
    begin
      crc_error_done <= crc_error_reg0 ? 1'b1 : 1'b0;
      crc_error_reg1 <= crc_error_done;
      crc_error_reg2 <= crc_error_reg1;
      crc_error_o    <= crc_error_reg2;
    end
  end 

//--------------------------------------------
// CRC Instantiation 
//--------------------------------------------
  mipi_csi2_rx_crc_calc crc_calc
    (
      .reset_n         ( RESET_n_I        ),
      .reset_crc       ( crc_reset        ),
      .clk             ( CAM_CLOCK_I    ),
      .enable          ( crc_enable       ),
      .data            ( crc_capture_data ),
      .crc_Lanewidth_i ( rxd_lanewidth    ),
      .crc_out_en      ( crc_out_en       ),
      .crc             ( crc_out          )
    ); 

 // ----------------------------------------------
 // ECC Function Calculation
 // ----------------------------------------------
function  ecc_error(
  input [15:0] wc_i,
  input [1:0]  vc_i,
  input [5:0]  dtype_i, 
  input [7:0]  ecc_i
);

reg   [25:0] data_in;
reg   [7:0]  ecc_data;
        
begin 
  data_in        = { 2'd0,wc_i, vc_i,dtype_i };
  ecc_data[0]    = ^{data_in[2:0]   , data_in[5:4]  , data_in[7]     , data_in[11:10] , data_in[13]    , data_in[16] , data_in[24:20]};
  ecc_data[1]    = ^{data_in[1:0]   , data_in[4:3]  , data_in[6]     , data_in[8]     , data_in[10]    , data_in[12] , data_in[14]   , data_in[17]   , data_in[23:20] ,data_in[25]};
  ecc_data[2]    = ^{data_in[0]     , data_in[3:2]  , data_in[6:5]   , data_in[9]     , data_in[12:11] , data_in[15] , data_in[18]   , data_in[22:20], data_in[25:24] };
  ecc_data[3]    = ^{data_in[3:1]   , data_in[9:7]  , data_in[15:13] , data_in[21:19] , data_in[25:23]};
  ecc_data[4]    = ^{data_in[9:4]   , data_in[20:16], data_in[25:22]};
  ecc_data[5]    = ^{data_in[19:10] , data_in[25:21]};
  ecc_data[7:6]  = 2'd0;
       
  if (ecc_i == ecc_data)
    ecc_error = 1'd0;
  else
    ecc_error = 1'd1;
end
endfunction  
       
endmodule/*****************************************************************************************************************************
--
--    File Name    : mipi_csi2_tx_crc_calc.v 

--    Description  : This module implements the Calculation of 16bit CRC for the HS packet data(PAYLOAD).


-- Targeted device : MICROCHIP-SoC                     
-- Author          : India Solutions Team

-- SVN Revision Information:
-- SVN $Revision: TBD
-- SVN $Date: TBD
--
--
--
-- COPYRIGHT 2022 BY MICROCHIP 
-- THE INFORMATION CONTAINED IN THIS DOCUMENT IS SUBJECT TO LICENSING RESTRICTIONS 
-- FROM MICROCHIP CORP.  IF YOU ARE NOT IN POSSESSION OF WRITTEN AUTHORIZATION FROM 
-- MICROCHIP FOR USE OF THIS FILE, THEN THE FILE SHOULD BE IMMEDIATELY DESTROYED AND 
-- NO BACK-UP OF THE FILE SHOULD BE MADE. 
-- 

--******************************************************************************************************************************/
module mipi_csi2_rx_crc_calc 
 (
   input            reset_n,                    // Reset signal for this Module
   input            clk,                        // Clock for this Module
   input            reset_crc,                  // Initial Reset CRC 
   input            enable,                     // Enable to state CRC Calculation
   input  [63 :0]   data,                       // Input data for which CRC has to be Calculated
   input  [3 : 0]   crc_Lanewidth_i,            // Input Lanewidth Value
   output           crc_out_en,                 // Output CRC val          
   output [15 : 0]  crc                         // output Calculated CRC
 );

//--------------------------------------
// Registers declarations 
//--------------------------------------
  reg [15: 0] lfsr_q;
  reg [15: 0] lfsr_c;
  reg [3 : 0] crc_Lanewidth_reg;    
  reg [0 :63] data_sel;     
  reg         enable_q;
  reg [15:0]  crc_q;
    
  
  assign crc = reset_crc ? 0 : (!enable && enable_q) ? lfsr_q : crc_q;
  assign crc_out_en = (!enable && enable_q);
//--------------------------------------
// Reflected Input 
//--------------------------------------
  always@(*)
  begin
    if ((crc_Lanewidth_reg == 1))
    begin
      data_sel = {data[7:0],56'd0};
    end
    else if ((crc_Lanewidth_reg == 2))
    begin
      data_sel = {data[15:0],48'd0};
    end
    else if ((crc_Lanewidth_reg == 4))
    begin
      data_sel = {data[31:0],32'd0};
    end
    else if ((crc_Lanewidth_reg == 8))
    begin
      data_sel = {data[63:0]};
    end
    else
    begin
      data_sel = 0;
    end
  end

//------------------------------------------------------
// Process to Calculate CRC 
//------------------------------------------------------
always@(*)
begin
//------------------------------------------------------
// Process to Calculate CRC for 1lanedata
//------------------------------------------------------
  if ((crc_Lanewidth_reg == 1))
  begin:CRC_1_LANE_CONFIG
    lfsr_c[0]  = lfsr_q[8]  ^ lfsr_q[12] ^ data_sel[0]    ^ data_sel[4];
    lfsr_c[1]  = lfsr_q[9]  ^ lfsr_q[13] ^ data_sel[1]    ^ data_sel[5];
    lfsr_c[2]  = lfsr_q[10] ^ lfsr_q[14] ^ data_sel[2]    ^ data_sel[6];
    lfsr_c[3]  = lfsr_q[11] ^ lfsr_q[15] ^ data_sel[3]    ^ data_sel[7];
    lfsr_c[4]  = lfsr_q[12] ^ data_sel[4];
    lfsr_c[5]  = lfsr_q[8]  ^ lfsr_q[12] ^ lfsr_q[13] ^ data_sel[0] ^ data_sel[4] ^ data_sel[5];
    lfsr_c[6]  = lfsr_q[9]  ^ lfsr_q[13] ^ lfsr_q[14] ^ data_sel[1] ^ data_sel[5] ^ data_sel[6];
    lfsr_c[7]  = lfsr_q[10] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[2] ^ data_sel[6] ^ data_sel[7];
    lfsr_c[8]  = lfsr_q[0]  ^ lfsr_q[11] ^ lfsr_q[15] ^ data_sel[3] ^ data_sel[7];
    lfsr_c[9]  = lfsr_q[1]  ^ lfsr_q[12] ^ data_sel[4];
    lfsr_c[10] = lfsr_q[2]  ^ lfsr_q[13] ^ data_sel[5];
    lfsr_c[11] = lfsr_q[3]  ^ lfsr_q[14] ^ data_sel[6];
    lfsr_c[12] = lfsr_q[4]  ^ lfsr_q[8]  ^ lfsr_q[12] ^ lfsr_q[15] ^ data_sel[0] ^ data_sel[4] ^ data_sel[7];
    lfsr_c[13] = lfsr_q[5]  ^ lfsr_q[9]  ^ lfsr_q[13] ^ data_sel[1]    ^ data_sel[5];
    lfsr_c[14] = lfsr_q[6]  ^ lfsr_q[10] ^ lfsr_q[14] ^ data_sel[2]    ^ data_sel[6];
    lfsr_c[15] = lfsr_q[7]  ^ lfsr_q[11] ^ lfsr_q[15] ^ data_sel[3]    ^ data_sel[7];
  end

//------------------------------------------------------
// Process to Calculate CRC for 2lanedata
//------------------------------------------------------
  else if (crc_Lanewidth_reg == 2)
  begin:CRC_2_LANE_CONFIG
    lfsr_c[0]  = lfsr_q[0] ^ lfsr_q[4]  ^ lfsr_q[8]  ^ lfsr_q[11] ^ lfsr_q[12] ^ data_sel[0]    ^ data_sel[4]    ^ data_sel[8]    ^ data_sel[11] ^ data_sel[12];
    lfsr_c[1]  = lfsr_q[1] ^ lfsr_q[5]  ^ lfsr_q[9]  ^ lfsr_q[12] ^ lfsr_q[13] ^ data_sel[1]    ^ data_sel[5]    ^ data_sel[9]    ^ data_sel[12] ^ data_sel[13];
    lfsr_c[2]  = lfsr_q[2] ^ lfsr_q[6]  ^ lfsr_q[10] ^ lfsr_q[13] ^ lfsr_q[14] ^ data_sel[2]    ^ data_sel[6]    ^ data_sel[10]   ^ data_sel[13] ^ data_sel[14];
    lfsr_c[3]  = lfsr_q[3] ^ lfsr_q[7]  ^ lfsr_q[11] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[3]    ^ data_sel[7]    ^ data_sel[11]   ^ data_sel[14] ^ data_sel[15];
    lfsr_c[4]  = lfsr_q[4] ^ lfsr_q[8]  ^ lfsr_q[12] ^ lfsr_q[15] ^ data_sel[4]    ^ data_sel[8]    ^ data_sel[12]   ^ data_sel[15];
    lfsr_c[5]  = lfsr_q[0] ^ lfsr_q[4]  ^ lfsr_q[5]  ^ lfsr_q[8]  ^ lfsr_q[9]  ^ lfsr_q[11] ^ lfsr_q[12] ^ lfsr_q[13] ^ data_sel[0]  ^ data_sel[4]  ^ data_sel[5]  ^ data_sel[8]  ^ data_sel[9]  ^ data_sel[11] ^ data_sel[12] ^ data_sel[13];
    lfsr_c[6]  = lfsr_q[1] ^ lfsr_q[5]  ^ lfsr_q[6]  ^ lfsr_q[9]  ^ lfsr_q[10] ^ lfsr_q[12] ^ lfsr_q[13] ^ lfsr_q[14] ^ data_sel[1]  ^ data_sel[5]  ^ data_sel[6]  ^ data_sel[9]  ^ data_sel[10] ^ data_sel[12] ^ data_sel[13] ^ data_sel[14];
    lfsr_c[7]  = lfsr_q[2] ^ lfsr_q[6]  ^ lfsr_q[7]  ^ lfsr_q[10] ^ lfsr_q[11] ^ lfsr_q[13] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[2]  ^ data_sel[6]  ^ data_sel[7]  ^ data_sel[10] ^ data_sel[11] ^ data_sel[13] ^ data_sel[14] ^ data_sel[15];
    lfsr_c[8]  = lfsr_q[3] ^ lfsr_q[7]  ^ lfsr_q[8]  ^ lfsr_q[11] ^ lfsr_q[12] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[3]    ^ data_sel[7]  ^ data_sel[8]  ^ data_sel[11] ^ data_sel[12] ^ data_sel[14] ^ data_sel[15];
    lfsr_c[9]  = lfsr_q[4] ^ lfsr_q[8]  ^ lfsr_q[9]  ^ lfsr_q[12] ^ lfsr_q[13] ^ lfsr_q[15] ^ data_sel[4]    ^ data_sel[8]    ^ data_sel[9]  ^ data_sel[12] ^ data_sel[13] ^ data_sel[15];
    lfsr_c[10] = lfsr_q[5] ^ lfsr_q[9]  ^ lfsr_q[10] ^ lfsr_q[13] ^ lfsr_q[14] ^ data_sel[5]    ^ data_sel[9]    ^ data_sel[10]   ^ data_sel[13] ^ data_sel[14];
    lfsr_c[11] = lfsr_q[6] ^ lfsr_q[10] ^ lfsr_q[11] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[6]    ^ data_sel[10]   ^ data_sel[11]   ^ data_sel[14] ^ data_sel[15];
    lfsr_c[12] = lfsr_q[0] ^ lfsr_q[4]  ^ lfsr_q[7]  ^ lfsr_q[8]  ^ lfsr_q[15] ^ data_sel[0]    ^ data_sel[4]    ^ data_sel[7]    ^ data_sel[8]  ^ data_sel[15];
    lfsr_c[13] = lfsr_q[1] ^ lfsr_q[5]  ^ lfsr_q[8]  ^ lfsr_q[9]  ^ data_sel[1]    ^ data_sel[5]    ^ data_sel[8]    ^ data_sel[9];
    lfsr_c[14] = lfsr_q[2] ^ lfsr_q[6]  ^ lfsr_q[9]  ^ lfsr_q[10] ^ data_sel[2]    ^ data_sel[6]    ^ data_sel[9]    ^ data_sel[10];
    lfsr_c[15] = lfsr_q[3] ^ lfsr_q[7]  ^ lfsr_q[10] ^ lfsr_q[11] ^ data_sel[3]    ^ data_sel[7]    ^ data_sel[10]   ^ data_sel[11];
  end

//------------------------------------------------------
// Process to Calculate CRC for 4lanedata
//------------------------------------------------------
  else if ((crc_Lanewidth_reg == 4))
  begin:CRC_4_LANE_CONFIG
    lfsr_c[0]  = lfsr_q[3] ^ lfsr_q[4] ^ lfsr_q[6] ^ lfsr_q[10] ^ lfsr_q[11] ^ lfsr_q[12] ^ data_sel[0]    ^ data_sel[4]    ^ data_sel[8]    ^ data_sel[11]   ^ data_sel[12]   ^ data_sel[19] ^ data_sel[20] ^ data_sel[22] ^ data_sel[26] ^ data_sel[27] ^ data_sel[28];
    lfsr_c[1]  = lfsr_q[4] ^ lfsr_q[5] ^ lfsr_q[7] ^ lfsr_q[11] ^ lfsr_q[12] ^ lfsr_q[13] ^ data_sel[1]    ^ data_sel[5]    ^ data_sel[9]    ^ data_sel[12]   ^ data_sel[13]   ^ data_sel[20] ^ data_sel[21] ^ data_sel[23] ^ data_sel[27] ^ data_sel[28] ^ data_sel[29];
    lfsr_c[2]  = lfsr_q[5] ^ lfsr_q[6] ^ lfsr_q[8] ^ lfsr_q[12] ^ lfsr_q[13] ^ lfsr_q[14] ^ data_sel[2]    ^ data_sel[6]    ^ data_sel[10]   ^ data_sel[13]   ^ data_sel[14]   ^ data_sel[21] ^ data_sel[22] ^ data_sel[24] ^ data_sel[28] ^ data_sel[29] ^ data_sel[30];
    lfsr_c[3]  = lfsr_q[6] ^ lfsr_q[7] ^ lfsr_q[9] ^ lfsr_q[13] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[3]    ^ data_sel[7]    ^ data_sel[11]   ^ data_sel[14]   ^ data_sel[15]   ^ data_sel[22] ^ data_sel[23] ^ data_sel[25] ^ data_sel[29] ^ data_sel[30] ^ data_sel[31];
    lfsr_c[4]  = lfsr_q[0] ^ lfsr_q[7] ^ lfsr_q[8] ^ lfsr_q[10] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[4]    ^ data_sel[8]    ^ data_sel[12]   ^ data_sel[15]   ^ data_sel[16]   ^ data_sel[23] ^ data_sel[24] ^ data_sel[26] ^ data_sel[30] ^ data_sel[31];
    lfsr_c[5]  = lfsr_q[0] ^ lfsr_q[1] ^ lfsr_q[3] ^ lfsr_q[4]  ^ lfsr_q[6]  ^ lfsr_q[8]  ^ lfsr_q[9]  ^ lfsr_q[10] ^ lfsr_q[12] ^ lfsr_q[15] ^ data_sel[0]    ^ data_sel[4]  ^ data_sel[5]  ^ data_sel[8]  ^ data_sel[9]  ^ data_sel[11] ^ data_sel[12] ^ data_sel[13] ^ data_sel[16] ^ data_sel[17] ^ data_sel[19] ^ data_sel[20] ^ data_sel[22] ^ data_sel[24] ^ data_sel[25] ^ data_sel[26] ^ data_sel[28] ^ data_sel[31];
    lfsr_c[6]  = lfsr_q[1] ^ lfsr_q[2] ^ lfsr_q[4] ^ lfsr_q[5]  ^ lfsr_q[7]  ^ lfsr_q[9]  ^ lfsr_q[10] ^ lfsr_q[11] ^ lfsr_q[13] ^ data_sel[1]    ^ data_sel[5]    ^ data_sel[6]  ^ data_sel[9]  ^ data_sel[10] ^ data_sel[12] ^ data_sel[13] ^ data_sel[14] ^ data_sel[17] ^ data_sel[18] ^ data_sel[20] ^ data_sel[21] ^ data_sel[23] ^ data_sel[25] ^ data_sel[26] ^ data_sel[27] ^ data_sel[29];
    lfsr_c[7]  = lfsr_q[2] ^ lfsr_q[3] ^ lfsr_q[5] ^ lfsr_q[6]  ^ lfsr_q[8]  ^ lfsr_q[10] ^ lfsr_q[11] ^ lfsr_q[12] ^ lfsr_q[14] ^ data_sel[2]    ^ data_sel[6]    ^ data_sel[7]  ^ data_sel[10] ^ data_sel[11] ^ data_sel[13] ^ data_sel[14] ^ data_sel[15] ^ data_sel[18] ^ data_sel[19] ^ data_sel[21] ^ data_sel[22] ^ data_sel[24] ^ data_sel[26] ^ data_sel[27] ^ data_sel[28] ^ data_sel[30];
    lfsr_c[8]  = lfsr_q[0] ^ lfsr_q[3] ^ lfsr_q[4] ^ lfsr_q[6]  ^ lfsr_q[7]  ^ lfsr_q[9]  ^ lfsr_q[11] ^ lfsr_q[12] ^ lfsr_q[13] ^ lfsr_q[15] ^ data_sel[3]    ^ data_sel[7]  ^ data_sel[8]  ^ data_sel[11] ^ data_sel[12] ^ data_sel[14] ^ data_sel[15] ^ data_sel[16] ^ data_sel[19] ^ data_sel[20] ^ data_sel[22] ^ data_sel[23] ^ data_sel[25] ^ data_sel[27] ^ data_sel[28] ^ data_sel[29] ^ data_sel[31];
    lfsr_c[9]  = lfsr_q[0] ^ lfsr_q[1] ^ lfsr_q[4] ^ lfsr_q[5]  ^ lfsr_q[7]  ^ lfsr_q[8]  ^ lfsr_q[10] ^ lfsr_q[12] ^ lfsr_q[13] ^ lfsr_q[14] ^ data_sel[4]    ^ data_sel[8]  ^ data_sel[9]  ^ data_sel[12] ^ data_sel[13] ^ data_sel[15] ^ data_sel[16] ^ data_sel[17] ^ data_sel[20] ^ data_sel[21] ^ data_sel[23] ^ data_sel[24] ^ data_sel[26] ^ data_sel[28] ^ data_sel[29] ^ data_sel[30];
    lfsr_c[10] = lfsr_q[0] ^ lfsr_q[1] ^ lfsr_q[2] ^ lfsr_q[5]  ^ lfsr_q[6]  ^ lfsr_q[8]  ^ lfsr_q[9]  ^ lfsr_q[11] ^ lfsr_q[13] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[5]  ^ data_sel[9]  ^ data_sel[10] ^ data_sel[13] ^ data_sel[14] ^ data_sel[16] ^ data_sel[17] ^ data_sel[18] ^ data_sel[21] ^ data_sel[22] ^ data_sel[24] ^ data_sel[25] ^ data_sel[27] ^ data_sel[29] ^ data_sel[30] ^ data_sel[31];
    lfsr_c[11] = lfsr_q[1] ^ lfsr_q[2] ^ lfsr_q[3] ^ lfsr_q[6]  ^ lfsr_q[7]  ^ lfsr_q[9]  ^ lfsr_q[10] ^ lfsr_q[12] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[6]    ^ data_sel[10] ^ data_sel[11] ^ data_sel[14] ^ data_sel[15] ^ data_sel[17] ^ data_sel[18] ^ data_sel[19] ^ data_sel[22] ^ data_sel[23] ^ data_sel[25] ^ data_sel[26] ^ data_sel[28] ^ data_sel[30] ^ data_sel[31];
    lfsr_c[12] = lfsr_q[0] ^ lfsr_q[2] ^ lfsr_q[6] ^ lfsr_q[7]  ^ lfsr_q[8]  ^ lfsr_q[12] ^ lfsr_q[13] ^ lfsr_q[15] ^ data_sel[0]    ^ data_sel[4]    ^ data_sel[7]    ^ data_sel[8]  ^ data_sel[15] ^ data_sel[16] ^ data_sel[18] ^ data_sel[22] ^ data_sel[23] ^ data_sel[24] ^ data_sel[28] ^ data_sel[29] ^ data_sel[31];
    lfsr_c[13] = lfsr_q[0] ^ lfsr_q[1] ^ lfsr_q[3] ^ lfsr_q[7]  ^ lfsr_q[8]  ^ lfsr_q[9]  ^ lfsr_q[13] ^ lfsr_q[14] ^ data_sel[1]    ^ data_sel[5]    ^ data_sel[8]    ^ data_sel[9]  ^ data_sel[16] ^ data_sel[17] ^ data_sel[19] ^ data_sel[23] ^ data_sel[24] ^ data_sel[25] ^ data_sel[29] ^ data_sel[30];
    lfsr_c[14] = lfsr_q[1] ^ lfsr_q[2] ^ lfsr_q[4] ^ lfsr_q[8]  ^ lfsr_q[9]  ^ lfsr_q[10] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[2]    ^ data_sel[6]    ^ data_sel[9]    ^ data_sel[10] ^ data_sel[17] ^ data_sel[18] ^ data_sel[20] ^ data_sel[24] ^ data_sel[25] ^ data_sel[26] ^ data_sel[30] ^ data_sel[31];
    lfsr_c[15] = lfsr_q[2] ^ lfsr_q[3] ^ lfsr_q[5] ^ lfsr_q[9]  ^ lfsr_q[10] ^ lfsr_q[11] ^ lfsr_q[15] ^ data_sel[3]    ^ data_sel[7]    ^ data_sel[10]   ^ data_sel[11]   ^ data_sel[18] ^ data_sel[19] ^ data_sel[21] ^ data_sel[25] ^ data_sel[26] ^ data_sel[27] ^ data_sel[31];
  end

  //------------------------------------------------------
  // Process to Calculate CRC for 8lanedata
  //------------------------------------------------------
  else if ((crc_Lanewidth_reg == 8))
  begin:CRC_8_LANE_CONFIG
    lfsr_c[0]  = lfsr_q[0] ^ lfsr_q[1] ^ lfsr_q[3] ^ lfsr_q[4] ^ lfsr_q[7] ^ lfsr_q[8] ^ lfsr_q[10] ^ lfsr_q[15] ^ data_sel[0] ^ data_sel[4] ^ data_sel[8] ^ data_sel[11] ^ data_sel[12] ^ data_sel[19] ^ data_sel[20] ^ data_sel[22] ^ data_sel[26] ^ data_sel[27] ^ data_sel[28] ^ data_sel[32] ^ data_sel[33] ^ data_sel[35] ^ data_sel[42] ^ data_sel[48] ^ data_sel[49] ^ data_sel[51] ^ data_sel[52] ^ data_sel[55] ^ data_sel[56] ^ data_sel[58] ^ data_sel[63];
    lfsr_c[1]  = lfsr_q[1] ^ lfsr_q[2] ^ lfsr_q[4] ^ lfsr_q[5] ^ lfsr_q[8] ^ lfsr_q[9] ^ lfsr_q[11] ^ data_sel[1] ^ data_sel[5] ^ data_sel[9] ^ data_sel[12] ^ data_sel[13] ^ data_sel[20] ^ data_sel[21] ^ data_sel[23] ^ data_sel[27] ^ data_sel[28] ^ data_sel[29] ^ data_sel[33] ^ data_sel[34] ^ data_sel[36] ^ data_sel[43] ^ data_sel[49] ^ data_sel[50] ^ data_sel[52] ^ data_sel[53] ^ data_sel[56] ^ data_sel[57] ^ data_sel[59];
    lfsr_c[2]  = lfsr_q[2] ^ lfsr_q[3] ^ lfsr_q[5] ^ lfsr_q[6] ^ lfsr_q[9] ^ lfsr_q[10] ^ lfsr_q[12] ^ data_sel[2] ^ data_sel[6] ^ data_sel[10] ^ data_sel[13] ^ data_sel[14] ^ data_sel[21] ^ data_sel[22] ^ data_sel[24] ^ data_sel[28] ^ data_sel[29] ^ data_sel[30] ^ data_sel[34] ^ data_sel[35] ^ data_sel[37] ^ data_sel[44] ^ data_sel[50] ^ data_sel[51] ^ data_sel[53] ^ data_sel[54] ^ data_sel[57] ^ data_sel[58] ^ data_sel[60];
    lfsr_c[3]  = lfsr_q[3] ^ lfsr_q[4] ^ lfsr_q[6] ^ lfsr_q[7] ^ lfsr_q[10] ^ lfsr_q[11] ^ lfsr_q[13] ^ data_sel[3] ^ data_sel[7] ^ data_sel[11] ^ data_sel[14] ^ data_sel[15] ^ data_sel[22] ^ data_sel[23] ^ data_sel[25] ^ data_sel[29] ^ data_sel[30] ^ data_sel[31] ^ data_sel[35] ^ data_sel[36] ^ data_sel[38] ^ data_sel[45] ^ data_sel[51] ^ data_sel[52] ^ data_sel[54] ^ data_sel[55] ^ data_sel[58] ^ data_sel[59] ^ data_sel[61];
    lfsr_c[4]  = lfsr_q[4] ^ lfsr_q[5] ^ lfsr_q[7] ^ lfsr_q[8] ^ lfsr_q[11] ^ lfsr_q[12] ^ lfsr_q[14] ^ data_sel[4] ^ data_sel[8] ^ data_sel[12] ^ data_sel[15] ^ data_sel[16] ^ data_sel[23] ^ data_sel[24] ^ data_sel[26] ^ data_sel[30] ^ data_sel[31] ^ data_sel[32] ^ data_sel[36] ^ data_sel[37] ^ data_sel[39] ^ data_sel[46] ^ data_sel[52] ^ data_sel[53] ^ data_sel[55] ^ data_sel[56] ^ data_sel[59] ^ data_sel[60] ^ data_sel[62];
    lfsr_c[5]  = lfsr_q[0] ^ lfsr_q[1] ^ lfsr_q[3] ^ lfsr_q[4] ^ lfsr_q[5] ^ lfsr_q[6] ^ lfsr_q[7] ^ lfsr_q[9] ^ lfsr_q[10] ^ lfsr_q[12] ^ lfsr_q[13] ^ data_sel[0] ^ data_sel[4] ^ data_sel[5] ^ data_sel[8] ^ data_sel[9] ^ data_sel[11] ^ data_sel[12] ^ data_sel[13] ^ data_sel[16] ^ data_sel[17] ^ data_sel[19] ^ data_sel[20] ^ data_sel[22] ^ data_sel[24] ^ data_sel[25] ^ data_sel[26] ^ data_sel[28] ^ data_sel[31] ^ data_sel[35] ^ data_sel[37] ^ data_sel[38] ^ data_sel[40] ^ data_sel[42] ^ data_sel[47] ^ data_sel[48] ^ data_sel[49] ^ data_sel[51] ^ data_sel[52] ^ data_sel[53] ^ data_sel[54] ^ data_sel[55] ^ data_sel[57] ^ data_sel[58] ^ data_sel[60] ^ data_sel[61];
    lfsr_c[6]  = lfsr_q[0] ^ lfsr_q[1] ^ lfsr_q[2] ^ lfsr_q[4] ^ lfsr_q[5] ^ lfsr_q[6] ^ lfsr_q[7] ^ lfsr_q[8] ^ lfsr_q[10] ^ lfsr_q[11] ^ lfsr_q[13] ^ lfsr_q[14] ^ data_sel[1] ^ data_sel[5] ^ data_sel[6] ^ data_sel[9] ^ data_sel[10] ^ data_sel[12] ^ data_sel[13] ^ data_sel[14] ^ data_sel[17] ^ data_sel[18] ^ data_sel[20] ^ data_sel[21] ^ data_sel[23] ^ data_sel[25] ^ data_sel[26] ^ data_sel[27] ^ data_sel[29] ^ data_sel[32] ^ data_sel[36] ^ data_sel[38] ^ data_sel[39] ^ data_sel[41] ^ data_sel[43] ^ data_sel[48] ^ data_sel[49] ^ data_sel[50] ^ data_sel[52] ^ data_sel[53] ^ data_sel[54] ^ data_sel[55] ^ data_sel[56] ^ data_sel[58] ^ data_sel[59] ^ data_sel[61] ^ data_sel[62];
    lfsr_c[7]  = lfsr_q[1] ^ lfsr_q[2] ^ lfsr_q[3] ^ lfsr_q[5] ^ lfsr_q[6] ^ lfsr_q[7] ^ lfsr_q[8] ^ lfsr_q[9] ^ lfsr_q[11] ^ lfsr_q[12] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[2] ^ data_sel[6] ^ data_sel[7] ^ data_sel[10] ^ data_sel[11] ^ data_sel[13] ^ data_sel[14] ^ data_sel[15] ^ data_sel[18] ^ data_sel[19] ^ data_sel[21] ^ data_sel[22] ^ data_sel[24] ^ data_sel[26] ^ data_sel[27] ^ data_sel[28] ^ data_sel[30] ^ data_sel[33] ^ data_sel[37] ^ data_sel[39] ^ data_sel[40] ^ data_sel[42] ^ data_sel[44] ^ data_sel[49] ^ data_sel[50] ^ data_sel[51] ^ data_sel[53] ^ data_sel[54] ^ data_sel[55] ^ data_sel[56] ^ data_sel[57] ^ data_sel[59] ^ data_sel[60] ^ data_sel[62] ^ data_sel[63];
    lfsr_c[8]  = lfsr_q[2] ^ lfsr_q[3] ^ lfsr_q[4] ^ lfsr_q[6] ^ lfsr_q[7] ^ lfsr_q[8] ^ lfsr_q[9] ^ lfsr_q[10] ^ lfsr_q[12] ^ lfsr_q[13] ^ lfsr_q[15] ^ data_sel[3] ^ data_sel[7] ^ data_sel[8] ^ data_sel[11] ^ data_sel[12] ^ data_sel[14] ^ data_sel[15] ^ data_sel[16] ^ data_sel[19] ^ data_sel[20] ^ data_sel[22] ^ data_sel[23] ^ data_sel[25] ^ data_sel[27] ^ data_sel[28] ^ data_sel[29] ^ data_sel[31] ^ data_sel[34] ^ data_sel[38] ^ data_sel[40] ^ data_sel[41] ^ data_sel[43] ^ data_sel[45] ^ data_sel[50] ^ data_sel[51] ^ data_sel[52] ^ data_sel[54] ^ data_sel[55] ^ data_sel[56] ^ data_sel[57] ^ data_sel[58] ^ data_sel[60] ^ data_sel[61] ^ data_sel[63];
    lfsr_c[9]  = lfsr_q[3] ^ lfsr_q[4] ^ lfsr_q[5] ^ lfsr_q[7] ^ lfsr_q[8] ^ lfsr_q[9] ^ lfsr_q[10] ^ lfsr_q[11] ^ lfsr_q[13] ^ lfsr_q[14] ^ data_sel[4] ^ data_sel[8] ^ data_sel[9] ^ data_sel[12] ^ data_sel[13] ^ data_sel[15] ^ data_sel[16] ^ data_sel[17] ^ data_sel[20] ^ data_sel[21] ^ data_sel[23] ^ data_sel[24] ^ data_sel[26] ^ data_sel[28] ^ data_sel[29] ^ data_sel[30] ^ data_sel[32] ^ data_sel[35] ^ data_sel[39] ^ data_sel[41] ^ data_sel[42] ^ data_sel[44] ^ data_sel[46] ^ data_sel[51] ^ data_sel[52] ^ data_sel[53] ^ data_sel[55] ^ data_sel[56] ^ data_sel[57] ^ data_sel[58] ^ data_sel[59] ^ data_sel[61] ^ data_sel[62];
    lfsr_c[10] = lfsr_q[4] ^ lfsr_q[5] ^ lfsr_q[6] ^ lfsr_q[8] ^ lfsr_q[9] ^ lfsr_q[10] ^ lfsr_q[11] ^ lfsr_q[12] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[5] ^ data_sel[9] ^ data_sel[10] ^ data_sel[13] ^ data_sel[14] ^ data_sel[16] ^ data_sel[17] ^ data_sel[18] ^ data_sel[21] ^ data_sel[22] ^ data_sel[24] ^ data_sel[25] ^ data_sel[27] ^ data_sel[29] ^ data_sel[30] ^ data_sel[31] ^ data_sel[33] ^ data_sel[36] ^ data_sel[40] ^ data_sel[42] ^ data_sel[43] ^ data_sel[45] ^ data_sel[47] ^ data_sel[52] ^ data_sel[53] ^ data_sel[54] ^ data_sel[56] ^ data_sel[57] ^ data_sel[58] ^ data_sel[59] ^ data_sel[60] ^ data_sel[62] ^ data_sel[63];
    lfsr_c[11] = lfsr_q[0] ^ lfsr_q[5] ^ lfsr_q[6] ^ lfsr_q[7] ^ lfsr_q[9] ^ lfsr_q[10] ^ lfsr_q[11] ^ lfsr_q[12] ^ lfsr_q[13] ^ lfsr_q[15] ^ data_sel[6] ^ data_sel[10] ^ data_sel[11] ^ data_sel[14] ^ data_sel[15] ^ data_sel[17] ^ data_sel[18] ^ data_sel[19] ^ data_sel[22] ^ data_sel[23] ^ data_sel[25] ^ data_sel[26] ^ data_sel[28] ^ data_sel[30] ^ data_sel[31] ^ data_sel[32] ^ data_sel[34] ^ data_sel[37] ^ data_sel[41] ^ data_sel[43] ^ data_sel[44] ^ data_sel[46] ^ data_sel[48] ^ data_sel[53] ^ data_sel[54] ^ data_sel[55] ^ data_sel[57] ^ data_sel[58] ^ data_sel[59] ^ data_sel[60] ^ data_sel[61] ^ data_sel[63];
    lfsr_c[12] = lfsr_q[0] ^ lfsr_q[3] ^ lfsr_q[4] ^ lfsr_q[6] ^ lfsr_q[11] ^ lfsr_q[12] ^ lfsr_q[13] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[0] ^ data_sel[4] ^ data_sel[7] ^ data_sel[8] ^ data_sel[15] ^ data_sel[16] ^ data_sel[18] ^ data_sel[22] ^ data_sel[23] ^ data_sel[24] ^ data_sel[28] ^ data_sel[29] ^ data_sel[31] ^ data_sel[38] ^ data_sel[44] ^ data_sel[45] ^ data_sel[47] ^ data_sel[48] ^ data_sel[51] ^ data_sel[52] ^ data_sel[54] ^ data_sel[59] ^ data_sel[60] ^ data_sel[61] ^ data_sel[62] ^ data_sel[63];
    lfsr_c[13] = lfsr_q[0] ^ lfsr_q[1] ^ lfsr_q[4] ^ lfsr_q[5] ^ lfsr_q[7] ^ lfsr_q[12] ^ lfsr_q[13] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[1] ^ data_sel[5] ^ data_sel[8] ^ data_sel[9] ^ data_sel[16] ^ data_sel[17] ^ data_sel[19] ^ data_sel[23] ^ data_sel[24] ^ data_sel[25] ^ data_sel[29] ^ data_sel[30] ^ data_sel[32] ^ data_sel[39] ^ data_sel[45] ^ data_sel[46] ^ data_sel[48] ^ data_sel[49] ^ data_sel[52] ^ data_sel[53] ^ data_sel[55] ^ data_sel[60] ^ data_sel[61] ^ data_sel[62] ^ data_sel[63];
    lfsr_c[14] = lfsr_q[1] ^ lfsr_q[2] ^ lfsr_q[5] ^ lfsr_q[6] ^ lfsr_q[8] ^ lfsr_q[13] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[2] ^ data_sel[6] ^ data_sel[9] ^ data_sel[10] ^ data_sel[17] ^ data_sel[18] ^ data_sel[20] ^ data_sel[24] ^ data_sel[25] ^ data_sel[26] ^ data_sel[30] ^ data_sel[31] ^ data_sel[33] ^ data_sel[40] ^ data_sel[46] ^ data_sel[47] ^ data_sel[49] ^ data_sel[50] ^ data_sel[53] ^ data_sel[54] ^ data_sel[56] ^ data_sel[61] ^ data_sel[62] ^ data_sel[63];
    lfsr_c[15] = lfsr_q[0] ^ lfsr_q[2] ^ lfsr_q[3] ^ lfsr_q[6] ^ lfsr_q[7] ^ lfsr_q[9] ^ lfsr_q[14] ^ lfsr_q[15] ^ data_sel[3] ^ data_sel[7] ^ data_sel[10] ^ data_sel[11] ^ data_sel[18] ^ data_sel[19] ^ data_sel[21] ^ data_sel[25] ^ data_sel[26] ^ data_sel[27] ^ data_sel[31] ^ data_sel[32] ^ data_sel[34] ^ data_sel[41] ^ data_sel[47] ^ data_sel[48] ^ data_sel[50] ^ data_sel[51] ^ data_sel[54] ^ data_sel[55] ^ data_sel[57] ^ data_sel[62] ^ data_sel[63];
  end
  else
  begin
    lfsr_c = 0;
  end
end

//------------------------------------------------------
// Process to assign initial CRC Value
//------------------------------------------------------
  always@(posedge clk,negedge reset_n)
  begin:INIT_CRC
    if (!reset_n)
    begin
      lfsr_q            <= 16'hFFFF;
      crc_Lanewidth_reg <= 'd0;
      enable_q          <= 1'b0;
      crc_q             <= 16'd0;
    end
    else
    begin
      crc_Lanewidth_reg <= crc_Lanewidth_i;
      enable_q          <= enable;
      crc_q             <= crc;
      if (reset_crc)
      begin
        lfsr_q <= 16'hFFFF;
      end
      else
      begin
        lfsr_q <= enable ? lfsr_c : lfsr_q;
      end
    end
  end


endmodule
/*****************************************************************************************************************************
--
--    File Name    : mipi_csi2_rx_cdcfifo.v

--    Description  : This module implements CDC fifo                                 

-- Targeted device : MICROCHIP-SoC                     
-- Author          : India Solutions Team

-- SVN Revision Information:
-- SVN $Revision: TBD
-- SVN $Date: TBD
--
--
--
-- COPYRIGHT 2022 BY MICROCHIP 
-- THE INFORMATION CONTAINED IN THIS DOCUMENT IS SUBJECT TO LICENSING RESTRICTIONS 
-- FROM MICROCHIP CORP.  IF YOU ARE NOT IN POSSESSION OF WRITTEN AUTHORIZATION FROM 
-- MICROCHIP FOR USE OF THIS FILE, THEN THE FILE SHOULD BE IMMEDIATELY DESTROYED AND 
-- NO BACK-UP OF THE FILE SHOULD BE MADE. 
-- 

--******************************************************************************************************************************/
`timescale 1ns/1ps
module mipi_csi2_rx_cdcfifo #(
                 //---------------------------Parameters----------------------------------------
                 parameter[3 : 0] ADDR_WIDTH = 12,
                 parameter[7 : 0] DATA_WIDTH = 8)
               (k_lim,
                wrrstn,
                // wrsrst,
                wrclk,
                wrreq,
                wrdata,
                wrfull,
                wrusedw,
                rdrstn,
                rdclk,
                // rdsrst,
                rdreq,
                rddata,
                rdempty,
                rdusedw);
  //  parameter [3:0]               ADDR_WIDTH = 12;
  //  parameter [7:0]               DATA_WIDTH = 32;
  input[ADDR_WIDTH - 1 : 0] k_lim;
  input wrrstn;
  //input                         wrsrst;
  input wrclk;
  input wrreq;
  input[(DATA_WIDTH - 1) : 0] wrdata;
  output reg wrfull;
  output[(ADDR_WIDTH - 1) : 0] wrusedw;
  input rdrstn;
  input rdclk;
  //input                         rdsrst;
  input rdreq;
  output[(DATA_WIDTH - 1) : 0] rddata;
  output rdempty;
  output reg[(ADDR_WIDTH - 1) : 0] rdusedw;
  //-----------------------------------------------------------------------------
  parameter[31 : 0] GRAY_P1 = 32'h00000001; // +1 in gray code
  parameter[31 : 0] GRAY_P2 = 32'h00000003; // +2 in gray code
  wire rdallow_n;
  wire wrallow_n;
  wire rdempty_n;
  reg[(ADDR_WIDTH - 1) : 0] rdaddr_r;
  reg[(ADDR_WIDTH - 1) : 0] rdaddr_n
                                    /* synthesis syn_maxfan=10 */
                                    ;
  reg[(ADDR_WIDTH - 1) : 0] rdaddr_sync_r;
  reg[(ADDR_WIDTH - 1) : 0] rdaddr_sync_rr;
  reg[(ADDR_WIDTH - 1) : 0] wraddr_r;
  reg[(ADDR_WIDTH - 1) : 0] wraddr_rr;
  reg[(ADDR_WIDTH - 1) : 0] wraddr_plus2_r;
  reg[(ADDR_WIDTH - 1) : 0] wraddr_plus1_r;
  reg[(ADDR_WIDTH - 1) : 0] wraddr_plus2_n;
  reg[(ADDR_WIDTH - 1) : 0] wraddr_sync_r;
  reg[(ADDR_WIDTH - 1) : 0] wraddr_sync_rr;
  reg[(ADDR_WIDTH - 1) : 0] wrusedw_r;
  wire[(ADDR_WIDTH - 2) : 0] zero;
  reg overflow,
      overflow1;
  //--------------------------------------------------------------
  //  Dual-port RAM instantiation
  //--------------------------------------------------------------
  assign zero = { ADDR_WIDTH - 1 { 1'b0 } };
  mipi_csi2_rx_cdcfiforam #(.ADDR_WIDTH(ADDR_WIDTH), .DATA_WIDTH(DATA_WIDTH)) dcram(.data(wrdata),
                                                                       .wren(wrallow_n),
                                                                       .wraddress(wraddr_r),
                                                                       //.rdaddress(rdaddr_n),
                                                                       .rdaddress(rdaddr_r),
                                                                       .wrclock(wrclk),
                                                                       .rdclock(rdclk),
                                                                       .q(rddata));
  //--------------------------------------------------------------
  //  Write control
  //--------------------------------------------------------------
  // Compute wraddr_plus2_n <=wraddr_plus2_r+'1'     
  always
    @(wraddr_plus2_r or
      zero)
    begin: WRADDR_PLUS_PROC
      reg[(ADDR_WIDTH - 1) : 0] tog;
      reg done;
      integer i;
      integer j;
      tog[(ADDR_WIDTH - 1)] = wraddr_plus2_r[(ADDR_WIDTH - 1)];
      tog[(ADDR_WIDTH - 2) : 0] = zero;
      done = 1'b0;
      for (i = 0; i <= (ADDR_WIDTH - 1); i = i + 1)
        begin
          for (j = i; j <= (ADDR_WIDTH - 1); j = j + 1)
            tog[i] = tog[i] ^ wraddr_plus2_r[j];
          wraddr_plus2_n[i] <= wraddr_plus2_r[i] ^ ((~done) & (~tog[i]));
          done = done | (~tog[i]);
        end
    end
  // Write process
  always
    @(negedge wrrstn or
      posedge wrclk)
    begin: WRITE_PROC
      reg[(ADDR_WIDTH - 1) : 0] wraddr_rr_bin;
      reg[(ADDR_WIDTH - 1) : 0] rdaddr_sync_rr_bin;
      integer i;
      if (wrrstn == 1'b0)
        begin
          wraddr_r <= { ADDR_WIDTH { 1'b0 } };
          wraddr_rr <= { ADDR_WIDTH { 1'b0 } };
          wraddr_plus1_r <= GRAY_P1[(ADDR_WIDTH - 1) : 0];
          wraddr_plus2_r <= GRAY_P2[(ADDR_WIDTH - 1) : 0];
          rdaddr_sync_r <= { ADDR_WIDTH { 1'b0 } };
          rdaddr_sync_rr <= { ADDR_WIDTH { 1'b0 } };
          wrusedw_r <= { ADDR_WIDTH { 1'b0 } };
          wrfull <= 1'b0;
          rdaddr_sync_rr_bin = { ADDR_WIDTH { 1'b0 } };
          wraddr_rr_bin = { ADDR_WIDTH { 1'b0 } };
        end
      else
        begin
          /*  if (wrsrst == 1'b1)
            begin
               wraddr_r <= {ADDR_WIDTH{1'b0}};
               wraddr_rr <= {ADDR_WIDTH{1'b0}};
               wraddr_plus1_r <= GRAY_P1[(ADDR_WIDTH - 1):0];
               wraddr_plus2_r <= GRAY_P2[(ADDR_WIDTH - 1):0];
               rdaddr_sync_r <= {ADDR_WIDTH{1'b0}};
               rdaddr_sync_rr <= {ADDR_WIDTH{1'b0}};
               wrusedw_r <= {ADDR_WIDTH{1'b0}};
               wrfull <= 1'b0;
               rdaddr_sync_rr_bin = {ADDR_WIDTH{1'b0}};
               wraddr_rr_bin = {ADDR_WIDTH{1'b0}};
            end
            else
            begin */
          // Maintain write pointers
          if (wrallow_n == 1'b1)
            begin
              wraddr_plus2_r <= wraddr_plus2_n;
              wraddr_plus1_r <= wraddr_plus2_r;
              wraddr_r <= wraddr_plus1_r;
            end
          // Wait for one cycle in order to allow data to be written into RAM
          // (wraddr_r can be used instead if RAM latency is not an issue)
          wraddr_rr <= wraddr_r;
          // Resynchronize read address pointer
          rdaddr_sync_r <= rdaddr_r;
          rdaddr_sync_rr <= rdaddr_sync_r;
          // Gray to binary conversion
          wraddr_rr_bin[(ADDR_WIDTH - 1)] = wraddr_rr[(ADDR_WIDTH - 1)];
          for (i = (ADDR_WIDTH - 2); i >= 0; i = i - 1)
            wraddr_rr_bin[i] = wraddr_rr_bin[i + 1] ^ wraddr_rr[i];
          rdaddr_sync_rr_bin[(ADDR_WIDTH - 1)] = rdaddr_sync_rr[(ADDR_WIDTH - 1)];
          for (i = (ADDR_WIDTH - 2); i >= 0; i = i - 1)
            rdaddr_sync_rr_bin[i] = rdaddr_sync_rr_bin[i + 1] ^ rdaddr_sync_rr[i];
          if (wrusedw_r >= k_lim)
            wrfull <= 1'b1;
          else
            wrfull <= 1'b0;
          // Generate word count
          { overflow1, wrusedw_r } <= wraddr_rr_bin - rdaddr_sync_rr_bin;
        end
    end
  //end
  assign wrusedw = wrusedw_r;
  assign wrallow_n = wrreq;
  //--------------------------------------------------------------
  //  Read control
  //--------------------------------------------------------------
  // Compute rdaddr_n <=rdaddr_r+rdallow_n 
  always
    @(rdaddr_r or
      rdallow_n or
      zero)
    begin: READ_ADDR_PROC
      reg[(ADDR_WIDTH - 1) : 0] tog;
      reg done;
      integer i;
      integer j;
      tog[(ADDR_WIDTH - 1)] = rdaddr_r[(ADDR_WIDTH - 1)];
      tog[(ADDR_WIDTH - 2) : 0] = zero;
      done = 1'b0;
      for (i = 0; i <= (ADDR_WIDTH - 1); i = i + 1)
        begin
          for (j = i; j <= (ADDR_WIDTH - 1); j = j + 1)
            tog[i] = tog[i] ^ rdaddr_r[j];
          rdaddr_n[i] <= rdaddr_r[i] ^ (rdallow_n & (~done) & (~tog[i]));
          done = done | (~tog[i]);
        end
    end
  // Read process
  always
    @(negedge rdrstn or
      posedge rdclk)
    begin: READ_PROC
      reg[(ADDR_WIDTH - 1) : 0] rdaddr_r_bin;
      reg[(ADDR_WIDTH - 1) : 0] wraddr_sync_rr_bin;
      integer i;
      if (rdrstn == 1'b0)
        begin
          rdaddr_r <= { ADDR_WIDTH { 1'b0 } };
          wraddr_sync_r <= { ADDR_WIDTH { 1'b0 } };
          wraddr_sync_rr <= { ADDR_WIDTH { 1'b0 } };
          rdusedw <= { ADDR_WIDTH { 1'b0 } };
          rdaddr_r_bin = { ADDR_WIDTH { 1'b0 } };
          wraddr_sync_rr_bin = { ADDR_WIDTH { 1'b0 } };
        end
      /* else 
       begin
          if (rdsrst == 1'b1)
          begin
             rdaddr_r <= {ADDR_WIDTH{1'b0}};
             wraddr_sync_r <= {ADDR_WIDTH{1'b0}};
             wraddr_sync_rr <= {ADDR_WIDTH{1'b0}};
             rdusedw <= {ADDR_WIDTH{1'b0}};
             rdaddr_r_bin = {ADDR_WIDTH{1'b0}};
             wraddr_sync_rr_bin = {ADDR_WIDTH{1'b0}};
          end*/
      else
        begin
          // Maintain read pointers
          rdaddr_r <= rdaddr_n;
          // Resynchronise write address pointer
          wraddr_sync_r <= wraddr_rr;
          wraddr_sync_rr <= wraddr_sync_r;
          // Gray to binary conversion
          wraddr_sync_rr_bin[(ADDR_WIDTH - 1)] = wraddr_sync_rr[(ADDR_WIDTH - 1)];
          for (i = (ADDR_WIDTH - 2); i >= 0; i = i - 1)
            wraddr_sync_rr_bin[i] = wraddr_sync_rr_bin[i + 1] ^ wraddr_sync_rr[i];
          rdaddr_r_bin[(ADDR_WIDTH - 1)] = rdaddr_r[(ADDR_WIDTH - 1)];
          for (i = (ADDR_WIDTH - 2); i >= 0; i = i - 1)
            rdaddr_r_bin[i] = rdaddr_r_bin[i + 1] ^ rdaddr_r[i];
          // Compute read word count
          { overflow, rdusedw } <= wraddr_sync_rr_bin - rdaddr_r_bin;
        end
    end
  //end
  assign rdempty_n = (wraddr_sync_rr == rdaddr_r) ? 1'b1 : 1'b0;
  assign rdempty = rdempty_n;
  assign rdallow_n = rdreq & (~rdempty_n);
endmodule
/*****************************************************************************************************************************
--
--    File Name    : mipi_csi2_rx_cdcfiforam.v

--    Description  : This module implements CDC FIFO RAM                                  

-- Targeted device : MICROCHIP-SoC                     
-- Author          : India Solutions Team

-- SVN Revision Information:
-- SVN $Revision: TBD
-- SVN $Date: TBD
--
--
--
-- COPYRIGHT 2022 BY MICROCHIP 
-- THE INFORMATION CONTAINED IN THIS DOCUMENT IS SUBJECT TO LICENSING RESTRICTIONS 
-- FROM MICROCHIP CORP.  IF YOU ARE NOT IN POSSESSION OF WRITTEN AUTHORIZATION FROM 
-- MICROCHIP FOR USE OF THIS FILE, THEN THE FILE SHOULD BE IMMEDIATELY DESTROYED AND 
-- NO BACK-UP OF THE FILE SHOULD BE MADE. 
-- 
--******************************************************************************************************************************/
`timescale 1ns/1ps
module mipi_csi2_rx_cdcfiforam(data,
                  wren,
                  wraddress,
                  rdaddress,
                  wrclock,
                  rdclock,
                  q);
  parameter ADDR_WIDTH = 4;
  parameter DATA_WIDTH = 32;
  input[(DATA_WIDTH - 1) : 0] data;
  input wren;
  input[(ADDR_WIDTH - 1) : 0] wraddress;
  input[(ADDR_WIDTH - 1) : 0] rdaddress;
  input wrclock;
  input rdclock;
  output[(DATA_WIDTH - 1) : 0] q;
  wire[(DATA_WIDTH - 1) : 0] q;
  reg[DATA_WIDTH - 1 : 0] ram_block[0 : 2 ** ADDR_WIDTH - 1]
                                                            /* synthesis syn_ramstyle = lsram */
                                                            ;
  reg[ADDR_WIDTH - 1 : 0] rdaddr_r;
  reg[ADDR_WIDTH - 1 : 0] wraddr_r;
  reg wren_r;
  reg[DATA_WIDTH - 1 : 0] wrdata_r;
  // Write process
  always
    @(posedge wrclock)
    begin:WR_ADDR_RAM_SYNC
      wren_r <= wren;
      wraddr_r <= wraddress;
      wrdata_r <= data;
      if (wren_r == 1'b1)
        begin
          ram_block[wraddr_r] <= wrdata_r;
        end
    end
  // Read process
  always
    @(posedge rdclock)
    begin:RD_ADDR_RAM
      rdaddr_r <= rdaddress;
    end
  assign q = ram_block[rdaddr_r];
endmodule
/*****************************************************************************************************************************
--
--    File Name    : byte2pixel_conversion.v 

--    Description  : This module implements conversion of byte data to pixel data.


-- Targeted device : MICROCHIP-SoC                     
-- Author          : India Solutions Team

-- SVN Revision Information:
-- SVN $Revision: TBD
-- SVN $Date: TBD
--
--
--
-- COPYRIGHT 2018 BY MICROCHIP 
-- THE INFORMATION CONTAINED IN THIS DOCUMENT IS SUBJECT TO LICENSING RESTRICTIONS 
-- FROM MICROCHIP CORP.  IF YOU ARE NOT IN POSSESSION OF WRITTEN AUTHORIZATION FROM 
-- MICROCHIP FOR USE OF THIS FILE, THEN THE FILE SHOULD BE IMMEDIATELY DESTROYED AND 
-- NO BACK-UP OF THE FILE SHOULD BE MADE. 
-- 

--******************************************************************************************************************************/
module mipi_csi2_rx_byte2pixel_conversion  
#(
    parameter g_DATAWIDTH       = 10,    // Width of input/output data 
    parameter g_LANE_WIDTH      = 8,     // No of MIPI Lanes -- for 1: 1 LANE,2: 2 LANES, 4: 4 LANES
    parameter g_NUM_OF_PIXELS   = 1,     // Number of pixels to output -- //1: 1Pixel , 4: 4Pixels
    parameter g_FIFO_SIZE       = 12     // Fifo Address width in Byte2pixel conversion module
 )
 (
 // Input Ports
   input                                            CAM_CLOCK_I,      // Clock from sensor
   input                                            READ_CLOCK_I,     // Pixel Clock
   input                                            RESET_n_I,        // System Reset
   input wire [g_LANE_WIDTH *8 - 1 : 0]             byte_data_i,      // Byte data from different lanes 
   input wire                                       byte_en_i,        // Enable signal which validates byte_data
   input                                            b2p_fv_i,         // Frame Valid

 // Output Ports
   output reg [g_NUM_OF_PIXELS*g_DATAWIDTH - 1 : 0] pixel_data_o,     // Pixel output data based on the datawidth
   output reg                                       line_valid_o,     // Enable signal which validates Pixel_data
   output wire                                      line_start_o,     // Image Line start pulse
   output wire                                      line_end_o        // Image data pixel Valid
   );

  // FSM Parameters 
  parameter S0 = 3'b000,
            S1 = 3'b001,
            S2 = 3'b010,
            S3 = 3'b011,
            S4 = 3'b100,
            S5 = 3'b101,
            S6 = 3'b110,
            S7 = 3'b111;
  parameter 
            state1 = 3'b001,
            state2 = 3'b010,
            state3 = 3'b011,
            state4 = 3'b100,
            state5 = 3'b101,
            state6 = 3'b110,
            state7 = 3'b111;
  parameter FIFO_DATA_WIDTH = g_DATAWIDTH*g_LANE_WIDTH;   //(g_DATAWIDTH == 8) ? 8 * g_LANE_WIDTH : 10*g_LANE_WIDTH;
  //--------------------------------------------------------------------
  // Nets and Registers Declarations
  //--------------------------------------------------------------------
  reg                                       pixel_valid;
  reg                                       le_reg;
  reg  [g_LANE_WIDTH * g_DATAWIDTH - 1 : 0] fifo_write_data,
                                            byte_data_arranged,
                                            byte_data_arranged_1,
                                            byte_data_arranged_2,
                                            byte_data_arranged_3,
                                            byte_data_arranged_4,
                                            byte_data_arranged_5;
  wire [g_LANE_WIDTH * g_DATAWIDTH - 1 : 0] byte_data_fifo;
  reg  [g_LANE_WIDTH*8 - 1 : 0]             byte_data, 
								                            reg0,
								                            reg1,
								                            reg2,
								                            reg3;
  reg                                       write_en,
                                            read_en,
                                            byte_en,
                                            byte_en1,
                                            byte_en2;
  reg  [5 : 0]                              wait_count;
  reg  [3 : 0]                              rd_cnt;
  reg  [2 : 0]                              data_count;
  reg  [8 : 0]                              read_en_reg;
  wire                                      empty,
                                            lv;
  reg                                       pix_distribute_2lane,
                                            pix_cnt_2lane;
  reg  [2 : 0]                              pix_distribute_4lane,
                                            pix_cnt_4lane,
                                            pix_distribute_8lane;
  reg                                       b2p_fv_reg;                                          

//--------------------------------------------------------------------
// Registering Inputs
//--------------------------------------------------------------------                                            
  always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
    if (!RESET_n_I)
    begin
      byte_data <= 0;
      byte_en   <= 0;
      byte_en1  <= 0;
      byte_en2  <= 0;
      b2p_fv_reg <= 0;
    end
    else
    begin
      byte_data <= byte_data_i;
      byte_en   <= byte_en_i;
      byte_en1  <= byte_en;
      byte_en2  <= byte_en1;
      b2p_fv_reg <= b2p_fv_i;
    end

//--------------------------------------------------------------------
// Arranging byte data to pixels
//--------------------------------------------------------------------
// --------------------  RAW8 1,2,4 Lanes  ---------------------------
  generate
    if ((g_DATAWIDTH == 8) && (g_LANE_WIDTH < 8))
    begin
      always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
      begin
        if (!RESET_n_I)
        begin
          fifo_write_data <= 0;
          write_en        <= 0;
        end
        else
        begin
          fifo_write_data <= byte_data;
          write_en        <= byte_en;
        end
      end
    end

    else if ((g_DATAWIDTH == 8) && (g_LANE_WIDTH == 8))
    begin
      always@(posedge CAM_CLOCK_I or negedge RESET_n_I)
      begin
        if (!RESET_n_I)
        begin
          fifo_write_data <= 0;
          write_en        <= 0;
        end
        else
        begin
          fifo_write_data <= byte_en ? {byte_data_i[31:0],byte_data[63:32]} : fifo_write_data;
          write_en        <= byte_en;
        end
      end
    end
  endgenerate
  
  //--------------------------------------------------------------------
  // RAW10 4Lanes
  //--------------------------------------------------------------------
  	generate 
		if((g_DATAWIDTH==10)  && (g_LANE_WIDTH==4))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en)
					data_count <= (data_count==3'b100) ? 3'b000:data_count+1;
				else 
					data_count <= 0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
						if (data_count>0) 
            begin
						  case(data_count)
						    state1  : fifo_write_data <= { reg0      [31 : 24] , byte_data [ 7  :  6 ] , reg0      [ 23 : 16 ] , byte_data[ 5 :4  ] , reg0      [ 15 : 8  ] , byte_data [3  : 2  ] , reg0 [ 7  : 0  ] , byte_data [ 1  : 0  ] };
						    state2  : fifo_write_data <= { byte_data [7  : 0 ] , byte_data [ 15 : 14 ] , reg0      [ 31 : 24 ] , byte_data[ 13:12 ] , reg0      [ 23 : 16 ] , byte_data [11 : 10 ] , reg0 [ 15 : 8  ] , byte_data [ 9  : 8  ] };
						    state3  : fifo_write_data <= { byte_data [15 : 8 ] , byte_data [ 23 : 22 ] , byte_data [ 7  : 0  ] , byte_data[ 21:20 ] , reg0      [ 31 : 24 ] , byte_data [19 : 18 ] , reg0 [ 23 : 16 ] , byte_data [ 17 : 16 ] };
						    state4  : fifo_write_data <= { byte_data [23 : 16] , byte_data [ 31 : 30 ] , byte_data [ 15 : 8  ] , byte_data[ 29:28 ] , byte_data [ 7  : 0  ] , byte_data [27 : 26 ] , reg0 [ 31 : 24 ] , byte_data [ 25 : 24 ] };
						    default : fifo_write_data <= 0;
						  endcase
						  write_en <= (data_count[0] | data_count[1] | data_count[2]);
						end 
						else 
            begin
						  write_en        <= 0;
						  fifo_write_data <= 0;
						end
				end		
			end
		endgenerate	


  //--------------------------------------------------------------------
  // RAW10 2Lanes
  //--------------------------------------------------------------------
	generate 
		if((g_DATAWIDTH==10)  && (g_LANE_WIDTH==2))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en)
					data_count <= (data_count==3'b101) ? 3'b001:data_count+1;
				else 
					data_count <= 0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
						if (data_count>0) 
            begin
						  case(data_count)
						    state2  : fifo_write_data <= { reg1 [ 15 : 8 ] , byte_data [ 3  : 2  ] , reg1[7:0]  , byte_data [1  : 0  ] };
						    state3  : fifo_write_data <= { reg1 [ 15 : 8 ] , reg0      [ 7  : 6  ] , reg1[7:0]  , reg0      [5  : 4  ] };
						    state4  : fifo_write_data <= { reg0 [ 7  : 0 ] , byte_data [ 11 : 10 ] , reg1[15:8] , byte_data [9  : 8  ] };
						    state5  : fifo_write_data <= { reg0 [ 7  : 0 ] , reg0      [ 15 : 14 ] , reg1[15:8] , reg0      [13 : 12 ] };
						    default : fifo_write_data <= 0;
						  endcase
						write_en <= (data_count>=3'b010);
						end 
						else begin
						write_en        <= 0;
						fifo_write_data <= 0;
						end
				end		
			end
		endgenerate

  //--------------------------------------------------------------------
  // RAW10 1Lane
  //--------------------------------------------------------------------
	generate 
		if((g_DATAWIDTH==10)  && (g_LANE_WIDTH==1))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en | byte_en2)
					data_count <= (data_count==3'b111) ? 3'b011:data_count+1;
				else 
					data_count <= 0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
          reg2 <= reg1;
          reg3 <= reg2;
						if (data_count>0) 
            begin
						 case(data_count)
						  state4  : fifo_write_data <= { reg3 [ 7 : 0 ] , byte_data[ 1 : 0] };
						  state5  : fifo_write_data <= { reg3 [ 7 : 0 ] , reg0     [ 3 : 2] };
						  state6  : fifo_write_data <= { reg3 [ 7 : 0 ] , reg1     [ 5 : 4] };
						  state7  : fifo_write_data <= { reg3 [ 7 : 0 ] , reg2     [ 7 : 6] };
						  default : fifo_write_data <= 0;
						 endcase
						write_en <= (data_count>=3'b100);
						end 
						else 
            begin
						  write_en        <= 0;
						  fifo_write_data <= 0;
						end
				end		
			end
		endgenerate

  //--------------------------------------------------------------------
  // RAW12 4Lanes
  //--------------------------------------------------------------------		
		generate 
			if((g_DATAWIDTH == 12) && (g_LANE_WIDTH==4)) 
			begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en)
					data_count <= (data_count==3'b010) ? 3'b000:data_count+1;
				else 
					data_count <= 0;
				end
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
						if (data_count>0) 
            begin
						  case(data_count)
						  state1  : fifo_write_data <= { byte_data [7  : 0 ] , byte_data [15 : 12 ] , reg0      [ 31 : 24] , byte_data [ 11 : 8  ] , reg0 [ 15 : 8  ] , reg0      [ 23 : 20 ] , reg0 [7  : 0  ] , reg0      [ 19 : 16 ] };
						  state2  : fifo_write_data <= { byte_data [23 : 16] , byte_data [31 : 28 ] , byte_data [ 15 : 8 ] , byte_data [ 27 : 24 ] , reg0 [ 31 : 24 ] , byte_data [ 7  : 4  ] , reg0 [23 : 16 ] , byte_data [ 3  : 0  ] };
						  default : fifo_write_data <= 0;
						  endcase
						write_en <= (data_count[0] | data_count[1] | data_count[2]);
						end 
						else 
            begin
						 write_en        <= 0;
						 fifo_write_data <= 0;
						end
				end		
			end
  //--------------------------------------------------------------------
  // RAW12 2Lanes
  //--------------------------------------------------------------------
			else if ((g_DATAWIDTH == 12) && (g_LANE_WIDTH==2))
			begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en)
					data_count <= (data_count==3'b010) ? 3'b000:data_count+1;
				else 
					data_count <= 0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
						if (data_count>0) 
            begin
						  case(data_count)
						    state1  : fifo_write_data <= { reg0      [ 15 : 8 ] , byte_data [ 7  : 4  ] , reg0 [ 7  : 0 ] , byte_data [ 3  : 0 ] };
						    state2  : fifo_write_data <= { byte_data [ 7  : 0 ] , byte_data [ 15 : 12 ] , reg0 [ 15 : 8 ] , byte_data [ 11 : 8 ] };
						    default : fifo_write_data <= 0;
						  endcase
						write_en <= (data_count[0] | data_count[1] | data_count[2]);
						end 
						else 
            begin
						write_en        <= 0;
						fifo_write_data <= 0;
						end
				end		
			end
  //--------------------------------------------------------------------
  // RAW12 1Lane
  //--------------------------------------------------------------------	
		else if((g_DATAWIDTH==12)  && (g_LANE_WIDTH==1))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en)
					data_count <= (data_count==3'b011) ? 3'b001:data_count+1;
				else 
					data_count <= 0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
          reg2 <= reg1;
          reg3 <= reg2;
						if (data_count>0) 
            begin
						  case(data_count)
						    state2  : fifo_write_data <= { reg1 [ 7 :0 ] , byte_data [ 3 : 0 ] };
						    state3  : fifo_write_data <= { reg1 [ 7 :0 ] , reg0      [ 7 : 4 ] };
						    default : fifo_write_data <= 0;
						  endcase
						write_en <= (data_count>=3'b010);
						end 
					
					else 
          begin
						write_en        <= 0;
						fifo_write_data <= 0;
						end
				end		
			end

  //--------------------------------------------------------------------
  // RAW14 1Lane
  //--------------------------------------------------------------------	
		else if((g_DATAWIDTH==14)  && (g_LANE_WIDTH==1))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en1)
					data_count <= (data_count == 3'b110) ? 3'b000 : data_count + 1'b1;
				else 
					data_count <= 3'd0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
          reg2 <= reg1;
          reg3 <= reg2;

						if (data_count > 0 ) 
            begin
						  case(data_count)
						    state3  : fifo_write_data <= { reg3 [ 7 : 0 ] , byte_data [ 5 : 0 ]                  };
						    state4  : fifo_write_data <= { reg3 [ 7 : 0 ] , byte_data [ 3 : 0 ] , reg0 [ 7 : 6 ] };
						    state5  : fifo_write_data <= { reg3 [ 7 : 0 ] , byte_data [ 1 : 0 ] , reg0 [ 7 : 4 ] };
						    state6  : fifo_write_data <= { reg3 [ 7 : 0 ] , reg0      [ 7 : 2 ]                  };
						    default : fifo_write_data <= 0;
						  endcase
						  write_en <= (data_count >= 3'b011);
						end 
					
					else 
          begin
						write_en        <= 0;
						fifo_write_data <= 0;
						end
				end		
			end      

  //--------------------------------------------------------------------
  // RAW14 2Lane
  //--------------------------------------------------------------------	
		else if((g_DATAWIDTH==14)  && (g_LANE_WIDTH==2))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en)
					data_count <= (data_count == 3'b111) ? 3'b001 : data_count + 1'b1;
				else 
					data_count <= 3'd0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else begin 
					reg0 <= byte_data;
					reg1 <= reg0;
          reg2 <= reg1;
          reg3 <= reg2;

						if (data_count > 0 ) 
            begin
						  case(data_count)
						    state2  : 
                begin
                  fifo_write_data <= { reg1 [ 15 : 8 ] , byte_data [ 11 : 6 ] , reg1 [ 7 : 0 ] , byte_data [ 5 : 0 ] };
     						  write_en        <= 1;
                end
						    
                state3  : 
                begin
                  fifo_write_data <= { reg1 [ 15 : 8 ] , byte_data [ 7 : 2 ] , reg1 [ 7 : 0 ] , byte_data [ 1 : 0 ] , reg0 [ 15 : 12 ] };
     						  write_en        <= 1;
                end

                state6  : 
                begin
                  fifo_write_data <= { reg1 [ 7 : 0 ] , byte_data [ 3 : 0 ] , reg0 [ 15 : 14 ] , reg2 [ 15 : 8 ] , reg0 [ 13 : 8 ] };
     						  write_en        <= 1;
                end

                state7  : 
                begin
                  fifo_write_data <= { reg1 [ 7 : 0 ] , reg0 [ 15 : 10 ] , reg2 [ 15 : 8 ] , reg0 [ 9 : 4 ] };
     						  write_en        <= 1;
                end
						    default : 
                begin
                  fifo_write_data <= 0;
     						  write_en        <= 0;
                end
						  endcase
						end 
					
					else 
          begin
						write_en        <= 0;
						fifo_write_data <= 0;
						end
				end		
			end      	

  //--------------------------------------------------------------------
  // RAW14 4Lane
  //--------------------------------------------------------------------	
		else if((g_DATAWIDTH==14)  && (g_LANE_WIDTH==4))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en)
					data_count <= (data_count == 3'b111) ? 3'b001 : data_count + 1'b1;
				else 
					data_count <= 3'd0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
          reg2 <= reg1;
          reg3 <= reg2;

						if (data_count > 0 ) 
            begin
						  case(data_count)
						    state1  : 
                begin
                  fifo_write_data <= {reg0[31:24],byte_data[23:18],reg0[23:16],byte_data[17:12],reg0[15:8],byte_data[11:6],reg0[7:0],byte_data[5:0]};
     						  write_en        <= 1;
                end
						    
                state3  : 
                begin
                  fifo_write_data <= {reg0[23:16],byte_data[15:10],reg0[15:8],byte_data[9:4],reg0[7:0],byte_data[3:0],reg0[31:30],reg1[31:24],reg0[29:24]};
     						  write_en        <= 1;
                end

                state5  : 
                begin
                  fifo_write_data <= {reg0[15:8],byte_data[7:2],reg0[7:0],byte_data[1:0],reg0[31:28],reg1[31:24],reg0[27:22],reg1[23:16],reg0[21:16]};
     						  write_en        <= 1;
                end

                state7  : 
                begin
                  fifo_write_data <= {reg0[7:0],reg0[31:26],reg1[31:24],reg0[25:20],reg1[23:16],reg0[19:14],reg1[15:8],reg0[13:8]};
     						  write_en        <= 1;
                end
						    default : 
                begin
                  fifo_write_data <= 0;
     						  write_en        <= 0;
                end
						  endcase
						end 
					
					else 
          begin
						write_en        <= 0;
						fifo_write_data <= 0;
						end
				end		
			end      	

  //--------------------------------------------------------------------
  // RAW16 1Lane
  //--------------------------------------------------------------------	
		else if((g_DATAWIDTH==16)  && (g_LANE_WIDTH==1))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en)
					data_count <= (data_count==3'b010) ? 3'b001 : data_count+1;
				else 
					data_count <= 0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
          reg2 <= reg1;
          reg3 <= reg2;
						if (data_count>0) 
            begin
						  case(data_count)
						    state2  : 
                begin
                  fifo_write_data <= { reg1[ 7 :0 ] , reg0[ 7 : 0 ] };
                  write_en        <= 1'b1;
                end
						    default : 
                begin
                  fifo_write_data <= 0;
                  write_en        <= 1'b0;
                end
						  endcase
						end 
					
					else 
          begin
						write_en        <= 0;
						fifo_write_data <= 0;
						end
				end		
			end

  //--------------------------------------------------------------------
  // RAW16 2Lane
  //--------------------------------------------------------------------	
		else if((g_DATAWIDTH==16)  && (g_LANE_WIDTH==2))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en)
					data_count <= (data_count==3'b010) ? 3'b001 : data_count+1;
				else 
					data_count <= 0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
          reg2 <= reg1;
          reg3 <= reg2;
						if (data_count>0) 
            begin
						  case(data_count)
						    state2  : 
                begin
                  fifo_write_data <= { reg0[ 7 :0 ] , reg0[ 15 : 8 ] , reg1[ 7 :0 ] , reg1[ 15 : 8 ] };
                  write_en        <= 1'b1;
                end
						    default : 
                begin
                  fifo_write_data <= 0;
                  write_en        <= 1'b0;
                end
						  endcase
						end 
					
					else 
          begin
						write_en        <= 0;
						fifo_write_data <= 0;
						end
				end		
			end      

  //--------------------------------------------------------------------
  // RAW16 4Lane
  //--------------------------------------------------------------------	
		else if((g_DATAWIDTH==16)  && (g_LANE_WIDTH==4))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en)
					data_count <= (data_count==3'b010) ? 3'b001 : data_count+1;
				else 
					data_count <= 0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
          reg2 <= reg1;
          reg3 <= reg2;
						if (data_count>0) 
            begin
						  case(data_count)
						    state1  : 
                begin
                  fifo_write_data <= { byte_data[ 23 : 16 ] ,byte_data[ 31 : 24 ] , byte_data[ 7 :0 ] , byte_data[ 15 : 8 ] , reg0[ 23 : 16 ] ,reg0[ 31 : 24 ] , reg0[ 7 :0 ] , reg0[ 15 : 8 ] };
                  write_en        <= 1'b1;
                end
						    default : 
                begin
                  fifo_write_data <= 0;
                  write_en        <= 1'b0;
                end
						  endcase
						end 
					
					else 
          begin
						write_en        <= 0;
						fifo_write_data <= 0;
						end
				end		
			end           

  //--------------------------------------------------------------------
  // 24 width- RGB 888 1Lane
  //--------------------------------------------------------------------	
		else if((g_DATAWIDTH==24)  && (g_LANE_WIDTH==1))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en)
					data_count <= (data_count == 3'b101) ? 3'b000 : data_count + 1'b1;
				else 
					data_count <= 3'd0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I)
         begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
          reg2 <= reg1;
          reg3 <= reg2;

						if (data_count > 0 ) 
            begin
						  case(data_count)
						    state2  : 
                begin
                  fifo_write_data <= {byte_data,reg0,reg1};
						      write_en        <= 1'b1;
                end
                
                state5  : 
                begin
                  fifo_write_data <= {byte_data,reg0,reg1};
						      write_en        <= 1'b1;
                end

						    default : 
                begin
                  fifo_write_data <= 0;
						      write_en        <= 0;
                end
						  endcase
						end 
					
					else 
          begin
						write_en        <= 0;
						fifo_write_data <= 0;
						end
				end		
			end           	

  //--------------------------------------------------------------------
  // 24 width- RGB 888, 2Lane
  //--------------------------------------------------------------------	
		else if((g_DATAWIDTH==24)  && (g_LANE_WIDTH==2))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en)
					data_count <= (data_count == 3'b010) ? 3'b000 : data_count + 1'b1;
				else 
					data_count <= 3'd0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
          reg2 <= reg1;
          reg3 <= reg2;

						if (data_count > 0 ) 
            begin
						  case(data_count)
						                    
                state2  : 
                begin
                  fifo_write_data <= {byte_data,reg0,reg1};
						      write_en        <= 1'b1;
                end

						    default : 
                begin
                  fifo_write_data <= 0;
						      write_en        <= 0;
                end
						  endcase
						end 
					
					else 
          begin
						write_en        <= 0;
						fifo_write_data <= 0;
						end
				end		
			end           	      
  
  //--------------------------------------------------------------------
  // 24 width- RGB 888, 4Lane
  //--------------------------------------------------------------------	
		else if((g_DATAWIDTH==24)  && (g_LANE_WIDTH==4))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en)
					data_count <= (data_count == 3'b010) ? 3'b000 : data_count + 1'b1;
				else 
					data_count <= 3'd0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
          reg2 <= reg1;
          reg3 <= reg2;

						if (data_count > 0 ) 
            begin
						  case(data_count)
						                    
                state2  : 
                begin
                  fifo_write_data <= {byte_data,reg0,reg1};
						      write_en        <= 1'b1;
                end

						    default : 
                begin
                  fifo_write_data <= 0;
						      write_en        <= 0;
                end
						  endcase
						end 
					
					else 
          begin
						write_en        <= 0;
						fifo_write_data <= 0;
						end
				end		
			end           	    

 //--------------------------------------------------------------------
  // RAW10 8Lanes
  //--------------------------------------------------------------------		
		else
		
			if((g_DATAWIDTH == 10) && (g_LANE_WIDTH==8)) 
			begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en)
					data_count <= (data_count==3'b101) ? 3'b001:data_count+1;
				else 
					data_count <= 0;
				end
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
                       
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
                    
          if (data_count>0) 
          begin
              case(data_count)
                  state1: 
                  begin
                    fifo_write_data <= {byte_data[39:32],byte_data[47:46],byte_data[31:24],byte_data[45:44],byte_data[23:16],byte_data[43:42],byte_data[15:8],byte_data[41:40],
                                             reg0[63: 56]   ,byte_data[7:6],reg0[55: 48]    ,byte_data[5:4],reg0[47: 40]    ,byte_data[3:2],reg0[39:32]   ,byte_data[1:0]};
                    write_en        <= 1;
			            end
                  state2: 
                  begin
                    fifo_write_data <= {byte_data[55:48],byte_data[63:62],byte_data[47:40],byte_data[61:60],byte_data[39:32],byte_data[59:58],byte_data[31:24],byte_data[57:56],
                                             byte_data[15:8] ,byte_data[23:22],byte_data[7 : 0],byte_data[21:20],reg0[63: 56]     ,byte_data[19: 18],reg0[55: 48]    ,byte_data[17:16]};
                    write_en        <= 1;
                  end
                  state4: 
                  begin
                    fifo_write_data <= {byte_data[7: 0],byte_data[15:14],reg0[63:56],byte_data[13:12],reg0[55:48],byte_data[11:10],reg0[47:40],byte_data[9:8],
                                       reg0[31 : 24],reg0[39:38],reg0[23:16],reg0[37:36],reg0[15:8],reg0[35:34],reg0[7:0],reg0[33:32] };
                    write_en        <= 1;
                  end
                  state5: 
                  begin
                    fifo_write_data <=  {byte_data[23:16],byte_data[31:30],byte_data[15:8],byte_data[29:28],byte_data[7:0],byte_data[27:26],reg0[63:56],byte_data[25:24],
                                        reg0[47:40],reg0[55:54],reg0[39:32],reg0[53:52] ,reg0[31:24],reg0[51:50],reg0[23:16],reg0[49:48]};
                    write_en        <= 1;
                  end
                  default: 
                  begin
                    fifo_write_data <= 0;
                    write_en        <= 0;
                  end
             endcase
          end 
          else 
          begin
						write_en        <= 0;
						fifo_write_data <= 0;
          end
				end		
			end 
 //--------------------------------------------------------------------
 // RAW12 8Lanes
 //--------------------------------------------------------------------		
		else 
			if((g_DATAWIDTH == 12) && (g_LANE_WIDTH==8)) 
			begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en)
					data_count <= (data_count==3'b011) ? 3'b001:data_count+1;
				else 
					data_count <= 0;
				end
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= byte_data;
					reg1 <= reg0;
          if (data_count>0) 
          begin
              case(data_count)
                  
                  state1: 
                  begin
                    fifo_write_data <= {byte_data[55:48],byte_data[63:60],byte_data[47:40],byte_data[59:56],byte_data[31:24],byte_data[39:36],byte_data[23:16],byte_data[35:32],
                                       byte_data[7:0], byte_data[15:12], reg0[63: 56]   ,byte_data[11:8]  ,reg0[47: 40]   ,reg0[55:52]  ,reg0[39: 32]    ,reg0[51:48]  };
                    write_en        <= 1;
                  end
                  state3: 
                  begin
                    fifo_write_data <= {byte_data[23:16],byte_data[31:28],byte_data[15:8],byte_data[27:24],reg0[63:56],byte_data[7:4],reg0[55:48],byte_data[3:0],
                                       reg0[39:32] ,reg0[47:44],reg0[31 : 24],reg0[43:40],reg0[15: 8]     ,reg0[23:20],reg0[7: 0]    ,reg0[19:16]};
                    write_en        <= 1;
                  end
                  default: 
                  begin
                    fifo_write_data <= 0;
                    write_en        <= 0;
                  end
              endcase
          end 
          else 
          begin
						write_en        <= 0;
						fifo_write_data <= 0;
          end
				end		
			end 
  
  //--------------------------------------------------------------------
  // RAW14 8Lane
  //--------------------------------------------------------------------	
		else if((g_DATAWIDTH==14)  && (g_LANE_WIDTH==8))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en1)
					data_count <= (data_count == 3'b111) ? 3'b001 : data_count + 1'b1;
				else 
					data_count <= 3'd0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= (byte_en) ? {byte_data_i[31:0],byte_data[63:32]}:reg0;
					reg1 <= reg0;
          reg2 <= reg1;
          reg3 <= reg2;

						if (data_count > 0 ) 
            begin
						  case(data_count)
						    state2  : 
                begin
                  fifo_write_data <= {reg1[23:16],reg1[47:42],reg1[15:8],reg1[41:36],reg1[7:0],reg1[35:30],reg2[63:56],reg1[29:24],reg2[31:24],reg2[55:50],reg2[23:16],reg2[49:44],reg2[15:8],reg2[43:38],reg2[7:0],reg2[37:32]};
     						  write_en        <= 1;
                end
						    
                state3  : 
                begin
                  fifo_write_data <= {reg0[7:0],reg0[31:26],reg1[63:56],reg0[25:20],reg1[55:48],reg0[19:14],reg1[47:40],reg0[13:8],reg1[15:8],reg1[39:34],reg1[7:0],reg1[33:28],reg2[63:56],reg1[27:22],reg2[55:48],reg1[21:16]};
     						  write_en        <= 1;
                end

                state5  : 
                begin
                  fifo_write_data <= {reg1[55:48],reg0[15:10],reg1[47:40],reg0[9:4],reg1[39:32],reg0[3:0],reg1[63:62],reg1[31:24],reg1[61:56],reg2[63:56],reg1[23:18],reg2[55:48],reg1[17:12],reg2[47:40],reg1[11:6],reg2[39:32],reg1[5:0]};
     						  write_en        <= 1;
                end

                state6  : 
                begin
                  fifo_write_data <= {reg0[39:32],reg0[63:58],reg0[31:24],reg0[57:52],reg0[23:16],reg0[51:46],reg0[15:8],reg0[45:40],reg1[47:40],reg0[7:2],reg1[39:32],reg0[1:0],reg1[63:60],reg1[31:24],reg1[59:54],reg1[23:16],reg1[53:48]};
     						  write_en        <= 1;
                end
						    default : 
                begin
                  fifo_write_data <= 0;
     						  write_en        <= 0;
                end
						  endcase
						end 
					
					else 
          begin
						write_en        <= 0;
						fifo_write_data <= 0;
						end
				end		
			end 

  //--------------------------------------------------------------------
  // RAW16 8Lane
  //--------------------------------------------------------------------	
		else if((g_DATAWIDTH==16)  && (g_LANE_WIDTH==8))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en1)
					data_count <= (data_count==3'b010) ? 3'b001 : data_count+1;
				else 
					data_count <= 0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= (byte_en) ? {byte_data_i[31:0],byte_data[63:32]} : reg0;
					reg1 <= reg0;
          reg2 <= reg1;
          reg3 <= reg2;
						if (data_count>0) 
            begin
						  case(data_count)
						    state1  : 
                begin
                  fifo_write_data <= { reg0[ 55 : 48 ] ,reg0[ 63 : 56 ] , reg0[ 39 : 32 ] , reg0[ 47 : 40 ], reg0[ 23 : 16 ] ,reg0[ 31 : 24 ] , reg0[ 7 :0 ] , reg0[ 15 : 8 ] , reg1[ 55 : 48 ] ,reg1[ 63 : 56 ] , reg1[ 39 : 32 ] , reg1[ 47 : 40 ], reg1[ 23 : 16 ] ,reg1[ 31 : 24 ] , reg1[ 7 :0 ] , reg1[ 15 : 8 ] };
                  write_en        <= 1'b1;
                end
						    default : 
                begin
                  fifo_write_data <= 0;
                  write_en        <= 1'b0;
                end
						  endcase
						end 
					
					else 
          begin
						write_en        <= 0;
						fifo_write_data <= 0;
						end
				end		
			end   

  //--------------------------------------------------------------------
  // 24 width- RGB 888, 8Lane
  //--------------------------------------------------------------------	
		else if((g_DATAWIDTH==24)  && (g_LANE_WIDTH==8))
		begin 
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I) 
      begin
				if(!RESET_n_I) 
					data_count <= 0;
				else if(byte_en1)
					data_count <= (data_count == 3'b010) ? 3'b000 : data_count + 1'b1;
				else 
					data_count <= 3'd0;
				end
		
			always @(posedge CAM_CLOCK_I or negedge RESET_n_I)
				if(!RESET_n_I) 
        begin
					fifo_write_data <= 0;
					write_en        <= 0;
				end 
				else 
        begin 
					reg0 <= (byte_en) ? {byte_data_i[31:0],byte_data[63:32]} : reg0;
					reg1 <= reg0;
          reg2 <= reg1;
          reg3 <= reg2;

						if (data_count > 0 ) 
            begin
						  case(data_count)
						                    
                state2  : 
                begin
                  fifo_write_data <= {reg0,reg1,reg2};
						      write_en        <= 1'b1;
                end

						    default : 
                begin
                  fifo_write_data <= 0;
						      write_en        <= 0;
                end
						  endcase
						end 
					
					else 
          begin
						write_en        <= 0;
						fifo_write_data <= 0;
						end
				end		
			end           	            

  endgenerate 

 //--------------------------------------------------------------------
 // Wait counter to wait for the read operation after write started
 //--------------------------------------------------------------------	 
  always@(posedge READ_CLOCK_I or negedge RESET_n_I)
  begin
    if (!RESET_n_I)
      wait_count <= 0;
    else
    begin
      if (empty)
        wait_count <= 0;
      else
        if (wait_count <= 62)
          wait_count <= wait_count + 1;
        else
          wait_count <= wait_count;
    end
  end

 //--------------------------------------------------------------------
 // Read Enable generation logic for CDC FIFO
 //--------------------------------------------------------------------	 
  generate
    if  (g_LANE_WIDTH == 1)
      begin
        always@(posedge READ_CLOCK_I or negedge RESET_n_I)
          if (!RESET_n_I)
            read_en <= 0;
          else
            if (wait_count > 8)
              read_en <= ~empty;
            else
              read_en <= 0;
      end
    else
      if (g_LANE_WIDTH == 2)
        begin
          always@(posedge READ_CLOCK_I or negedge RESET_n_I)
            if (!RESET_n_I)
              begin
                read_en       <= 0;
                pix_cnt_2lane <= 0;
              end
            else
              if ((wait_count > 8) && ~empty)
                begin
                  pix_cnt_2lane <= pix_cnt_2lane + 1;
                  read_en       <= ~pix_cnt_2lane;
                end
              else
                begin
                  read_en       <= 0;
                  pix_cnt_2lane <= 0;
                end
        end
      else
        if  ((g_LANE_WIDTH == 4) && (g_NUM_OF_PIXELS == 1))
          begin
            always@(posedge READ_CLOCK_I or negedge RESET_n_I)
              if (!RESET_n_I)
                begin
                  read_en       <= 0;
                  pix_cnt_4lane <= 0;
                end
              else
                if (wait_count > 8)
                  begin
                    pix_cnt_4lane <= pix_cnt_4lane + 1;
                    read_en       <= ~pix_cnt_4lane[0] & ~pix_cnt_4lane[1];
                  end
                else
                  begin
                    read_en       <= 0;
                    pix_cnt_4lane <= 0;
                  end
          end
	 else
        if  ((g_LANE_WIDTH == 4) && (g_NUM_OF_PIXELS == 4))
          begin
            always@(posedge READ_CLOCK_I or negedge RESET_n_I)
              if (!RESET_n_I)
                  read_en <= 0;
              else
                if (wait_count > 8)
                    read_en <= ~empty;
                else
                    read_en <= 0;
          end
          
    else
        if  ((g_LANE_WIDTH == 8) && (g_NUM_OF_PIXELS == 1))
          begin
            always@(posedge READ_CLOCK_I or negedge RESET_n_I)
              if (!RESET_n_I)
                 begin
     			         read_en <= 0;
				           rd_cnt  <= 0;
				  end
              else
                if (wait_count > 61)
                   if (rd_cnt == 0 )
                     begin
                      read_en <= ~empty;
                      rd_cnt  <= rd_cnt+1;
                     end 
                    else 
                     begin
                      read_en <= 0;
                      rd_cnt  <= rd_cnt+1;
                      if (rd_cnt == 7) 
                         rd_cnt <= 0;
                    end
                else
                begin
                    read_en <= 0;
                    rd_cnt <= 0;
                end
          end     
    else
        if  ((g_LANE_WIDTH == 8) && (g_NUM_OF_PIXELS == 4))
          begin
            always@(posedge READ_CLOCK_I or negedge RESET_n_I)
              if (!RESET_n_I)
                 begin
    			         read_en <= 0;
				           rd_cnt  <= 0;
                 end
         	    else
                if (wait_count > 8)
                    if (rd_cnt == 0 )
                      begin
                        read_en <= ~empty;
                        rd_cnt  <= rd_cnt+1;
                       end  
                    else
                       begin
                         read_en <= 0;
                         rd_cnt  <= 0;
                        
                    end  
                else
                      read_en <= 0;
          end
  endgenerate

 //--------------------------------------------------------------------
 // registering Read_en
 //--------------------------------------------------------------------	
  always@(posedge READ_CLOCK_I or negedge RESET_n_I)
    begin
      if (!RESET_n_I)
      begin
        read_en_reg <= 0;
      end
      else
      begin
        read_en_reg <= { read_en_reg[7 : 0], read_en };
      end
    end

 //--------------------------------------------------------------------
 // Line Valid signal generation logic based on different data widths and lanes.
 //--------------------------------------------------------------------    
  assign lv =   (g_LANE_WIDTH == 1)                            ? (read_en_reg[0] & read_en_reg[1]) : 
                (g_LANE_WIDTH == 2)                            ? (read_en_reg[0] | read_en_reg[1]) : 
			         ((g_LANE_WIDTH == 4) && (g_NUM_OF_PIXELS == 1)) ? (read_en_reg[0] | read_en_reg[1] | read_en_reg[2] | read_en): 
			         ((g_LANE_WIDTH == 4) && (g_NUM_OF_PIXELS == 4)) ? (read_en_reg[2] & read_en_reg[1]): 
               ((g_LANE_WIDTH == 8) && (g_NUM_OF_PIXELS == 1)) ? (read_en_reg[0] | read_en_reg[1] | read_en_reg[2] |read_en_reg[3] | read_en_reg[4] | read_en_reg[5] | read_en_reg[6] |read_en): 
               ((g_LANE_WIDTH == 8) && (g_NUM_OF_PIXELS == 4)) ? (read_en_reg[1] | read_en_reg[2]): read_en_reg[0];

 //--------------------------------------------------------------------
 // registering Line valid Signal.
 //--------------------------------------------------------------------                
  always@(posedge READ_CLOCK_I or negedge RESET_n_I)
    begin
      if (!RESET_n_I)
        line_valid_o <= 0;
      else
        line_valid_o <= (lv) ? 1'b1 : 1'b0;
    end

  always@(posedge READ_CLOCK_I or negedge RESET_n_I)
    begin
      if (!RESET_n_I)
        begin
          byte_data_arranged   <= 0;
          byte_data_arranged_1 <= 0;
          byte_data_arranged_2 <= 0;
          byte_data_arranged_3 <= 0;
          byte_data_arranged_4 <= 0;
          byte_data_arranged_5 <= 0;
        end
      else
        begin
          byte_data_arranged   <= byte_data_fifo;
          byte_data_arranged_1 <= byte_data_arranged;
          byte_data_arranged_2 <= byte_data_arranged_1;
          byte_data_arranged_3 <= byte_data_arranged_2;
          byte_data_arranged_4 <= byte_data_arranged_3;
          byte_data_arranged_5 <= byte_data_arranged_4;
        end
    end

 //--------------------------------------------------------------------
 // Pixel data generation logic
 //--------------------------------------------------------------------     
  generate
    if (g_LANE_WIDTH == 1)
      begin
        always@(posedge READ_CLOCK_I or negedge RESET_n_I)
          if (!RESET_n_I)
            begin
              pixel_data_o <= 0;
            end
          else
            if (lv)
              begin
                pixel_data_o <= byte_data_arranged;
              end
            else
              begin
                pixel_data_o <= 0;
              end
      end
    else
    if  (g_LANE_WIDTH == 2)
        begin
          always@(posedge READ_CLOCK_I or negedge RESET_n_I)
            if (!RESET_n_I)
              begin
                pix_distribute_2lane <= 0;
                pixel_data_o         <= 0;
              end
            else
              if (lv)
                begin
                  pix_distribute_2lane <= pix_distribute_2lane + 1;
                  pixel_data_o         <= (pix_distribute_2lane) ? byte_data_arranged[g_DATAWIDTH*2-1 : g_DATAWIDTH] : byte_data_arranged[g_DATAWIDTH-1 : 0];
                end
              else
                begin
                  pix_distribute_2lane <= 0;
                  pixel_data_o         <= 0;
                end
        end
    else
    if  ((g_LANE_WIDTH == 4) && (g_NUM_OF_PIXELS == 1))
         begin
            always@(posedge READ_CLOCK_I or negedge RESET_n_I)
              if (!RESET_n_I)
                begin
                  pix_distribute_4lane <= 0;
                  pixel_data_o         <= 0;
                end
              else
                if (lv)
                  begin
                    case (pix_distribute_4lane)
                      S0:
                        begin
                          pixel_data_o         <= byte_data_arranged_1[g_DATAWIDTH-1 : 0];
                          pix_distribute_4lane <= S1;
                        end
                      S1:
                        begin
                          pixel_data_o         <= byte_data_arranged_1[g_DATAWIDTH*2-1 : g_DATAWIDTH];
                          pix_distribute_4lane <= S2;
                        end
                      S2:
                        begin
                          pixel_data_o         <= byte_data_arranged_1[g_DATAWIDTH*3-1 : g_DATAWIDTH*2];
                          pix_distribute_4lane <= S3;
                        end
                      S3:
                        begin
                          pixel_data_o         <= byte_data_arranged_1[g_DATAWIDTH*4-1 : g_DATAWIDTH*3];
                          pix_distribute_4lane <= S0;
                        end
                      default:
                        pixel_data_o <= 0;
                    endcase
                  end
				
                else
                  begin
                    pix_distribute_4lane <= 0;
                    pixel_data_o <= 0;
                  end
          end
    else
    if  ((g_LANE_WIDTH == 4) && (g_NUM_OF_PIXELS == 4))
        begin
            always@(posedge READ_CLOCK_I or negedge RESET_n_I)
              if (!RESET_n_I)
                   pixel_data_o <= 0;
              else
                if (lv)
				          pixel_data_o <= byte_data_arranged_1;
                else
                  pixel_data_o <= 0;
        end          

    else 
    if  ((g_LANE_WIDTH == 8) && (g_NUM_OF_PIXELS == 4))
        begin
               always@(posedge READ_CLOCK_I or negedge RESET_n_I)
                    if (!RESET_n_I)
                      begin
                        pix_distribute_8lane <= 0;
                        pixel_data_o         <= 0;
                      end
                    else
                      if (lv)
                        begin
                          case (pix_distribute_8lane)
                            S0:
                              begin
                                pixel_data_o         <= byte_data_arranged_1[g_DATAWIDTH*4-1 : 0];
                                pix_distribute_8lane <= S1;
                              end
                            S1:
                              begin
                                pixel_data_o         <= byte_data_arranged_1[g_DATAWIDTH*8-1 : g_DATAWIDTH*4];
                                pix_distribute_8lane <= S0;
                              end
                          
                            default:
                              pixel_data_o <= 0;
                             endcase
                        end
                    end    
    else                
    if  ((g_LANE_WIDTH == 8) && (g_NUM_OF_PIXELS == 1))
        begin
               always@(posedge READ_CLOCK_I or negedge RESET_n_I)
                    if (!RESET_n_I)
                      begin
                        pix_distribute_8lane <= 0;
                        pixel_data_o         <= 0;
                      end
                    else
                      if (lv)
                        begin
                          case (pix_distribute_8lane)
                            S0:
                              begin
                                pixel_data_o         <= byte_data_arranged_5[g_DATAWIDTH-1 : 0];
                                pix_distribute_8lane <= S1;
                              end
                            S1:
                              begin
                                pixel_data_o         <= byte_data_arranged_5[g_DATAWIDTH*2-1 : g_DATAWIDTH];
                                pix_distribute_8lane <= S2;
                              end
                            S2:
                              begin
                                pixel_data_o         <= byte_data_arranged_5[g_DATAWIDTH*3-1 : g_DATAWIDTH*2];
                                pix_distribute_8lane <= S3;
                              end
                            S3:
                              begin
                                pixel_data_o         <= byte_data_arranged_5[g_DATAWIDTH*4-1 : g_DATAWIDTH*3];
                                pix_distribute_8lane <= S4;
                              end
                            S4: 
                              begin
                                pixel_data_o         <= byte_data_arranged_5[g_DATAWIDTH*5-1 : g_DATAWIDTH*4];
                                pix_distribute_8lane <= S5;
                              end 
                            S5:
                             begin
                                pixel_data_o         <= byte_data_arranged_5[g_DATAWIDTH*6-1 : g_DATAWIDTH*5];
                                pix_distribute_8lane <= S6;
                              end  
                            S6:
                             begin
                                pixel_data_o         <= byte_data_arranged_5[g_DATAWIDTH*7-1 : g_DATAWIDTH*6];
                                pix_distribute_8lane <= S7;
                              end  
                            S7: 
                              begin
                                pixel_data_o         <= byte_data_arranged_5[g_DATAWIDTH*8-1 : g_DATAWIDTH*7];
                                pix_distribute_8lane <= S0;
                              end  
                            default:
                              pixel_data_o <= 0;
                          endcase
                        end
				 	
                else
                   begin
                    pix_distribute_8lane <= 0;
                    pixel_data_o         <= 0;
              end    
              
        end    
     
  endgenerate

 //--------------------------------------------------------------------
 // CDC FIFO instantiation 
 //--------------------------------------------------------------------  
  mipi_csi2_rx_cdcfifo #(
               .ADDR_WIDTH ( g_FIFO_SIZE       ), //9
               .DATA_WIDTH ( FIFO_DATA_WIDTH   )
               ) byte2pix_fifo
               (
                .k_lim   ( 12'h1FF        ),
                .wrrstn  ( RESET_n_I     ),
                .wrclk   ( CAM_CLOCK_I    ),
                .wrreq   ( write_en       ),
                .wrdata  ( fifo_write_data),
                .wrfull  (                ),
                .wrusedw (                ),
                .rdrstn  ( RESET_n_I     ),
                .rdclk   ( READ_CLOCK_I   ),
                .rdreq   ( read_en        ),
                .rddata  ( byte_data_fifo ),
                .rdempty ( empty          ),
                .rdusedw (                )
              );
 //--------------------------------------------------------------------
 // outputs generation logic
 //--------------------------------------------------------------------               
  always@(posedge READ_CLOCK_I or negedge RESET_n_I)
    if (!RESET_n_I)
      pixel_valid <= 0;
    else
      pixel_valid <= lv;
  always@(posedge READ_CLOCK_I or negedge RESET_n_I)
    if (!RESET_n_I)
      begin
        le_reg <= 0;
      end
    else
      begin
        le_reg <= pixel_valid;
      end

  assign line_start_o = pixel_valid & ~le_reg;
  assign line_end_o   = pixel_valid & ~lv;
  
endmodule
module AXI4S_INITIATOR_MIPIRX
#(
	parameter g_DATAWIDTH		= 10,
	parameter g_NUM_OF_PIXELS	= 4
  )
  (
  // Input Ports
  input												CLOCK_I,
  input												RESET_n_I,
  input	[g_NUM_OF_PIXELS * g_DATAWIDTH - 1 : 0]		DATA_I,
  input												DATA_VALID_I,
  input												EOF_I,
  input												FRAME_VALID_I,
  // Output Ports
  output [g_NUM_OF_PIXELS * g_DATAWIDTH - 1 : 0]	TDATA_O,
  output [g_DATAWIDTH/8 - 1 : 0]                    TSTRB_O,
  output [g_DATAWIDTH/8 - 1 : 0]                    TKEEP_O,
  output 											TVALID_O,
  output											TLAST_O,
  output [3 : 0]									TUSER_O  
  );

  reg   										 eof_dly1;
  reg   										 frame_valid_dly1;
  reg   										 data_valid_dly1;
  reg   [g_NUM_OF_PIXELS * g_DATAWIDTH - 1 : 0] data_dly1;
  wire   										 tvalid_fe;
  
  assign TDATA_O		=	data_dly1;
  assign TSTRB_O    	= {(g_DATAWIDTH/8){1'b1}};
  assign TKEEP_O    	=   {(g_DATAWIDTH/8){1'b1}};
  assign TVALID_O		=	data_valid_dly1;
  assign TLAST_O		=	tvalid_fe;
  assign TUSER_O[0]		=	eof_dly1;
  assign TUSER_O[3] 	=   frame_valid_dly1;
  assign TUSER_O[2 : 1] =   2'b0;
  
  assign tvalid_fe = (data_valid_dly1 & (!DATA_VALID_I));
  
  always @(posedge CLOCK_I or negedge RESET_n_I)
    if(!RESET_n_I)
      begin
        eof_dly1			<= 0;
		frame_valid_dly1	<= 0;
		data_valid_dly1		<= 0;
		data_dly1			<= {(g_NUM_OF_PIXELS *g_DATAWIDTH){1'b0}};
	  end
	else
	  begin
	    eof_dly1			<= EOF_I;
		frame_valid_dly1	<= FRAME_VALID_I;
		data_valid_dly1		<= DATA_VALID_I;
		data_dly1			<= DATA_I;
      end 
 endmodule