open_project -project {C:\CAM-LCD-disco-kit\hart-software-services\build/bootmode1/fpgenprogProject\proj_fp\proj_fp.pro}
enable_device -name {target} -enable 1
set_programming_file -name {target} -file {C:\CAM-LCD-disco-kit\hart-software-services\build/bootmode1/fpgenprogProject\proj_fp\target.ppd}
set_programming_action -action {PROGRAM} -name {target}
run_selected_actions
save_project
close_project
