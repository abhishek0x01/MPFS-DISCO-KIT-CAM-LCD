--=================================================================================================
-- File Name                           : Bayer_Interpolation.vhd
-- Description                         : Supporting both Native mode and AXI4 Stream mode

-- Targeted device                     : Microchip-SoC
-- Author                              : India Solutions Team
--
-- COPYRIGHT 2022 BY MICROCHIP
-- THE INFORMATION CONTAINED IN THIS DOCUMENT IS SUBJECT TO LICENSING RESTRICTIONS FROM MICROSEMI
-- CORP. IF YOU ARE NOT IN POSSESSION OF WRITTEN AUTHORIZATION FROM MICROSEMI FOR USE OF THIS
-- FILE, THEN THE FILE SHOULD BE IMMEDIATELY DESTROYED AND NO BACK-UP OF THE FILE SHOULD BE MADE.
--
--=================================================================================================
--=================================================================================================
-- Libraries
--=================================================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;
use IEEE.STD_LOGIC_UNSIGNED.all;
--=================================================================================================
-- Bayer_Interpolation entity declaration
--=================================================================================================                                                          
entity Bayer_Interpolation is
  generic(
-- Generic List
    -- Number of input pixels
    G_PIXELS : integer := 1;

    -- Specifies the data width
    G_DATA_WIDTH : integer range 0 to 12 := 8;

    -- Specifies the ram size
    G_RAM_SIZE : integer range 0 to 4096 := 2048;

    G_CONFIG : integer range 0 to 1 := 0;  --  0=Native and 1= AXI4 Lite

    G_FORMAT : integer range 0 to 1 := 0  --  0=Native and 1= AXI4 Streaming   
    );
  port (
-- Port List
    -- System reset     
    RESETN_I : in std_logic;

    -- System clock
    SYS_CLK_I : in std_logic;

    -- Specifies the input data is valid or not
    DATA_VALID_I : in std_logic;

    -- Data input
    TDATA_I : in std_logic_vector(G_PIXELS*G_DATA_WIDTH-1 downto 0);

    -- Specifies the valid control signal
    TVALID_I : in std_logic;

    TREADY_O : out std_logic;

    TUSER_I : in std_logic_vector(3 downto 0);

    -- Red data input     
    DATA_I : in std_logic_vector (G_PIXELS*G_DATA_WIDTH - 1 downto 0);

    -- Specifies the end of the frame
    EOF_I : in std_logic;

    -- Specifies the bayer format
    BAYER_FORMAT : in std_logic_vector(1 downto 0);

    -- AXI4 reset
    AXI_RESETN_I : in std_logic;
    -- axi clk
    AXI_CLK_I    : in std_logic;

    -- axi write adrs channel
    AXI_AWVALID_I : in std_logic;

    AXI_AWREADY_O : out std_logic;

    AXI_AWADDR_I : in std_logic_vector (31 downto 0);

    AXI_AWPROT_I : in std_logic_vector(2 downto 0);

    AXI_AWBURST_I : in std_logic_vector(1 downto 0);
    -- axi write data channel
    AXI_WDATA_I   : in std_logic_vector (31 downto 0);

    AXI_WVALID_I : in std_logic;

    AXI_WREADY_O : out std_logic;

    AXI_WSTRB_I  : in  std_logic_vector(3 downto 0);
    -- axi write response channel
    AXI_BVALID_O : out std_logic;

    AXI_BREADY_I : in std_logic;

    AXI_BRESP_O   : out std_logic_vector(1 downto 0);
    -- axi read adrs channel
    AXI_ARVALID_I : in  std_logic;

    AXI_ARREADY_O : out std_logic;

    AXI_ARADDR_I : in std_logic_vector (31 downto 0);

    AXI_ARPROT_I : in std_logic_vector(2 downto 0);

    AXI_ARBURST_I : in  std_logic_vector(1 downto 0);
    -- axi read data channel
    AXI_RDATA_O   : out std_logic_vector (31 downto 0);

    AXI_RVALID_O : out std_logic;

    AXI_RREADY_I : in std_logic;

    AXI_RRESP_O : out std_logic_vector(1 downto 0);
    -- axi full signals
    AXI_AWID_I  : in  std_logic_vector(1 downto 0);

    AXI_AWLEN_I : in std_logic_vector(7 downto 0);

    AXI_AWSIZE_I : in std_logic_vector(2 downto 0);

    AXI_AWLOCK_I : in std_logic_vector(1 downto 0);

    AXI_AWCACHE_I : in std_logic_vector(3 downto 0);

    AXI_AWUSER_I : in std_logic;

    AXI_AWQOS_I : in std_logic_vector(3 downto 0);

    AXI_AWREGION_I : in std_logic_vector(3 downto 0);

    AXI_WLAST_I : in std_logic;

    AXI_WUSER_I : in std_logic;

    AXI_BUSER_O : out std_logic;

    AXI_ARUSER_I : in std_logic;

    AXI_RUSER_O : out std_logic;

    AXI_RID_O : out std_logic_vector(1 downto 0);

    AXI_RLAST_O : out std_logic;

    AXI_BID_O : out std_logic_vector(1 downto 0);

    AXI_ARID_I : in std_logic_vector(1 downto 0);

    AXI_ARLEN_I : in std_logic_vector(7 downto 0);

    AXI_ARSIZE_I : in std_logic_vector(2 downto 0);

    AXI_ARLOCK_I : in std_logic_vector(1 downto 0);

    AXI_ARCACHE_I : in std_logic_vector(3 downto 0);

    AXI_ARQOS_I : in std_logic_vector(3 downto 0);

    AXI_ARREGION_I : in std_logic_vector(3 downto 0);

    -- Specifies the valid RGB data
    RGB_VALID_O : out std_logic;

    -- Output red colour
    R_O : out std_logic_vector(G_PIXELS*G_DATA_WIDTH-1 downto 0);

    -- Output green colour
    G_O : out std_logic_vector(G_PIXELS*G_DATA_WIDTH-1 downto 0);

    -- Output Blue colour
    B_O : out std_logic_vector(G_PIXELS*G_DATA_WIDTH-1 downto 0);

    DATA_O : out std_logic_vector(3*G_PIXELS*G_DATA_WIDTH-1 downto 0);

    -- Specifies the end of the frame
    EOF_O : out std_logic;

    TUSER_O : out std_logic_vector(3 downto 0);
    -- Data input
    TDATA_O : out std_logic_vector(3*G_PIXELS*G_DATA_WIDTH-1 downto 0);

    TSTRB_O : out std_logic_vector(G_DATA_WIDTH/8 - 1 downto 0);

    TKEEP_O : out std_logic_vector(G_DATA_WIDTH/8 - 1 downto 0);

    TLAST_O  : out std_logic;
    -- Specifies the valid control signal
    TVALID_O : out std_logic

    );
end Bayer_Interpolation;
--=================================================================================================
-- Bayer_Interpolation architecture body
--=================================================================================================
architecture rtl of Bayer_Interpolation is
--=================================================================================================
-- Component declarations
--=================================================================================================
  component Bayer_Native
    generic(
      G_PIXELS     : integer := 1;
      G_DATA_WIDTH : integer range 0 to 12 := 8;
      G_RAM_SIZE   : integer range 0 to 4096 := 2048
      );
    port (
      SYS_CLK_I    : in  std_logic;
      RESETN_I     : in  std_logic;
      DATA_VALID_I : in  std_logic;
      EOF_I        : in  std_logic;
      BAYER_FORMAT : in  std_logic_vector(1 downto 0);
      DATA_I       : in  std_logic_vector(G_PIXELS*G_DATA_WIDTH-1 downto 0);
      RGB_VALID_O  : out std_logic;
      R_O          : out std_logic_vector(G_PIXELS*G_DATA_WIDTH-1 downto 0);
      G_O          : out std_logic_vector(G_PIXELS*G_DATA_WIDTH-1 downto 0);
      B_O          : out std_logic_vector(G_PIXELS*G_DATA_WIDTH-1 downto 0);
      EOF_O        : out std_logic
      );
  end component;

  component AXI4S_INITIATOR_BAYER
    generic(
      G_PIXELS     : integer               := 1;
      G_DATA_WIDTH : integer range 8 to 64 := 8
      );
    port (
      RESETN_I     : in  std_logic;
      SYS_CLK_I    : in  std_logic;
      DATA_I       : in  std_logic_vector(3*G_PIXELS*G_DATA_WIDTH-1 downto 0);
      EOF_I        : in  std_logic;
      DATA_VALID_I : in  std_logic;
      TLAST_O      : out std_logic;
      TUSER_O      : out std_logic_vector(3 downto 0);
      TDATA_O      : out std_logic_vector(3*G_PIXELS*G_DATA_WIDTH-1 downto 0);
      TSTRB_O      : out std_logic_vector(G_DATA_WIDTH/8 - 1 downto 0);
      TKEEP_O      : out std_logic_vector(G_DATA_WIDTH/8 - 1 downto 0);
      TVALID_O     : out std_logic
      );
  end component;

  component AXI4S_TARGET_BAYER
    generic(
      G_PIXELS     : integer               := 1;
      G_DATA_WIDTH : integer range 8 to 64 := 8
      );
    port (
      TDATA_I      : in  std_logic_vector(G_PIXELS*G_DATA_WIDTH-1 downto 0);
      TVALID_I     : in  std_logic;
      TUSER_I      : in  std_logic_vector(3 downto 0);
      TREADY_O     : out std_logic;
      DATA_O       : out std_logic_vector(G_PIXELS*G_DATA_WIDTH-1 downto 0);
      DATA_VALID_O : out std_logic;
      EOF_O        : out std_logic
      );
  end component;

  component AXI4Lite_IF_BI
    port (
      AXI_RESETN_I   : in  std_logic;
      AXI_CLK_I      : in  std_logic;
      AXI_AWVALID_I  : in  std_logic;
      AXI_AWREADY_O  : out std_logic;
      AXI_AWADDR_I   : in  std_logic_vector (31 downto 0);
      AXI_AWPROT_I   : in  std_logic_vector(2 downto 0);
      AXI_AWBURST_I  : in  std_logic_vector(1 downto 0);
      AXI_WDATA_I    : in  std_logic_vector (31 downto 0);
      AXI_WVALID_I   : in  std_logic;
      AXI_WREADY_O   : out std_logic;
      AXI_WSTRB_I    : in  std_logic_vector(3 downto 0);
      AXI_BVALID_O   : out std_logic;
      AXI_BREADY_I   : in  std_logic;
      AXI_BRESP_O    : out std_logic_vector(1 downto 0);
      AXI_ARVALID_I  : in  std_logic;
      AXI_ARREADY_O  : out std_logic;
      AXI_ARADDR_I   : in  std_logic_vector (31 downto 0);
      AXI_ARPROT_I   : in  std_logic_vector(2 downto 0);
      AXI_ARBURST_I  : in  std_logic_vector(1 downto 0);
      AXI_RDATA_O    : out std_logic_vector (31 downto 0);
      AXI_RVALID_O   : out std_logic;
      AXI_RREADY_I   : in  std_logic;
      AXI_RRESP_O    : out std_logic_vector(1 downto 0);
      AXI_AWID_I     : in  std_logic_vector(1 downto 0);
      AXI_AWLEN_I    : in  std_logic_vector(7 downto 0);
      AXI_AWSIZE_I   : in  std_logic_vector(2 downto 0);
      AXI_AWLOCK_I   : in  std_logic_vector(1 downto 0);
      AXI_AWCACHE_I  : in  std_logic_vector(3 downto 0);
      AXI_AWUSER_I   : in  std_logic;
      AXI_AWQOS_I    : in  std_logic_vector(3 downto 0);
      AXI_AWREGION_I : in  std_logic_vector(3 downto 0);
      AXI_WLAST_I    : in  std_logic;
      AXI_WUSER_I    : in  std_logic;
      AXI_BUSER_O    : out std_logic;
      AXI_ARUSER_I   : in  std_logic;
      AXI_RUSER_O    : out std_logic;
      AXI_RID_O      : out std_logic_vector(1 downto 0);
      AXI_RLAST_O    : out std_logic;
      AXI_BID_O      : out std_logic_vector(1 downto 0);
      AXI_ARID_I     : in  std_logic_vector(1 downto 0);
      AXI_ARLEN_I    : in  std_logic_vector(7 downto 0);
      AXI_ARSIZE_I   : in  std_logic_vector(2 downto 0);
      AXI_ARLOCK_I   : in  std_logic_vector(1 downto 0);
      AXI_ARCACHE_I  : in  std_logic_vector(3 downto 0);
      AXI_ARQOS_I    : in  std_logic_vector(3 downto 0);
      AXI_ARREGION_I : in  std_logic_vector(3 downto 0);
      bayer_format_o : out std_logic_vector(1 downto 0)
      );
  end component;
--=================================================================================================
-- Synthesis Attributes
--=================================================================================================
--NA--
--=================================================================================================
-- Constant declarations
--=================================================================================================
--NA--
--=================================================================================================
-- Signal declarations
--=================================================================================================
  signal s_eof_slv            : std_logic;
  signal s_eof_mstr           : std_logic;
  signal s_bayer_format_axi4L : std_logic_vector (1 downto 0);
  signal s_data_slv           : std_logic_vector ((G_PIXELS*G_DATA_WIDTH - 1) downto 0);
  signal s_dvalid_slv         : std_logic;
  signal s_dvalid_mstr        : std_logic;
  signal s_bayer_red_o        : std_logic_vector (G_PIXELS*G_DATA_WIDTH-1 downto 0);
  signal s_bayer_green_o      : std_logic_vector (G_PIXELS*G_DATA_WIDTH-1 downto 0);
  signal s_bayer_blue_o       : std_logic_vector (G_PIXELS*G_DATA_WIDTH-1 downto 0);

  signal s_data_axi_init : std_logic_vector (3*G_PIXELS*G_DATA_WIDTH-1 downto 0);

  signal s_red_axi   : std_logic_vector (G_PIXELS*G_DATA_WIDTH-1 downto 0);
  signal s_green_axi : std_logic_vector (G_PIXELS*G_DATA_WIDTH-1 downto 0);
  signal s_blue_axi  : std_logic_vector (G_PIXELS*G_DATA_WIDTH-1 downto 0);

  signal s_data_o_axi : std_logic_vector (3*G_PIXELS*G_DATA_WIDTH-1 downto 0);

begin
  s_data_axi_init <= s_red_axi & s_green_axi & s_blue_axi;
--=================================================================================================
-- Top level output port assignments
--=================================================================================================
--NA--
--=================================================================================================
-- Generate blocks
--=================================================================================================
--NA--
--=================================================================================================
-- Asynchronous blocks
--=================================================================================================
--NA--
--=================================================================================================
-- Synchronous blocks
--=================================================================================================
--NA--  
--=================================================================================================
-- Component Instantiations
--=================================================================================================
  Bayer_Native_FORMAT : if G_PIXELS = 1 and G_FORMAT = 0 and G_CONFIG = 0 generate
    Bayer_Native_INST_0 : Bayer_Native
      generic map(
        G_DATA_WIDTH => G_DATA_WIDTH,
        G_PIXELS     => G_PIXELS,
        G_RAM_SIZE   => G_RAM_SIZE
        )
      port map(
        SYS_CLK_I    => SYS_CLK_I,
        RESETN_I     => RESETN_I,
        BAYER_FORMAT => BAYER_FORMAT,
        EOF_I        => EOF_I,
        DATA_VALID_I => DATA_VALID_I,
        DATA_I       => DATA_I,
        R_O          => R_O,
        G_O          => G_O,
        B_O          => B_O,
        EOF_O        => EOF_O,
        RGB_VALID_O  => RGB_VALID_O
        );
  end generate;

  Bayer_AXI4S_AXI4L_Native_FORMAT : if G_PIXELS = 1 and G_FORMAT = 1 and G_CONFIG = 0 generate
    Bayer_AXI4S_AXI4L_Native_INST_1 : Bayer_Native
      generic map(
        G_DATA_WIDTH => G_DATA_WIDTH,
        G_PIXELS     => G_PIXELS,
        G_RAM_SIZE   => G_RAM_SIZE
        )
      port map(
        SYS_CLK_I    => SYS_CLK_I,
        RESETN_I     => RESETN_I,
        BAYER_FORMAT => BAYER_FORMAT,
        EOF_I        => s_eof_slv,
        DATA_VALID_I => s_dvalid_slv,
        DATA_I       => s_data_slv,
        R_O          => s_red_axi,
        G_O          => s_green_axi,
        B_O          => s_blue_axi,
        EOF_O        => s_eof_mstr,
        RGB_VALID_O  => s_dvalid_mstr
        );
  end generate;
--
  Bayer_AXI4S_Native_AXI4L_FORMAT : if G_PIXELS = 1 and G_FORMAT = 0 and G_CONFIG = 1 generate
    Bayer_AXI4S_Native_AXI4L_INST_2 : Bayer_Native
      generic map(
        G_DATA_WIDTH => G_DATA_WIDTH,
        G_PIXELS     => G_PIXELS,
        G_RAM_SIZE   => G_RAM_SIZE
        )
      port map(
        SYS_CLK_I    => SYS_CLK_I,
        RESETN_I     => RESETN_I,
        BAYER_FORMAT => s_bayer_format_axi4L,
        EOF_I        => EOF_I,
        DATA_VALID_I => DATA_VALID_I,
        DATA_I       => DATA_I,
        R_O          => R_O,
        G_O          => G_O,
        B_O          => B_O,
        EOF_O        => EOF_O,
        RGB_VALID_O  => RGB_VALID_O
        );
  end generate;
--
  Bayer_AXI4S_AXI4L_FORMAT : if G_PIXELS = 1 and G_FORMAT = 1 and G_CONFIG = 1 generate
    Bayer_AXI4S_AXI4L_INST_3 : Bayer_Native
      generic map(
        G_DATA_WIDTH => G_DATA_WIDTH,
        G_PIXELS     => G_PIXELS,
        G_RAM_SIZE   => G_RAM_SIZE
        )
      port map(
        SYS_CLK_I    => SYS_CLK_I,
        RESETN_I     => RESETN_I,
        BAYER_FORMAT => s_bayer_format_axi4L,
        EOF_I        => s_eof_slv,
        DATA_VALID_I => s_dvalid_slv,
        DATA_I       => s_data_slv,
        R_O          => s_red_axi,
        G_O          => s_green_axi,
        B_O          => s_blue_axi,
        EOF_O        => s_eof_mstr,
        RGB_VALID_O  => s_dvalid_mstr
        );
  end generate;

  Bayer_tar_FORMAT : if G_FORMAT = 1 generate
    Bayer_Interpolation_AXI_TAR_INST : AXI4S_TARGET_BAYER
      generic map(
        G_DATA_WIDTH => G_DATA_WIDTH,
        G_PIXELS     => G_PIXELS
        )
      port map(
        TVALID_I     => TVALID_I,
        TDATA_I      => TDATA_I,
        TUSER_I      => TUSER_I,
        TREADY_O     => TREADY_O,
        DATA_VALID_O => s_dvalid_slv,
        EOF_O        => s_eof_slv,
        DATA_O       => s_data_slv
        );
  end generate;

  BI_axi4lite_FORMAT : if G_CONFIG = 1 generate
    Bayer_Interpolation_AXI_LITE_INST : AXI4Lite_IF_BI
      port map(
        AXI_RESETN_I   => AXI_RESETN_I,
        AXI_CLK_I      => AXI_CLK_I,
        AXI_AWVALID_I  => AXI_AWVALID_I,
        AXI_AWREADY_O  => AXI_AWREADY_O,
        AXI_AWADDR_I   => AXI_AWADDR_I,
        AXI_AWPROT_I   => AXI_AWPROT_I,
        AXI_AWBURST_I  => AXI_AWBURST_I,
        AXI_WDATA_I    => AXI_WDATA_I,
        AXI_WVALID_I   => AXI_WVALID_I,
        AXI_WREADY_O   => AXI_WREADY_O,
        AXI_WSTRB_I    => AXI_WSTRB_I,
        AXI_BVALID_O   => AXI_BVALID_O,
        AXI_BREADY_I   => AXI_BREADY_I,
        AXI_BRESP_O    => AXI_BRESP_O,
        AXI_ARVALID_I  => AXI_ARVALID_I,
        AXI_ARREADY_O  => AXI_ARREADY_O,
        AXI_ARADDR_I   => AXI_ARADDR_I,
        AXI_ARPROT_I   => AXI_ARPROT_I,
        AXI_ARBURST_I  => AXI_ARBURST_I,
        AXI_RDATA_O    => AXI_RDATA_O,
        AXI_RVALID_O   => AXI_RVALID_O,
        AXI_RREADY_I   => AXI_RREADY_I,
        AXI_RRESP_O    => AXI_RRESP_O,
        AXI_AWID_I     => AXI_AWID_I,
        AXI_AWLEN_I    => AXI_AWLEN_I,
        AXI_AWSIZE_I   => AXI_AWSIZE_I,
        AXI_AWLOCK_I   => AXI_AWLOCK_I,
        AXI_AWCACHE_I  => AXI_AWCACHE_I,
        AXI_AWUSER_I   => AXI_AWUSER_I,
        AXI_AWQOS_I    => AXI_AWQOS_I,
        AXI_AWREGION_I => AXI_AWREGION_I,
        AXI_WLAST_I    => AXI_WLAST_I,
        AXI_WUSER_I    => AXI_WUSER_I,
        AXI_BUSER_O    => AXI_BUSER_O,
        AXI_ARUSER_I   => AXI_ARUSER_I,
        AXI_RUSER_O    => AXI_RUSER_O,
        AXI_RID_O      => AXI_RID_O,
        AXI_RLAST_O    => AXI_RLAST_O,
        AXI_BID_O      => AXI_BID_O,
        AXI_ARID_I     => AXI_ARID_I,
        AXI_ARLEN_I    => AXI_ARLEN_I,
        AXI_ARSIZE_I   => AXI_ARSIZE_I,
        AXI_ARLOCK_I   => AXI_ARLOCK_I,
        AXI_ARCACHE_I  => AXI_ARCACHE_I,
        AXI_ARQOS_I    => AXI_ARQOS_I,
        AXI_ARREGION_I => AXI_ARREGION_I,
        bayer_format_o => s_bayer_format_axi4L
        );
  end generate;

  Bayer_4p_Native_FORMAT : if G_PIXELS = 4 and G_FORMAT = 0 and G_CONFIG = 0 generate
    Bayer_4P_Native_INST : Bayer_Native
      generic map(
        G_DATA_WIDTH => G_DATA_WIDTH,
        G_PIXELS     => G_PIXELS,
        G_RAM_SIZE   => G_RAM_SIZE
        )
      port map(
        SYS_CLK_I    => SYS_CLK_I,
        RESETN_I     => RESETN_I,
        BAYER_FORMAT => BAYER_FORMAT,
        EOF_I        => EOF_I,
        DATA_VALID_I => DATA_VALID_I,
        DATA_I       => DATA_I,
        R_O          => R_O,
        G_O          => G_O,
        B_O          => B_O,
        EOF_O        => EOF_O,
        RGB_VALID_O  => RGB_VALID_O
        );
	--DATA_O       <= s_bayer_red_o & s_bayer_green_o & s_bayer_blue_o;
  end generate;

  Bayer_4p_Native_AXI4L_FORMAT : if G_PIXELS = 4 and G_FORMAT = 0 and G_CONFIG = 1 generate
    Bayer_4P_Native_AXI4L_INST : Bayer_Native
      generic map(
        G_DATA_WIDTH => G_DATA_WIDTH,
        G_PIXELS     => G_PIXELS,
        G_RAM_SIZE   => G_RAM_SIZE
        )
      port map(
        SYS_CLK_I    => SYS_CLK_I,
        RESETN_I     => RESETN_I,
        BAYER_FORMAT => s_bayer_format_axi4L,
        EOF_I        => EOF_I,
        DATA_VALID_I => DATA_VALID_I,
        DATA_I       => DATA_I,
        R_O          => R_O,
        G_O          => G_O,
        B_O          => B_O,
        EOF_O        => EOF_O,
        RGB_VALID_O  => RGB_VALID_O
        );
		--DATA_O       <= s_bayer_red_o & s_bayer_green_o & s_bayer_blue_o;
  end generate;

  Bayer_4p_AXI4S_Native_FORMAT : if G_PIXELS = 4 and G_FORMAT = 1 and G_CONFIG = 0 generate
    Bayer_4P_AXI4S_Native_INST : Bayer_Native
      generic map(
        G_DATA_WIDTH => G_DATA_WIDTH,
        G_PIXELS     => G_PIXELS,
        G_RAM_SIZE   => G_RAM_SIZE
        )
      port map(
        SYS_CLK_I    => SYS_CLK_I,
        RESETN_I     => RESETN_I,
        BAYER_FORMAT => BAYER_FORMAT,
        EOF_I        => s_eof_slv,
        DATA_VALID_I => s_dvalid_slv,
        DATA_I       => s_data_slv,
        R_O          => s_bayer_red_o,
        G_O          => s_bayer_green_o,
        B_O          => s_bayer_blue_o,
        EOF_O        => s_eof_mstr,
        RGB_VALID_O  => s_dvalid_mstr
        );
		s_data_o_axi <= s_bayer_red_o & s_bayer_green_o & s_bayer_blue_o;
  end generate;

  Bayer_4p_AXI4S_FORMAT : if G_PIXELS = 4 and G_FORMAT = 1 and G_CONFIG = 1 generate
    Bayer_4P_AXI4S_INST : Bayer_Native
      generic map(
        G_DATA_WIDTH => G_DATA_WIDTH,
        G_PIXELS     => G_PIXELS,
        G_RAM_SIZE   => G_RAM_SIZE
        )
      port map(
        SYS_CLK_I    => SYS_CLK_I,
        RESETN_I     => RESETN_I,
        BAYER_FORMAT => s_bayer_format_axi4L,
        EOF_I        => s_eof_slv,
        DATA_VALID_I => s_dvalid_slv,
        DATA_I       => s_data_slv,
        R_O          => s_bayer_red_o,
        G_O          => s_bayer_green_o,
        B_O          => s_bayer_blue_o,
        EOF_O        => s_eof_mstr,
        RGB_VALID_O  => s_dvalid_mstr
        );
		s_data_o_axi <= s_bayer_red_o & s_bayer_green_o &s_bayer_blue_o;
  end generate;

  Bayer_init1p_FORMAT : if G_FORMAT = 1 and G_PIXELS = 1 generate
    Bayer_Interpolation_AXI_INIT1P_INST : AXI4S_INITIATOR_BAYER
      generic map(
        G_PIXELS     => G_PIXELS,
        G_DATA_WIDTH => G_DATA_WIDTH
        )
      port map(
        RESETN_I     => RESETN_I,
        SYS_CLK_I    => SYS_CLK_I,
        DATA_VALID_I => s_dvalid_mstr,
        EOF_I        => s_eof_mstr,
        DATA_I       => s_data_axi_init,
        TLAST_O      => TLAST_O,
        TUSER_O      => TUSER_O,
        TSTRB_O      => TSTRB_O,
        TKEEP_O      => TKEEP_O,
        TVALID_O     => TVALID_O,
        TDATA_O      => TDATA_O
        );
  end generate;

  Bayer_init4p_FORMAT : if G_FORMAT = 1 and G_PIXELS = 4 generate
    Bayer_Interpolation_AXI_INIT4P_INST : AXI4S_INITIATOR_BAYER
      generic map(
        G_PIXELS     => G_PIXELS,
        G_DATA_WIDTH => G_DATA_WIDTH
        )
      port map(
        RESETN_I     => RESETN_I,
        SYS_CLK_I    => SYS_CLK_I,
        DATA_VALID_I => s_dvalid_mstr,
        EOF_I        => s_eof_mstr,
        DATA_I       => s_data_o_axi,
        TLAST_O      => TLAST_O,
        TUSER_O      => TUSER_O,
        TSTRB_O      => TSTRB_O,
        TKEEP_O      => TKEEP_O,
        TVALID_O     => TVALID_O,
        TDATA_O      => TDATA_O
        );
  end generate;
