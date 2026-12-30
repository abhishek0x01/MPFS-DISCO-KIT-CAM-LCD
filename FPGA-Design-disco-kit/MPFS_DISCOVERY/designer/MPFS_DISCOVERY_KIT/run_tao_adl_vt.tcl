set_device -family {PolarFireSoC} -die {MPFS095T} -speed {-1}
read_adl {C:\CAM-LCD-disco-kit\FPGA-Design-disco-kit\MPFS_DISCOVERY\designer\MPFS_DISCOVERY_KIT\MPFS_DISCOVERY_KIT.adl}
read_afl {C:\CAM-LCD-disco-kit\FPGA-Design-disco-kit\MPFS_DISCOVERY\designer\MPFS_DISCOVERY_KIT\MPFS_DISCOVERY_KIT.afl}
map_netlist
read_sdc {C:\CAM-LCD-disco-kit\FPGA-Design-disco-kit\MPFS_DISCOVERY\constraint\MPFS_DISCOVERY_KIT_derived_constraints.sdc}
check_constraints {C:\CAM-LCD-disco-kit\FPGA-Design-disco-kit\MPFS_DISCOVERY\constraint\timing_sdc_errors.log}
estimate_jitter -report {C:\CAM-LCD-disco-kit\FPGA-Design-disco-kit\MPFS_DISCOVERY\designer\MPFS_DISCOVERY_KIT\timing_analysis_jitter_report.txt}
write_sdc -mode smarttime {C:\CAM-LCD-disco-kit\FPGA-Design-disco-kit\MPFS_DISCOVERY\designer\MPFS_DISCOVERY_KIT\timing_analysis.sdc}
