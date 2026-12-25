set_device -family {PolarFireSoC} -die {MPFS095T} -speed {-1}
read_adl {C:\discovery-kit-reference-design-LCD-LVGL\MPFS_DISCOVERY\designer\MPFS_DISCOVERY_KIT\MPFS_DISCOVERY_KIT.adl}
read_afl {C:\discovery-kit-reference-design-LCD-LVGL\MPFS_DISCOVERY\designer\MPFS_DISCOVERY_KIT\MPFS_DISCOVERY_KIT.afl}
map_netlist
check_constraints {C:\discovery-kit-reference-design-LCD-LVGL\MPFS_DISCOVERY\constraint\timing_sdc_errors.log}
estimate_jitter -report {C:\discovery-kit-reference-design-LCD-LVGL\MPFS_DISCOVERY\designer\MPFS_DISCOVERY_KIT\timing_analysis_jitter_report.txt}
write_sdc -mode smarttime {C:\discovery-kit-reference-design-LCD-LVGL\MPFS_DISCOVERY\designer\MPFS_DISCOVERY_KIT\timing_analysis.sdc}