end rtl;
---- ********************************************************************/ 
-- Microsemi Corporation Proprietary and Confidential 
-- Copyright 2018 Microsemi Corporation.  All rights reserved.
--
-- ANY USE OR REDISTRIBUTION IN PART OR IN WHOLE MUST BE HANDLED IN 
-- ACCORDANCE WITH THE MICROSEMI LICENSE AGREEMENT AND MUST BE APPROVED 
-- IN ADVANCE IN WRITING.  
--  
-- Description:  Writes data into LSRAM
--
-- Revision Information:
-- Date     Description
-- 07Mar18 Initial Release 
--
-- SVN Revision Information:
-- SVN $Revision: $
-- SVN $Date: $
--
-- Resolved SARs
-- SAR      Date     Who   Description
--
-- Notes: 
--        
-- *********************************************************************/ 

--=================================================================================================
-- Libraries
--=================================================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_SIGNED.all;
use IEEE.NUMERIC_STD.all;


entity Bayer_Native is
  generic(
-- Generic List
    -- Number of input pixels
    G_PIXELS : integer := 1;

    -- Specifies the data width
    G_DATA_WIDTH : integer range 0 to 12 := 8;

    -- Specifies the ram size
    G_RAM_SIZE : integer range 0 to 4096 := 2048
    );
  port (
-- Port List
    -- System reset
    RESETN_I : in std_logic;

    -- System clock
    SYS_CLK_I : in std_logic;

    -- Specifies the input data is valid or not
    DATA_VALID_I : in std_logic;

    -- Specifies the end of the frame
    EOF_I : in std_logic;
	
	-- Specifies the bayer format
	BAYER_FORMAT : in std_logic_vector(1 downto 0);

    -- Data input
    DATA_I : in std_logic_vector(G_PIXELS * G_DATA_WIDTH - 1 downto 0);

    -- Specifies the valid RGB data
    RGB_VALID_O : out std_logic;

    -- Output red colour
    R_O : out std_logic_vector(G_PIXELS * G_DATA_WIDTH - 1 downto 0);

    -- Output green colour
    G_O : out std_logic_vector(G_PIXELS * G_DATA_WIDTH - 1 downto 0);

    -- Output Blue colour
    B_O : out std_logic_vector(G_PIXELS * G_DATA_WIDTH - 1 downto 0);

    -- Specifies the end of the frame
    EOF_O : out std_logic
    );

end entity Bayer_Native;


architecture Bayer_Native_arch of Bayer_Native is

  component Bayer_Interpolation_4k is
    generic(
      G_DATA_WIDTH   : integer := G_DATA_WIDTH;
      G_RAM_SIZE     : integer := G_RAM_SIZE
      );
    port (
      RESETN_I     : in  std_logic;
      SYS_CLK_I    : in  std_logic;
      DATA_VALID_I : in  std_logic;
      EOF_I        : in  std_logic;
	  BAYER_FORMAT : in std_logic_vector(1 downto 0);
      DATA_I       : in  std_logic_vector(4*G_DATA_WIDTH-1 downto 0);
      RGB_VALID_O  : out std_logic;
      R_O          : out std_logic_vector(4*G_DATA_WIDTH-1 downto 0);
      G_O          : out std_logic_vector(4*G_DATA_WIDTH-1 downto 0);
      B_O          : out std_logic_vector(4*G_DATA_WIDTH-1 downto 0);
      EOF_O        : out std_logic
      );
  end component Bayer_Interpolation_4k;

  component Bayer_Interpolation_1p is
    generic(
      G_DATA_WIDTH   : integer := G_DATA_WIDTH;
      G_RAM_SIZE     : integer := G_RAM_SIZE
      );
    port (
      RESETN_I     : in  std_logic;
      SYS_CLK_I    : in  std_logic;
      DATA_VALID_I : in  std_logic;
      EOF_I        : in  std_logic;
	  BAYER_FORMAT : in std_logic_vector(1 downto 0);
      DATA_I       : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      RGB_VALID_O  : out std_logic;
      R_O          : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      G_O          : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      B_O          : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      EOF_O        : out std_logic
      );
  end component Bayer_Interpolation_1p;

begin  -- architecture bayer_top_arch

bayer_interpolation_4pix : if G_PIXELS = 4 generate
    Bayer_Interpolation_4pix_inst : bayer_interpolation_4k
      port map (
        RESETN_I     => RESETN_I,
        SYS_CLK_I    => SYS_CLK_I,
        DATA_VALID_I => DATA_VALID_I,
        EOF_I        => EOF_I,
		BAYER_FORMAT => BAYER_FORMAT,
        DATA_I       => DATA_I,
        RGB_VALID_O  => RGB_VALID_O,
        R_O          => R_O,
        G_O          => G_O,
        B_O          => B_O,
        EOF_O        => EOF_O
        );
  end generate bayer_interpolation_4pix;
  
  bayer_interpolation_1pix : if G_PIXELS = 1 generate
    Bayer_Interpolation_1pix_inst : Bayer_Interpolation_1p
	 generic map (
	    G_DATA_WIDTH => G_DATA_WIDTH,
        G_RAM_SIZE   => G_RAM_SIZE)
      port map (
        RESETN_I     => RESETN_I,
        SYS_CLK_I    => SYS_CLK_I,
        DATA_VALID_I => DATA_VALID_I,
        EOF_I        => EOF_I,
		BAYER_FORMAT => BAYER_FORMAT,
        DATA_I       => DATA_I,
        RGB_VALID_O  => RGB_VALID_O,
        R_O          => R_O,
        G_O          => G_O,
        B_O          => B_O,
        EOF_O        => EOF_O
        );
  end generate bayer_interpolation_1pix;
  
end architecture Bayer_Native_arch;

---- ********************************************************************/ 
-- Microsemi Corporation Proprietary and Confidential 
-- Copyright 2018 Microsemi Corporation.  All rights reserved.
--
-- ANY USE OR REDISTRIBUTION IN PART OR IN WHOLE MUST BE HANDLED IN 
-- ACCORDANCE WITH THE MICROSEMI LICENSE AGREEMENT AND MUST BE APPROVED 
-- IN ADVANCE IN WRITING.  
--  
-- Description:  Writes data into LSRAM
--
-- Revision Information:
-- Date     Description
-- 07Mar18 Initial Release 
--
-- SVN Revision Information:
-- SVN $Revision: $
-- SVN $Date: $
--
-- Resolved SARs
-- SAR      Date     Who   Description
--
-- Notes: 
--        
-- *********************************************************************/ 

--=================================================================================================
-- Libraries
--=================================================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_SIGNED.all;
use IEEE.NUMERIC_STD.all;

--=================================================================================================
-- Bayer_Interpolation entity declaration
--=================================================================================================
entity Bayer_Interpolation_1p is
  generic(
-- Generic List
    -- Specifies the data width
    G_DATA_WIDTH : integer range 0 to 12 := 10;

    -- Specifies the ram size
    G_RAM_SIZE : integer range 0 to 4096 := 4096
    );
  port (
-- Port List
    -- System reset
    RESETN_I : in std_logic;

    -- System clock
    SYS_CLK_I : in std_logic;

    -- Specifies the input data is valid or not
    DATA_VALID_I : in std_logic;

    -- Specifies the bayer format
    BAYER_FORMAT : in std_logic_vector(1 downto 0);

    -- Specifies the end of the frame
    EOF_I : in std_logic;

    -- Data input
    DATA_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Specifies the valid RGB data
    RGB_VALID_O : out std_logic;

    -- Output red colour
    R_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Output green colour
    G_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Output Blue colour
    B_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Specifies the end of the frame
    EOF_O : out std_logic
    );
end Bayer_Interpolation_1p;
--=================================================================================================
-- Architecture body
--=================================================================================================
architecture Bayer_Interpolation_1p of Bayer_Interpolation_1p is

--=================================================================================================
-- Component declarations
--=================================================================================================
  component WRITE_LSRAM
    generic(
      G_ADDRESS_WIDTH : integer range 0 to 32 := 16
      );
    port (
      RESETN_I      : in  std_logic;
      SYS_CLK_I     : in  std_logic;
      DATA_VALID_I  : in  std_logic;
      EOF_I         : in  std_logic;
      RES_DET_O     : out std_logic;
      RAM1_WR_EN_O  : out std_logic;
      RAM2_WR_EN_O  : out std_logic;
      RAM3_WR_EN_O  : out std_logic;
      RAM_ADDRESS_O : out std_logic_vector(G_ADDRESS_WIDTH-1 downto 0);
      V_COUNTER_O   : out std_logic_vector(15 downto 0);
      H_RES_O       : out std_logic_vector(15 downto 0);
      V_RES_O       : out std_logic_vector(15 downto 0);
      EOF_O         : out std_logic
      );
  end component;

  component READ_LSRAM
    generic(
      G_DATA_WIDTH    : integer range 0 to 12 := 8;
      G_ADDRESS_WIDTH : integer range 0 to 32 := 16
      );
    port (
      RESETN_I      : in  std_logic;
      SYS_CLK_I     : in  std_logic;
      DATA_VALID_I  : in  std_logic;
      RAM1_DATA_I   : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      RAM2_DATA_I   : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      RAM3_DATA_I   : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      V_COUNTER_I   : in  std_logic_vector(15 downto 0);
      H_RES_I       : in  std_logic_vector(15 downto 0);
      V_RES_I       : in  std_logic_vector(15 downto 0);
      RES_DET_I     : in  std_logic;
      RAM_RE_EN_O   : out std_logic;
      RAM_ADDRESS_O : out std_logic_vector(G_ADDRESS_WIDTH-1 downto 0);
      DATA_VALID_O  : out std_logic;
      H_COUNTER_O   : out std_logic_vector(15 downto 0);
      V_COUNTER_O   : out std_logic_vector(15 downto 0);
      DATA_11_O     : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_12_O     : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_13_O     : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_21_O     : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_22_O     : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_23_O     : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_31_O     : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_32_O     : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_33_O     : out std_logic_vector(G_DATA_WIDTH-1 downto 0)
      );
  end component;

  component BAYER_FILTER
    generic(
      G_DATA_WIDTH : integer range 0 to 12 := 8
      );
    port (
      RESETN_I     : in  std_logic;
      SYS_CLK_I    : in  std_logic;
      DATA_VALID_I : in  std_logic;
      BAYER_FORMAT : in  std_logic_vector(1 downto 0);
      HC_I         : in  std_logic_vector(15 downto 0);
      VC_I         : in  std_logic_vector(15 downto 0);
      H_MAX_I      : in  std_logic_vector(15 downto 0);
      V_MAX_I      : in  std_logic_vector(15 downto 0);
      DATA_11_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_12_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_13_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_21_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_22_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_23_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_31_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_32_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_33_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      RGB_VALID_O  : out std_logic;
      R_O          : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      G_O          : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      B_O          : out std_logic_vector(G_DATA_WIDTH-1 downto 0)
      );
  end component;

  component ramDualPort_bayer
    generic(
      DATA_WIDTH    : integer := 8;
      ADDRESS_WIDTH : integer := 11;
      BUFF_DEPTH    : integer := 4096
      );
    port(
      clk    : in  std_logic;
      we_a   : in  std_logic;
      we_b   : in  std_logic;
      addr_a : in  std_logic_vector((ADDRESS_WIDTH -1) downto 0);
      addr_b : in  std_logic_vector((ADDRESS_WIDTH -1) downto 0);
      data_a : in  std_logic_vector((DATA_WIDTH -1) downto 0);
      q_b    : out std_logic_vector((DATA_WIDTH -1) downto 0)
      );
  end component;
--=================================================================================================
-- Synthesis Attributes
--=================================================================================================
--NA--

--=================================================================================================
-- Function declarations
--=================================================================================================
--NA--

--=================================================================================================
-- Signal declarations
--=================================================================================================     
  constant G_ADDRESS_WIDTH : integer := 16;
  signal s_ram1_write_en   : std_logic;
  signal s_ram2_write_en   : std_logic;
  signal s_ram3_write_en   : std_logic;
  signal s_ram1_read_en    : std_logic;
  signal s_data_valid      : std_logic;
  signal s_res_det         : std_logic;

  signal s_ram_w_address : std_logic_vector(G_ADDRESS_WIDTH-1 downto 0);
  signal s_ram_r_address : std_logic_vector(G_ADDRESS_WIDTH-1 downto 0);

  signal s_ram1_data      : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_ram2_data      : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_ram3_data      : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_v_counter      : std_logic_vector(15 downto 0);
  signal s_read_h_counter : std_logic_vector(15 downto 0);
  signal s_read_v_counter : std_logic_vector(15 downto 0);
  signal s_h_resolution   : std_logic_vector(15 downto 0);
  signal s_v_resolution   : std_logic_vector(15 downto 0);

  signal s_data_11 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data_12 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data_13 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data_21 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data_22 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data_23 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data_31 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data_32 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data_33 : std_logic_vector(G_DATA_WIDTH-1 downto 0);

begin
--=================================================================================================
-- Component Instantiations
--=================================================================================================
--------------------
-- WRITE_LSRAM_INST
--------------------
  WRITE_LSRAM_INST : WRITE_LSRAM
    generic map(
      G_ADDRESS_WIDTH => G_ADDRESS_WIDTH
      )
    port map(
      RESETN_I      => RESETN_I,
      SYS_CLK_I     => SYS_CLK_I,
      DATA_VALID_I  => DATA_VALID_I,
      EOF_I         => EOF_I,
      RES_DET_O     => s_res_det,
      RAM1_WR_EN_O  => s_ram1_write_en,
      RAM2_WR_EN_O  => s_ram2_write_en,
      RAM3_WR_EN_O  => s_ram3_write_en,
      RAM_ADDRESS_O => s_ram_w_address,
      V_COUNTER_O   => s_v_counter,
      H_RES_O       => s_h_resolution,
      V_RES_O       => s_v_resolution,
      EOF_O         => EOF_O
      );

--------------------
-- READ_LSRAM_INST
--------------------
  READ_LSRAM_INST : READ_LSRAM
    generic map(
      G_DATA_WIDTH    => G_DATA_WIDTH,
      G_ADDRESS_WIDTH => G_ADDRESS_WIDTH
      )
    port map(
      RESETN_I      => RESETN_I,
      SYS_CLK_I     => SYS_CLK_I,
      DATA_VALID_I  => DATA_VALID_I,
      RAM1_DATA_I   => s_ram1_data,
      RAM2_DATA_I   => s_ram2_data,
      RAM3_DATA_I   => s_ram3_data,
      V_COUNTER_I   => s_v_counter,
      H_RES_I       => s_h_resolution,
      V_RES_I       => s_v_resolution,
      RES_DET_I     => s_res_det,
      RAM_RE_EN_O   => s_ram1_read_en,
      RAM_ADDRESS_O => s_ram_r_address,
      DATA_VALID_O  => s_data_valid,
      H_COUNTER_O   => s_read_h_counter,
      V_COUNTER_O   => s_read_v_counter,
      DATA_11_O     => s_data_11,
      DATA_12_O     => s_data_12,
      DATA_13_O     => s_data_13,
      DATA_21_O     => s_data_21,
      DATA_22_O     => s_data_22,
      DATA_23_O     => s_data_23,
      DATA_31_O     => s_data_31,
      DATA_32_O     => s_data_32,
      DATA_33_O     => s_data_33
      );


  --------------------------
-- BAYER_INTERPOLATION_1P_INST
---------------------------
  BAYER_INTERPOLATION_1P_INST : BAYER_FILTER
    generic map(
      G_DATA_WIDTH => G_DATA_WIDTH
      )
    port map(
      RESETN_I     => RESETN_I,
      SYS_CLK_I    => SYS_CLK_I,
      DATA_VALID_I => s_data_valid,
      BAYER_FORMAT => BAYER_FORMAT,
      HC_I         => s_read_h_counter,
      VC_I         => s_read_v_counter,
      H_MAX_I      => s_h_resolution,
      V_MAX_I      => s_v_resolution,
      DATA_11_I    => s_data_11,
      DATA_12_I    => s_data_12,
      DATA_13_I    => s_data_13,
      DATA_21_I    => s_data_21,
      DATA_22_I    => s_data_22,
      DATA_23_I    => s_data_23,
      DATA_31_I    => s_data_31,
      DATA_32_I    => s_data_32,
      DATA_33_I    => s_data_33,
      RGB_VALID_O  => RGB_VALID_O,
      R_O          => R_O,
      G_O          => G_O,
      B_O          => B_O
      );


--------------------
-- RAM1_INST
--------------------
  RAM1_INST : ramDualPort_bayer
    generic map(
      DATA_WIDTH    => G_DATA_WIDTH,
      ADDRESS_WIDTH => G_ADDRESS_WIDTH,
      BUFF_DEPTH    => G_RAM_SIZE
      )
    port map(
      clk    => SYS_CLK_I,
      we_a   => s_ram1_write_en,
      we_b   => s_ram1_read_en,
      addr_a => s_ram_w_address,
      addr_b => s_ram_r_address,
      data_a => DATA_I,
      q_b    => s_ram1_data
      );
--------------------
-- RAM2_INST
--------------------
  RAM2_INST : ramDualPort_bayer
    generic map(
      DATA_WIDTH    => G_DATA_WIDTH,
      ADDRESS_WIDTH => G_ADDRESS_WIDTH,
      BUFF_DEPTH    => G_RAM_SIZE
      )
    port map(
      clk    => SYS_CLK_I,
      we_a   => s_ram2_write_en,
      we_b   => s_ram1_read_en,
      addr_a => s_ram_w_address,
      addr_b => s_ram_r_address,
      data_a => DATA_I,
      q_b    => s_ram2_data
      );

--------------------
-- RAM3_INST
--------------------
  RAM3_INST : ramDualPort_bayer
    generic map(
      DATA_WIDTH    => G_DATA_WIDTH,
      ADDRESS_WIDTH => G_ADDRESS_WIDTH,
      BUFF_DEPTH    => G_RAM_SIZE
      )
    port map(
      clk    => SYS_CLK_I,
      we_a   => s_ram3_write_en,
      we_b   => s_ram1_read_en,
      addr_a => s_ram_w_address,
      addr_b => s_ram_r_address,
      data_a => DATA_I,
      q_b    => s_ram3_data
      );

end Bayer_Interpolation_1p;

