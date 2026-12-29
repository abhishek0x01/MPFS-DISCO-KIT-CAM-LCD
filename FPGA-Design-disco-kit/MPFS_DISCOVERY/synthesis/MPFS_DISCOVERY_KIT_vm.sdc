# Written by Synplify Pro version map202503actsp1, Build 108R. Synopsys Run ID: sid1798541828 
# Top Level Design Parameters 

# Clocks 
create_clock -period 10.000 -waveform {0.000 5.000} -name {PF_CCC_C0_PF_CCC_C0_0_PF_CCC|pll_inst_0_clkint_12_inferred_clock} [get_pins {CLOCKS_AND_RESETS_0/CCC_FIC_x_CLK/PF_CCC_C0_0/pll_inst_0/OUT3}] 
create_clock -period 10.000 -waveform {0.000 5.000} -name {PF_CCC_C0_PF_CCC_C0_0_PF_CCC|pll_inst_0_clkint_8_inferred_clock} [get_pins {CLOCKS_AND_RESETS_0/CCC_FIC_x_CLK/PF_CCC_C0_0/pll_inst_0/OUT2}] 
create_clock -period 10.000 -waveform {0.000 5.000} -name {PF_CCC_C0_PF_CCC_C0_0_PF_CCC|pll_inst_0_clkint_4_inferred_clock} [get_pins {CLOCKS_AND_RESETS_0/CCC_FIC_x_CLK/PF_CCC_C0_0/pll_inst_0/OUT1}] 
create_clock -period 10.000 -waveform {0.000 5.000} -name {PF_CCC_C0_PF_CCC_C0_0_PF_CCC|pll_inst_0_clkint_0_inferred_clock} [get_pins {CLOCKS_AND_RESETS_0/CCC_FIC_x_CLK/PF_CCC_C0_0/pll_inst_0/OUT0}] 
create_clock -period 10.000 -waveform {0.000 5.000} -name {MPFS_DISCOVERY_KIT|REF_CLK_50MHz} [get_ports {REF_CLK_50MHz}] 
create_clock -period 10.000 -waveform {0.000 5.000} -name {PF_CCC_C2_PF_CCC_C2_0_PF_CCC|pll_inst_0_clkint_0_inferred_clock} [get_pins {CAMERA_DDR_1/IMX219_IF_TOP_0/PF_CCC_C2_0/PF_CCC_C2_0/pll_inst_0/OUT0}] 
create_clock -period 10.000 -waveform {0.000 5.000} -name {PF_IOD_GENERIC_RX_C0_PF_CLK_DIV_FIFO_PF_CLK_DIV_DELAY|CLK_DIV_OUT_inferred_clock} [get_pins {CAMERA_DDR_1/IMX219_IF_TOP_0/CAM_IOD_TIP_TOP_0/PF_IOD_GENERIC_RX_C0_0/PF_CLK_DIV_FIFO/I_CDD/Y_DIV}] 
create_clock -period 10.000 -waveform {0.000 5.000} -name {PF_IOD_GENERIC_RX_C0|CLK_0_Y_inferred_clock} [get_pins {CAMERA_DDR_1/IMX219_IF_TOP_0/CAM_IOD_TIP_TOP_0/PF_IOD_GENERIC_RX_C0_0/CLK_0/Y}] 

# Virtual Clocks 

# Generated Clocks 

# Paths Between Clocks 

# Multicycle Constraints 

# Point-to-point Delay Constraints 

# False Path Constraints 

# Output Load Constraints 

# Driving Cell Constraints 

# Input Delay Constraints 

# Output Delay Constraints 

# Wire Loads 

# Other Constraints 

# syn_hier Attributes 

# set_case Attributes 

# Clock Delay Constraints 
set Inferred_clkgroup_0 [list PF_CCC_C0_PF_CCC_C0_0_PF_CCC|pll_inst_0_clkint_12_inferred_clock]
set Inferred_clkgroup_1 [list PF_CCC_C0_PF_CCC_C0_0_PF_CCC|pll_inst_0_clkint_8_inferred_clock]
set Inferred_clkgroup_2 [list PF_CCC_C0_PF_CCC_C0_0_PF_CCC|pll_inst_0_clkint_4_inferred_clock]
set Inferred_clkgroup_3 [list PF_CCC_C0_PF_CCC_C0_0_PF_CCC|pll_inst_0_clkint_0_inferred_clock]
set Inferred_clkgroup_4 [list MPFS_DISCOVERY_KIT|REF_CLK_50MHz]
set Inferred_clkgroup_5 [list PF_CCC_C2_PF_CCC_C2_0_PF_CCC|pll_inst_0_clkint_0_inferred_clock]
set Inferred_clkgroup_6 [list PF_IOD_GENERIC_RX_C0_PF_CLK_DIV_FIFO_PF_CLK_DIV_DELAY|CLK_DIV_OUT_inferred_clock]
set Inferred_clkgroup_10 [list PF_IOD_GENERIC_RX_C0|CLK_0_Y_inferred_clock]
set_clock_groups -asynchronous -group $Inferred_clkgroup_0
set_clock_groups -asynchronous -group $Inferred_clkgroup_1
set_clock_groups -asynchronous -group $Inferred_clkgroup_2
set_clock_groups -asynchronous -group $Inferred_clkgroup_3
set_clock_groups -asynchronous -group $Inferred_clkgroup_4
set_clock_groups -asynchronous -group $Inferred_clkgroup_5
set_clock_groups -asynchronous -group $Inferred_clkgroup_6
set_clock_groups -asynchronous -group $Inferred_clkgroup_10

set_clock_groups -asynchronous -group [get_clocks {PF_CCC_C0_PF_CCC_C0_0_PF_CCC|pll_inst_0_clkint_12_inferred_clock}]
set_clock_groups -asynchronous -group [get_clocks {PF_CCC_C0_PF_CCC_C0_0_PF_CCC|pll_inst_0_clkint_8_inferred_clock}]
set_clock_groups -asynchronous -group [get_clocks {PF_CCC_C0_PF_CCC_C0_0_PF_CCC|pll_inst_0_clkint_4_inferred_clock}]
set_clock_groups -asynchronous -group [get_clocks {PF_CCC_C0_PF_CCC_C0_0_PF_CCC|pll_inst_0_clkint_0_inferred_clock}]
set_clock_groups -asynchronous -group [get_clocks {MPFS_DISCOVERY_KIT|REF_CLK_50MHz}]
set_clock_groups -asynchronous -group [get_clocks {PF_CCC_C2_PF_CCC_C2_0_PF_CCC|pll_inst_0_clkint_0_inferred_clock}]
set_clock_groups -asynchronous -group [get_clocks {PF_IOD_GENERIC_RX_C0_PF_CLK_DIV_FIFO_PF_CLK_DIV_DELAY|CLK_DIV_OUT_inferred_clock}]
set_clock_groups -asynchronous -group [get_clocks {PF_IOD_GENERIC_RX_C0|CLK_0_Y_inferred_clock}]

# syn_mode Attributes 

# Cells 

# Port DRC Rules 

# Input Transition Constraints 

# Unused constraints (intentionally commented out) 


# Non-forward-annotatable constraints (intentionally commented out) 

# Block Path constraints 

