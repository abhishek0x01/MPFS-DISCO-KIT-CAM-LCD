//////////////////////////////////////////////////////////////////////
// Created by SmartDesign Fri Dec 25 13:06:44 2026
// Version: 2025.2 2025.2.0.14
//////////////////////////////////////////////////////////////////////

`timescale 1ns / 100ps

// CAMERA_DDR
module CAMERA_DDR(
    // Inputs
    AXI4mmaster0_MASTER0_ARADDR,
    AXI4mmaster0_MASTER0_ARBURST,
    AXI4mmaster0_MASTER0_ARCACHE,
    AXI4mmaster0_MASTER0_ARID,
    AXI4mmaster0_MASTER0_ARLEN,
    AXI4mmaster0_MASTER0_ARLOCK,
    AXI4mmaster0_MASTER0_ARPROT,
    AXI4mmaster0_MASTER0_ARQOS,
    AXI4mmaster0_MASTER0_ARREGION,
    AXI4mmaster0_MASTER0_ARSIZE,
    AXI4mmaster0_MASTER0_ARUSER,
    AXI4mmaster0_MASTER0_ARVALID,
    AXI4mmaster0_MASTER0_AWADDR,
    AXI4mmaster0_MASTER0_AWBURST,
    AXI4mmaster0_MASTER0_AWCACHE,
    AXI4mmaster0_MASTER0_AWID,
    AXI4mmaster0_MASTER0_AWLEN,
    AXI4mmaster0_MASTER0_AWLOCK,
    AXI4mmaster0_MASTER0_AWPROT,
    AXI4mmaster0_MASTER0_AWQOS,
    AXI4mmaster0_MASTER0_AWREGION,
    AXI4mmaster0_MASTER0_AWSIZE,
    AXI4mmaster0_MASTER0_AWUSER,
    AXI4mmaster0_MASTER0_AWVALID,
    AXI4mmaster0_MASTER0_BREADY,
    AXI4mmaster0_MASTER0_RREADY,
    AXI4mmaster0_MASTER0_WDATA,
    AXI4mmaster0_MASTER0_WLAST,
    AXI4mmaster0_MASTER0_WSTRB,
    AXI4mmaster0_MASTER0_WUSER,
    AXI4mmaster0_MASTER0_WVALID,
    AXI4mslave0_SLAVE0_ARREADY,
    AXI4mslave0_SLAVE0_AWREADY,
    AXI4mslave0_SLAVE0_BID,
    AXI4mslave0_SLAVE0_BRESP,
    AXI4mslave0_SLAVE0_BUSER,
    AXI4mslave0_SLAVE0_BVALID,
    AXI4mslave0_SLAVE0_RDATA,
    AXI4mslave0_SLAVE0_RID,
    AXI4mslave0_SLAVE0_RLAST,
    AXI4mslave0_SLAVE0_RRESP,
    AXI4mslave0_SLAVE0_RUSER,
    AXI4mslave0_SLAVE0_RVALID,
    AXI4mslave0_SLAVE0_WREADY,
    CAM1_RXD,
    CAM1_RX_CLK_N,
    CAM1_RX_CLK_P,
    DDR_AXI4_ARBITER_PF_C0_0_pin_ddr_ctrl_ready_i,
    DDR_Write_0_pin_ddr_clock_i,
    IMX219_IF_TOP_0_pin_ARST_N,
    IMX219_IF_TOP_0_pin_FAB_REF_CLK,
    MIRRORED_SLAVE_AXI4_arready,
    MIRRORED_SLAVE_AXI4_awready,
    MIRRORED_SLAVE_AXI4_bid,
    MIRRORED_SLAVE_AXI4_bresp,
    MIRRORED_SLAVE_AXI4_bvalid,
    MIRRORED_SLAVE_AXI4_rdata,
    MIRRORED_SLAVE_AXI4_rid,
    MIRRORED_SLAVE_AXI4_rlast,
    MIRRORED_SLAVE_AXI4_rresp,
    MIRRORED_SLAVE_AXI4_rvalid,
    MIRRORED_SLAVE_AXI4_wready,
    RXD_N,
    // Outputs
    AXI4mmaster0_MASTER0_ARREADY,
    AXI4mmaster0_MASTER0_AWREADY,
    AXI4mmaster0_MASTER0_BID,
    AXI4mmaster0_MASTER0_BRESP,
    AXI4mmaster0_MASTER0_BUSER,
    AXI4mmaster0_MASTER0_BVALID,
    AXI4mmaster0_MASTER0_RDATA,
    AXI4mmaster0_MASTER0_RID,
    AXI4mmaster0_MASTER0_RLAST,
    AXI4mmaster0_MASTER0_RRESP,
    AXI4mmaster0_MASTER0_RUSER,
    AXI4mmaster0_MASTER0_RVALID,
    AXI4mmaster0_MASTER0_WREADY,
    AXI4mslave0_SLAVE0_ARADDR,
    AXI4mslave0_SLAVE0_ARBURST,
    AXI4mslave0_SLAVE0_ARCACHE,
    AXI4mslave0_SLAVE0_ARID,
    AXI4mslave0_SLAVE0_ARLEN,
    AXI4mslave0_SLAVE0_ARLOCK,
    AXI4mslave0_SLAVE0_ARPROT,
    AXI4mslave0_SLAVE0_ARQOS,
    AXI4mslave0_SLAVE0_ARREGION,
    AXI4mslave0_SLAVE0_ARSIZE,
    AXI4mslave0_SLAVE0_ARUSER,
    AXI4mslave0_SLAVE0_ARVALID,
    AXI4mslave0_SLAVE0_AWADDR,
    AXI4mslave0_SLAVE0_AWBURST,
    AXI4mslave0_SLAVE0_AWCACHE,
    AXI4mslave0_SLAVE0_AWID,
    AXI4mslave0_SLAVE0_AWLEN,
    AXI4mslave0_SLAVE0_AWLOCK,
    AXI4mslave0_SLAVE0_AWPROT,
    AXI4mslave0_SLAVE0_AWQOS,
    AXI4mslave0_SLAVE0_AWREGION,
    AXI4mslave0_SLAVE0_AWSIZE,
    AXI4mslave0_SLAVE0_AWUSER,
    AXI4mslave0_SLAVE0_AWVALID,
    AXI4mslave0_SLAVE0_BREADY,
    AXI4mslave0_SLAVE0_RREADY,
    AXI4mslave0_SLAVE0_WDATA,
    AXI4mslave0_SLAVE0_WLAST,
    AXI4mslave0_SLAVE0_WSTRB,
    AXI4mslave0_SLAVE0_WUSER,
    AXI4mslave0_SLAVE0_WVALID,
    MIRRORED_SLAVE_AXI4_araddr,
    MIRRORED_SLAVE_AXI4_arburst,
    MIRRORED_SLAVE_AXI4_arcache,
    MIRRORED_SLAVE_AXI4_arid,
    MIRRORED_SLAVE_AXI4_arlen,
    MIRRORED_SLAVE_AXI4_arlock,
    MIRRORED_SLAVE_AXI4_arprot,
    MIRRORED_SLAVE_AXI4_arsize,
    MIRRORED_SLAVE_AXI4_arvalid,
    MIRRORED_SLAVE_AXI4_awaddr,
    MIRRORED_SLAVE_AXI4_awburst,
    MIRRORED_SLAVE_AXI4_awcache,
    MIRRORED_SLAVE_AXI4_awid,
    MIRRORED_SLAVE_AXI4_awlen,
    MIRRORED_SLAVE_AXI4_awlock,
    MIRRORED_SLAVE_AXI4_awprot,
    MIRRORED_SLAVE_AXI4_awsize,
    MIRRORED_SLAVE_AXI4_awvalid,
    MIRRORED_SLAVE_AXI4_bready,
    MIRRORED_SLAVE_AXI4_rready,
    MIRRORED_SLAVE_AXI4_wdata,
    MIRRORED_SLAVE_AXI4_wlast,
    MIRRORED_SLAVE_AXI4_wstrb,
    MIRRORED_SLAVE_AXI4_wvalid
);

//--------------------------------------------------------------------
// Input
//--------------------------------------------------------------------
input  [31:0]  AXI4mmaster0_MASTER0_ARADDR;
input  [1:0]   AXI4mmaster0_MASTER0_ARBURST;
input  [3:0]   AXI4mmaster0_MASTER0_ARCACHE;
input  [3:0]   AXI4mmaster0_MASTER0_ARID;
input  [7:0]   AXI4mmaster0_MASTER0_ARLEN;
input  [1:0]   AXI4mmaster0_MASTER0_ARLOCK;
input  [2:0]   AXI4mmaster0_MASTER0_ARPROT;
input  [3:0]   AXI4mmaster0_MASTER0_ARQOS;
input  [3:0]   AXI4mmaster0_MASTER0_ARREGION;
input  [2:0]   AXI4mmaster0_MASTER0_ARSIZE;
input  [0:0]   AXI4mmaster0_MASTER0_ARUSER;
input          AXI4mmaster0_MASTER0_ARVALID;
input  [31:0]  AXI4mmaster0_MASTER0_AWADDR;
input  [1:0]   AXI4mmaster0_MASTER0_AWBURST;
input  [3:0]   AXI4mmaster0_MASTER0_AWCACHE;
input  [3:0]   AXI4mmaster0_MASTER0_AWID;
input  [7:0]   AXI4mmaster0_MASTER0_AWLEN;
input  [1:0]   AXI4mmaster0_MASTER0_AWLOCK;
input  [2:0]   AXI4mmaster0_MASTER0_AWPROT;
input  [3:0]   AXI4mmaster0_MASTER0_AWQOS;
input  [3:0]   AXI4mmaster0_MASTER0_AWREGION;
input  [2:0]   AXI4mmaster0_MASTER0_AWSIZE;
input  [0:0]   AXI4mmaster0_MASTER0_AWUSER;
input          AXI4mmaster0_MASTER0_AWVALID;
input          AXI4mmaster0_MASTER0_BREADY;
input          AXI4mmaster0_MASTER0_RREADY;
input  [511:0] AXI4mmaster0_MASTER0_WDATA;
input          AXI4mmaster0_MASTER0_WLAST;
input  [63:0]  AXI4mmaster0_MASTER0_WSTRB;
input  [0:0]   AXI4mmaster0_MASTER0_WUSER;
input          AXI4mmaster0_MASTER0_WVALID;
input          AXI4mslave0_SLAVE0_ARREADY;
input          AXI4mslave0_SLAVE0_AWREADY;
input  [4:0]   AXI4mslave0_SLAVE0_BID;
input  [1:0]   AXI4mslave0_SLAVE0_BRESP;
input  [0:0]   AXI4mslave0_SLAVE0_BUSER;
input          AXI4mslave0_SLAVE0_BVALID;
input  [63:0]  AXI4mslave0_SLAVE0_RDATA;
input  [4:0]   AXI4mslave0_SLAVE0_RID;
input          AXI4mslave0_SLAVE0_RLAST;
input  [1:0]   AXI4mslave0_SLAVE0_RRESP;
input  [0:0]   AXI4mslave0_SLAVE0_RUSER;
input          AXI4mslave0_SLAVE0_RVALID;
input          AXI4mslave0_SLAVE0_WREADY;
input  [1:0]   CAM1_RXD;
input          CAM1_RX_CLK_N;
input          CAM1_RX_CLK_P;
input          DDR_AXI4_ARBITER_PF_C0_0_pin_ddr_ctrl_ready_i;
input          DDR_Write_0_pin_ddr_clock_i;
input          IMX219_IF_TOP_0_pin_ARST_N;
input          IMX219_IF_TOP_0_pin_FAB_REF_CLK;
input          MIRRORED_SLAVE_AXI4_arready;
input          MIRRORED_SLAVE_AXI4_awready;
input  [3:0]   MIRRORED_SLAVE_AXI4_bid;
input  [1:0]   MIRRORED_SLAVE_AXI4_bresp;
input          MIRRORED_SLAVE_AXI4_bvalid;
input  [511:0] MIRRORED_SLAVE_AXI4_rdata;
input  [3:0]   MIRRORED_SLAVE_AXI4_rid;
input          MIRRORED_SLAVE_AXI4_rlast;
input  [1:0]   MIRRORED_SLAVE_AXI4_rresp;
input          MIRRORED_SLAVE_AXI4_rvalid;
input          MIRRORED_SLAVE_AXI4_wready;
input  [1:0]   RXD_N;
//--------------------------------------------------------------------
// Output
//--------------------------------------------------------------------
output         AXI4mmaster0_MASTER0_ARREADY;
output         AXI4mmaster0_MASTER0_AWREADY;
output [3:0]   AXI4mmaster0_MASTER0_BID;
output [1:0]   AXI4mmaster0_MASTER0_BRESP;
output [0:0]   AXI4mmaster0_MASTER0_BUSER;
output         AXI4mmaster0_MASTER0_BVALID;
output [511:0] AXI4mmaster0_MASTER0_RDATA;
output [3:0]   AXI4mmaster0_MASTER0_RID;
output         AXI4mmaster0_MASTER0_RLAST;
output [1:0]   AXI4mmaster0_MASTER0_RRESP;
output [0:0]   AXI4mmaster0_MASTER0_RUSER;
output         AXI4mmaster0_MASTER0_RVALID;
output         AXI4mmaster0_MASTER0_WREADY;
output [31:0]  AXI4mslave0_SLAVE0_ARADDR;
output [1:0]   AXI4mslave0_SLAVE0_ARBURST;
output [3:0]   AXI4mslave0_SLAVE0_ARCACHE;
output [4:0]   AXI4mslave0_SLAVE0_ARID;
output [7:0]   AXI4mslave0_SLAVE0_ARLEN;
output [1:0]   AXI4mslave0_SLAVE0_ARLOCK;
output [2:0]   AXI4mslave0_SLAVE0_ARPROT;
output [3:0]   AXI4mslave0_SLAVE0_ARQOS;
output [3:0]   AXI4mslave0_SLAVE0_ARREGION;
output [2:0]   AXI4mslave0_SLAVE0_ARSIZE;
output [0:0]   AXI4mslave0_SLAVE0_ARUSER;
output         AXI4mslave0_SLAVE0_ARVALID;
output [31:0]  AXI4mslave0_SLAVE0_AWADDR;
output [1:0]   AXI4mslave0_SLAVE0_AWBURST;
output [3:0]   AXI4mslave0_SLAVE0_AWCACHE;
output [4:0]   AXI4mslave0_SLAVE0_AWID;
output [7:0]   AXI4mslave0_SLAVE0_AWLEN;
output [1:0]   AXI4mslave0_SLAVE0_AWLOCK;
output [2:0]   AXI4mslave0_SLAVE0_AWPROT;
output [3:0]   AXI4mslave0_SLAVE0_AWQOS;
output [3:0]   AXI4mslave0_SLAVE0_AWREGION;
output [2:0]   AXI4mslave0_SLAVE0_AWSIZE;
output [0:0]   AXI4mslave0_SLAVE0_AWUSER;
output         AXI4mslave0_SLAVE0_AWVALID;
output         AXI4mslave0_SLAVE0_BREADY;
output         AXI4mslave0_SLAVE0_RREADY;
output [63:0]  AXI4mslave0_SLAVE0_WDATA;
output         AXI4mslave0_SLAVE0_WLAST;
output [7:0]   AXI4mslave0_SLAVE0_WSTRB;
output [0:0]   AXI4mslave0_SLAVE0_WUSER;
output         AXI4mslave0_SLAVE0_WVALID;
output [31:0]  MIRRORED_SLAVE_AXI4_araddr;
output [1:0]   MIRRORED_SLAVE_AXI4_arburst;
output [3:0]   MIRRORED_SLAVE_AXI4_arcache;
output [3:0]   MIRRORED_SLAVE_AXI4_arid;
output [7:0]   MIRRORED_SLAVE_AXI4_arlen;
output [1:0]   MIRRORED_SLAVE_AXI4_arlock;
output [2:0]   MIRRORED_SLAVE_AXI4_arprot;
output [2:0]   MIRRORED_SLAVE_AXI4_arsize;
output         MIRRORED_SLAVE_AXI4_arvalid;
output [31:0]  MIRRORED_SLAVE_AXI4_awaddr;
output [1:0]   MIRRORED_SLAVE_AXI4_awburst;
output [3:0]   MIRRORED_SLAVE_AXI4_awcache;
output [3:0]   MIRRORED_SLAVE_AXI4_awid;
output [7:0]   MIRRORED_SLAVE_AXI4_awlen;
output [1:0]   MIRRORED_SLAVE_AXI4_awlock;
output [2:0]   MIRRORED_SLAVE_AXI4_awprot;
output [2:0]   MIRRORED_SLAVE_AXI4_awsize;
output         MIRRORED_SLAVE_AXI4_awvalid;
output         MIRRORED_SLAVE_AXI4_bready;
output         MIRRORED_SLAVE_AXI4_rready;
output [511:0] MIRRORED_SLAVE_AXI4_wdata;
output         MIRRORED_SLAVE_AXI4_wlast;
output [63:0]  MIRRORED_SLAVE_AXI4_wstrb;
output         MIRRORED_SLAVE_AXI4_wvalid;
//--------------------------------------------------------------------
// Nets
//--------------------------------------------------------------------
wire           CAM1_RX_CLK_N;
wire           CAM1_RX_CLK_P;
wire   [1:0]   CAM1_RXD;
wire   [31:0]  DDR_AXI4_ARBITER_PF_C0_0_araddr;
wire   [1:0]   DDR_AXI4_ARBITER_PF_C0_0_arburst;
wire   [3:0]   DDR_AXI4_ARBITER_PF_C0_0_arcache;
wire   [3:0]   DDR_AXI4_ARBITER_PF_C0_0_arid;
wire   [7:0]   DDR_AXI4_ARBITER_PF_C0_0_arlen;
wire   [1:0]   DDR_AXI4_ARBITER_PF_C0_0_arlock;
wire   [2:0]   DDR_AXI4_ARBITER_PF_C0_0_arprot;
wire   [2:0]   DDR_AXI4_ARBITER_PF_C0_0_arsize;
wire           DDR_AXI4_ARBITER_PF_C0_0_arvalid;
wire   [31:0]  DDR_AXI4_ARBITER_PF_C0_0_awaddr;
wire   [1:0]   DDR_AXI4_ARBITER_PF_C0_0_awburst;
wire   [3:0]   DDR_AXI4_ARBITER_PF_C0_0_awcache;
wire   [3:0]   DDR_AXI4_ARBITER_PF_C0_0_awid;
wire   [7:0]   DDR_AXI4_ARBITER_PF_C0_0_awlen;
wire   [1:0]   DDR_AXI4_ARBITER_PF_C0_0_awlock;
wire   [2:0]   DDR_AXI4_ARBITER_PF_C0_0_awprot;
wire   [2:0]   DDR_AXI4_ARBITER_PF_C0_0_awsize;
wire           DDR_AXI4_ARBITER_PF_C0_0_awvalid;
wire           DDR_AXI4_ARBITER_PF_C0_0_bready;
wire           DDR_AXI4_ARBITER_PF_C0_0_pin_ddr_ctrl_ready_i;
wire           MIRRORED_SLAVE_AXI4_arready;
wire           MIRRORED_SLAVE_AXI4_awready;
wire   [3:0]   MIRRORED_SLAVE_AXI4_bid;
wire   [1:0]   MIRRORED_SLAVE_AXI4_bresp;
wire           MIRRORED_SLAVE_AXI4_bvalid;
wire   [511:0] MIRRORED_SLAVE_AXI4_rdata;
wire   [3:0]   MIRRORED_SLAVE_AXI4_rid;
wire           MIRRORED_SLAVE_AXI4_rlast;
wire           DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_RREADY;
wire   [1:0]   MIRRORED_SLAVE_AXI4_rresp;
wire           MIRRORED_SLAVE_AXI4_rvalid;
wire   [511:0] DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WDATA;
wire           DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WLAST;
wire           MIRRORED_SLAVE_AXI4_wready;
wire   [63:0]  DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WSTRB;
wire           DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WVALID;
wire           DDR_AXI4_ARBITER_PF_C0_0_w0_ack_o;
wire           DDR_AXI4_ARBITER_PF_C0_0_w0_done_o;
wire   [7:0]   DDR_Write_0_beats_to_write_o7to0;
wire           DDR_Write_0_pin_ddr_clock_i;
wire   [511:0] DDR_Write_0_rdata_o;
wire           DDR_Write_0_rdata_rdy_o;
wire           DDR_Write_0_write_req_o;
wire   [31:0]  DDR_Write_0_write_start_addr_o;
wire           FIC2_CAM_INTERCONNECT_0_MASTER0_ARREADY;
wire           FIC2_CAM_INTERCONNECT_0_MASTER0_AWREADY;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_MASTER0_BID;
wire   [1:0]   FIC2_CAM_INTERCONNECT_0_MASTER0_BRESP;
wire           FIC2_CAM_INTERCONNECT_0_MASTER0_BVALID;
wire   [511:0] FIC2_CAM_INTERCONNECT_0_MASTER0_RDATA;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_MASTER0_RID;
wire           FIC2_CAM_INTERCONNECT_0_MASTER0_RLAST;
wire   [1:0]   FIC2_CAM_INTERCONNECT_0_MASTER0_RRESP;
wire           FIC2_CAM_INTERCONNECT_0_MASTER0_RVALID;
wire           FIC2_CAM_INTERCONNECT_0_MASTER0_WREADY;
wire   [31:0]  AXI4mmaster0_MASTER0_ARADDR;
wire   [1:0]   AXI4mmaster0_MASTER0_ARBURST;
wire   [3:0]   AXI4mmaster0_MASTER0_ARCACHE;
wire   [3:0]   AXI4mmaster0_MASTER0_ARID;
wire   [7:0]   AXI4mmaster0_MASTER0_ARLEN;
wire   [1:0]   AXI4mmaster0_MASTER0_ARLOCK;
wire   [2:0]   AXI4mmaster0_MASTER0_ARPROT;
wire   [3:0]   AXI4mmaster0_MASTER0_ARQOS;
wire   [3:0]   AXI4mmaster0_MASTER0_ARREGION;
wire   [2:0]   AXI4mmaster0_MASTER0_ARSIZE;
wire   [0:0]   AXI4mmaster0_MASTER0_ARUSER;
wire           AXI4mmaster0_MASTER0_ARVALID;
wire   [31:0]  AXI4mmaster0_MASTER0_AWADDR;
wire   [1:0]   AXI4mmaster0_MASTER0_AWBURST;
wire   [3:0]   AXI4mmaster0_MASTER0_AWCACHE;
wire   [3:0]   AXI4mmaster0_MASTER0_AWID;
wire   [7:0]   AXI4mmaster0_MASTER0_AWLEN;
wire   [1:0]   AXI4mmaster0_MASTER0_AWLOCK;
wire   [2:0]   AXI4mmaster0_MASTER0_AWPROT;
wire   [3:0]   AXI4mmaster0_MASTER0_AWQOS;
wire   [3:0]   AXI4mmaster0_MASTER0_AWREGION;
wire   [2:0]   AXI4mmaster0_MASTER0_AWSIZE;
wire   [0:0]   AXI4mmaster0_MASTER0_AWUSER;
wire           AXI4mmaster0_MASTER0_AWVALID;
wire           AXI4mmaster0_MASTER0_BREADY;
wire   [0:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mmaster0_BUSER;
wire           AXI4mmaster0_MASTER0_RREADY;
wire   [0:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mmaster0_RUSER;
wire   [511:0] AXI4mmaster0_MASTER0_WDATA;
wire           AXI4mmaster0_MASTER0_WLAST;
wire   [63:0]  AXI4mmaster0_MASTER0_WSTRB;
wire   [0:0]   AXI4mmaster0_MASTER0_WUSER;
wire           AXI4mmaster0_MASTER0_WVALID;
wire   [31:0]  FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARADDR;
wire   [1:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARBURST;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARCACHE;
wire   [4:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARID;
wire   [7:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARLEN;
wire   [1:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARLOCK;
wire   [2:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARPROT;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARQOS;
wire           AXI4mslave0_SLAVE0_ARREADY;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARREGION;
wire   [2:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARSIZE;
wire   [0:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARUSER;
wire           FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARVALID;
wire   [31:0]  FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWADDR;
wire   [1:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWBURST;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWCACHE;
wire   [4:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWID;
wire   [7:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWLEN;
wire   [1:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWLOCK;
wire   [2:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWPROT;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWQOS;
wire           AXI4mslave0_SLAVE0_AWREADY;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWREGION;
wire   [2:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWSIZE;
wire   [0:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWUSER;
wire           FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWVALID;
wire   [4:0]   AXI4mslave0_SLAVE0_BID;
wire           FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_BREADY;
wire   [1:0]   AXI4mslave0_SLAVE0_BRESP;
wire   [0:0]   AXI4mslave0_SLAVE0_BUSER;
wire           AXI4mslave0_SLAVE0_BVALID;
wire   [63:0]  AXI4mslave0_SLAVE0_RDATA;
wire   [4:0]   AXI4mslave0_SLAVE0_RID;
wire           AXI4mslave0_SLAVE0_RLAST;
wire           FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_RREADY;
wire   [1:0]   AXI4mslave0_SLAVE0_RRESP;
wire   [0:0]   AXI4mslave0_SLAVE0_RUSER;
wire           AXI4mslave0_SLAVE0_RVALID;
wire   [63:0]  FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WDATA;
wire           FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WLAST;
wire           AXI4mslave0_SLAVE0_WREADY;
wire   [7:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WSTRB;
wire   [0:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WUSER;
wire           FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WVALID;
wire   [31:0]  IMX219_IF_TOP_0_c1_data_out_o;
wire           IMX219_IF_TOP_0_CAMCLK_RESET_N;
wire           IMX219_IF_TOP_0_frame_valid_o;
wire           IMX219_IF_TOP_0_line_valid_o;
wire           IMX219_IF_TOP_0_PARALLEL_CLOCK;
wire           IMX219_IF_TOP_0_pin_ARST_N;
wire           IMX219_IF_TOP_0_pin_FAB_REF_CLK;
wire   [1:0]   RXD_N;
wire   [4:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWID_net_0;
wire   [31:0]  FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWADDR_net_0;
wire   [7:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWLEN_net_0;
wire   [2:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWSIZE_net_0;
wire   [1:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWBURST_net_0;
wire   [1:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWLOCK_net_0;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWCACHE_net_0;
wire   [2:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWPROT_net_0;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWQOS_net_0;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWREGION_net_0;
wire           FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWVALID_net_0;
wire   [63:0]  FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WDATA_net_0;
wire   [7:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WSTRB_net_0;
wire           FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WLAST_net_0;
wire           FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WVALID_net_0;
wire           FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_BREADY_net_0;
wire   [4:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARID_net_0;
wire   [31:0]  FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARADDR_net_0;
wire   [7:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARLEN_net_0;
wire   [2:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARSIZE_net_0;
wire   [1:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARBURST_net_0;
wire   [1:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARLOCK_net_0;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARCACHE_net_0;
wire   [2:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARPROT_net_0;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARQOS_net_0;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARREGION_net_0;
wire           FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARVALID_net_0;
wire           FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_RREADY_net_0;
wire   [0:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWUSER_net_0;
wire   [0:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WUSER_net_0;
wire   [0:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARUSER_net_0;
wire           FIC2_CAM_INTERCONNECT_0_MASTER0_AWREADY_net_0;
wire           FIC2_CAM_INTERCONNECT_0_MASTER0_WREADY_net_0;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_MASTER0_BID_net_0;
wire   [1:0]   FIC2_CAM_INTERCONNECT_0_MASTER0_BRESP_net_0;
wire           FIC2_CAM_INTERCONNECT_0_MASTER0_BVALID_net_0;
wire           FIC2_CAM_INTERCONNECT_0_MASTER0_ARREADY_net_0;
wire   [3:0]   FIC2_CAM_INTERCONNECT_0_MASTER0_RID_net_0;
wire   [511:0] FIC2_CAM_INTERCONNECT_0_MASTER0_RDATA_net_0;
wire   [1:0]   FIC2_CAM_INTERCONNECT_0_MASTER0_RRESP_net_0;
wire           FIC2_CAM_INTERCONNECT_0_MASTER0_RLAST_net_0;
wire           FIC2_CAM_INTERCONNECT_0_MASTER0_RVALID_net_0;
wire   [0:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mmaster0_BUSER_net_0;
wire   [0:0]   FIC2_CAM_INTERCONNECT_0_pin_AXI4mmaster0_RUSER_net_0;
wire   [3:0]   DDR_AXI4_ARBITER_PF_C0_0_awid_net_0;
wire   [31:0]  DDR_AXI4_ARBITER_PF_C0_0_awaddr_net_0;
wire   [7:0]   DDR_AXI4_ARBITER_PF_C0_0_awlen_net_0;
wire   [2:0]   DDR_AXI4_ARBITER_PF_C0_0_awsize_net_0;
wire   [1:0]   DDR_AXI4_ARBITER_PF_C0_0_awburst_net_0;
wire   [1:0]   DDR_AXI4_ARBITER_PF_C0_0_awlock_net_0;
wire   [3:0]   DDR_AXI4_ARBITER_PF_C0_0_awcache_net_0;
wire   [2:0]   DDR_AXI4_ARBITER_PF_C0_0_awprot_net_0;
wire           DDR_AXI4_ARBITER_PF_C0_0_awvalid_net_0;
wire   [511:0] DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WDATA_net_0;
wire   [63:0]  DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WSTRB_net_0;
wire           DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WLAST_net_0;
wire           DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WVALID_net_0;
wire           DDR_AXI4_ARBITER_PF_C0_0_bready_net_0;
wire   [3:0]   DDR_AXI4_ARBITER_PF_C0_0_arid_net_0;
wire   [31:0]  DDR_AXI4_ARBITER_PF_C0_0_araddr_net_0;
wire   [7:0]   DDR_AXI4_ARBITER_PF_C0_0_arlen_net_0;
wire   [2:0]   DDR_AXI4_ARBITER_PF_C0_0_arsize_net_0;
wire   [1:0]   DDR_AXI4_ARBITER_PF_C0_0_arburst_net_0;
wire   [1:0]   DDR_AXI4_ARBITER_PF_C0_0_arlock_net_0;
wire   [3:0]   DDR_AXI4_ARBITER_PF_C0_0_arcache_net_0;
wire   [2:0]   DDR_AXI4_ARBITER_PF_C0_0_arprot_net_0;
wire           DDR_AXI4_ARBITER_PF_C0_0_arvalid_net_0;
wire           DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_RREADY_net_0;
wire   [15:8]  beats_to_write_o_slice_0;
wire   [15:0]  beats_to_write_o_net_0;
//--------------------------------------------------------------------
// TiedOff Nets
//--------------------------------------------------------------------
wire           GND_net;
wire   [7:0]   r0_burst_size_i_const_net_0;
wire   [31:0]  r0_rstart_addr_i_const_net_0;
wire   [1:0]   bayer_format_const_net_0;
wire   [7:0]   frame_ddr_addr_i_const_net_0;
//--------------------------------------------------------------------
// Constant assignments
//--------------------------------------------------------------------
assign GND_net                      = 1'b0;
assign r0_burst_size_i_const_net_0  = 8'h00;
assign r0_rstart_addr_i_const_net_0 = 32'h00000000;
assign bayer_format_const_net_0     = 2'h0;
assign frame_ddr_addr_i_const_net_0 = 8'h88;
//--------------------------------------------------------------------
// Top level output port assignments
//--------------------------------------------------------------------
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWID_net_0            = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWID;
assign AXI4mslave0_SLAVE0_AWID[4:0]                                  = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWID_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWADDR_net_0          = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWADDR;
assign AXI4mslave0_SLAVE0_AWADDR[31:0]                               = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWADDR_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWLEN_net_0           = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWLEN;
assign AXI4mslave0_SLAVE0_AWLEN[7:0]                                 = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWLEN_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWSIZE_net_0          = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWSIZE;
assign AXI4mslave0_SLAVE0_AWSIZE[2:0]                                = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWSIZE_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWBURST_net_0         = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWBURST;
assign AXI4mslave0_SLAVE0_AWBURST[1:0]                               = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWBURST_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWLOCK_net_0          = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWLOCK;
assign AXI4mslave0_SLAVE0_AWLOCK[1:0]                                = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWLOCK_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWCACHE_net_0         = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWCACHE;
assign AXI4mslave0_SLAVE0_AWCACHE[3:0]                               = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWCACHE_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWPROT_net_0          = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWPROT;
assign AXI4mslave0_SLAVE0_AWPROT[2:0]                                = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWPROT_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWQOS_net_0           = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWQOS;
assign AXI4mslave0_SLAVE0_AWQOS[3:0]                                 = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWQOS_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWREGION_net_0        = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWREGION;
assign AXI4mslave0_SLAVE0_AWREGION[3:0]                              = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWREGION_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWVALID_net_0         = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWVALID;
assign AXI4mslave0_SLAVE0_AWVALID                                    = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWVALID_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WDATA_net_0           = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WDATA;
assign AXI4mslave0_SLAVE0_WDATA[63:0]                                = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WDATA_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WSTRB_net_0           = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WSTRB;
assign AXI4mslave0_SLAVE0_WSTRB[7:0]                                 = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WSTRB_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WLAST_net_0           = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WLAST;
assign AXI4mslave0_SLAVE0_WLAST                                      = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WLAST_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WVALID_net_0          = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WVALID;
assign AXI4mslave0_SLAVE0_WVALID                                     = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WVALID_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_BREADY_net_0          = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_BREADY;
assign AXI4mslave0_SLAVE0_BREADY                                     = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_BREADY_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARID_net_0            = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARID;
assign AXI4mslave0_SLAVE0_ARID[4:0]                                  = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARID_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARADDR_net_0          = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARADDR;
assign AXI4mslave0_SLAVE0_ARADDR[31:0]                               = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARADDR_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARLEN_net_0           = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARLEN;
assign AXI4mslave0_SLAVE0_ARLEN[7:0]                                 = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARLEN_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARSIZE_net_0          = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARSIZE;
assign AXI4mslave0_SLAVE0_ARSIZE[2:0]                                = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARSIZE_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARBURST_net_0         = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARBURST;
assign AXI4mslave0_SLAVE0_ARBURST[1:0]                               = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARBURST_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARLOCK_net_0          = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARLOCK;
assign AXI4mslave0_SLAVE0_ARLOCK[1:0]                                = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARLOCK_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARCACHE_net_0         = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARCACHE;
assign AXI4mslave0_SLAVE0_ARCACHE[3:0]                               = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARCACHE_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARPROT_net_0          = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARPROT;
assign AXI4mslave0_SLAVE0_ARPROT[2:0]                                = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARPROT_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARQOS_net_0           = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARQOS;
assign AXI4mslave0_SLAVE0_ARQOS[3:0]                                 = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARQOS_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARREGION_net_0        = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARREGION;
assign AXI4mslave0_SLAVE0_ARREGION[3:0]                              = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARREGION_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARVALID_net_0         = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARVALID;
assign AXI4mslave0_SLAVE0_ARVALID                                    = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARVALID_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_RREADY_net_0          = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_RREADY;
assign AXI4mslave0_SLAVE0_RREADY                                     = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_RREADY_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWUSER_net_0[0]       = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWUSER[0];
assign AXI4mslave0_SLAVE0_AWUSER[0:0]                                = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWUSER_net_0[0];
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WUSER_net_0[0]        = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WUSER[0];
assign AXI4mslave0_SLAVE0_WUSER[0:0]                                 = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WUSER_net_0[0];
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARUSER_net_0[0]       = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARUSER[0];
assign AXI4mslave0_SLAVE0_ARUSER[0:0]                                = FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARUSER_net_0[0];
assign FIC2_CAM_INTERCONNECT_0_MASTER0_AWREADY_net_0                 = FIC2_CAM_INTERCONNECT_0_MASTER0_AWREADY;
assign AXI4mmaster0_MASTER0_AWREADY                                  = FIC2_CAM_INTERCONNECT_0_MASTER0_AWREADY_net_0;
assign FIC2_CAM_INTERCONNECT_0_MASTER0_WREADY_net_0                  = FIC2_CAM_INTERCONNECT_0_MASTER0_WREADY;
assign AXI4mmaster0_MASTER0_WREADY                                   = FIC2_CAM_INTERCONNECT_0_MASTER0_WREADY_net_0;
assign FIC2_CAM_INTERCONNECT_0_MASTER0_BID_net_0                     = FIC2_CAM_INTERCONNECT_0_MASTER0_BID;
assign AXI4mmaster0_MASTER0_BID[3:0]                                 = FIC2_CAM_INTERCONNECT_0_MASTER0_BID_net_0;
assign FIC2_CAM_INTERCONNECT_0_MASTER0_BRESP_net_0                   = FIC2_CAM_INTERCONNECT_0_MASTER0_BRESP;
assign AXI4mmaster0_MASTER0_BRESP[1:0]                               = FIC2_CAM_INTERCONNECT_0_MASTER0_BRESP_net_0;
assign FIC2_CAM_INTERCONNECT_0_MASTER0_BVALID_net_0                  = FIC2_CAM_INTERCONNECT_0_MASTER0_BVALID;
assign AXI4mmaster0_MASTER0_BVALID                                   = FIC2_CAM_INTERCONNECT_0_MASTER0_BVALID_net_0;
assign FIC2_CAM_INTERCONNECT_0_MASTER0_ARREADY_net_0                 = FIC2_CAM_INTERCONNECT_0_MASTER0_ARREADY;
assign AXI4mmaster0_MASTER0_ARREADY                                  = FIC2_CAM_INTERCONNECT_0_MASTER0_ARREADY_net_0;
assign FIC2_CAM_INTERCONNECT_0_MASTER0_RID_net_0                     = FIC2_CAM_INTERCONNECT_0_MASTER0_RID;
assign AXI4mmaster0_MASTER0_RID[3:0]                                 = FIC2_CAM_INTERCONNECT_0_MASTER0_RID_net_0;
assign FIC2_CAM_INTERCONNECT_0_MASTER0_RDATA_net_0                   = FIC2_CAM_INTERCONNECT_0_MASTER0_RDATA;
assign AXI4mmaster0_MASTER0_RDATA[511:0]                             = FIC2_CAM_INTERCONNECT_0_MASTER0_RDATA_net_0;
assign FIC2_CAM_INTERCONNECT_0_MASTER0_RRESP_net_0                   = FIC2_CAM_INTERCONNECT_0_MASTER0_RRESP;
assign AXI4mmaster0_MASTER0_RRESP[1:0]                               = FIC2_CAM_INTERCONNECT_0_MASTER0_RRESP_net_0;
assign FIC2_CAM_INTERCONNECT_0_MASTER0_RLAST_net_0                   = FIC2_CAM_INTERCONNECT_0_MASTER0_RLAST;
assign AXI4mmaster0_MASTER0_RLAST                                    = FIC2_CAM_INTERCONNECT_0_MASTER0_RLAST_net_0;
assign FIC2_CAM_INTERCONNECT_0_MASTER0_RVALID_net_0                  = FIC2_CAM_INTERCONNECT_0_MASTER0_RVALID;
assign AXI4mmaster0_MASTER0_RVALID                                   = FIC2_CAM_INTERCONNECT_0_MASTER0_RVALID_net_0;
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mmaster0_BUSER_net_0[0]       = FIC2_CAM_INTERCONNECT_0_pin_AXI4mmaster0_BUSER[0];
assign AXI4mmaster0_MASTER0_BUSER[0:0]                               = FIC2_CAM_INTERCONNECT_0_pin_AXI4mmaster0_BUSER_net_0[0];
assign FIC2_CAM_INTERCONNECT_0_pin_AXI4mmaster0_RUSER_net_0[0]       = FIC2_CAM_INTERCONNECT_0_pin_AXI4mmaster0_RUSER[0];
assign AXI4mmaster0_MASTER0_RUSER[0:0]                               = FIC2_CAM_INTERCONNECT_0_pin_AXI4mmaster0_RUSER_net_0[0];
assign DDR_AXI4_ARBITER_PF_C0_0_awid_net_0                           = DDR_AXI4_ARBITER_PF_C0_0_awid;
assign MIRRORED_SLAVE_AXI4_awid[3:0]                                 = DDR_AXI4_ARBITER_PF_C0_0_awid_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_awaddr_net_0                         = DDR_AXI4_ARBITER_PF_C0_0_awaddr;
assign MIRRORED_SLAVE_AXI4_awaddr[31:0]                              = DDR_AXI4_ARBITER_PF_C0_0_awaddr_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_awlen_net_0                          = DDR_AXI4_ARBITER_PF_C0_0_awlen;
assign MIRRORED_SLAVE_AXI4_awlen[7:0]                                = DDR_AXI4_ARBITER_PF_C0_0_awlen_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_awsize_net_0                         = DDR_AXI4_ARBITER_PF_C0_0_awsize;
assign MIRRORED_SLAVE_AXI4_awsize[2:0]                               = DDR_AXI4_ARBITER_PF_C0_0_awsize_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_awburst_net_0                        = DDR_AXI4_ARBITER_PF_C0_0_awburst;
assign MIRRORED_SLAVE_AXI4_awburst[1:0]                              = DDR_AXI4_ARBITER_PF_C0_0_awburst_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_awlock_net_0                         = DDR_AXI4_ARBITER_PF_C0_0_awlock;
assign MIRRORED_SLAVE_AXI4_awlock[1:0]                               = DDR_AXI4_ARBITER_PF_C0_0_awlock_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_awcache_net_0                        = DDR_AXI4_ARBITER_PF_C0_0_awcache;
assign MIRRORED_SLAVE_AXI4_awcache[3:0]                              = DDR_AXI4_ARBITER_PF_C0_0_awcache_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_awprot_net_0                         = DDR_AXI4_ARBITER_PF_C0_0_awprot;
assign MIRRORED_SLAVE_AXI4_awprot[2:0]                               = DDR_AXI4_ARBITER_PF_C0_0_awprot_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_awvalid_net_0                        = DDR_AXI4_ARBITER_PF_C0_0_awvalid;
assign MIRRORED_SLAVE_AXI4_awvalid                                   = DDR_AXI4_ARBITER_PF_C0_0_awvalid_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WDATA_net_0  = DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WDATA;
assign MIRRORED_SLAVE_AXI4_wdata[511:0]                              = DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WDATA_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WSTRB_net_0  = DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WSTRB;
assign MIRRORED_SLAVE_AXI4_wstrb[63:0]                               = DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WSTRB_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WLAST_net_0  = DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WLAST;
assign MIRRORED_SLAVE_AXI4_wlast                                     = DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WLAST_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WVALID_net_0 = DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WVALID;
assign MIRRORED_SLAVE_AXI4_wvalid                                    = DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WVALID_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_bready_net_0                         = DDR_AXI4_ARBITER_PF_C0_0_bready;
assign MIRRORED_SLAVE_AXI4_bready                                    = DDR_AXI4_ARBITER_PF_C0_0_bready_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_arid_net_0                           = DDR_AXI4_ARBITER_PF_C0_0_arid;
assign MIRRORED_SLAVE_AXI4_arid[3:0]                                 = DDR_AXI4_ARBITER_PF_C0_0_arid_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_araddr_net_0                         = DDR_AXI4_ARBITER_PF_C0_0_araddr;
assign MIRRORED_SLAVE_AXI4_araddr[31:0]                              = DDR_AXI4_ARBITER_PF_C0_0_araddr_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_arlen_net_0                          = DDR_AXI4_ARBITER_PF_C0_0_arlen;
assign MIRRORED_SLAVE_AXI4_arlen[7:0]                                = DDR_AXI4_ARBITER_PF_C0_0_arlen_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_arsize_net_0                         = DDR_AXI4_ARBITER_PF_C0_0_arsize;
assign MIRRORED_SLAVE_AXI4_arsize[2:0]                               = DDR_AXI4_ARBITER_PF_C0_0_arsize_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_arburst_net_0                        = DDR_AXI4_ARBITER_PF_C0_0_arburst;
assign MIRRORED_SLAVE_AXI4_arburst[1:0]                              = DDR_AXI4_ARBITER_PF_C0_0_arburst_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_arlock_net_0                         = DDR_AXI4_ARBITER_PF_C0_0_arlock;
assign MIRRORED_SLAVE_AXI4_arlock[1:0]                               = DDR_AXI4_ARBITER_PF_C0_0_arlock_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_arcache_net_0                        = DDR_AXI4_ARBITER_PF_C0_0_arcache;
assign MIRRORED_SLAVE_AXI4_arcache[3:0]                              = DDR_AXI4_ARBITER_PF_C0_0_arcache_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_arprot_net_0                         = DDR_AXI4_ARBITER_PF_C0_0_arprot;
assign MIRRORED_SLAVE_AXI4_arprot[2:0]                               = DDR_AXI4_ARBITER_PF_C0_0_arprot_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_arvalid_net_0                        = DDR_AXI4_ARBITER_PF_C0_0_arvalid;
assign MIRRORED_SLAVE_AXI4_arvalid                                   = DDR_AXI4_ARBITER_PF_C0_0_arvalid_net_0;
assign DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_RREADY_net_0 = DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_RREADY;
assign MIRRORED_SLAVE_AXI4_rready                                    = DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_RREADY_net_0;
//--------------------------------------------------------------------
// Slices assignments
//--------------------------------------------------------------------
assign DDR_Write_0_beats_to_write_o7to0 = beats_to_write_o_net_0[7:0];
assign beats_to_write_o_slice_0         = beats_to_write_o_net_0[15:8];
//--------------------------------------------------------------------
// Component instances
//--------------------------------------------------------------------
//--------DDR_AXI4_ARBITER_PF_C0
DDR_AXI4_ARBITER_PF_C0 DDR_AXI4_ARBITER_PF_C0_0(
        // Inputs
        .reset_i          ( IMX219_IF_TOP_0_pin_ARST_N ),
        .sys_clk_i        ( DDR_Write_0_pin_ddr_clock_i ),
        .ddr_ctrl_ready_i ( DDR_AXI4_ARBITER_PF_C0_0_pin_ddr_ctrl_ready_i ),
        .r0_req_i         ( GND_net ),
        .w0_data_valid_i  ( DDR_Write_0_rdata_rdy_o ),
        .w0_req_i         ( DDR_Write_0_write_req_o ),
        .r0_burst_size_i  ( r0_burst_size_i_const_net_0 ),
        .r0_rstart_addr_i ( r0_rstart_addr_i_const_net_0 ),
        .w0_burst_size_i  ( DDR_Write_0_beats_to_write_o7to0 ),
        .w0_data_i        ( DDR_Write_0_rdata_o ),
        .w0_wstart_addr_i ( DDR_Write_0_write_start_addr_o ),
        .awready          ( MIRRORED_SLAVE_AXI4_awready ),
        .wready           ( MIRRORED_SLAVE_AXI4_wready ),
        .bid              ( MIRRORED_SLAVE_AXI4_bid ),
        .bresp            ( MIRRORED_SLAVE_AXI4_bresp ),
        .bvalid           ( MIRRORED_SLAVE_AXI4_bvalid ),
        .arready          ( MIRRORED_SLAVE_AXI4_arready ),
        .rid              ( MIRRORED_SLAVE_AXI4_rid ),
        .rdata            ( MIRRORED_SLAVE_AXI4_rdata ),
        .rresp            ( MIRRORED_SLAVE_AXI4_rresp ),
        .rlast            ( MIRRORED_SLAVE_AXI4_rlast ),
        .rvalid           ( MIRRORED_SLAVE_AXI4_rvalid ),
        // Outputs
        .r0_ack_o         (  ),
        .r0_data_valid_o  (  ),
        .r0_done_o        (  ),
        .w0_ack_o         ( DDR_AXI4_ARBITER_PF_C0_0_w0_ack_o ),
        .w0_done_o        ( DDR_AXI4_ARBITER_PF_C0_0_w0_done_o ),
        .rdata_o          (  ),
        .awid             ( DDR_AXI4_ARBITER_PF_C0_0_awid ),
        .awaddr           ( DDR_AXI4_ARBITER_PF_C0_0_awaddr ),
        .awlen            ( DDR_AXI4_ARBITER_PF_C0_0_awlen ),
        .awsize           ( DDR_AXI4_ARBITER_PF_C0_0_awsize ),
        .awburst          ( DDR_AXI4_ARBITER_PF_C0_0_awburst ),
        .awlock           ( DDR_AXI4_ARBITER_PF_C0_0_awlock ),
        .awcache          ( DDR_AXI4_ARBITER_PF_C0_0_awcache ),
        .awprot           ( DDR_AXI4_ARBITER_PF_C0_0_awprot ),
        .awvalid          ( DDR_AXI4_ARBITER_PF_C0_0_awvalid ),
        .wdata            ( DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WDATA ),
        .wstrb            ( DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WSTRB ),
        .wlast            ( DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WLAST ),
        .wvalid           ( DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_WVALID ),
        .bready           ( DDR_AXI4_ARBITER_PF_C0_0_bready ),
        .arid             ( DDR_AXI4_ARBITER_PF_C0_0_arid ),
        .araddr           ( DDR_AXI4_ARBITER_PF_C0_0_araddr ),
        .arlen            ( DDR_AXI4_ARBITER_PF_C0_0_arlen ),
        .arsize           ( DDR_AXI4_ARBITER_PF_C0_0_arsize ),
        .arburst          ( DDR_AXI4_ARBITER_PF_C0_0_arburst ),
        .arlock           ( DDR_AXI4_ARBITER_PF_C0_0_arlock ),
        .arcache          ( DDR_AXI4_ARBITER_PF_C0_0_arcache ),
        .arprot           ( DDR_AXI4_ARBITER_PF_C0_0_arprot ),
        .arvalid          ( DDR_AXI4_ARBITER_PF_C0_0_arvalid ),
        .rready           ( DDR_AXI4_ARBITER_PF_C0_0_pin_MIRRORED_SLAVE_AXI4_RREADY ) 
        );

//--------DDR_Write
DDR_Write DDR_Write_0(
        // Inputs
        .data_valid_i         ( IMX219_IF_TOP_0_line_valid_o ),
        .ddr_clock_i          ( DDR_Write_0_pin_ddr_clock_i ),
        .frame_valid_i        ( IMX219_IF_TOP_0_frame_valid_o ),
        .parallel_clk_i       ( IMX219_IF_TOP_0_PARALLEL_CLOCK ),
        .reset_i              ( IMX219_IF_TOP_0_CAMCLK_RESET_N ),
        .write_ackn_i         ( DDR_AXI4_ARBITER_PF_C0_0_w0_ack_o ),
        .write_done_i         ( DDR_AXI4_ARBITER_PF_C0_0_w0_done_o ),
        .bayer_format         ( bayer_format_const_net_0 ),
        .data_i               ( IMX219_IF_TOP_0_c1_data_out_o ),
        .frame_ddr_addr_i     ( frame_ddr_addr_i_const_net_0 ),
        // Outputs
        .rdata_rdy_o          ( DDR_Write_0_rdata_rdy_o ),
        .write_req_o          ( DDR_Write_0_write_req_o ),
        .beats_to_write_o     ( beats_to_write_o_net_0 ),
        .display_frame_addr_o (  ),
        .rdata_o              ( DDR_Write_0_rdata_o ),
        .write_start_addr_o   ( DDR_Write_0_write_start_addr_o ) 
        );

//--------COREAXI4INTERCONNECT_C0
COREAXI4INTERCONNECT_C0 FIC2_CAM_INTERCONNECT_0(
        // Inputs
        .ACLK             ( DDR_Write_0_pin_ddr_clock_i ),
        .ARESETN          ( IMX219_IF_TOP_0_pin_ARST_N ),
        .SLAVE0_AWREADY   ( AXI4mslave0_SLAVE0_AWREADY ),
        .SLAVE0_WREADY    ( AXI4mslave0_SLAVE0_WREADY ),
        .SLAVE0_BID       ( AXI4mslave0_SLAVE0_BID ),
        .SLAVE0_BRESP     ( AXI4mslave0_SLAVE0_BRESP ),
        .SLAVE0_BVALID    ( AXI4mslave0_SLAVE0_BVALID ),
        .SLAVE0_ARREADY   ( AXI4mslave0_SLAVE0_ARREADY ),
        .SLAVE0_RID       ( AXI4mslave0_SLAVE0_RID ),
        .SLAVE0_RDATA     ( AXI4mslave0_SLAVE0_RDATA ),
        .SLAVE0_RRESP     ( AXI4mslave0_SLAVE0_RRESP ),
        .SLAVE0_RLAST     ( AXI4mslave0_SLAVE0_RLAST ),
        .SLAVE0_RVALID    ( AXI4mslave0_SLAVE0_RVALID ),
        .SLAVE0_BUSER     ( AXI4mslave0_SLAVE0_BUSER ),
        .SLAVE0_RUSER     ( AXI4mslave0_SLAVE0_RUSER ),
        .MASTER0_AWID     ( AXI4mmaster0_MASTER0_AWID ),
        .MASTER0_AWADDR   ( AXI4mmaster0_MASTER0_AWADDR ),
        .MASTER0_AWLEN    ( AXI4mmaster0_MASTER0_AWLEN ),
        .MASTER0_AWSIZE   ( AXI4mmaster0_MASTER0_AWSIZE ),
        .MASTER0_AWBURST  ( AXI4mmaster0_MASTER0_AWBURST ),
        .MASTER0_AWLOCK   ( AXI4mmaster0_MASTER0_AWLOCK ),
        .MASTER0_AWCACHE  ( AXI4mmaster0_MASTER0_AWCACHE ),
        .MASTER0_AWPROT   ( AXI4mmaster0_MASTER0_AWPROT ),
        .MASTER0_AWQOS    ( AXI4mmaster0_MASTER0_AWQOS ),
        .MASTER0_AWREGION ( AXI4mmaster0_MASTER0_AWREGION ),
        .MASTER0_AWVALID  ( AXI4mmaster0_MASTER0_AWVALID ),
        .MASTER0_WDATA    ( AXI4mmaster0_MASTER0_WDATA ),
        .MASTER0_WSTRB    ( AXI4mmaster0_MASTER0_WSTRB ),
        .MASTER0_WLAST    ( AXI4mmaster0_MASTER0_WLAST ),
        .MASTER0_WVALID   ( AXI4mmaster0_MASTER0_WVALID ),
        .MASTER0_BREADY   ( AXI4mmaster0_MASTER0_BREADY ),
        .MASTER0_ARID     ( AXI4mmaster0_MASTER0_ARID ),
        .MASTER0_ARADDR   ( AXI4mmaster0_MASTER0_ARADDR ),
        .MASTER0_ARLEN    ( AXI4mmaster0_MASTER0_ARLEN ),
        .MASTER0_ARSIZE   ( AXI4mmaster0_MASTER0_ARSIZE ),
        .MASTER0_ARBURST  ( AXI4mmaster0_MASTER0_ARBURST ),
        .MASTER0_ARLOCK   ( AXI4mmaster0_MASTER0_ARLOCK ),
        .MASTER0_ARCACHE  ( AXI4mmaster0_MASTER0_ARCACHE ),
        .MASTER0_ARPROT   ( AXI4mmaster0_MASTER0_ARPROT ),
        .MASTER0_ARQOS    ( AXI4mmaster0_MASTER0_ARQOS ),
        .MASTER0_ARREGION ( AXI4mmaster0_MASTER0_ARREGION ),
        .MASTER0_ARVALID  ( AXI4mmaster0_MASTER0_ARVALID ),
        .MASTER0_RREADY   ( AXI4mmaster0_MASTER0_RREADY ),
        .MASTER0_AWUSER   ( AXI4mmaster0_MASTER0_AWUSER ),
        .MASTER0_WUSER    ( AXI4mmaster0_MASTER0_WUSER ),
        .MASTER0_ARUSER   ( AXI4mmaster0_MASTER0_ARUSER ),
        // Outputs
        .SLAVE0_AWID      ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWID ),
        .SLAVE0_AWADDR    ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWADDR ),
        .SLAVE0_AWLEN     ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWLEN ),
        .SLAVE0_AWSIZE    ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWSIZE ),
        .SLAVE0_AWBURST   ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWBURST ),
        .SLAVE0_AWLOCK    ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWLOCK ),
        .SLAVE0_AWCACHE   ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWCACHE ),
        .SLAVE0_AWPROT    ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWPROT ),
        .SLAVE0_AWQOS     ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWQOS ),
        .SLAVE0_AWREGION  ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWREGION ),
        .SLAVE0_AWVALID   ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWVALID ),
        .SLAVE0_WDATA     ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WDATA ),
        .SLAVE0_WSTRB     ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WSTRB ),
        .SLAVE0_WLAST     ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WLAST ),
        .SLAVE0_WVALID    ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WVALID ),
        .SLAVE0_BREADY    ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_BREADY ),
        .SLAVE0_ARID      ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARID ),
        .SLAVE0_ARADDR    ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARADDR ),
        .SLAVE0_ARLEN     ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARLEN ),
        .SLAVE0_ARSIZE    ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARSIZE ),
        .SLAVE0_ARBURST   ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARBURST ),
        .SLAVE0_ARLOCK    ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARLOCK ),
        .SLAVE0_ARCACHE   ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARCACHE ),
        .SLAVE0_ARPROT    ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARPROT ),
        .SLAVE0_ARQOS     ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARQOS ),
        .SLAVE0_ARREGION  ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARREGION ),
        .SLAVE0_ARVALID   ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARVALID ),
        .SLAVE0_RREADY    ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_RREADY ),
        .SLAVE0_AWUSER    ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_AWUSER ),
        .SLAVE0_WUSER     ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_WUSER ),
        .SLAVE0_ARUSER    ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mslave0_ARUSER ),
        .MASTER0_AWREADY  ( FIC2_CAM_INTERCONNECT_0_MASTER0_AWREADY ),
        .MASTER0_WREADY   ( FIC2_CAM_INTERCONNECT_0_MASTER0_WREADY ),
        .MASTER0_BID      ( FIC2_CAM_INTERCONNECT_0_MASTER0_BID ),
        .MASTER0_BRESP    ( FIC2_CAM_INTERCONNECT_0_MASTER0_BRESP ),
        .MASTER0_BVALID   ( FIC2_CAM_INTERCONNECT_0_MASTER0_BVALID ),
        .MASTER0_ARREADY  ( FIC2_CAM_INTERCONNECT_0_MASTER0_ARREADY ),
        .MASTER0_RID      ( FIC2_CAM_INTERCONNECT_0_MASTER0_RID ),
        .MASTER0_RDATA    ( FIC2_CAM_INTERCONNECT_0_MASTER0_RDATA ),
        .MASTER0_RRESP    ( FIC2_CAM_INTERCONNECT_0_MASTER0_RRESP ),
        .MASTER0_RLAST    ( FIC2_CAM_INTERCONNECT_0_MASTER0_RLAST ),
        .MASTER0_RVALID   ( FIC2_CAM_INTERCONNECT_0_MASTER0_RVALID ),
        .MASTER0_BUSER    ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mmaster0_BUSER ),
        .MASTER0_RUSER    ( FIC2_CAM_INTERCONNECT_0_pin_AXI4mmaster0_RUSER ) 
        );

//--------IMX219_IF_TOP
IMX219_IF_TOP IMX219_IF_TOP_0(
        // Inputs
        .ARST_N          ( IMX219_IF_TOP_0_pin_ARST_N ),
        .CAM1_RX_CLK_N   ( CAM1_RX_CLK_N ),
        .CAM1_RX_CLK_P   ( CAM1_RX_CLK_P ),
        .FAB_REF_CLK     ( IMX219_IF_TOP_0_pin_FAB_REF_CLK ),
        .INIT_DONE       ( IMX219_IF_TOP_0_pin_ARST_N ),
        .RESTART_TRNG    ( GND_net ),
        .SKIP_TRNG       ( GND_net ),
        .TRNG_RST_N      ( IMX219_IF_TOP_0_pin_ARST_N ),
        .CAM1_RXD        ( CAM1_RXD ),
        .RXD_N           ( RXD_N ),
        // Outputs
        .CAMCLK_RESET_N  ( IMX219_IF_TOP_0_CAMCLK_RESET_N ),
        .CAMERA_CLK      (  ),
        .PARALLEL_CLOCK  ( IMX219_IF_TOP_0_PARALLEL_CLOCK ),
        .frame_end_o     (  ),
        .frame_start_o   (  ),
        .frame_valid_o   ( IMX219_IF_TOP_0_frame_valid_o ),
        .line_valid_o    ( IMX219_IF_TOP_0_line_valid_o ),
        .pll_lock_o      (  ),
        .training_done_o (  ),
        .c1_data_out_o   ( IMX219_IF_TOP_0_c1_data_out_o ) 
        );


endmodule