-- ********************************************************************/ 
-- Microsemi Corporation Proprietary and Confidential 
-- Copyright 2018 Microsemi Corporation.  All rights reserved.
--
-- ANY USE OR REDISTRIBUTION IN PART OR IN WHOLE MUST BE HANDLED IN 
-- ACCORDANCE WITH THE MICROSEMI LICENSE AGREEMENT AND MUST BE APPROVED 
-- IN ADVANCE IN WRITING.  
--  
-- Description:  This block will convert the data read from LSRAM to RGB format
--
-- Revision Information:
-- Date     Description
-- 07Mar18 Initial Release 
--
-- SVN Revision Information:
-- SVN $Revision: $
-- SVN $Date: $
--
-- Resolved SARs
-- SAR      Date     Who   Description
--
-- Notes: 
--        
-- *********************************************************************/ 

--=================================================================================================
-- Libraries
--=================================================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_SIGNED.all;
use IEEE.NUMERIC_STD.all;

--=================================================================================================
-- BAYER_FILTER entity declaration
--=================================================================================================
entity BAYER_FILTER is
  generic(
-- Generic List
    -- Specifies the data width
    G_DATA_WIDTH : integer range 0 to 12 := 8
    );
  port (
-- Port List
    -- System reset
    RESETN_I : in std_logic;

    -- System clock
    SYS_CLK_I : in std_logic;

    -- Specifies the input data is valid or not
    DATA_VALID_I : in std_logic;

    -- Specifies the bayer format
    BAYER_FORMAT : in std_logic_vector(1 downto 0);

    -- Horizontal count
    HC_I : in std_logic_vector(15 downto 0);

    -- Vertical count
    VC_I : in std_logic_vector(15 downto 0);

    -- Horizontal resolution
    H_MAX_I : in std_logic_vector(15 downto 0);

    -- Vertical resolution
    V_MAX_I : in std_logic_vector(15 downto 0);

    -- Data read from LSRAM, which goes to (1,1) place of 3X3 matrix
    DATA_11_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (1,2) place of 3X3 matrix
    DATA_12_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (1,3) place of 3X3 matrix
    DATA_13_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (2,1) place of 3X3 matrix
    DATA_21_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (2,2) place of 3X3 matrix
    DATA_22_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (2,3) place of 3X3 matrix
    DATA_23_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (3,1) place of 3X3 matrix
    DATA_31_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (3,2) place of 3X3 matrix
    DATA_32_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (3,3) place of 3X3 matrix
    DATA_33_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Specifies the valid RGB data
    RGB_VALID_O : out std_logic;

    -- Output red colour
    R_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Output green colour
    G_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Output Blue colour
    B_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0)
    );
end BAYER_FILTER;

--=================================================================================================
-- Architecture body
--=================================================================================================
architecture BAYER_FILTER of BAYER_FILTER is

--=================================================================================================
-- Component declarations
--=================================================================================================
--NA--

--=================================================================================================
-- Synthesis Attributes
--=================================================================================================
--NA--

--=================================================================================================
-- Function declarations
--=================================================================================================
--NA--

--=================================================================================================
-- Signal declarations
--=================================================================================================                                                                               

  signal s_hc    : std_logic;
  signal s_vc    : std_logic;
  signal s_vc_hc : std_logic_vector(1 downto 0);

  signal s_boundary_hc_vc : std_logic_vector(3 downto 0);
  signal s_r              : unsigned(G_DATA_WIDTH+4 downto 0);
  signal s_g              : unsigned(G_DATA_WIDTH+4 downto 0);
  signal s_b              : unsigned(G_DATA_WIDTH+4 downto 0);

  signal s_data_11 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_12 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_13 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_21 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_22 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_23 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_31 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_32 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_33 : std_logic_vector(G_DATA_WIDTH+4 downto 0);

begin


--=================================================================================================
-- Top level output port assignments
--=================================================================================================
  R_O <= std_logic_vector(s_r(G_DATA_WIDTH-1 downto 0));
  G_O <= std_logic_vector(s_g(G_DATA_WIDTH-1 downto 0));
  B_O <= std_logic_vector(s_b(G_DATA_WIDTH-1 downto 0));


--=================================================================================================
-- GENERATE blocks
--=================================================================================================
--NA--


--=================================================================================================
-- Asynchronous blocks
--=================================================================================================
  s_boundary_hc_vc <= "0000" when (VC_I = 0) else
                      "0001" when (HC_I = 0) else
                      "0010" when (HC_I = H_MAX_I) else
                      "0011" when (VC_I = V_MAX_I - 1) else
                      "0100";


  s_hc <= HC_I(0) when (BAYER_FORMAT = "00" or BAYER_FORMAT = "10") else
          not(HC_I(0));

  s_vc <= VC_I(0) when (BAYER_FORMAT = "00" or BAYER_FORMAT = "01") else
          not(VC_I(0));

  s_vc_hc <= s_vc & s_hc;

  s_data_11 <= "00000" & DATA_11_I;
  s_data_12 <= "00000" & DATA_12_I;
  s_data_13 <= "00000" & DATA_13_I;
  s_data_21 <= "00000" & DATA_21_I;
  s_data_22 <= "00000" & DATA_22_I;
  s_data_23 <= "00000" & DATA_23_I;
  s_data_31 <= "00000" & DATA_31_I;
  s_data_32 <= "00000" & DATA_32_I;
  s_data_33 <= "00000" & DATA_33_I;
--=================================================================================================
-- Synchronous blocks
--=================================================================================================
--------------------------------------------------------------------------
-- Name       : LSRAM_READ_FSM_PROC
-- Description: FSM implements LSRAM READ
--------------------------------------------------------------------------
  LSRAM_READ_FSM_PROC :
  process(SYS_CLK_I, RESETN_I)
  begin
    if (RESETN_I = '0') then
      s_r         <= (others => '0');
      s_g         <= (others => '0');
      s_b         <= (others => '0');
      RGB_VALID_O <= '0';
    elsif rising_edge(SYS_CLK_I) then
      if(DATA_VALID_I = '1') then
        RGB_VALID_O <= '1';
        case s_boundary_hc_vc is

          when "0000" =>
		   if (BAYER_FORMAT = "00" or BAYER_FORMAT = "01") then 
            if(s_hc = '0') then
              s_r <= unsigned(s_data_22);
              s_g <= shift_right(unsigned(s_data_23 + s_data_21), 1);
              s_b <= shift_right(unsigned(s_data_33 + s_data_31), 1);
            else
              s_r <= shift_right(unsigned(s_data_23 + s_data_21), 1);
              s_g <= unsigned(s_data_22);
              s_b <= unsigned(s_data_32);
            end if;
		   elsif (BAYER_FORMAT = "10" or BAYER_FORMAT = "11" ) then 
		    if(s_hc = '0') then
              s_r <= unsigned(s_data_32);
              s_g <= unsigned(s_data_22);
              s_b <= shift_right(unsigned(s_data_21 + s_data_23), 1);
            else
              s_r <= shift_right(unsigned(s_data_31 + s_data_33), 1);
              s_g <=  shift_right(unsigned(s_data_21 + s_data_23),1);
              s_b <= unsigned(s_data_22);
            end if;
		  end if;

          when "0001" =>
		   if (BAYER_FORMAT = "00" or BAYER_FORMAT = "10") then 
            if(s_vc = '0') then
              s_r <= unsigned(s_data_22);
              s_g <= shift_right(unsigned(s_data_23 + s_data_12), 1);
              s_b <= shift_right(unsigned(s_data_33 + s_data_13), 1);
            else
              s_r <= shift_right(unsigned(s_data_12 + s_data_32), 1);
              s_g <= unsigned(s_data_22);
              s_b <= unsigned(s_data_23);
            end if;
		   elsif (BAYER_FORMAT = "01" or BAYER_FORMAT = "11") then 
		    if(s_vc = '0') then
              s_r <= unsigned(s_data_23);
              s_g <= unsigned(s_data_22);
              s_b <= shift_right(unsigned(s_data_12 + s_data_32), 1);
            else
              s_r <= shift_right(unsigned(s_data_13 + s_data_33), 1);
              s_g <= shift_right(unsigned(s_data_12 + s_data_23), 1);
              s_b <= unsigned(s_data_22);
			end if;
		  end if;

          when "0010" =>
		  if (BAYER_FORMAT = "00" or BAYER_FORMAT = "10") then 
            if(s_vc = '1') then
              s_r <= shift_right(unsigned(s_data_11 + s_data_31), 1);
              s_g <= shift_right(unsigned(s_data_12 + s_data_21), 1);
              s_b <= unsigned(s_data_22);
            else
              s_r <= unsigned(s_data_21);
              s_g <= unsigned(s_data_22);
              s_b <= shift_right(unsigned(s_data_32+s_data_12), 1);
            end if;
		  elsif (BAYER_FORMAT = "01" or BAYER_FORMAT = "11") then
            if(s_vc = '1') then
              s_r <= shift_right(unsigned(s_data_12 + s_data_32), 1);
              s_g <= unsigned(s_data_22);
              s_b <= unsigned(s_data_21);
            else
              s_r <= unsigned(s_data_22);
              s_g <= shift_right(unsigned(s_data_21+s_data_12), 1);
              s_b <= shift_right(unsigned(s_data_11+s_data_31), 1);
            end if;	
         end if;			

          when "0011" => 
		   if (BAYER_FORMAT = "00" or BAYER_FORMAT = "01") then 
            if(s_hc = '0') then
              s_r <= unsigned(s_data_12);
              s_g <= unsigned(s_data_22);
              s_b <= shift_right(unsigned(s_data_23 + s_data_21), 1);
            else
              s_r <= shift_right(unsigned(s_data_11 + s_data_13), 1);
              s_g <= shift_right(unsigned(s_data_23 + s_data_21), 1);
              s_b <= unsigned(s_data_22);
            end if;
		   elsif (BAYER_FORMAT = "10" or BAYER_FORMAT = "11" ) then 
		    if(s_hc = '0') then
              s_r <= unsigned(s_data_22);
              s_g <= shift_right(unsigned(s_data_23 + s_data_21), 1);
              s_b <= shift_right(unsigned(s_data_13 + s_data_11), 1);
            else
              s_r <= shift_right(unsigned(s_data_21 + s_data_23), 1);
              s_g <= unsigned(s_data_22);
              s_b <= unsigned(s_data_12);
            end if;
		   end if;
		   

          when "0100" =>
            if(s_vc_hc = "11") then
              s_r <= shift_right(unsigned(s_data_11 + s_data_13 + s_data_31 + s_data_33), 2);
              s_g <= shift_right(unsigned(s_data_12 + s_data_21 + s_data_23 + s_data_32), 2);
              s_b <= unsigned(s_data_22);
            elsif(s_vc_hc = "10") then
              s_r <= shift_right(unsigned(s_data_12 + s_data_32), 1);
                                        --s_r <= DATA_12_I + DATA_32_I;                                         
              s_g <= unsigned(s_data_22);
              s_b <= shift_right(unsigned(s_data_21 + s_data_23), 1);
            elsif(s_vc_hc = "01") then
              s_r <= shift_right(unsigned(s_data_21 + s_data_23), 1);
              s_g <= unsigned(s_data_22);
              s_b <= shift_right(unsigned(s_data_12 + s_data_32), 1);
            else
              s_r <= unsigned(s_data_22);
              s_g <= shift_right(unsigned(s_data_12 + s_data_21 + s_data_23 + s_data_32), 2);
              s_b <= shift_right(unsigned(s_data_11 + s_data_13 + s_data_31 + s_data_33), 2);
            end if;

          when others =>
            s_r         <= (others => '0');
            s_g         <= (others => '0');
            s_b         <= (others => '0');
            RGB_VALID_O <= '0';

        end case;

      else
        s_r         <= (others => '0');
        s_g         <= (others => '0');
        s_b         <= (others => '0');
        RGB_VALID_O <= '0';
      end if;
    end if;
  end process;

--=================================================================================================
-- Component Instantiations
--=================================================================================================
  --NA--

end BAYER_FILTER;

--=================================================================================================
-- Libraries
--=================================================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_SIGNED.all;
use IEEE.NUMERIC_STD.all;

--=================================================================================================
-- WRITE_LSRAM entity declaration
--=================================================================================================
entity WRITE_LSRAM is
  generic(
-- Generic List
    -- Specifies the ram address bit width
    G_ADDRESS_WIDTH : integer range 0 to 32 := 16
    );
  port (
-- Port List
    -- System reset
    RESETN_I : in std_logic;

    -- System clock
    SYS_CLK_I : in std_logic;

    -- Specifies the input data is valid or not
    DATA_VALID_I : in std_logic;

    -- Specifies the end of the frame
    EOF_I : in std_logic;

    -- Resoluion detected goes high after resolution detection
    RES_DET_O : out std_logic;

    -- Specifies the write enable signal for RAM1
    RAM1_WR_EN_O : out std_logic;

    -- Specifies the write enable signal for RAM2
    RAM2_WR_EN_O : out std_logic;

    -- Specifies the write enable signal for RAM3
    RAM3_WR_EN_O : out std_logic;

    -- Specifies the RAM address
    RAM_ADDRESS_O : out std_logic_vector(G_ADDRESS_WIDTH-1 downto 0);

    -- Specifies the vertical counter value
    V_COUNTER_O : out std_logic_vector(15 downto 0);

    -- Specifies the horizontal resolution value
    H_RES_O : out std_logic_vector(15 downto 0);

    -- Specifies the vertical resolution value
    V_RES_O : out std_logic_vector(15 downto 0);

    -- Specifies the end of the frame
    EOF_O : out std_logic
    );
end WRITE_LSRAM;

--=================================================================================================
-- Architecture body
--=================================================================================================
architecture WRITE_LSRAM of WRITE_LSRAM is

--=================================================================================================
-- Component declarations
--=================================================================================================
--NA--

--=================================================================================================
-- Synthesis Attributes
--=================================================================================================
--NA--

--=================================================================================================
-- Function declarations
--=================================================================================================
--NA--

--=================================================================================================
-- Signal declarations
--=================================================================================================                                                                               

  signal s_ram_address : std_logic_vector(G_ADDRESS_WIDTH-1 downto 0);
  signal s_ram_counter : std_logic_vector(1 downto 0);
  signal s_eof_counter : std_logic_vector(1 downto 0);



  signal s_v_counter : std_logic_vector(15 downto 0);
  signal s_h_res     : std_logic_vector(15 downto 0);
  signal s_v_res     : std_logic_vector(15 downto 0);


  signal s_data_valid_dly1 : std_logic;
  signal s_data_valid_dly2 : std_logic;
  signal s_data_valid_fe   : std_logic;
  signal s_data_valid_re   : std_logic;
  signal s_eof_dly1        : std_logic;
  signal s_eof_dly2        : std_logic;
  signal s_eof_re          : std_logic;
  signal s_eof_fe          : std_logic;
  signal s_v_res_detect    : std_logic;
  signal s_frist_dv_re     : std_logic;
  signal s_frist_dv_fe     : std_logic;
  signal s_dv_high         : std_logic;


begin


--=================================================================================================
-- Top level output port assignments
--=================================================================================================
  V_COUNTER_O   <= s_v_counter;
  H_RES_O       <= s_h_res - '1';
  RES_DET_O     <= s_v_res_detect;
  RAM1_WR_EN_O  <= DATA_VALID_I when (s_ram_counter = 0) else '0';
  RAM2_WR_EN_O  <= DATA_VALID_I when (s_ram_counter = 1) else '0';
  RAM3_WR_EN_O  <= DATA_VALID_I when (s_ram_counter = 2) else '0';
  RAM_ADDRESS_O <= s_ram_address;
--=================================================================================================
-- GENERATE blocks
--=================================================================================================
--NA--


--=================================================================================================
-- Asynchronous blocks
--=================================================================================================

  s_data_valid_fe <= s_data_valid_dly2 and not(s_data_valid_dly1);
  s_data_valid_re <= s_data_valid_dly1 and not(s_data_valid_dly2);
  s_eof_re        <= s_eof_dly1 and not(s_eof_dly2);
  s_eof_fe        <= s_eof_dly2 and not(s_eof_dly1);
  s_dv_high       <= s_frist_dv_re and not(s_frist_dv_fe);

--=================================================================================================
-- Synchronous blocks
--=================================================================================================
--------------------------------------------------------------------------
-- Name       : DLY_PROC
-- Description: Generates delayed version of signals
--------------------------------------------------------------------------
  DLY_PROC : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_data_valid_dly1 <= '0';
      s_data_valid_dly2 <= '0';
      s_eof_dly1        <= '0';
      s_eof_dly2        <= '0';
    elsif(rising_edge(SYS_CLK_I))then
      s_data_valid_dly1 <= DATA_VALID_I;
      s_data_valid_dly2 <= s_data_valid_dly1;
      s_eof_dly1        <= EOF_I;
      s_eof_dly2        <= s_eof_dly1;
    end if;
  end process;

--------------------------------------------------------------------------
-- Name       : RES_DET
-- Description: Generates signals to detect resolution
--------------------------------------------------------------------------
  RES_DET : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_eof_counter  <= (others => '0');
      s_v_res_detect <= '0';
      s_frist_dv_re  <= '0';
      s_frist_dv_fe  <= '0';
      s_h_res        <= (others => '0');
      s_v_res        <= (others => '0');
      V_RES_O        <= (others => '0');
      EOF_O          <= '0';
    elsif(rising_edge(SYS_CLK_I))then
      if(s_data_valid_re = '1') then
        s_frist_dv_re <= '1';
      end if;
      if(s_data_valid_fe = '1') then
        s_frist_dv_fe <= '1';
      end if;
      if(s_dv_high = '1') then
        s_h_res <= s_h_res + '1';
      end if;
      if(s_eof_counter = "10") then
        s_v_res_detect <= '1';
        V_RES_O        <= s_v_res + 1;
        EOF_O          <= EOF_I;
      elsif(s_eof_re = '1') then
        s_eof_counter <= s_eof_counter + '1';
        s_v_res       <= s_v_counter - '1';
      end if;
    end if;
  end process;

--------------------------------------------------------------------------
-- Name       : RAM_ADDR_GEN
-- Description: Generates the RAM address 
--------------------------------------------------------------------------
  RAM_ADDR_GEN : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_ram_address <= (others => '0');
    elsif(rising_edge(SYS_CLK_I))then
      if(DATA_VALID_I = '1')then
        s_ram_address <= s_ram_address + 1;
      else
        s_ram_address <= (others => '0');
      end if;
    end if;
  end process;

  --------------------------------------------------------------------------
-- Name       : RAM_COUNT_GEN
-- Description: Generates the RAM count 
--------------------------------------------------------------------------
  RAM_COUNT_GEN : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_ram_counter <= (others => '0');
    elsif(rising_edge(SYS_CLK_I))then
      if(s_data_valid_fe = '1')then
        if(s_ram_counter = 2) then
          s_ram_counter <= (others => '0');
        else
          s_ram_counter <= s_ram_counter + 1;
        end if;
      else
        s_ram_counter <= s_ram_counter;
      end if;
    end if;
  end process;

--------------------------------------------------------------------------
-- Name       : H_V_COUNT_GEN
-- Description: Generates the horizontal and vertical counter value 
--------------------------------------------------------------------------
  H_V_COUNT_GEN : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_v_counter <= (others => '0');
    elsif(rising_edge(SYS_CLK_I))then
      if(s_eof_fe = '1') then
        s_v_counter <= (others => '0');
      else
        if(s_data_valid_fe = '1') then
          s_v_counter <= s_v_counter + 1;
        end if;
      end if;
    end if;
  end process;

--=================================================================================================
-- Component Instantiations
--=================================================================================================
  --NA--

end WRITE_LSRAM;


--=================================================================================================
-- Libraries
--=================================================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_SIGNED.all;
use IEEE.NUMERIC_STD.all;

--=================================================================================================
-- READ_LSRAM entity declaration
--=================================================================================================
entity READ_LSRAM is
  generic(
-- Generic List
    -- Specifies the data width
    G_DATA_WIDTH : integer range 0 to 12 := 8;

    -- Specifies the ram address bit width
    G_ADDRESS_WIDTH : integer range 0 to 32 := 16
    );
  port (
-- Port List
    -- System reset
    RESETN_I : in std_logic;

    -- System clock
    SYS_CLK_I : in std_logic;

    -- Specifies the input data is valid or not
    DATA_VALID_I : in std_logic;

    -- Data input from RAM1
    RAM1_DATA_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data input from RAM2
    RAM2_DATA_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data input from RAM3
    RAM3_DATA_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Specifies the vertical counter value
    V_COUNTER_I : in std_logic_vector(15 downto 0);

    -- Specifies the horizontal resolution value
    H_RES_I : in std_logic_vector(15 downto 0);

    -- Specifies the vertical resolution value
    V_RES_I : in std_logic_vector(15 downto 0);

    -- Resolution detected - high after detection
    RES_DET_I : in std_logic;

    -- Specifies the read enable signal for RAM1
    RAM_RE_EN_O : out std_logic;

    -- Specifies the RAM address
    RAM_ADDRESS_O : out std_logic_vector(G_ADDRESS_WIDTH-1 downto 0);

    -- Data valid output signal
    DATA_VALID_O : out std_logic;

    -- Specifies the horizontal counter value
    H_COUNTER_O : out std_logic_vector(15 downto 0);

    -- Specifies the vertical counter value
    V_COUNTER_O : out std_logic_vector(15 downto 0);

    -- -- 3x3 Matrix output
    -- 1st row 1st column
    DATA_11_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 1st row 2nd column
    DATA_12_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 1st row 3rd column
    DATA_13_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 2nd row 1st column
    DATA_21_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 2nd row 2nd column
    DATA_22_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 2nd row 3rd column
    DATA_23_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 3rd row 1st column
    DATA_31_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 3rd row 2nd column
    DATA_32_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 3rd row 3rd column
    DATA_33_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0)
    );
end READ_LSRAM;

--=================================================================================================
-- Architecture body
--=================================================================================================
architecture READ_LSRAM of READ_LSRAM is

--=================================================================================================
-- Component declarations
--=================================================================================================
--NA--

--=================================================================================================
-- Synthesis Attributes
--=================================================================================================
--NA--

--=================================================================================================
-- Function declarations
--=================================================================================================
--NA--

--=================================================================================================
-- Signal declarations
--=================================================================================================                                                                               
  type FSM_STATE is (IDLE,
                     FIRST_LINE,
                     MID_RANGE,
					 WAIT_state,
                     LAST_LINE);
  signal s_state : FSM_STATE;

  signal s_data_valid_dly1    : std_logic;
  signal s_data_valid_dly2    : std_logic;
  signal s_data_valid_re      : std_logic;
  signal s_data_valid_fe      : std_logic;
  signal s_data_valid_fe_dly  : std_logic;
  signal s_data_valid_fe_dly2 : std_logic;
  signal s_data_valid_o       : std_logic;
  signal s_data_valid_o_dly   : std_logic;
  signal s_data_valid_o_dly2  : std_logic;
  signal s_data_valid_o_dly3  : std_logic;
  signal s_last_pixel         : std_logic;
  signal s_last_pixel_dly     : std_logic;
  signal s_first_fe    		  : std_logic;
  signal s_second_re   		  : std_logic;
  signal s_dv_low      		  : std_logic;

  signal s_mod3_counter : std_logic_vector(1 downto 0);

  signal s_h_counter      		: std_logic_vector(15 downto 0);
  signal s_h_counter_dly1 		: std_logic_vector(15 downto 0);
  signal s_h_counter_dly2 		: std_logic_vector(15 downto 0);
  signal s_h_counter_dly3 		: std_logic_vector(15 downto 0);
  signal s_v_counter      		: std_logic_vector(15 downto 0);
  signal s_v_counter_dly1 		: std_logic_vector(15 downto 0);
  signal s_v_counter_dly2 		: std_logic_vector(15 downto 0);
  signal s_v_counter_dly3 		: std_logic_vector(15 downto 0);
  signal s_h_res          		: std_logic_vector(15 downto 0);
  signal s_dv_blanking_counter 	: std_logic_vector(15 downto 0);
  signal s_l_dv_count 			: std_logic_vector(15 downto 0);
  signal s_wait_counter 		: std_logic_vector(15 downto 0);

  signal s_shiftreg1 : std_logic_vector((G_DATA_WIDTH*3)-1 downto 0);
  signal s_shiftreg2 : std_logic_vector((G_DATA_WIDTH*3)-1 downto 0);
  signal s_shiftreg3 : std_logic_vector((G_DATA_WIDTH*3)-1 downto 0);
begin

--=================================================================================================
-- Top level output port assignments
--=================================================================================================
  DATA_VALID_O  <= s_data_valid_o_dly3;
  RAM_ADDRESS_O <= s_h_counter;
  H_COUNTER_O   <= s_h_counter_dly3;
  V_COUNTER_O   <= s_v_counter_dly3;
  RAM_RE_EN_O   <= not(s_data_valid_o);

  DATA_11_O <= s_shiftreg2((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "00" else
               s_shiftreg3((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "01" else
               s_shiftreg1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "10" else
               (others => '0');

  DATA_12_O <= s_shiftreg2((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "00" else
               s_shiftreg3((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "01" else
               s_shiftreg1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "10" else
               (others => '0');

  DATA_13_O <= s_shiftreg2(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "00" else
               s_shiftreg3(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "01" else
               s_shiftreg1(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "10" else
               (others => '0');

  DATA_21_O <= s_shiftreg3((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "00" else
               s_shiftreg1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "01" else
               s_shiftreg2((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "10" else
               (others => '0');

  DATA_22_O <= s_shiftreg3((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "00" else
               s_shiftreg1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "01" else
               s_shiftreg2((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "10" else
               (others => '0');

  DATA_23_O <= s_shiftreg3(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "00" else
               s_shiftreg1(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "01" else
               s_shiftreg2(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "10" else
               (others => '0');

  DATA_31_O <= s_shiftreg1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "00" else
               s_shiftreg2((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "01" else
               s_shiftreg3((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "10" else
               (others => '0');

  DATA_32_O <= s_shiftreg1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "00" else
               s_shiftreg2((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "01" else
               s_shiftreg3((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "10" else
               (others => '0');

  DATA_33_O <= s_shiftreg1(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "00" else
               s_shiftreg2(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "01" else
               s_shiftreg3(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "10" else
               (others => '0');
--=================================================================================================
-- GENERATE blocks
--=================================================================================================
--NA--
--=================================================================================================
-- Asynchronous blocks
--=================================================================================================

  s_data_valid_fe <= s_data_valid_dly2 and not(s_data_valid_dly1);
  s_data_valid_re <= s_data_valid_dly1 and not(s_data_valid_dly2);
  s_h_res         <= H_RES_I;
  s_dv_low		  <= s_first_fe and not(s_second_re);
  s_l_dv_count    <= s_dv_blanking_counter - 4;

--=================================================================================================
-- Synchronous blocks
--=================================================================================================

--------------------------------------------------------------------------
-- Name       : DLY_PROC
-- Description: Generates delayed version of signals
--------------------------------------------------------------------------
  DLY_PROC : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_data_valid_dly1    <= '0';
      s_data_valid_dly2    <= '0';
      s_data_valid_o_dly   <= '0';
      s_data_valid_o_dly2  <= '0';
      s_data_valid_fe_dly  <= '0';
      s_data_valid_fe_dly2 <= '0';
      s_last_pixel_dly     <= '0';
      s_h_counter_dly1     <= (others => '0');
      s_h_counter_dly2     <= (others => '0');
      s_h_counter_dly3     <= (others => '0');
      s_v_counter_dly1     <= (others => '0');
      s_v_counter_dly2     <= (others => '0');
      s_v_counter_dly3     <= (others => '0');
    elsif(rising_edge(SYS_CLK_I))then
      s_data_valid_dly1    <= DATA_VALID_I;
      s_data_valid_dly2    <= s_data_valid_dly1;
      s_data_valid_o_dly   <= s_data_valid_o;
      s_data_valid_o_dly2  <= s_data_valid_o_dly;
      s_data_valid_o_dly3  <= s_data_valid_o_dly2;
      s_data_valid_fe_dly  <= s_data_valid_fe;
      s_data_valid_fe_dly2 <= s_data_valid_fe_dly;
      s_h_counter_dly1     <= s_h_counter;
      s_h_counter_dly2     <= s_h_counter_dly1;
      s_h_counter_dly3     <= s_h_counter_dly2;
      s_v_counter_dly1     <= s_v_counter;
      s_v_counter_dly2     <= s_v_counter_dly1;
      s_v_counter_dly3     <= s_v_counter_dly2;
      s_last_pixel_dly     <= s_last_pixel;
    end if;
  end process;

--------------------------------------------------------------------------
-- Name       : SHIFT_REGISTER_PROC
-- Description: stores the RAM data in shift register
--------------------------------------------------------------------------
  SHIFT_REGISTER_PROC : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_shiftreg1 <= (others => '0');
      s_shiftreg2 <= (others => '0');
      s_shiftreg3 <= (others => '0');
    elsif(rising_edge(SYS_CLK_I))then
      if(s_data_valid_o_dly = '1' or s_data_valid_fe_dly = '1' or s_last_pixel_dly = '1') then
        s_shiftreg1(G_DATA_WIDTH-1 downto 0) <= RAM1_DATA_I;
        s_shiftreg1(3*G_DATA_WIDTH-1 downto G_DATA_WIDTH)
          <= s_shiftreg1(2*G_DATA_WIDTH-1 downto 0);
        s_shiftreg2(G_DATA_WIDTH-1 downto 0) <= RAM2_DATA_I;
        s_shiftreg2(3*G_DATA_WIDTH-1 downto G_DATA_WIDTH)
          <= s_shiftreg2(2*G_DATA_WIDTH-1 downto 0);
        s_shiftreg3(G_DATA_WIDTH-1 downto 0) <= RAM3_DATA_I;
        s_shiftreg3(3*G_DATA_WIDTH-1 downto G_DATA_WIDTH)
          <= s_shiftreg3(2*G_DATA_WIDTH-1 downto 0);
      else
        s_shiftreg1 <= (others => '0');
        s_shiftreg2 <= (others => '0');
        s_shiftreg3 <= (others => '0');
      end if;
    end if;
  end process;

--------------------------------------------------------------------------
-- Name       : PIXEL_SELECTION
-- Description: Generates the counter to specify RAM to read
--------------------------------------------------------------------------
  PIXEL_SELECTION : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_mod3_counter <= (others => '0');
    elsif(rising_edge(SYS_CLK_I))then
      if(s_data_valid_fe_dly2 = '1')then
        if(s_mod3_counter = 2) then
          s_mod3_counter <= (others => '0');
        else
          s_mod3_counter <= s_mod3_counter + 1;
        end if;
      else
        s_mod3_counter <= s_mod3_counter;
      end if;
    end if;
  end process;
  
  --------------------------------------------------------------------------
-- Name       : Line Valid low gap calculation 
-- Description: This will calculate the data valid line gap
--------------------------------------------------------------------------
Line_Gap : process (RESETN_I, SYS_CLK_I)
 begin
    if(RESETN_I = '0')then
		s_dv_blanking_counter <= (others => '0');
		s_first_fe <= '0';
		s_second_re <= '0';
    elsif(rising_edge(SYS_CLK_I))then
		if(s_data_valid_fe = '1') then
			s_first_fe <= '1';
		end if;
		if(s_first_fe = '1') then 
			if(s_data_valid_re = '1') then 
				s_second_re <= '1';                
			end if;
		end if;
		if (s_dv_low = '1') then 
			s_dv_blanking_counter <= s_dv_blanking_counter + '1';
		end if;
	end if;		
 end process;

--------------------------------------------------------------------------
-- Name       : LSRAM_READ_FSM_PROC
-- Description: FSM implements LSRAM READ
--------------------------------------------------------------------------
  LSRAM_READ_FSM_PROC :
  process(SYS_CLK_I, RESETN_I)
  begin
    if (RESETN_I = '0') then
      s_state        <= IDLE;
      s_data_valid_o <= '0';
	  s_wait_counter <= (others => '0');
    elsif rising_edge(SYS_CLK_I) then
      case s_state is
--------------------
-- IDLE state
--------------------
        when IDLE =>
          s_data_valid_o <= '0';
          s_last_pixel   <= '0';
		  s_wait_counter <= (others => '0');
          if(s_data_valid_re = '1' and RES_DET_I = '1') then
            s_state <= FIRST_LINE;
          else
            s_state <= IDLE;
          end if;
--------------------
-- FIRST_LINE state
--------------------
        when FIRST_LINE =>
          if(s_data_valid_fe = '1') then
            s_state <= MID_RANGE;
          else
            s_state <= FIRST_LINE;
          end if;
--------------------
-- MID_RANGE state
--------------------
        when MID_RANGE =>
          if(V_COUNTER_I >= V_RES_I) then
            s_state <= WAIT_state;
          else
            s_state <= MID_RANGE;
          end if;
          s_data_valid_o <= DATA_VALID_I;
--------------------
-- WAIT_state
--------------------
        when WAIT_state =>
			if(s_data_valid_o = '0') then
				s_wait_counter <= s_wait_counter + '1';
			end if;
			if(s_wait_counter = s_l_dv_count) then 
				s_state <= LAST_LINE;
            else
            s_state <= WAIT_state;
			end if;
           s_data_valid_o <= '0';
--------------------
-- LAST_LINE state
--------------------
        when LAST_LINE => 
            s_data_valid_o <= '1';
          if(s_h_counter = s_h_res) then
            s_state        <= IDLE;
            s_data_valid_o <= '0';
            s_last_pixel   <= '1';
          else
            s_state <= LAST_LINE;
          end if;
--------------------
-- OTHERS state
--------------------
        when others =>
          s_state        <= IDLE;
          s_data_valid_o <= '0';
          s_last_pixel   <= '0';
      end case;
    end if;
  end process;

--------------------------------------------------------------------------
-- Name       : H_V_COUNT_GEN
-- Description: Generates the horizontal and vertical counter value 
--------------------------------------------------------------------------
  H_V_COUNT_GEN : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_h_counter <= (others => '0');
      s_v_counter <= (others => '0');
    elsif(rising_edge(SYS_CLK_I))then
      if(s_state = IDLE) then
        s_h_counter <= (others => '0');
        s_v_counter <= (others => '0');
      elsif(s_state = MID_RANGE or s_state = LAST_LINE) then
        if(s_data_valid_o = '1') then
          s_h_counter <= s_h_counter + '1';
        end if;
        if(s_data_valid_fe = '1') then
          s_v_counter <= s_v_counter + '1';
          s_h_counter <= (others => '0');
        end if;
      end if;
    end if;
  end process;

--=================================================================================================
-- Component Instantiations
--=================================================================================================
  --NA--

end READ_LSRAM;

-- ****************************************************************************
--
--    File Name    : ramDualPort_bayer.vhd 

--    Description  : This module implements dual port ram .

-- Targeted device : Microsemi-SoC                     
-- Author          : India Solutions Team

-- SVN Revision Information:
-- SVN $Revision: TBD
-- SVN $Date: TBD
--
--
--
-- COPYRIGHT 2018 BY MICROSEMI 
-- THE INFORMATION CONTAINED IN THIS DOCUMENT IS SUBJECT TO LICENSING RESTRICTIONS 
-- FROM MICROSEMI CORP.  IF YOU ARE NOT IN POSSESSION OF WRITTEN AUTHORIZATION FROM 
-- MICROSEMI FOR USE OF THIS FILE, THEN THE FILE SHOULD BE IMMEDIATELY DESTROYED AND 
-- NO BACK-UP OF THE FILE SHOULD BE MADE. 
--
--
-- **************************************************************************** 

library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;


entity ramDualPort_bayer is
  generic (DATA_WIDTH    : integer := 24;
           ADDRESS_WIDTH : integer := 11;
           BUFF_DEPTH    : integer := 1280
           );
  port(
    --Inputs                                                                                                            
    clk    : in std_logic;
    we_a   : in std_logic;
    we_b   : in std_logic;
    addr_a : in std_logic_vector ((ADDRESS_WIDTH -1) downto 0);
    addr_b : in std_logic_vector ((ADDRESS_WIDTH -1) downto 0);
    data_a : in std_logic_vector ((DATA_WIDTH -1) downto 0);

    --Outputs
    q_b : out std_logic_vector ((DATA_WIDTH -1) downto 0)
    );
end ramDualPort_bayer;

architecture rtl of ramDualPort_bayer is

--Declare the RAM variable
  type t_ram_reg is array((BUFF_DEPTH-1) downto 0) of std_logic_vector ((DATA_WIDTH -1) downto 0);
  signal ram : t_ram_reg;

  attribute syn_ramstyle        : string;
  attribute syn_ramstyle of ram : signal is "lsram";

  signal q_b_reg : std_logic_vector ((DATA_WIDTH -1) downto 0);

begin

  q_b <= q_b_reg;

--*****************************************************************************************************************************
--********************************Process to write in to RAM array*************************************************************
--*****************************************************************************************************************************
  p_WrRam : process(clk)
  begin
    if rising_edge(clk) then
      if (we_a = '1') then
        if (conv_integer(addr_a) <= (BUFF_DEPTH-1)) then
          ram (conv_integer(addr_a)) <= data_a;
        else
          null;
        end if;
      end if;
    end if;
  end process p_WrRam;

--******************************************************************************************************************************
--********************************Process to read from RAM array****************************************************************
--******************************************************************************************************************************
  p_RdRam : process(clk)
  begin
    if rising_edge(clk) then
      if (we_b = '1') then
        null;
      else
        if (conv_integer(addr_b) <= (BUFF_DEPTH-1)) then
          q_b_reg <= ram (conv_integer(addr_b));
        else
          q_b_reg <= (others => '0');
        end if;
      end if;
    end if;
  end process p_RdRam;

end rtl;
---- ********************************************************************/ 
-- Microsemi Corporation Proprietary and Confidential 
-- Copyright 2018 Microsemi Corporation.  All rights reserved.
--
-- ANY USE OR REDISTRIBUTION IN PART OR IN WHOLE MUST BE HANDLED IN 
-- ACCORDANCE WITH THE MICROSEMI LICENSE AGREEMENT AND MUST BE APPROVED 
-- IN ADVANCE IN WRITING.  
--  
-- Description:  Writes data into LSRAM
--
-- Revision Information:
-- Date     Description
-- 07Mar18 Initial Release 
--
-- SVN Revision Information:
-- SVN $Revision: $
-- SVN $Date: $
--
-- Resolved SARs
-- SAR      Date     Who   Description
--
-- Notes: 
--        
-- *********************************************************************/ 

--=================================================================================================
-- Libraries
--=================================================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_SIGNED.all;
use IEEE.NUMERIC_STD.all;

--=================================================================================================
-- Bayer_Interpolation entity declaration
--=================================================================================================
entity Bayer_Interpolation_4k is
  generic(
-- Generic List
    -- Specifies the data width
    G_DATA_WIDTH : integer range 0 to 12 := 10;

    -- Specifies the ram size
    G_RAM_SIZE : integer range 0 to 4096 := 4096
    );
  port (
-- Port List
    -- System reset
    RESETN_I : in std_logic;

    -- System clock
    SYS_CLK_I : in std_logic;

    -- Specifies the input data is valid or not
    DATA_VALID_I : in std_logic;

    -- Specifies the bayer format
    BAYER_FORMAT : in std_logic_vector(1 downto 0);

    -- Specifies the end of the frame
    EOF_I : in std_logic;

    -- Data input
    DATA_I : in std_logic_vector(4*G_DATA_WIDTH-1 downto 0);

    -- Specifies the valid RGB data
    RGB_VALID_O : out std_logic;

    -- Output red colour of first pixel
    R_O : out std_logic_vector(4*G_DATA_WIDTH-1 downto 0);

    -- Output green colour of first pixel
    G_O : out std_logic_vector(4*G_DATA_WIDTH-1 downto 0);

    -- Output Blue colour of first pixel
    B_O : out std_logic_vector(4*G_DATA_WIDTH-1 downto 0);

    -- Specifies the end of the frame
    EOF_O : out std_logic
    );
end Bayer_Interpolation_4k;
--=================================================================================================
-- Architecture body
--=================================================================================================
architecture Bayer_Interpolation_4k of Bayer_Interpolation_4k is

--=================================================================================================
-- Component declarations
--=================================================================================================
  component WRITE_LSRAM_4k
    generic(
      G_ADDRESS_WIDTH : integer range 0 to 32 := 16
      );
    port (
      RESETN_I      : in  std_logic;
      SYS_CLK_I     : in  std_logic;
      DATA_VALID_I  : in  std_logic;
      EOF_I         : in  std_logic;
      RES_DET_O     : out std_logic;
      RAM1_WR_EN_O  : out std_logic;
      RAM2_WR_EN_O  : out std_logic;
      RAM3_WR_EN_O  : out std_logic;
      RAM_ADDRESS_O : out std_logic_vector(G_ADDRESS_WIDTH-1 downto 0);
      V_COUNTER_O   : out std_logic_vector(15 downto 0);
      H_RES_O       : out std_logic_vector(15 downto 0);
      V_RES_O       : out std_logic_vector(15 downto 0);
      EOF_O         : out std_logic
      );
  end component;

  component READ_LSRAM_4k
    generic(
      G_DATA_WIDTH    : integer range 0 to 12 := 8;
      G_ADDRESS_WIDTH : integer range 0 to 32 := 16
      );
    port (
      RESETN_I      : in  std_logic;
      SYS_CLK_I     : in  std_logic;
      DATA_VALID_I  : in  std_logic;
      RAM1_DATA_I   : in  std_logic_vector(4*G_DATA_WIDTH-1 downto 0);
      RAM2_DATA_I   : in  std_logic_vector(4*G_DATA_WIDTH-1 downto 0);
      RAM3_DATA_I   : in  std_logic_vector(4*G_DATA_WIDTH-1 downto 0);
      V_COUNTER_I   : in  std_logic_vector(15 downto 0);
      H_RES_I       : in  std_logic_vector(15 downto 0);
      V_RES_I       : in  std_logic_vector(15 downto 0);
      RES_DET_I     : in  std_logic;
      RAM_RE_EN_O   : out std_logic;
      RAM_ADDRESS_O : out std_logic_vector(G_ADDRESS_WIDTH-1 downto 0);
      DATA_VALID_O  : out std_logic;
      H_COUNTER_O   : out std_logic_vector(15 downto 0);
      V_COUNTER_O   : out std_logic_vector(15 downto 0);
      DATA1_11_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA1_12_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA1_13_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA1_21_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA1_22_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA1_23_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA1_31_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA1_32_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA1_33_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA2_11_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA2_12_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA2_13_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA2_21_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA2_22_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA2_23_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA2_31_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA2_32_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA2_33_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA3_11_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA3_12_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA3_13_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA3_21_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA3_22_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA3_23_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA3_31_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA3_32_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA3_33_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA4_11_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA4_12_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA4_13_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA4_21_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA4_22_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA4_23_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA4_31_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA4_32_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA4_33_O    : out std_logic_vector(G_DATA_WIDTH-1 downto 0)
      );
  end component;

  component BAYER_FILTER_4k
    generic(
      G_DATA_WIDTH   : integer range 0 to 12 := 8;
      G_BAYER_NUMBER : integer range 0 to 3  := 0
      );
    port (
      RESETN_I     : in  std_logic;
      SYS_CLK_I    : in  std_logic;
      DATA_VALID_I : in  std_logic;
      BAYER_FORMAT : in  std_logic_vector(1 downto 0);
      HC_I         : in  std_logic_vector(15 downto 0);
      VC_I         : in  std_logic_vector(15 downto 0);
      H_MAX_I      : in  std_logic_vector(15 downto 0);
      V_MAX_I      : in  std_logic_vector(15 downto 0);
      DATA_11_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_12_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_13_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_21_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_22_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_23_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_31_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_32_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      DATA_33_I    : in  std_logic_vector(G_DATA_WIDTH-1 downto 0);
      RGB_VALID_O  : out std_logic;
      R_O          : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      G_O          : out std_logic_vector(G_DATA_WIDTH-1 downto 0);
      B_O          : out std_logic_vector(G_DATA_WIDTH-1 downto 0)
      );
  end component;

  component ramDualPort_bayer_4k
    generic(
      DATA_WIDTH    : integer := 8;
      ADDRESS_WIDTH : integer := 11;
      BUFF_DEPTH    : integer := 4096
      );
    port(
      clk    : in  std_logic;
      we_a   : in  std_logic;
      we_b   : in  std_logic;
      addr_a : in  std_logic_vector((ADDRESS_WIDTH -1) downto 0);
      addr_b : in  std_logic_vector((ADDRESS_WIDTH -1) downto 0);
      data_a : in  std_logic_vector((DATA_WIDTH -1) downto 0);
      q_b    : out std_logic_vector((DATA_WIDTH -1) downto 0)
      );
  end component;
--=================================================================================================
-- Synthesis Attributes
--=================================================================================================
--NA--

--=================================================================================================
-- Function declarations
--=================================================================================================
--NA--

--=================================================================================================
-- Signal declarations
--=================================================================================================     
  constant G_ADDRESS_WIDTH : integer := 16;
  signal s_ram1_write_en   : std_logic;
  signal s_ram2_write_en   : std_logic;
  signal s_ram3_write_en   : std_logic;
  signal s_ram1_read_en    : std_logic;
  signal s_data_valid      : std_logic;
  signal s_res_det         : std_logic;

  signal s_ram_w_address : std_logic_vector(G_ADDRESS_WIDTH-1 downto 0);
  signal s_ram_r_address : std_logic_vector(G_ADDRESS_WIDTH-1 downto 0);

  signal s_data_in_align  : std_logic_vector(4*G_DATA_WIDTH-1 downto 0);
  signal s_ram1_data      : std_logic_vector(4*G_DATA_WIDTH-1 downto 0);
  signal s_ram2_data      : std_logic_vector(4*G_DATA_WIDTH-1 downto 0);
  signal s_ram3_data      : std_logic_vector(4*G_DATA_WIDTH-1 downto 0);
  signal s_v_counter      : std_logic_vector(15 downto 0);
  signal s_read_h_counter : std_logic_vector(15 downto 0);
  signal s_read_v_counter : std_logic_vector(15 downto 0);
  signal s_h_resolution   : std_logic_vector(15 downto 0);
  signal s_v_resolution   : std_logic_vector(15 downto 0);

  signal s_data1_11 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data1_12 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data1_13 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data1_21 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data1_22 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data1_23 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data1_31 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data1_32 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data1_33 : std_logic_vector(G_DATA_WIDTH-1 downto 0);

  signal s_data2_11 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data2_12 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data2_13 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data2_21 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data2_22 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data2_23 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data2_31 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data2_32 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data2_33 : std_logic_vector(G_DATA_WIDTH-1 downto 0);

  signal s_data3_11 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data3_12 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data3_13 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data3_21 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data3_22 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data3_23 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data3_31 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data3_32 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data3_33 : std_logic_vector(G_DATA_WIDTH-1 downto 0);

  signal s_data4_11 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data4_12 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data4_13 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data4_21 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data4_22 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data4_23 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data4_31 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data4_32 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_data4_33 : std_logic_vector(G_DATA_WIDTH-1 downto 0);

  signal s_r1 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_r2 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_r3 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_r4 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_g1 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_g2 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_g3 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_g4 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_b1 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_b2 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_b3 : std_logic_vector(G_DATA_WIDTH-1 downto 0);
  signal s_b4 : std_logic_vector(G_DATA_WIDTH-1 downto 0);

begin

--=================================================================================================
-- Top level output port assignments
--=================================================================================================

  R_O <= s_r4 & s_r3 & s_r2 & s_r1;
  G_O <= s_g4 & s_g3 & s_g2 & s_g1;
  B_O <= s_b4 & s_b3 & s_b2 & s_b1;
  --s_data_in_align <= DATA_I(7 DOWNTO 0) & DATA_I(15 DOWNTO 8) & DATA_I(23 DOWNTO 16) & DATA_I(31 DOWNTO 24);
  s_data_in_align <= DATA_I((G_DATA_WIDTH)-1 downto 0) & DATA_I((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) & DATA_I((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) & DATA_I((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH);

--=================================================================================================
-- Component Instantiations
--=================================================================================================
--------------------
-- WRITE_LSRAM_INST
--------------------
  WRITE_LSRAM_INST : WRITE_LSRAM_4k
    generic map(
      G_ADDRESS_WIDTH => G_ADDRESS_WIDTH
      )
    port map(
      RESETN_I      => RESETN_I,
      SYS_CLK_I     => SYS_CLK_I,
      DATA_VALID_I  => DATA_VALID_I,
      EOF_I         => EOF_I,
      RES_DET_O     => s_res_det,
      RAM1_WR_EN_O  => s_ram1_write_en,
      RAM2_WR_EN_O  => s_ram2_write_en,
      RAM3_WR_EN_O  => s_ram3_write_en,
      RAM_ADDRESS_O => s_ram_w_address,
      V_COUNTER_O   => s_v_counter,
      H_RES_O       => s_h_resolution,
      V_RES_O       => s_v_resolution,
      EOF_O         => EOF_O
      );

--------------------
-- READ_LSRAM_INST
--------------------
  READ_LSRAM_INST : READ_LSRAM_4k
    generic map(
      G_DATA_WIDTH    => G_DATA_WIDTH,
      G_ADDRESS_WIDTH => G_ADDRESS_WIDTH
      )
    port map(
      RESETN_I      => RESETN_I,
      SYS_CLK_I     => SYS_CLK_I,
      DATA_VALID_I  => DATA_VALID_I,
      RAM1_DATA_I   => s_ram1_data,
      RAM2_DATA_I   => s_ram2_data,
      RAM3_DATA_I   => s_ram3_data,
      V_COUNTER_I   => s_v_counter,
      H_RES_I       => s_h_resolution,
      V_RES_I       => s_v_resolution,
      RES_DET_I     => s_res_det,
      RAM_RE_EN_O   => s_ram1_read_en,
      RAM_ADDRESS_O => s_ram_r_address,
      DATA_VALID_O  => s_data_valid,
      H_COUNTER_O   => s_read_h_counter,
      V_COUNTER_O   => s_read_v_counter,
      DATA1_11_O    => s_data1_11,
      DATA1_12_O    => s_data1_12,
      DATA1_13_O    => s_data1_13,
      DATA1_21_O    => s_data1_21,
      DATA1_22_O    => s_data1_22,
      DATA1_23_O    => s_data1_23,
      DATA1_31_O    => s_data1_31,
      DATA1_32_O    => s_data1_32,
      DATA1_33_O    => s_data1_33,
      DATA2_11_O    => s_data2_11,
      DATA2_12_O    => s_data2_12,
      DATA2_13_O    => s_data2_13,
      DATA2_21_O    => s_data2_21,
      DATA2_22_O    => s_data2_22,
      DATA2_23_O    => s_data2_23,
      DATA2_31_O    => s_data2_31,
      DATA2_32_O    => s_data2_32,
      DATA2_33_O    => s_data2_33,
      DATA3_11_O    => s_data3_11,
      DATA3_12_O    => s_data3_12,
      DATA3_13_O    => s_data3_13,
      DATA3_21_O    => s_data3_21,
      DATA3_22_O    => s_data3_22,
      DATA3_23_O    => s_data3_23,
      DATA3_31_O    => s_data3_31,
      DATA3_32_O    => s_data3_32,
      DATA3_33_O    => s_data3_33,
      DATA4_11_O    => s_data4_11,
      DATA4_12_O    => s_data4_12,
      DATA4_13_O    => s_data4_13,
      DATA4_21_O    => s_data4_21,
      DATA4_22_O    => s_data4_22,
      DATA4_23_O    => s_data4_23,
      DATA4_31_O    => s_data4_31,
      DATA4_32_O    => s_data4_32,
      DATA4_33_O    => s_data4_33
      );


  --------------------------
-- BAYER_INTERPOLATION_INST1
---------------------------
  BAYER_INTERPOLATION_INST1 : BAYER_FILTER_4k
    generic map(
      G_DATA_WIDTH   => G_DATA_WIDTH,
      G_BAYER_NUMBER => 0
      )
    port map(
      RESETN_I     => RESETN_I,
      SYS_CLK_I    => SYS_CLK_I,
      BAYER_FORMAT => BAYER_FORMAT,
      DATA_VALID_I => s_data_valid,
      HC_I         => s_read_h_counter,
      VC_I         => s_read_v_counter,
      H_MAX_I      => s_h_resolution,
      V_MAX_I      => s_v_resolution,
      DATA_11_I    => s_data1_11,
      DATA_12_I    => s_data1_12,
      DATA_13_I    => s_data1_13,
      DATA_21_I    => s_data1_21,
      DATA_22_I    => s_data1_22,
      DATA_23_I    => s_data1_23,
      DATA_31_I    => s_data1_31,
      DATA_32_I    => s_data1_32,
      DATA_33_I    => s_data1_33,
      RGB_VALID_O  => RGB_VALID_O,
      R_O          => s_r1,
      G_O          => s_g1,
      B_O          => s_b1
      );


  --------------------------
-- BAYER_INTERPOLATION_INST2
---------------------------
  BAYER_INTERPOLATION_INST2 : BAYER_FILTER_4k
    generic map(
      G_DATA_WIDTH   => G_DATA_WIDTH,
      G_BAYER_NUMBER => 1
      )
    port map(
      RESETN_I     => RESETN_I,
      SYS_CLK_I    => SYS_CLK_I,
      DATA_VALID_I => s_data_valid,
      BAYER_FORMAT => BAYER_FORMAT,
      HC_I         => s_read_h_counter,
      VC_I         => s_read_v_counter,
      H_MAX_I      => s_h_resolution,
      V_MAX_I      => s_v_resolution,
      DATA_11_I    => s_data2_11,
      DATA_12_I    => s_data2_12,
      DATA_13_I    => s_data2_13,
      DATA_21_I    => s_data2_21,
      DATA_22_I    => s_data2_22,
      DATA_23_I    => s_data2_23,
      DATA_31_I    => s_data2_31,
      DATA_32_I    => s_data2_32,
      DATA_33_I    => s_data2_33,
      RGB_VALID_O  => open,
      R_O          => s_r2,
      G_O          => s_g2,
      B_O          => s_b2
      );

  --------------------------
-- BAYER_INTERPOLATION_INST3
---------------------------
  BAYER_INTERPOLATION_INST3 : BAYER_FILTER_4k
    generic map(
      G_DATA_WIDTH   => G_DATA_WIDTH,
      G_BAYER_NUMBER => 2
      )
    port map(
      RESETN_I     => RESETN_I,
      SYS_CLK_I    => SYS_CLK_I,
      DATA_VALID_I => s_data_valid,
      BAYER_FORMAT => BAYER_FORMAT,
      HC_I         => s_read_h_counter,
      VC_I         => s_read_v_counter,
      H_MAX_I      => s_h_resolution,
      V_MAX_I      => s_v_resolution,
      DATA_11_I    => s_data3_11,
      DATA_12_I    => s_data3_12,
      DATA_13_I    => s_data3_13,
      DATA_21_I    => s_data3_21,
      DATA_22_I    => s_data3_22,
      DATA_23_I    => s_data3_23,
      DATA_31_I    => s_data3_31,
      DATA_32_I    => s_data3_32,
      DATA_33_I    => s_data3_33,
      RGB_VALID_O  => open,
      R_O          => s_r3,
      G_O          => s_g3,
      B_O          => s_b3
      );

  --------------------------
-- BAYER_INTERPOLATION_INST4
---------------------------
  BAYER_INTERPOLATION_INST4 : BAYER_FILTER_4k
    generic map(
      G_DATA_WIDTH   => G_DATA_WIDTH,
      G_BAYER_NUMBER => 3
      )
    port map(
      RESETN_I     => RESETN_I,
      SYS_CLK_I    => SYS_CLK_I,
      DATA_VALID_I => s_data_valid,
      BAYER_FORMAT => BAYER_FORMAT,
      HC_I         => s_read_h_counter,
      VC_I         => s_read_v_counter,
      H_MAX_I      => s_h_resolution,
      V_MAX_I      => s_v_resolution,
      DATA_11_I    => s_data4_11,
      DATA_12_I    => s_data4_12,
      DATA_13_I    => s_data4_13,
      DATA_21_I    => s_data4_21,
      DATA_22_I    => s_data4_22,
      DATA_23_I    => s_data4_23,
      DATA_31_I    => s_data4_31,
      DATA_32_I    => s_data4_32,
      DATA_33_I    => s_data4_33,
      RGB_VALID_O  => open,
      R_O          => s_r4,
      G_O          => s_g4,
      B_O          => s_b4
      );


--------------------
-- RAM1_INST
--------------------
  RAM1_INST : ramDualPort_bayer_4k
    generic map(
      DATA_WIDTH    => 4*G_DATA_WIDTH,
      ADDRESS_WIDTH => G_ADDRESS_WIDTH,
      BUFF_DEPTH    => G_RAM_SIZE
      )
    port map(
      clk    => SYS_CLK_I,
      we_a   => s_ram1_write_en,
      we_b   => s_ram1_read_en,
      addr_a => s_ram_w_address,
      addr_b => s_ram_r_address,
      data_a => s_data_in_align,
      q_b    => s_ram1_data
      );
--------------------
-- RAM2_INST
--------------------
  RAM2_INST : ramDualPort_bayer_4k
    generic map(
      DATA_WIDTH    => 4*G_DATA_WIDTH,
      ADDRESS_WIDTH => G_ADDRESS_WIDTH,
      BUFF_DEPTH    => G_RAM_SIZE
      )
    port map(
      clk    => SYS_CLK_I,
      we_a   => s_ram2_write_en,
      we_b   => s_ram1_read_en,
      addr_a => s_ram_w_address,
      addr_b => s_ram_r_address,
      data_a => s_data_in_align,
      q_b    => s_ram2_data
      );

--------------------
-- RAM3_INST
--------------------
  RAM3_INST : ramDualPort_bayer_4k
    generic map(
      DATA_WIDTH    => 4*G_DATA_WIDTH,
      ADDRESS_WIDTH => G_ADDRESS_WIDTH,
      BUFF_DEPTH    => G_RAM_SIZE
      )
    port map(
      clk    => SYS_CLK_I,
      we_a   => s_ram3_write_en,
      we_b   => s_ram1_read_en,
      addr_a => s_ram_w_address,
      addr_b => s_ram_r_address,
      data_a => s_data_in_align,
      q_b    => s_ram3_data
      );

end Bayer_Interpolation_4k;

-- ********************************************************************/ 
-- Microsemi Corporation Proprietary and Confidential 
-- Copyright 2018 Microsemi Corporation.  All rights reserved.
--
-- ANY USE OR REDISTRIBUTION IN PART OR IN WHOLE MUST BE HANDLED IN 
-- ACCORDANCE WITH THE MICROSEMI LICENSE AGREEMENT AND MUST BE APPROVED 
-- IN ADVANCE IN WRITING.  
--  
-- Description:  This block will convert the data read from LSRAM to RGB format
--
-- Revision Information:
-- Date     Description
-- 07Mar18 Initial Release 
--
-- SVN Revision Information:
-- SVN $Revision: $
-- SVN $Date: $
--
-- Resolved SARs
-- SAR      Date     Who   Description
--
-- Notes: 
--        
-- *********************************************************************/ 

--=================================================================================================
-- Libraries
--=================================================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_SIGNED.all;
use IEEE.NUMERIC_STD.all;

--=================================================================================================
-- BAYER_FILTER entity declaration
--=================================================================================================
entity BAYER_FILTER_4k is
  generic(
-- Generic List
    -- Specifies the data width
    G_DATA_WIDTH : integer range 0 to 12 := 8;

    -- Specifies the bayer format
    G_BAYER_NUMBER : integer range 0 to 3 := 0
    );
  port (
-- Port List
    -- System reset
    RESETN_I : in std_logic;

    -- System clock
    SYS_CLK_I : in std_logic;

    -- Specifies the input data is valid or not
    DATA_VALID_I : in std_logic;

    -- Specifies the bayer format
    BAYER_FORMAT : in std_logic_vector(1 downto 0);

    -- Horizontal count
    HC_I : in std_logic_vector(15 downto 0);

    -- Vertical count
    VC_I : in std_logic_vector(15 downto 0);

    -- Horizontal resolution
    H_MAX_I : in std_logic_vector(15 downto 0);

    -- Vertical resolution
    V_MAX_I : in std_logic_vector(15 downto 0);

    -- Data read from LSRAM, which goes to (1,1) place of 3X3 matrix
    DATA_11_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (1,2) place of 3X3 matrix
    DATA_12_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (1,3) place of 3X3 matrix
    DATA_13_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (2,1) place of 3X3 matrix
    DATA_21_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (2,2) place of 3X3 matrix
    DATA_22_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (2,3) place of 3X3 matrix
    DATA_23_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (3,1) place of 3X3 matrix
    DATA_31_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (3,2) place of 3X3 matrix
    DATA_32_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Data read from LSRAM, which goes to (3,3) place of 3X3 matrix
    DATA_33_I : in std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Specifies the valid RGB data
    RGB_VALID_O : out std_logic;

    -- Output red colour
    R_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Output green colour
    G_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- Output Blue colour
    B_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0)
    );
end BAYER_FILTER_4k;

--=================================================================================================
-- Architecture body
--=================================================================================================
architecture BAYER_FILTER of BAYER_FILTER_4k is

--=================================================================================================
-- Component declarations
--=================================================================================================
--NA--

--=================================================================================================
-- Synthesis Attributes
--=================================================================================================
--NA--

--=================================================================================================
-- Function declarations
--=================================================================================================
--NA--

--=================================================================================================
-- Signal declarations
--=================================================================================================                                                                               

  signal s_hc    : std_logic;
  signal s_hb    : std_logic;
  signal s_vc    : std_logic;
  signal s_vc_hc : std_logic_vector(1 downto 0);

  signal s_boundary_hc_vc : std_logic_vector(3 downto 0);
  signal s_r              : unsigned(G_DATA_WIDTH+4 downto 0);
  signal s_g              : unsigned(G_DATA_WIDTH+4 downto 0);
  signal s_b              : unsigned(G_DATA_WIDTH+4 downto 0);

  signal s_data_11 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_12 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_13 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_21 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_22 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_23 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_31 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_32 : std_logic_vector(G_DATA_WIDTH+4 downto 0);
  signal s_data_33 : std_logic_vector(G_DATA_WIDTH+4 downto 0);

begin


--=================================================================================================
-- Top level output port assignments
--=================================================================================================
  R_O <= std_logic_vector(s_r(G_DATA_WIDTH-1 downto 0));
  G_O <= std_logic_vector(s_g(G_DATA_WIDTH-1 downto 0));
  B_O <= std_logic_vector(s_b(G_DATA_WIDTH-1 downto 0));


--=================================================================================================
-- GENERATE blocks
--=================================================================================================
--NA--


--=================================================================================================
-- Asynchronous blocks
--=================================================================================================
  s_boundary_hc_vc <= "0000" when (VC_I = 0) else
                      "0001" when ((HC_I = 0) and (G_BAYER_NUMBER = 0)) else
                      "0010" when ((HC_I = H_MAX_I) and (G_BAYER_NUMBER = 3)) else
                      "0011" when (VC_I = V_MAX_I - 1) else
                      "0100";


  s_hb <= '0' when (G_BAYER_NUMBER = 0 or G_BAYER_NUMBER = 2) else '1';

  s_hc <= s_hb when (BAYER_FORMAT = "00" or BAYER_FORMAT = "10") else not(s_hb);

  s_vc <= VC_I(0) when (BAYER_FORMAT = "00" or BAYER_FORMAT = "01") else
          not(VC_I(0));

  s_vc_hc <= s_vc & s_hc;

  s_data_11 <= "00000" & DATA_11_I;
  s_data_12 <= "00000" & DATA_12_I;
  s_data_13 <= "00000" & DATA_13_I;
  s_data_21 <= "00000" & DATA_21_I;
  s_data_22 <= "00000" & DATA_22_I;
  s_data_23 <= "00000" & DATA_23_I;
  s_data_31 <= "00000" & DATA_31_I;
  s_data_32 <= "00000" & DATA_32_I;
  s_data_33 <= "00000" & DATA_33_I;
--=================================================================================================
-- Synchronous blocks
--=================================================================================================
--------------------------------------------------------------------------
-- Name       : LSRAM_READ_FSM_PROC
-- Description: FSM implements LSRAM READ
--------------------------------------------------------------------------
  LSRAM_READ_FSM_PROC :
  process(SYS_CLK_I, RESETN_I)
  begin
    if (RESETN_I = '0') then
      s_r         <= (others => '0');
      s_g         <= (others => '0');
      s_b         <= (others => '0');
      RGB_VALID_O <= '0';
    elsif rising_edge(SYS_CLK_I) then
      if(DATA_VALID_I = '1') then
        RGB_VALID_O <= '1';
		case s_boundary_hc_vc is
		
          when "0000" =>
		   if (BAYER_FORMAT = "00" or BAYER_FORMAT = "01") then 
            if(s_hc = '0') then
              s_r <= unsigned(s_data_22);
              s_g <= shift_right(unsigned(s_data_23 + s_data_21), 1);
              s_b <= shift_right(unsigned(s_data_33 + s_data_31), 1);
            else
              s_r <= shift_right(unsigned(s_data_23 + s_data_21), 1);
              s_g <= unsigned(s_data_22);
              s_b <= unsigned(s_data_32);
            end if;
		   elsif (BAYER_FORMAT = "10" or BAYER_FORMAT = "11" ) then 
		    if(s_hc = '0') then
              s_r <= unsigned(s_data_32);
              s_g <= unsigned(s_data_22);
              s_b <= shift_right(unsigned(s_data_21 + s_data_23), 1);
            else
              s_r <= shift_right(unsigned(s_data_31 + s_data_33), 1);
              s_g <=  shift_right(unsigned(s_data_21 + s_data_23),1);
              s_b <= unsigned(s_data_22);
            end if;
		  end if;

          when "0001" =>
		   if (BAYER_FORMAT = "00" or BAYER_FORMAT = "10") then 
            if(s_vc = '0') then
              s_r <= unsigned(s_data_22);
              s_g <= shift_right(unsigned(s_data_23 + s_data_12), 1);
              s_b <= shift_right(unsigned(s_data_33 + s_data_13), 1);
            else
              s_r <= shift_right(unsigned(s_data_12 + s_data_32), 1);
              s_g <= unsigned(s_data_22);
              s_b <= unsigned(s_data_23);
            end if;
		   elsif (BAYER_FORMAT = "01" or BAYER_FORMAT = "11") then 
		    if(s_vc = '0') then
              s_r <= unsigned(s_data_23);
              s_g <= unsigned(s_data_22);
              s_b <= shift_right(unsigned(s_data_12 + s_data_32), 1);
            else
              s_r <= shift_right(unsigned(s_data_13 + s_data_33), 1);
              s_g <= shift_right(unsigned(s_data_12 + s_data_23), 1);
              s_b <= unsigned(s_data_22);
			end if;
		  end if;

          when "0010" =>
		  if (BAYER_FORMAT = "00" or BAYER_FORMAT = "10") then 
            if(s_vc = '1') then
              s_r <= shift_right(unsigned(s_data_11 + s_data_31), 1);
              s_g <= shift_right(unsigned(s_data_12 + s_data_21), 1);
              s_b <= unsigned(s_data_22);
            else
              s_r <= unsigned(s_data_21);
              s_g <= unsigned(s_data_22);
              s_b <= shift_right(unsigned(s_data_32+s_data_12), 1);
            end if;
		  elsif (BAYER_FORMAT = "01" or BAYER_FORMAT = "11") then
            if(s_vc = '1') then
              s_r <= shift_right(unsigned(s_data_12 + s_data_32), 1);
              s_g <= unsigned(s_data_22);
              s_b <= unsigned(s_data_21);
            else
              s_r <= unsigned(s_data_22);
              s_g <= shift_right(unsigned(s_data_21+s_data_12), 1);
              s_b <= shift_right(unsigned(s_data_11+s_data_31), 1);
            end if;	
         end if;			

          when "0011" => 
		   if (BAYER_FORMAT = "00" or BAYER_FORMAT = "01") then 
            if(s_hc = '0') then
              s_r <= unsigned(s_data_12);
              s_g <= unsigned(s_data_22);
              s_b <= shift_right(unsigned(s_data_23 + s_data_21), 1);
            else
              s_r <= shift_right(unsigned(s_data_11 + s_data_13), 1);
              s_g <= shift_right(unsigned(s_data_23 + s_data_21), 1);
              s_b <= unsigned(s_data_22);
            end if;
		   elsif (BAYER_FORMAT = "10" or BAYER_FORMAT = "11" ) then 
		    if(s_hc = '0') then
              s_r <= unsigned(s_data_22);
              s_g <= shift_right(unsigned(s_data_23 + s_data_21), 1);
              s_b <= shift_right(unsigned(s_data_13 + s_data_11), 1);
            else
              s_r <= shift_right(unsigned(s_data_21 + s_data_23), 1);
              s_g <= unsigned(s_data_22);
              s_b <= unsigned(s_data_12);
            end if;
		   end if;
		   

          when "0100" =>
            if(s_vc_hc = "11") then
              s_r <= shift_right(unsigned(s_data_11 + s_data_13 + s_data_31 + s_data_33), 2);
              s_g <= shift_right(unsigned(s_data_12 + s_data_21 + s_data_23 + s_data_32), 2);
              s_b <= unsigned(s_data_22);
            elsif(s_vc_hc = "10") then
              s_r <= shift_right(unsigned(s_data_12 + s_data_32), 1);
                                        --s_r <= DATA_12_I + DATA_32_I;                                         
              s_g <= unsigned(s_data_22);
              s_b <= shift_right(unsigned(s_data_21 + s_data_23), 1);
            elsif(s_vc_hc = "01") then
              s_r <= shift_right(unsigned(s_data_21 + s_data_23), 1);
              s_g <= unsigned(s_data_22);
              s_b <= shift_right(unsigned(s_data_12 + s_data_32), 1);
            else
              s_r <= unsigned(s_data_22);
              s_g <= shift_right(unsigned(s_data_12 + s_data_21 + s_data_23 + s_data_32), 2);
              s_b <= shift_right(unsigned(s_data_11 + s_data_13 + s_data_31 + s_data_33), 2);
            end if;

          when others =>
            s_r         <= (others => '0');
            s_g         <= (others => '0');
            s_b         <= (others => '0');
            RGB_VALID_O <= '0';

        end case;

      else
        s_r         <= (others => '0');
        s_g         <= (others => '0');
        s_b         <= (others => '0');
        RGB_VALID_O <= '0';
      end if;
    end if;
  end process;

--=================================================================================================
-- Component Instantiations
--=================================================================================================
  --NA--

end BAYER_FILTER;

--=================================================================================================
-- Libraries
--=================================================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_SIGNED.all;
use IEEE.NUMERIC_STD.all;

--=================================================================================================
-- WRITE_LSRAM entity declaration
--=================================================================================================
entity WRITE_LSRAM_4k is
  generic(
-- Generic List
    -- Specifies the ram address bit width
    G_ADDRESS_WIDTH : integer range 0 to 32 := 16
    );
  port (
-- Port List
    -- System reset
    RESETN_I : in std_logic;

    -- System clock
    SYS_CLK_I : in std_logic;

    -- Specifies the input data is valid or not
    DATA_VALID_I : in std_logic;

    -- Specifies the end of the frame
    EOF_I : in std_logic;

    -- Resoluion detected goes high after resolution detection
    RES_DET_O : out std_logic;

    -- Specifies the write enable signal for RAM1
    RAM1_WR_EN_O : out std_logic;

    -- Specifies the write enable signal for RAM2
    RAM2_WR_EN_O : out std_logic;

    -- Specifies the write enable signal for RAM3
    RAM3_WR_EN_O : out std_logic;

    -- Specifies the RAM address
    RAM_ADDRESS_O : out std_logic_vector(G_ADDRESS_WIDTH-1 downto 0);

    -- Specifies the vertical counter value
    V_COUNTER_O : out std_logic_vector(15 downto 0);

    -- Specifies the horizontal resolution value
    H_RES_O : out std_logic_vector(15 downto 0);

    -- Specifies the vertical resolution value
    V_RES_O : out std_logic_vector(15 downto 0);

    -- Specifies the end of the frame
    EOF_O : out std_logic
    );
end WRITE_LSRAM_4k;

--=================================================================================================
-- Architecture body
--=================================================================================================
architecture WRITE_LSRAM of WRITE_LSRAM_4k is

--=================================================================================================
-- Component declarations
--=================================================================================================
--NA--

--=================================================================================================
-- Synthesis Attributes
--=================================================================================================
--NA--

--=================================================================================================
-- Function declarations
--=================================================================================================
--NA--

--=================================================================================================
-- Signal declarations
--=================================================================================================                                                                               

  signal s_ram_address : std_logic_vector(G_ADDRESS_WIDTH-1 downto 0);
  signal s_ram_counter : std_logic_vector(1 downto 0);
  signal s_eof_counter : std_logic_vector(1 downto 0);



  signal s_v_counter : std_logic_vector(15 downto 0);
  signal s_h_res     : std_logic_vector(15 downto 0);
  signal s_v_res     : std_logic_vector(15 downto 0);


  signal s_data_valid_dly1 : std_logic;
  signal s_data_valid_dly2 : std_logic;
  signal s_data_valid_fe   : std_logic;
  signal s_data_valid_re   : std_logic;
  signal s_eof_dly1        : std_logic;
  signal s_eof_dly2        : std_logic;
  signal s_eof_re          : std_logic;
  signal s_eof_fe          : std_logic;
  signal s_v_res_detect    : std_logic;
  signal s_frist_dv_re     : std_logic;
  signal s_frist_dv_fe     : std_logic;
  signal s_dv_high         : std_logic;


begin


--=================================================================================================
-- Top level output port assignments
--=================================================================================================
  V_COUNTER_O   <= s_v_counter;
  H_RES_O       <= s_h_res - '1';
  RES_DET_O     <= s_v_res_detect;
  RAM1_WR_EN_O  <= DATA_VALID_I when (s_ram_counter = 0) else '0';
  RAM2_WR_EN_O  <= DATA_VALID_I when (s_ram_counter = 1) else '0';
  RAM3_WR_EN_O  <= DATA_VALID_I when (s_ram_counter = 2) else '0';
  RAM_ADDRESS_O <= s_ram_address;
--=================================================================================================
-- GENERATE blocks
--=================================================================================================
--NA--


--=================================================================================================
-- Asynchronous blocks
--=================================================================================================

  s_data_valid_fe <= s_data_valid_dly2 and not(s_data_valid_dly1);
  s_data_valid_re <= s_data_valid_dly1 and not(s_data_valid_dly2);
  s_eof_re        <= s_eof_dly1 and not(s_eof_dly2);
  s_eof_fe        <= s_eof_dly2 and not(s_eof_dly1);
  s_dv_high       <= s_frist_dv_re and not(s_frist_dv_fe);

--=================================================================================================
-- Synchronous blocks
--=================================================================================================
--------------------------------------------------------------------------
-- Name       : DLY_PROC
-- Description: Generates delayed version of signals
--------------------------------------------------------------------------
  DLY_PROC : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_data_valid_dly1 <= '0';
      s_data_valid_dly2 <= '0';
      s_eof_dly1        <= '0';
      s_eof_dly2        <= '0';
    elsif(rising_edge(SYS_CLK_I))then
      s_data_valid_dly1 <= DATA_VALID_I;
      s_data_valid_dly2 <= s_data_valid_dly1;
      s_eof_dly1        <= EOF_I;
      s_eof_dly2        <= s_eof_dly1;
    end if;
  end process;

--------------------------------------------------------------------------
-- Name       : RES_DET
-- Description: Generates signals to detect resolution
--------------------------------------------------------------------------
  RES_DET : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_eof_counter  <= (others => '0');
      s_v_res_detect <= '0';
      s_frist_dv_re  <= '0';
      s_frist_dv_fe  <= '0';
      s_h_res        <= (others => '0');
      s_v_res        <= (others => '0');
      V_RES_O        <= (others => '0');
      EOF_O          <= '0';
    elsif(rising_edge(SYS_CLK_I))then
      if(s_data_valid_re = '1') then
        s_frist_dv_re <= '1';
      end if;
      if(s_data_valid_fe = '1') then
        s_frist_dv_fe <= '1';
      end if;
      if(s_dv_high = '1') then
        s_h_res <= s_h_res + '1';
      end if;
      if(s_eof_counter = "10") then
        s_v_res_detect <= '1';
        V_RES_O        <= s_v_res + 1;
        EOF_O          <= EOF_I;
      elsif(s_eof_re = '1') then
        s_eof_counter <= s_eof_counter + '1';
        s_v_res       <= s_v_counter - '1';
      end if;
    end if;
  end process;

--------------------------------------------------------------------------
-- Name       : RAM_ADDR_GEN
-- Description: Generates the RAM address 
--------------------------------------------------------------------------
  RAM_ADDR_GEN : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_ram_address <= (others => '0');
    elsif(rising_edge(SYS_CLK_I))then
      if(DATA_VALID_I = '1')then
        s_ram_address <= s_ram_address + 1;
      else
        s_ram_address <= (others => '0');
      end if;
    end if;
  end process;

  --------------------------------------------------------------------------
-- Name       : RAM_COUNT_GEN
-- Description: Generates the RAM count 
--------------------------------------------------------------------------
  RAM_COUNT_GEN : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_ram_counter <= (others => '0');
    elsif(rising_edge(SYS_CLK_I))then
      if(s_data_valid_fe = '1')then
        if(s_ram_counter = 2) then
          s_ram_counter <= (others => '0');
        else
          s_ram_counter <= s_ram_counter + 1;
        end if;
      else
        s_ram_counter <= s_ram_counter;
      end if;
    end if;
  end process;

--------------------------------------------------------------------------
-- Name       : H_V_COUNT_GEN
-- Description: Generates the horizontal and vertical counter value 
--------------------------------------------------------------------------
  H_V_COUNT_GEN : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_v_counter <= (others => '0');
    elsif(rising_edge(SYS_CLK_I))then
      if(s_eof_fe = '1') then
        s_v_counter <= (others => '0');
      else
        if(s_data_valid_fe = '1') then
          s_v_counter <= s_v_counter + 1;
        end if;
      end if;
    end if;
  end process;

--=================================================================================================
-- Component Instantiations
--=================================================================================================
  --NA--

end WRITE_LSRAM;


--=================================================================================================
-- Libraries
--=================================================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_SIGNED.all;
use IEEE.NUMERIC_STD.all;

--=================================================================================================
-- READ_LSRAM entity declaration
--=================================================================================================
entity READ_LSRAM_4k is
  generic(
-- Generic List
    -- Specifies the data width
    G_DATA_WIDTH : integer range 0 to 12 := 8;

    -- Specifies the ram address bit width
    G_ADDRESS_WIDTH : integer range 0 to 32 := 16
    );
  port (
-- Port List
    -- System reset
    RESETN_I : in std_logic;

    -- System clock
    SYS_CLK_I : in std_logic;

    -- Specifies the input data is valid or not
    DATA_VALID_I : in std_logic;

    -- Data input from RAM1
    RAM1_DATA_I : in std_logic_vector(4*G_DATA_WIDTH-1 downto 0);

    -- Data input from RAM2
    RAM2_DATA_I : in std_logic_vector(4*G_DATA_WIDTH-1 downto 0);

    -- Data input from RAM3
    RAM3_DATA_I : in std_logic_vector(4*G_DATA_WIDTH-1 downto 0);

    -- Specifies the vertical counter value
    V_COUNTER_I : in std_logic_vector(15 downto 0);

    -- Specifies the horizontal resolution value
    H_RES_I : in std_logic_vector(15 downto 0);

    -- Specifies the vertical resolution value
    V_RES_I : in std_logic_vector(15 downto 0);

    -- Resolution detected - high after detection
    RES_DET_I : in std_logic;

    -- Specifies the read enable signal for RAM1
    RAM_RE_EN_O : out std_logic;

    -- Specifies the RAM address
    RAM_ADDRESS_O : out std_logic_vector(G_ADDRESS_WIDTH-1 downto 0);

    -- Data valid output signal
    DATA_VALID_O : out std_logic;

    -- Specifies the horizontal counter value
    H_COUNTER_O : out std_logic_vector(15 downto 0);

    -- Specifies the vertical counter value
    V_COUNTER_O : out std_logic_vector(15 downto 0);

    -- -- 3x3 Matrix output for bilinear interpolation1
    -- 1st row 1st column
    DATA1_11_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 1st row 2nd column
    DATA1_12_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 1st row 3rd column
    DATA1_13_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 2nd row 1st column
    DATA1_21_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 2nd row 2nd column
    DATA1_22_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 2nd row 3rd column
    DATA1_23_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 3rd row 1st column
    DATA1_31_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 3rd row 2nd column
    DATA1_32_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 3rd row 3rd column
    DATA1_33_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- -- 3x3 Matrix output for bilinear interpolation2
    -- 1st row 1st column
    DATA2_11_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 1st row 2nd column
    DATA2_12_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 1st row 3rd column
    DATA2_13_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 2nd row 1st column
    DATA2_21_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 2nd row 2nd column
    DATA2_22_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 2nd row 3rd column
    DATA2_23_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 3rd row 1st column
    DATA2_31_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 3rd row 2nd column
    DATA2_32_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 3rd row 3rd column
    DATA2_33_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- -- 3x3 Matrix output for bilinear interpolation3
    -- 1st row 1st column
    DATA3_11_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 1st row 2nd column
    DATA3_12_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 1st row 3rd column
    DATA3_13_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 2nd row 1st column
    DATA3_21_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 2nd row 2nd column
    DATA3_22_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 2nd row 3rd column
    DATA3_23_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 3rd row 1st column
    DATA3_31_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 3rd row 2nd column
    DATA3_32_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 3rd row 3rd column
    DATA3_33_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- -- 3x3 Matrix output for bilinear interpolation4
    -- 1st row 1st column
    DATA4_11_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 1st row 2nd column
    DATA4_12_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 1st row 3rd column
    DATA4_13_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 2nd row 1st column
    DATA4_21_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 2nd row 2nd column
    DATA4_22_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 2nd row 3rd column
    DATA4_23_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 3rd row 1st column
    DATA4_31_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 3rd row 2nd column
    DATA4_32_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0);

    -- 3rd row 3rd column
    DATA4_33_O : out std_logic_vector(G_DATA_WIDTH-1 downto 0)
    );
end READ_LSRAM_4k;

--=================================================================================================
-- Architecture body
--=================================================================================================
architecture READ_LSRAM of READ_LSRAM_4k is

--=================================================================================================
-- Component declarations
--=================================================================================================
--NA--

--=================================================================================================
-- Synthesis Attributes
--=================================================================================================
--NA--

--=================================================================================================
-- Function declarations
--=================================================================================================
--NA--

--=================================================================================================
-- Signal declarations
--=================================================================================================                                                                               
  type FSM_STATE is (IDLE,
                     FIRST_LINE,
                     MID_RANGE,
					 WAIT_state,
                     LAST_LINE);
  signal s_state : FSM_STATE;

  type READ_STATE is (IDLE,
                      LINE_START,
                      LINE_READ);
  signal s_r_state : READ_STATE;

  signal s_data_valid_dly1    : std_logic;
  signal s_data_valid_dly2    : std_logic;
  signal s_data_valid_re      : std_logic;
  signal s_data_valid_fe      : std_logic;
  signal s_data_valid_fe_dly  : std_logic;
  signal s_data_valid_fe_dly2 : std_logic;
  signal s_data_valid_o       : std_logic;
  signal s_data_valid_o_dly   : std_logic;
--  signal s_data_valid_o_fe  : std_logic;
  signal s_data_valid_o_dly2  : std_logic;
  signal s_data_valid_o_dly3  : std_logic;
--  signal s_last_pixel       : std_logic;
--  signal s_last_pixel_dly   : std_logic;
  signal s_first_fe  		  : std_logic;
  signal s_second_re 		  : std_logic;
  signal s_dv_low	 		  : std_logic;
  

  signal s_mod3_counter : std_logic_vector(1 downto 0);

  signal s_h_counter      		: std_logic_vector(15 downto 0);
  signal s_h_counter_dly1 		: std_logic_vector(15 downto 0);
  signal s_h_counter_dly2 		: std_logic_vector(15 downto 0);
  signal s_h_counter_dly3 		: std_logic_vector(15 downto 0);
  signal s_v_counter      		: std_logic_vector(15 downto 0);
  signal s_v_counter_dly1 		: std_logic_vector(15 downto 0);
  signal s_v_counter_dly2 		: std_logic_vector(15 downto 0);
  signal s_v_counter_dly3 		: std_logic_vector(15 downto 0);
  signal s_h_res          		: std_logic_vector(15 downto 0);
  signal s_dv_blanking_counter  : std_logic_vector(15 downto 0);
  signal s_l_dv_count	  		: std_logic_vector(15 downto 0);
  signal s_wait_counter   		: std_logic_vector(15 downto 0);

  signal s_line1_pixel1   : std_logic_vector((G_DATA_WIDTH*4)-1 downto 0);
  signal s_line1_pixel2   : std_logic_vector((G_DATA_WIDTH*4)-1 downto 0);
  signal s_line2_pixel1   : std_logic_vector((G_DATA_WIDTH*4)-1 downto 0);
  signal s_line2_pixel2   : std_logic_vector((G_DATA_WIDTH*4)-1 downto 0);
  signal s_line3_pixel1   : std_logic_vector((G_DATA_WIDTH*4)-1 downto 0);
  signal s_line3_pixel2   : std_logic_vector((G_DATA_WIDTH*4)-1 downto 0);
  signal s_line1_pix1_lsb : std_logic_vector((G_DATA_WIDTH)-1 downto 0);
  signal s_line2_pix1_lsb : std_logic_vector((G_DATA_WIDTH)-1 downto 0);
  signal s_line3_pix1_lsb : std_logic_vector((G_DATA_WIDTH)-1 downto 0);
begin


--=================================================================================================
-- Top level output port assignments
--=================================================================================================
  DATA_VALID_O  <= s_data_valid_o_dly3;
  RAM_ADDRESS_O <= s_h_counter;
  H_COUNTER_O   <= s_h_counter_dly3;
  V_COUNTER_O   <= s_v_counter_dly3;
  RAM_RE_EN_O   <= not(s_data_valid_o);

-- Data input to bilinear interpolation2


  DATA1_11_O <= s_line2_pix1_lsb(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "00" else
                s_line3_pix1_lsb(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "01" else
                s_line1_pix1_lsb(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "10" else
                (others => '0');

  DATA1_12_O <= s_line2_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line3_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line1_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA1_13_O <= s_line2_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line3_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line1_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA1_21_O <= s_line3_pix1_lsb(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "00" else
                s_line1_pix1_lsb(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "01" else
                s_line2_pix1_lsb(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "10" else
                (others => '0');

  DATA1_22_O <= s_line3_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line1_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line2_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA1_23_O <= s_line3_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line1_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line2_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA1_31_O <= s_line1_pix1_lsb(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "00" else
                s_line2_pix1_lsb(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "01" else
                s_line3_pix1_lsb(G_DATA_WIDTH-1 downto 0) when s_mod3_counter = "10" else
                (others => '0');

  DATA1_32_O <= s_line1_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line2_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line3_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA1_33_O <= s_line1_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line2_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line3_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

-- Data input to bilinear interpolation2


  DATA2_11_O <= s_line2_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line3_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line1_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA2_12_O <= s_line2_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line3_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line1_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA2_13_O <= s_line2_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line3_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line1_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA2_21_O <= s_line3_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line1_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line2_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA2_22_O <= s_line3_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line1_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line2_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA2_23_O <= s_line3_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line1_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line2_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA2_31_O <= s_line1_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line2_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line3_pixel1((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA2_32_O <= s_line1_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line2_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line3_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA2_33_O <= s_line1_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line2_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line3_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

-- Data input to bilinear interpolation3


  DATA3_11_O <= s_line2_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line3_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line1_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA3_12_O <= s_line2_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line3_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line1_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA3_13_O <= s_line2_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "00" else
                s_line3_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "01" else
                s_line1_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "10" else
                (others => '0');

  DATA3_21_O <= s_line3_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line1_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line2_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA3_22_O <= s_line3_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line1_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line2_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA3_23_O <= s_line3_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "00" else
                s_line1_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "01" else
                s_line2_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "10" else
                (others => '0');

  DATA3_31_O <= s_line1_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line2_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line3_pixel1((3*G_DATA_WIDTH)-1 downto 2*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA3_32_O <= s_line1_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line2_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line3_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA3_33_O <= s_line1_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "00" else
                s_line2_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "01" else
                s_line3_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "10" else
                (others => '0');

-- Data input to bilinear interpolation3


  DATA4_11_O <= s_line2_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line3_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line1_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA4_12_O <= s_line2_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "00" else
                s_line3_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "01" else
                s_line1_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "10" else
                (others => '0');

  DATA4_13_O <= s_line2_pixel2((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line3_pixel2((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line1_pixel2((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA4_21_O <= s_line3_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line1_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line2_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA4_22_O <= s_line3_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "00" else
                s_line1_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "01" else
                s_line2_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "10" else
                (others => '0');

  DATA4_23_O <= s_line3_pixel2((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line1_pixel2((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line2_pixel2((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA4_31_O <= s_line1_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line2_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line3_pixel1((2*G_DATA_WIDTH)-1 downto G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');

  DATA4_32_O <= s_line1_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "00" else
                s_line2_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "01" else
                s_line3_pixel1((G_DATA_WIDTH)-1 downto 0) when s_mod3_counter = "10" else
                (others => '0');

  DATA4_33_O <= s_line1_pixel2((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "00" else
                s_line2_pixel2((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "01" else
                s_line3_pixel2((4*G_DATA_WIDTH)-1 downto 3*G_DATA_WIDTH) when s_mod3_counter = "10" else
                (others => '0');
--=================================================================================================
-- GENERATE blocks
--=================================================================================================
--NA--
--=================================================================================================
-- Asynchronous blocks
--=================================================================================================

  s_data_valid_fe   <= s_data_valid_dly2 and not(s_data_valid_dly1);
  s_data_valid_re   <= s_data_valid_dly1 and not(s_data_valid_dly2);
  s_h_res           <= H_RES_I;
--s_data_valid_o_fe <= s_data_valid_o_dly and not(s_data_valid_o);
  s_dv_low		    <= s_first_fe and not(s_second_re);
  s_l_dv_count      <= s_dv_blanking_counter - 4;
--=================================================================================================
-- Synchronous blocks
--=================================================================================================

--------------------------------------------------------------------------
-- Name       : DLY_PROC
-- Description: Generates delayed version of signals
--------------------------------------------------------------------------
  DLY_PROC : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_data_valid_dly1    <= '0';
      s_data_valid_dly2    <= '0';
      s_data_valid_o_dly   <= '0';
      s_data_valid_o_dly2  <= '0';
      s_data_valid_fe_dly  <= '0';
      s_data_valid_fe_dly2 <= '0';
--      s_last_pixel_dly     <= '0';
      s_h_counter_dly1     <= (others => '0');
      s_h_counter_dly2     <= (others => '0');
      s_h_counter_dly3     <= (others => '0');
      s_v_counter_dly1     <= (others => '0');
      s_v_counter_dly2     <= (others => '0');
      s_v_counter_dly3     <= (others => '0');
    elsif(rising_edge(SYS_CLK_I))then
      s_data_valid_dly1    <= DATA_VALID_I;
      s_data_valid_dly2    <= s_data_valid_dly1;
      s_data_valid_o_dly   <= s_data_valid_o;
      s_data_valid_o_dly2  <= s_data_valid_o_dly;
      s_data_valid_o_dly3  <= s_data_valid_o_dly2;
      s_data_valid_fe_dly  <= s_data_valid_fe;
      s_data_valid_fe_dly2 <= s_data_valid_fe_dly;
      s_h_counter_dly1     <= s_h_counter;
      s_h_counter_dly2     <= s_h_counter_dly1;
      s_h_counter_dly3     <= s_h_counter_dly2;
      s_v_counter_dly1     <= s_v_counter;
      s_v_counter_dly2     <= s_v_counter_dly1;
      s_v_counter_dly3     <= s_v_counter_dly2;
--      s_last_pixel_dly     <= s_last_pixel;
    end if;
  end process;

--------------------------------------------------------------------------
-- Name       : PIXEL_SELECTION
-- Description: Generates the counter to specify RAM to read
--------------------------------------------------------------------------
  PIXEL_SELECTION : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_mod3_counter <= (others => '0');
    elsif(rising_edge(SYS_CLK_I))then
      if(s_data_valid_fe_dly2 = '1')then
        if(s_mod3_counter = 2) then
          s_mod3_counter <= (others => '0');
        else
          s_mod3_counter <= s_mod3_counter + 1;
        end if;
      else
        s_mod3_counter <= s_mod3_counter;
      end if;
    end if;
  end process;
  
--------------------------------------------------------------------------
-- Name       : Line Valid low gap calculation 
-- Description:
--------------------------------------------------------------------------
Line_Gap : process (RESETN_I, SYS_CLK_I)
 begin
    if(RESETN_I = '0')then
		s_dv_blanking_counter <= (others => '0');
		s_first_fe <= '0';
		s_second_re <= '0';
    elsif(rising_edge(SYS_CLK_I))then
		if(s_data_valid_fe = '1') then
			s_first_fe <= '1';
		end if;
		if(s_first_fe = '1') then 
			if(s_data_valid_re = '1') then 
				s_second_re <= '1';                
			end if;
		end if;
		if (s_dv_low = '1') then 
			s_dv_blanking_counter <= s_dv_blanking_counter + '1';
		end if;
	end if;		
 end process;
 
--------------------------------------------------------------------------
-- Name       : LSRAM_READ_FSM_PROC
-- Description: FSM implements LSRAM READ
--------------------------------------------------------------------------
  LINE_READ_FSM_PROC :
  process(SYS_CLK_I, RESETN_I)
  begin
    if (RESETN_I = '0') then
      s_r_state        <= IDLE;
      s_line1_pixel1   <= (others => '0');
      s_line2_pixel1   <= (others => '0');
      s_line3_pixel1   <= (others => '0');
      s_line1_pixel2   <= (others => '0');
      s_line2_pixel2   <= (others => '0');
      s_line3_pixel2   <= (others => '0');
      s_line1_pix1_lsb <= (others => '0');
      s_line2_pix1_lsb <= (others => '0');
      s_line3_pix1_lsb <= (others => '0');
    elsif rising_edge(SYS_CLK_I) then
      case s_r_state is
--------------------
-- IDLE state
--------------------
        when IDLE =>
          if(s_data_valid_o = '1') then
            s_r_state <= LINE_START;
                                        -- s_line1_pixel1  <= RAM1_DATA_I;
                                        -- s_line2_pixel1  <= RAM2_DATA_I;
                                        -- s_line3_pixel1  <= RAM3_DATA_I;
          else
            s_r_state      <= IDLE;
            s_line1_pixel1 <= (others => '0');
            s_line2_pixel1 <= (others => '0');
            s_line3_pixel1 <= (others => '0');
            s_line1_pixel2 <= (others => '0');
            s_line2_pixel2 <= (others => '0');
            s_line3_pixel2 <= (others => '0');
          end if;
--------------------
-- LINE_START state
--------------------
        when LINE_START =>
          s_r_state      <= LINE_READ;
          s_line1_pixel2 <= RAM1_DATA_I;
          s_line2_pixel2 <= RAM2_DATA_I;
          s_line3_pixel2 <= RAM3_DATA_I;
--------------------
-- LINE_READ state
--------------------
        when LINE_READ =>
          s_line1_pixel1   <= s_line1_pixel2;
          s_line2_pixel1   <= s_line2_pixel2;
          s_line3_pixel1   <= s_line3_pixel2;
          s_line1_pix1_lsb <= s_line1_pixel1(G_DATA_WIDTH-1 downto 0);
          s_line2_pix1_lsb <= s_line2_pixel1(G_DATA_WIDTH-1 downto 0);
          s_line3_pix1_lsb <= s_line3_pixel1(G_DATA_WIDTH-1 downto 0);
          s_line1_pixel2   <= RAM1_DATA_I;
          s_line2_pixel2   <= RAM2_DATA_I;
          s_line3_pixel2   <= RAM3_DATA_I;
          if(s_data_valid_fe_dly = '1') then
            s_r_state <= IDLE;
          else
            s_r_state <= LINE_READ;
          end if;
--------------------
-- OTHERS state
--------------------
        when others =>
          s_r_state      <= IDLE;
          s_line1_pixel1 <= (others => '0');
          s_line2_pixel1 <= (others => '0');
          s_line3_pixel1 <= (others => '0');
          s_line1_pixel2 <= (others => '0');
          s_line2_pixel2 <= (others => '0');
          s_line3_pixel2 <= (others => '0');
      end case;
    end if;
  end process;
--------------------------------------------------------------------------
-- Name       : LSRAM_READ_FSM_PROC
-- Description: FSM implements LSRAM READ
--------------------------------------------------------------------------
  LSRAM_READ_FSM_PROC :
  process(SYS_CLK_I, RESETN_I)
  begin
    if (RESETN_I = '0') then
      s_state        <= IDLE;
      s_data_valid_o <= '0';
	  s_wait_counter <= (others => '0');
    elsif rising_edge(SYS_CLK_I) then
      case s_state is
--------------------
-- IDLE state
--------------------
        when IDLE =>
          s_data_valid_o <= '0';
--        s_last_pixel   <= '0';
		  s_wait_counter <= (others => '0');
          if(s_data_valid_re = '1' and RES_DET_I = '1') then
            s_state <= FIRST_LINE;
          else
            s_state <= IDLE;
          end if;
--------------------
-- FIRST_LINE state
--------------------
        when FIRST_LINE =>
          if(s_data_valid_fe = '1') then
            s_state <= MID_RANGE;
          else
            s_state <= FIRST_LINE;
          end if;
--------------------
-- MID_RANGE state
--------------------
        when MID_RANGE =>
          if(V_COUNTER_I >= V_RES_I) then
            s_state <= WAIT_state;
          else
            s_state <= MID_RANGE;
          end if;
          s_data_valid_o <= DATA_VALID_I;
--------------------
-- WAIT_state
--------------------
when WAIT_state =>
			if(s_data_valid_o = '0') then
				s_wait_counter <= s_wait_counter + '1';
			end if;
			if(s_wait_counter = s_l_dv_count) then 
				s_state <= LAST_LINE;
				s_wait_counter <= (others => '0');
            else
            s_state <= WAIT_state;
			end if;
           s_data_valid_o <= '0';
--------------------
-- LAST_LINE state
--------------------
        when LAST_LINE =>
          s_data_valid_o <= '1';
          if(s_h_counter = s_h_res) then
            s_state        <= IDLE;
            s_data_valid_o <= '0';
--            s_last_pixel   <= '1';
          else
            s_state <= LAST_LINE;
          end if;
--------------------
-- OTHERS state
--------------------
        when others =>
          s_state        <= IDLE;
          s_data_valid_o <= '0';
--          s_last_pixel   <= '0';
      end case;
    end if;
  end process;

--------------------------------------------------------------------------
-- Name       : H_V_COUNT_GEN
-- Description: Generates the horizontal and vertical counter value 
--------------------------------------------------------------------------
  H_V_COUNT_GEN : process (RESETN_I, SYS_CLK_I)
  begin
    if(RESETN_I = '0')then
      s_h_counter <= (others => '0');
      s_v_counter <= (others => '0');
    elsif(rising_edge(SYS_CLK_I))then
      if(s_state = IDLE) then
        s_h_counter <= (others => '0');
        s_v_counter <= (others => '0');
      elsif(s_state = MID_RANGE or s_state = LAST_LINE) then
        if(s_data_valid_o = '1') then
          s_h_counter <= s_h_counter + '1';
        end if;
        if(s_data_valid_fe = '1') then
          s_v_counter <= s_v_counter + '1';
          s_h_counter <= (others => '0');
        end if;
      end if;
    end if;
  end process;


--=================================================================================================
-- Component Instantiations
--=================================================================================================
  --NA--

end READ_LSRAM;

-- ****************************************************************************
--
--    File Name    : ramDualPort_bayer.vhd 

--    Description  : This module implements dual port ram .

-- Targeted device : Microsemi-SoC                     
-- Author          : India Solutions Team

-- SVN Revision Information:
-- SVN $Revision: TBD
-- SVN $Date: TBD
--
--
--
-- COPYRIGHT 2018 BY MICROSEMI 
-- THE INFORMATION CONTAINED IN THIS DOCUMENT IS SUBJECT TO LICENSING RESTRICTIONS 
-- FROM MICROSEMI CORP.  IF YOU ARE NOT IN POSSESSION OF WRITTEN AUTHORIZATION FROM 
-- MICROSEMI FOR USE OF THIS FILE, THEN THE FILE SHOULD BE IMMEDIATELY DESTROYED AND 
-- NO BACK-UP OF THE FILE SHOULD BE MADE. 
--
--
-- **************************************************************************** 

library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;


entity ramDualPort_bayer_4k is
  generic (DATA_WIDTH    : integer := 32;
           ADDRESS_WIDTH : integer := 11;
           BUFF_DEPTH    : integer := 1280
           );
  port(
    --Inputs                                                                                                            
    clk    : in std_logic;
    we_a   : in std_logic;
    we_b   : in std_logic;
    addr_a : in std_logic_vector ((ADDRESS_WIDTH -1) downto 0);
    addr_b : in std_logic_vector ((ADDRESS_WIDTH -1) downto 0);
    data_a : in std_logic_vector ((DATA_WIDTH -1) downto 0);

    --Outputs
    q_b : out std_logic_vector ((DATA_WIDTH -1) downto 0)
    );
end ramDualPort_bayer_4k;

architecture rtl of ramDualPort_bayer_4k is

--Declare the RAM variable
  type t_ram_reg is array((BUFF_DEPTH-1) downto 0) of std_logic_vector ((DATA_WIDTH -1) downto 0);
  signal ram : t_ram_reg;

  attribute syn_ramstyle        : string;
  attribute syn_ramstyle of ram : signal is "lsram";

  signal q_b_reg : std_logic_vector ((DATA_WIDTH -1) downto 0);

begin

  q_b <= q_b_reg;

--*****************************************************************************************************************************
--********************************Process to write in to RAM array*************************************************************
--*****************************************************************************************************************************
  p_WrRam : process(clk)
  begin
    if rising_edge(clk) then
      if (we_a = '1') then
        if (conv_integer(addr_a) <= (BUFF_DEPTH-1)) then
          ram (conv_integer(addr_a)) <= data_a;
        else
          null;
        end if;
      end if;
    end if;
  end process p_WrRam;

--******************************************************************************************************************************
--********************************Process to read from RAM array****************************************************************
--******************************************************************************************************************************
  p_RdRam : process(clk)
  begin
    if rising_edge(clk) then
      if (we_b = '1') then
        null;
      else
        if (conv_integer(addr_b) <= (BUFF_DEPTH-1)) then
          q_b_reg <= ram (conv_integer(addr_b));
        else
          q_b_reg <= (others => '0');
        end if;
      end if;
    end if;
  end process p_RdRam;

end rtl;
--=================================================================================================
-- File Name                           : AXI4Lite_IF_BI.vhd

-- Targeted device                     : Microsemi-SoC
-- Author                              : India Solutions Team
--
-- COPYRIGHT 2021 BY MICROSEMI
-- THE INFORMATION CONTAINED IN THIS DOCUMENT IS SUBJECT TO LICENSING RESTRICTIONS FROM MICROSEMI
-- CORP. IF YOU ARE NOT IN POSSESSION OF WRITTEN AUTHORIZATION FROM MICROSEMI FOR USE OF THIS
-- FILE, THEN THE FILE SHOULD BE IMMEDIATELY DESTROYED AND NO BACK-UP OF THE FILE SHOULD BE MADE.
--
--=================================================================================================
--=================================================================================================
-- Libraries
--=================================================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;
--=================================================================================================
-- AXI4Lite_IF_BI entity declaration
--=================================================================================================
entity AXI4Lite_IF_BI is
  port (
-- Port list
    -- AXI4 reset
    AXI_RESETN_I : in std_logic;
    -- axi clk
    AXI_CLK_I    : in std_logic;

    -- axi write adrs channel
    AXI_AWVALID_I : in std_logic;

    AXI_AWREADY_O : out std_logic;

    AXI_AWADDR_I : in std_logic_vector (31 downto 0);

    AXI_AWPROT_I : in std_logic_vector(2 downto 0);

    AXI_AWBURST_I : in std_logic_vector(1 downto 0);
    -- axi write data channel
    AXI_WDATA_I   : in std_logic_vector (31 downto 0);

    AXI_WVALID_I : in std_logic;

    AXI_WREADY_O : out std_logic;

    AXI_WSTRB_I  : in  std_logic_vector(3 downto 0);
    -- axi write response channel
    AXI_BVALID_O : out std_logic;

    AXI_BREADY_I : in std_logic;

    AXI_BRESP_O   : out std_logic_vector(1 downto 0);
    -- axi read adrs channel
    AXI_ARVALID_I : in  std_logic;

    AXI_ARREADY_O : out std_logic;

    AXI_ARADDR_I : in std_logic_vector (31 downto 0);

    AXI_ARPROT_I : in std_logic_vector(2 downto 0);

    AXI_ARBURST_I : in  std_logic_vector(1 downto 0);
    -- axi read data channel
    AXI_RDATA_O   : out std_logic_vector (31 downto 0);

    AXI_RVALID_O : out std_logic;

    AXI_RREADY_I : in std_logic;

    AXI_RRESP_O : out std_logic_vector(1 downto 0);
    -- axi full signals
    AXI_AWID_I  : in  std_logic_vector(1 downto 0);

    AXI_AWLEN_I : in std_logic_vector(7 downto 0);

    AXI_AWSIZE_I : in std_logic_vector(2 downto 0);

    AXI_AWLOCK_I : in std_logic_vector(1 downto 0);

    AXI_AWCACHE_I : in std_logic_vector(3 downto 0);

    AXI_AWUSER_I : in std_logic;

    AXI_AWQOS_I : in std_logic_vector(3 downto 0);

    AXI_AWREGION_I : in std_logic_vector(3 downto 0);

    AXI_WLAST_I : in std_logic;

    AXI_WUSER_I : in std_logic;

    AXI_BUSER_O : out std_logic;

    AXI_ARUSER_I : in std_logic;

    AXI_RUSER_O : out std_logic;

    AXI_RID_O : out std_logic_vector(1 downto 0);

    AXI_RLAST_O : out std_logic;

    AXI_BID_O : out std_logic_vector(1 downto 0);

    AXI_ARID_I : in std_logic_vector(1 downto 0);

    AXI_ARLEN_I : in std_logic_vector(7 downto 0);

    AXI_ARSIZE_I : in std_logic_vector(2 downto 0);

    AXI_ARLOCK_I : in std_logic_vector(1 downto 0);

    AXI_ARCACHE_I : in std_logic_vector(3 downto 0);

    AXI_ARQOS_I : in std_logic_vector(3 downto 0);

    AXI_ARREGION_I : in std_logic_vector(3 downto 0);

    bayer_format_o : out std_logic_vector(1 downto 0)
    );
end AXI4Lite_IF_BI;
--=================================================================================================
-- AXI4Lite_IF_BI architecture body
--=================================================================================================
architecture AXI4Lite_IF_BI of AXI4Lite_IF_BI is
--=================================================================================================
-- Component declarations
--=================================================================================================
  component AXI4LITE_SUB_BLK_BI is
    port (
      RESETN_I          : in  std_logic;
      CLK_I             : in  std_logic;
      AWVALID_I         : in  std_logic;
      AWREADY_O         : out std_logic;
      AWADDR_I          : in  std_logic_vector (31 downto 0);
      AWPROT_I          : in  std_logic_vector(2 downto 0);
      AWBURST_I         : in  std_logic_vector(1 downto 0);
      AWSIZE_I          : in  std_logic_vector(2 downto 0);
      AWID_I            : in  std_logic_vector(1 downto 0);
      AWLEN_I           : in  std_logic_vector(7 downto 0);
      WDATA_I           : in  std_logic_vector (31 downto 0);
      WVALID_I          : in  std_logic;
      WREADY_O          : out std_logic;
      WSTRB_I           : in  std_logic_vector(3 downto 0);
      BVALID_O          : out std_logic;
      BREADY_I          : in  std_logic;
      BRESP_O           : out std_logic_vector(1 downto 0);
      BID_O             : out std_logic_vector(1 downto 0);
      AWREGION_I        : in  std_logic_vector(3 downto 0);
      ARVALID_I         : in  std_logic;
      ARREADY_O         : out std_logic;
      ARADDR_I          : in  std_logic_vector (31 downto 0);
      ARPROT_I          : in  std_logic_vector(2 downto 0);
      ARBURST_I         : in  std_logic_vector(1 downto 0);
      ARLOCK_I          : in  std_logic_vector(1 downto 0);
      ARCACHE_I         : in  std_logic_vector(3 downto 0);
      ARQOS_I           : in  std_logic_vector(3 downto 0);
      ARSIZE_I          : in  std_logic_vector(2 downto 0);
      ARLEN_I           : in  std_logic_vector(7 downto 0);
      ARID_I            : in  std_logic_vector(1 downto 0);
      RDATA_O           : out std_logic_vector (31 downto 0);
      RVALID_O          : out std_logic;
      RREADY_I          : in  std_logic;
      RRESP_O           : out std_logic_vector(1 downto 0);
      RID_O             : out std_logic_vector(1 downto 0);
      RLAST_O           : out std_logic;
      BUSER_O           : out std_logic;
      RUSER_O           : out std_logic;
      ARUSER_I          : in  std_logic;
      ARREGION_I        : in  std_logic_vector(3 downto 0);
      AWUSER_I          : in  std_logic;
      AWQOS_I           : in  std_logic_vector(3 downto 0);
      AWLOCK_I          : in  std_logic_vector(1 downto 0);
      AWCACHE_I         : in  std_logic_vector(3 downto 0);
      WUSER_I           : in  std_logic;
      WLAST_I           : in  std_logic;
      USER_DATA_VALID_O : out std_logic;
      USER_AWADDR_O     : out std_logic_vector(31 downto 0);
      USER_WDATA_O      : out std_logic_vector(31 downto 0);
      USER_ARADDR_O     : out std_logic_vector(31 downto 0);
      USER_RDATA_I      : in  std_logic_vector(31 downto 0)
      );
  end component;

  component AXI4LITE_USR_BLK_BI is
    port (
      RESETN_I          : in  std_logic;
      CLK_I             : in  std_logic;
      USER_DATA_VALID_I : in  std_logic;
      USER_AWADDR_I     : in  std_logic_vector(31 downto 0);
      USER_WDATA_I      : in  std_logic_vector(31 downto 0);
      USER_ARADDR_I     : in  std_logic_vector(31 downto 0);
      USER_RDATA_O      : out std_logic_vector(31 downto 0);
      BAYER_FORMAT_O    : out std_logic_vector(1 downto 0)
      );
  end component;
--=================================================================================================
-- Synthesis Attributes
--=================================================================================================
--NA--
--=================================================================================================
-- Signal declarations
--=================================================================================================
  signal s_user_data_valid : std_logic;
  signal s_user_awaddr     : std_logic_vector(31 downto 0);
  signal s_user_wdata      : std_logic_vector(31 downto 0);
  signal s_user_araddr     : std_logic_vector(31 downto 0);
  signal s_user_rdata      : std_logic_vector(31 downto 0);

begin
--=================================================================================================
-- Top level output port assignments
--=================================================================================================
--NA--
--=================================================================================================
-- Generate blocks
--=================================================================================================
--NA--
--=================================================================================================
-- Asynchronous blocks
--=================================================================================================
--NA--
--=================================================================================================
-- Synchronous blocks
--=================================================================================================
--NA--             
--=================================================================================================
-- Component Instantiations
--=================================================================================================
  AXI4LITE_SUB_BLK_BI_INST : AXI4LITE_SUB_BLK_BI
    port map(
      RESETN_I          => AXI_RESETN_I,
      CLK_I             => AXI_CLK_I,
      AWVALID_I         => AXI_AWVALID_I,
      AWREADY_O         => AXI_AWREADY_O,
      AWADDR_I          => AXI_AWADDR_I,
      AWPROT_I          => AXI_AWPROT_I,
      AWBURST_I         => AXI_AWBURST_I,
      AWSIZE_I          => AXI_AWSIZE_I,
      WDATA_I           => AXI_WDATA_I,
      WVALID_I          => AXI_WVALID_I,
      WREADY_O          => AXI_WREADY_O,
      WSTRB_I           => AXI_WSTRB_I,
      BVALID_O          => AXI_BVALID_O,
      BREADY_I          => AXI_BREADY_I,
      BRESP_O           => AXI_BRESP_O,
      RDATA_O           => AXI_RDATA_O,
      RVALID_O          => AXI_RVALID_O,
      RREADY_I          => AXI_RREADY_I,
      RRESP_O           => AXI_RRESP_O,
      AWREGION_I        => AXI_AWREGION_I,
      ARVALID_I         => AXI_ARVALID_I,
      ARREADY_O         => AXI_ARREADY_O,
      ARADDR_I          => AXI_ARADDR_I,
      ARPROT_I          => AXI_ARPROT_I,
      ARBURST_I         => AXI_ARBURST_I,
      ARREGION_I        => AXI_ARREGION_I,
      ARLOCK_I          => AXI_ARLOCK_I,
      ARCACHE_I         => AXI_ARCACHE_I,
      ARQOS_I           => AXI_ARQOS_I,
      ARSIZE_I          => AXI_ARSIZE_I,
      ARLEN_I           => AXI_ARLEN_I,
      ARID_I            => AXI_ARID_I,
      AWUSER_I          => AXI_AWUSER_I,
      AWQOS_I           => AXI_AWQOS_I,
      AWLOCK_I          => AXI_AWLOCK_I,
      AWCACHE_I         => AXI_AWCACHE_I,
      WUSER_I           => AXI_WUSER_I,
      WLAST_I           => AXI_WLAST_I,
      AWID_I            => AXI_AWID_I,
      AWLEN_I           => AXI_AWLEN_I,
      RLAST_O           => AXI_RLAST_O,
      BUSER_O           => AXI_BUSER_O,
      RUSER_O           => AXI_RUSER_O,
      ARUSER_I          => AXI_ARUSER_I,
      USER_DATA_VALID_O => s_user_data_valid,
      USER_AWADDR_O     => s_user_awaddr,
      USER_WDATA_O      => s_user_wdata,
      USER_ARADDR_O     => s_user_araddr,
      USER_RDATA_I      => s_user_rdata
      );

  AXI4LITE_USR_BLK_BI_INST : AXI4LITE_USR_BLK_BI
    port map(
      RESETN_I          => AXI_RESETN_I,
      CLK_I             => AXI_CLK_I,
      USER_DATA_VALID_I => s_user_data_valid,
      USER_AWADDR_I     => s_user_awaddr,
      USER_WDATA_I      => s_user_wdata,
      USER_ARADDR_I     => s_user_araddr,
      USER_RDATA_O      => s_user_rdata,
      BAYER_FORMAT_O    => BAYER_FORMAT_O

      );
end architecture AXI4Lite_IF_BI;
--=================================================================================================
-- File Name                           : AXI4LITE_SUB_BLK_BI.vhd

-- Targeted device                     : Microsemi-SoC
-- Author                              : India Solutions Team
--
-- COPYRIGHT 2021 BY MICROSEMI
-- THE INFORMATION CONTAINED IN THIS DOCUMENT IS SUBJECT TO LICENSING RESTRICTIONS FROM MICROSEMI
-- CORP. IF YOU ARE NOT IN POSSESSION OF WRITTEN AUTHORIZATION FROM MICROSEMI FOR USE OF THIS
-- FILE, THEN THE FILE SHOULD BE IMMEDIATELY DESTROYED AND NO BACK-UP OF THE FILE SHOULD BE MADE.
--
--=================================================================================================
--=================================================================================================
-- Libraries
--=================================================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;
--=================================================================================================
-- AXI4LITE_SUB_BLK_BI entity declaration
--=================================================================================================
entity AXI4LITE_SUB_BLK_BI is
  port (
-- Port list
    -- AXI4 reset
    RESETN_I          : in  std_logic;
    -- axi clk                                  
    CLK_I             : in  std_logic;
    -- axi write adrs channel-awvalid           
    AWVALID_I         : in  std_logic;
    -- axi write adrs channel-awready           
    AWREADY_O         : out std_logic;
    -- axi write adrs channel-awaddr            
    AWADDR_I          : in  std_logic_vector (31 downto 0);
    -- axi write adrs channel-awprot            
    AWPROT_I          : in  std_logic_vector(2 downto 0);
    -- axi write adrs channel-burst type        
    AWBURST_I         : in  std_logic_vector(1 downto 0);
    -- axi write data channel-write data        
    WDATA_I           : in  std_logic_vector (31 downto 0);
    -- axi write data channel-wvalid            
    WVALID_I          : in  std_logic;
    -- axi write data channel-wready            
    WREADY_O          : out std_logic;
    -- axi write adrs channel strobe            
    WSTRB_I           : in  std_logic_vector(3 downto 0);
    -- axi write response channel valid         
    BVALID_O          : out std_logic;
    -- axi write response channel-ready         
    BREADY_I          : in  std_logic;
    -- axi write response                       
    BRESP_O           : out std_logic_vector(1 downto 0);
    -- axi read adrs channel arvalid            
    ARVALID_I         : in  std_logic;
    -- axi read adrs channel arready            
    ARREADY_O         : out std_logic;
    -- axi read adrs channel addr               
    ARADDR_I          : in  std_logic_vector (31 downto 0);
    -- axi read adrs channel arprot             
    ARPROT_I          : in  std_logic_vector(2 downto 0);
    -- axi read adrs channel arburst            
    ARBURST_I         : in  std_logic_vector(1 downto 0);
    -- axi read data channel data               
    RDATA_O           : out std_logic_vector (31 downto 0);
    -- axi read data channel valid              
    RVALID_O          : out std_logic;
    -- axi read data channel ready              
    RREADY_I          : in  std_logic;
    -- axi read data channel response           
    RRESP_O           : out std_logic_vector(1 downto 0);
    -- axi address write ID                     
    AWID_I            : in  std_logic_vector(1 downto 0);
    -- axi burst length                         
    AWLEN_I           : in  std_logic_vector(7 downto 0);
    -- axi burst size                           
    AWSIZE_I          : in  std_logic_vector(2 downto 0);
    -- axi lock                                 
    AWLOCK_I          : in  std_logic_vector(1 downto 0);
    -- axi cache                                
    AWCACHE_I         : in  std_logic_vector(3 downto 0);
    -- axi awuser                               
    AWUSER_I          : in  std_logic;
    -- axi qos                                  
    AWQOS_I           : in  std_logic_vector(3 downto 0);
    -- axi region                               
    AWREGION_I        : in  std_logic_vector(3 downto 0);
    -- axi last                                 
    WLAST_I           : in  std_logic;
    -- axi wuser                                
    WUSER_I           : in  std_logic;
    -- axi buser                                
    BUSER_O           : out std_logic;
    -- axi aruser                               
    ARUSER_I          : in  std_logic;
    -- axi ruser                                
    RUSER_O           : out std_logic;
    -- axi RID                                  
    RID_O             : out std_logic_vector(1 downto 0);
    -- axi read last                            
    RLAST_O           : out std_logic;
    -- axi BID                                  
    BID_O             : out std_logic_vector(1 downto 0);
    -- axi RID                                  
    ARID_I            : in  std_logic_vector(1 downto 0);
    -- axi read length                          
    ARLEN_I           : in  std_logic_vector(7 downto 0);
    -- axi read size                            
    ARSIZE_I          : in  std_logic_vector(2 downto 0);
    -- axi read lock                            
    ARLOCK_I          : in  std_logic_vector(1 downto 0);
    -- axi read cache                           
    ARCACHE_I         : in  std_logic_vector(3 downto 0);
    -- axi read qos                             
    ARQOS_I           : in  std_logic_vector(3 downto 0);
    -- axi read region                          
    ARREGION_I        : in  std_logic_vector(3 downto 0);
    -- user logic ports -  data valid
    USER_DATA_VALID_O : out std_logic;
    -- user logic ports - write address
    USER_AWADDR_O     : out std_logic_vector(31 downto 0);
    -- user logic ports -  write data
    USER_WDATA_O      : out std_logic_vector(31 downto 0);
    -- user logic ports - read address
    USER_ARADDR_O     : out std_logic_vector(31 downto 0);
    -- user logic ports - read data     
    USER_RDATA_I      : in  std_logic_vector(31 downto 0)

    );
end AXI4LITE_SUB_BLK_BI;
--=================================================================================================
-- AXI4LITE_SUB_BLK_BI architecture body
--=================================================================================================
architecture AXI4LITE_SUB_BLK_BI of AXI4LITE_SUB_BLK_BI is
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
  type state is (a, b, c, d);
  signal s_state   : state;
  signal s_wready  : std_logic;
  signal s_awready : std_logic;
  signal s_arready : std_logic;
  signal s_bvalid  : std_logic;
  signal s_rvalid  : std_logic;

begin
--=================================================================================================
-- Top level output port assignments
--=================================================================================================
  WREADY_O  <= s_wready;
  AWREADY_O <= s_awready;
  ARREADY_O <= s_arready;
  RDATA_O   <= USER_RDATA_I;
  RVALID_O  <= s_rvalid;
  RRESP_O   <= "00";
  BVALID_O  <= s_bvalid;
  BUSER_O   <= '0';
  RUSER_O   <= '0';
  RID_O     <= "00";
  RLAST_O   <= '0';
  BID_O     <= AWID_I;
--=================================================================================================
-- Generate blocks
--=================================================================================================
--NA--
--=================================================================================================
-- Asynchronous blocks
--=================================================================================================
--NA--
--=================================================================================================
-- Synchronous blocks
--=================================================================================================
--------------------------------------------------------------------------
-- Name       : P_WRITE_DATA
-- Description: DECODE THE AXI DATA AND GENERATE USER DATA
--------------------------------------------------------------------------
  P_WRITE_DATA :
  process (RESETN_I, CLK_I)
  begin
    if RESETN_I = '0' then
      USER_AWADDR_O     <= (others => '0');
      USER_DATA_VALID_O <= '0';
      s_awready         <= '0';
      s_wready          <= '0';
      s_state           <= a;
      s_bvalid          <= '0';

    elsif (RISING_EDGE (CLK_I)) then
      case s_state is
        when a =>
          if (AWVALID_I = '1' and WVALID_I = '1') then
            USER_AWADDR_O     <= AWADDR_I;
            USER_DATA_VALID_O <= '1';
            USER_WDATA_O      <= WDATA_I;
            s_state           <= d;
            s_awready         <= '1';
            s_wready          <= '1';
            s_bvalid          <= '1';
          elsif (AWVALID_I = '1') then
            s_awready         <= '1';
            s_wready          <= '0';
            USER_AWADDR_O     <= AWADDR_I;
            s_state           <= b;
            USER_DATA_VALID_O <= '0';
          elsif (WVALID_I = '1') then
            s_awready         <= '0';
            s_wready          <= '1';
            USER_WDATA_O      <= WDATA_I;
            s_state           <= c;
            USER_DATA_VALID_O <= '0';
          end if;
        when b =>
          if (WVALID_I = '1') then
            USER_WDATA_O      <= WDATA_I;
            USER_DATA_VALID_O <= '1';
            s_state           <= d;
            s_wready          <= '1';
            s_bvalid          <= '1';
          end if;
          s_awready <= '0';
        when c =>
          if (AWVALID_I = '1') then
            USER_AWADDR_O     <= AWADDR_I;
            USER_DATA_VALID_O <= '1';
            s_state           <= d;
            s_bvalid          <= '1';
          end if;
          s_wready <= '0';
        when d =>
          USER_DATA_VALID_O <= '0';
          s_awready         <= '0';
          s_wready          <= '0';
          if (BREADY_I = '1') then
            s_state  <= a;
            s_bvalid <= '0';
          end if;
        when others => null;
      end case;
    end if;
  end process;
--------------------------------------------------------------------------
-- Name       : P_READ_DATA
-- Description: DECODE THE AXI DATA AND GENERATE USER DATA
--------------------------------------------------------------------------      
  P_READ_DATA :
  process (RESETN_I, CLK_I)
  begin
    if RESETN_I = '0' then
      s_rvalid <= '0';
    elsif (RISING_EDGE (CLK_I)) then
      if (ARVALID_I = '1' and s_arready = '1') then
        USER_ARADDR_O <= ARADDR_I;
      end if;
      if (ARVALID_I = '1' and s_arready = '1' and s_rvalid = '0') then
        s_rvalid <= '1';
      elsif (RREADY_I = '1' and s_rvalid = '1') then
        s_rvalid <= '0';
      end if;
    end if;
  end process;
--------------------------------------------------------------------------
-- Name       : P_RESPONSE
-- Description: OUTPUT ON RESPONSE CAHNNEL
--------------------------------------------------------------------------
  P_RESPONSE :
  process (RESETN_I, CLK_I)
  begin
    if RESETN_I = '0' then
      BRESP_O   <= "11";
      s_arready <= '0';
    elsif (RISING_EDGE (CLK_I)) then
      if (AWBURST_I = "01" and AWVALID_I = '1')then
        BRESP_O <= "00";
      else
        BRESP_O <= "10";
      end if;
      s_arready <= '1';
    end if;
  end process;
--=================================================================================================
-- Component Instantiations
--=================================================================================================
--NA--
end architecture AXI4LITE_SUB_BLK_BI;
--=================================================================================================
-- File Name                           : AXI4LITE_USR_BLK_BI.vhd

-- Targeted device                     : Microsemi-SoC
-- Author                              : India Solutions Team
--
-- COPYRIGHT 2021 BY MICROSEMI
-- THE INFORMATION CONTAINED IN THIS DOCUMENT IS SUBJECT TO LICENSING RESTRICTIONS FROM MICROSEMI
-- CORP. IF YOU ARE NOT IN POSSESSION OF WRITTEN AUTHORIZATION FROM MICROSEMI FOR USE OF THIS
-- FILE, THEN THE FILE SHOULD BE IMMEDIATELY DESTROYED AND NO BACK-UP OF THE FILE SHOULD BE MADE.
--
--=================================================================================================
--=================================================================================================
-- Libraries
--=================================================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;
--=================================================================================================
-- AXI4LITE_USR_BLK_BI entity declaration
--=================================================================================================
entity AXI4LITE_USR_BLK_BI is
  port (
-- Port list
    -- AXI4 reset
    RESETN_I          : in  std_logic;
    -- AXI4 clock       
    CLK_I             : in  std_logic;
    -- user logic ports -  data valid
    USER_DATA_VALID_I : in  std_logic;
    -- user logic ports - write address
    USER_AWADDR_I     : in  std_logic_vector(31 downto 0);
    -- user logic ports -  write data
    USER_WDATA_I      : in  std_logic_vector(31 downto 0);
    -- user logic ports - read address
    USER_ARADDR_I     : in  std_logic_vector(31 downto 0);
    -- user logic ports - read data     
    USER_RDATA_O      : out std_logic_vector(31 downto 0);

    BAYER_FORMAT_O : out std_logic_vector(1 downto 0)

    );
end AXI4LITE_USR_BLK_BI;
--=================================================================================================
-- AXI4LITE_USR_BLK_BI architecture body
--=================================================================================================
architecture AXI4LITE_USR_BLK_BI of AXI4LITE_USR_BLK_BI is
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
  constant C_BAYER_FORMAT_ADDR : std_logic_vector(11 downto 0) := x"000";
  constant C_USER_ADDR_0       : std_logic_vector(11 downto 0) := x"040";
  constant C_USER_ADDR_1       : std_logic_vector(11 downto 0) := x"044";
  signal s_bayer               : std_logic_vector(31 downto 0);
  signal s_user_data_0         : std_logic_vector(31 downto 0);
  signal s_user_data_1         : std_logic_vector(31 downto 0);
begin
--=================================================================================================
-- Top level output port assignments
--=================================================================================================
  BAYER_FORMAT_O(1 downto 0) <= s_bayer(1 downto 0);
--=================================================================================================
-- Generate blocks
--=================================================================================================
--NA--
--=================================================================================================
-- Asynchronous blocks
--=================================================================================================
--NA--

--------------------------------------------------------------------------
-- Name       : READ_DECODE_PROC
-- Description: Process implements the AXI4 read operation
--------------------------------------------------------------------------
  WRITE_DECODE_PROC :
  process (RESETN_I, CLK_I)
  begin
    if(RESETN_I = '0')then
      s_bayer(1 downto 0) <= "11";
      s_user_data_0       <= x"01234567";
      s_user_data_1       <= x"89abcdef";

    elsif (CLK_I'event and CLK_I = '1') then
      if (USER_DATA_VALID_I = '1') then
        case USER_AWADDR_I(11 downto 0) is
--------------------
-- C_BAYER_FORMAT_ADDR
--------------------
          when C_BAYER_FORMAT_ADDR(11 downto 0) =>
            s_bayer <= USER_WDATA_I(31 downto 0);
--------------------
-- USER READ WRITE REGISTERS
--------------------
          when C_USER_ADDR_0(11 downto 0) =>
            s_user_data_0 <= USER_WDATA_I(31 downto 0);

          when C_USER_ADDR_1(11 downto 0) =>
            s_user_data_1 <= USER_WDATA_I(31 downto 0);
--------------------
-- OTHERS
--------------------
          when others =>
            null;
        end case;
      end if;
    end if;
  end process;
--=================================================================================================
-- Synchronous blocks
--=================================================================================================
--------------------------------------------------------------------------
-- Name       : READ_DECODE_PROC
-- Description: Process implements the AXI4 write operation
--------------------------------------------------------------------------
  READ_DECODE_PROC :
  process (USER_ARADDR_I, s_user_data_0, s_user_data_1, s_bayer)
  begin
    case USER_ARADDR_I(11 downto 0) is
--------------------
-- C_RGB_SUM_ADDR
--------------------
      when C_BAYER_FORMAT_ADDR(11 downto 0) =>
        USER_RDATA_O <= s_bayer;
--------------------
-- USER READ WRITE REGISTERS
--------------------
      when C_USER_ADDR_0(11 downto 0) =>
        USER_RDATA_O <= s_user_data_0;

      when C_USER_ADDR_1(11 downto 0) =>
        USER_RDATA_O <= s_user_data_1;
--------------------
-- OTHERS
--------------------
      when others =>
        USER_RDATA_O <= (others => '0');
    end case;
  end process;
--=================================================================================================
-- Component Instantiations
--=================================================================================================
--NA--
end architecture AXI4LITE_USR_BLK_BI;
-- ********************************************************************/ 
-- Microsemi Corporation Proprietary and Confidential 
-- Copyright 2020 Microsemi Corporation.  All rights reserved.
--
-- ANY USE OR REDISTRIBUTION IN PART OR IN WHOLE MUST BE HANDLED IN 
-- ACCORDANCE WITH THE MICROSEMI LICENSE AGREEMENT AND MUST BE APPROVED 
-- IN ADVANCE IN WRITING.  
--  
-- Revision Information:        1.0
-- Date:                                    01/22/2021 
-- Description:  AXI4 Streaming Template for synchronous operation
-- This template assume entire system and AXI4 Streaming Bus use the same clock
-- Cross-clock domain handling or back pressure features are NOT supported
--      ** AXI4 Streaming Interface **
--      ACLK            All signals are synchronous to this clock
--      ARESETN         Asynchronous active low reset
--      TDATA           Frame data is transmitted on this bus
--      TVALID          Indicates that the source is ready to send data
--      TREADY          Indicates that the sink is ready to accept data
--      TLAST           Indicates End-of-Frame
--      TID             Needed for switch
--      TDEST           Needed for switch
--      TUSER           Reserved for SOF etc
--
--      ** AXI4 Lite Interface (Configuration) **
--      ** Not Defined ** 
--      
--      Questions / Open Action Items:
--      AXI4 Lite interface needs to be defined for control signals
--
-- Limitations:
--  TID, TDEST, TKEEP, TSTRB not supported              
--
-- Recommendations:
--              
-- Update History:
--              12/07 - Interface defined
--              12/10 - Initial version
--              01/04 - Update for sync interface
--      01/22 - Update for TUSER support                                
-- SVN Revision Information:
-- SVN $Revision: $
-- SVN $Date: $
-- Resolved SARs
-- SAR      Date     Who   Description
-- *********************************************************************/ 
--=================================================================================================
-- Libraries
--=================================================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_UNSIGNED.all;
use IEEE.NUMERIC_STD.all;
--=================================================================================================
-- AXI4S_INITIATOR entity declaration
--=================================================================================================
-- Takes native video interface data and converts to AXI4S
entity AXI4S_INITIATOR_BAYER is
  generic(
    G_PIXELS     : integer               := 1;
    -- Specifies the R, G, B pixel data width
    G_DATA_WIDTH : integer range 8 to 96 := 8
    );
  port (
-- Port List 
-- System reset 
    RESETN_I : in std_logic;

    -- System clock
    SYS_CLK_I : in std_logic;
    -- R, G, B Data Input
    DATA_I    : in std_logic_vector(3*G_PIXELS*G_DATA_WIDTH-1 downto 0);

    -- Specifies the input data is valid or not
    DATA_VALID_I : in std_logic;

    -- Specifies the EOF signal
    EOF_I : in std_logic;

    TUSER_O : out std_logic_vector(3 downto 0);

    -- Data input
    TDATA_O : out std_logic_vector(3*G_PIXELS*G_DATA_WIDTH-1 downto 0);

    TSTRB_O : out std_logic_vector(G_DATA_WIDTH/8 - 1 downto 0);

    TKEEP_O : out std_logic_vector(G_DATA_WIDTH/8 - 1 downto 0);

    TLAST_O  : out std_logic;
    -- Specifies the valid control signal
    TVALID_O : out std_logic

    );
end AXI4S_INITIATOR_BAYER;
--=================================================================================================
-- Architecture body
--=================================================================================================
architecture AXI4S_INITIATOR_BAYER of AXI4S_INITIATOR_BAYER is
--=================================================================================================
-- Component declarations
--=================================================================================================
--NA--
--=================================================================================================
-- Signal declarations
--=================================================================================================
  signal s_tvalid_fe       : std_logic;
  signal s_data_valid_dly1 : std_logic;
  signal s_eof_dly1        : std_logic;
  signal s_data_dly1       : std_logic_vector(3*G_PIXELS*G_DATA_WIDTH-1 downto 0);
begin
--=================================================================================================
-- Top level port assignments
--=================================================================================================
  TDATA_O             <= s_data_dly1;
  TVALID_O            <= s_data_valid_dly1;
  TLAST_O             <= s_tvalid_fe;
  TUSER_O(0)          <= s_eof_dly1;
  TUSER_O(3 downto 1) <= (others => '0');
  TSTRB_O             <= (others => '1');
  TKEEP_O             <= (others => '1');

--=================================================================================================
-- Asynchronous blocks
--=================================================================================================
  s_tvalid_fe <= s_data_valid_dly1 and not(DATA_VALID_I);
--=================================================================================================
-- Synchronous blocks
--=================================================================================================
--------------------------------------------------------------------------
-- Name       : SIGNAL_DELAY
-- Description: Process to delay signal and find rising edge
--------------------------------------------------------------------------
  SIGNAL_DELAY :
  process(SYS_CLK_I, RESETN_I)
  begin
    if (RESETN_I = '0') then
      s_eof_dly1        <= '0';
      s_data_valid_dly1 <= '0';
      s_data_dly1       <= (others => '0');
    elsif rising_edge(SYS_CLK_I) then
      s_data_dly1       <= DATA_I;
      s_data_valid_dly1 <= DATA_VALID_I;
      s_eof_dly1        <= EOF_I;
    end if;
  end process;
--=================================================================================================
-- Component Instantiations
--=================================================================================================
--NA--
end AXI4S_INITIATOR_BAYER;

library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_UNSIGNED.all;
use IEEE.NUMERIC_STD.all;
--=================================================================================================
-- AXI4S_TARGET entity declaration
--=================================================================================================
-- Takes AXI4S and converts to native video interface data
entity AXI4S_TARGET_BAYER is
  generic(
-- Generic List
    G_PIXELS     : integer               := 1;
    -- Specifies the R, G, B pixel data width
    G_DATA_WIDTH : integer range 8 to 96 := 8
    );
  port (
-- Port List 
    -- Data input
    TDATA_I : in std_logic_vector(G_PIXELS*G_DATA_WIDTH-1 downto 0);

    -- Specifies the valid control signal
    TVALID_I : in std_logic;

    TREADY_O : out std_logic;

    TUSER_I : in std_logic_vector(3 downto 0);

    -- R, G, B Data Output
    DATA_O : out std_logic_vector(G_PIXELS*G_DATA_WIDTH-1 downto 0);

    -- Specifies the output data is valid or not
    DATA_VALID_O : out std_logic;

    -- Specifies the EOF signal
    EOF_O : out std_logic

    );
end AXI4S_TARGET_BAYER;
--=================================================================================================
-- Architecture body
--=================================================================================================
architecture AXI4S_TARGET_BAYER of AXI4S_TARGET_BAYER is
--=================================================================================================
-- Component declarations
--=================================================================================================
--NA--
--=================================================================================================
-- Signal declarations
--=================================================================================================
--NA--  
begin
--=================================================================================================
-- Top level port assignments
--=================================================================================================
  DATA_O       <= TDATA_I;
  DATA_VALID_O <= TVALID_I;
  EOF_O        <= TUSER_I(0);
  TREADY_O     <= '1';
--=================================================================================================
-- Component Instantiations
--=================================================================================================
--NA--
end AXI4S_TARGET_BAYER;