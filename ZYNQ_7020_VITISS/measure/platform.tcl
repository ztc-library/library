# 
# Usage: To re-create this platform project launch xsct with below options.
# xsct G:\zynq_7020\ZYNQ_7020_VITISS\measure\platform.tcl
# 
# OR launch xsct and run below command.
# source G:\zynq_7020\ZYNQ_7020_VITISS\measure\platform.tcl
# 
# To create the platform in a different location, modify the -out option of "platform create" command.
# -out option specifies the output directory of the platform project.

platform create -name {measure}\
-hw {G:\zynq_7020\ZYNQ_7020_VITISS\design_1_wrappeR.xsa}\
-proc {ps7_cortexa9_0} -os {standalone} -out {G:/zynq_7020/ZYNQ_7020_VITISS}

platform write
platform generate -domains 
platform active {measure}
platform generate
domain active {zynq_fsbl}
bsp reload
domain active {standalone_domain}
bsp reload
platform config -updatehw {G:/zynq_7020/ZYNQ_7020_VITISS/design_1_wrapper1.xsa}
platform generate -domains 
platform clean
platform generate
platform clean
platform generate
platform active {measure}
platform config -updatehw {G:/zynq_7020/ZYNQ_7020_VITISS/design_1_wrapper2.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/ZYNQ_7020_VITISS/design_1_wrapper3.xsa}
platform clean
platform generate
platform clean
platform generate
platform active {measure}
platform config -updatehw {G:/zynq_7020/ZYNQ_7020_VITISS/design_1_wrapper4.xsa}
platform generate -domains 
platform active {measure}
domain active {zynq_fsbl}
bsp reload
bsp reload
bsp config stdout "ps7_uart_0"
bsp config stdin "ps7_uart_0"
bsp config stdin "ps7_uart_0"
bsp write
bsp reload
catch {bsp regenerate}
platform config -updatehw {G:/zynq_7020/ZYNQ_7020_VITISS/design_1_wrapper5.xsa}
platform generate -domains zynq_fsbl 
platform clean
platform generate
platform generate -domains standalone_domain,zynq_fsbl 
platform active {measure}
platform config -updatehw {G:/zynq_7020/ZYNQ_7020_VITISS/design_1_wrapper6.xsa}
platform generate -domains 
platform generate -domains 
bsp reload
domain active {standalone_domain}
bsp reload
bsp reload
platform config -updatehw {G:/1_hello_world/system_wrapper1.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/ZYNQ_7020_VITISS/system_wrapper1226.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/ZYNQ_7020_VITISS/design_1_wrapper1227.xsa}
platform generate -domains 
domain active {zynq_fsbl}
bsp reload
bsp reload
domain active {standalone_domain}
bsp reload
bsp reload
bsp reload
domain active {zynq_fsbl}
bsp reload
domain active {standalone_domain}
bsp reload
bsp reload
bsp reload
bsp reload
bsp config stdin "ps7_uart_1"
bsp config stdout "ps7_uart_1"
bsp write
bsp reload
catch {bsp regenerate}
platform active {measure}
domain active {zynq_fsbl}
bsp reload
domain active {standalone_domain}
bsp reload
bsp config stdin "ps7_uart_1"
bsp config pmu_sleep_timer "false"
bsp write
platform clean
platform generate
platform clean
platform generate
platform active {measure}
platform config -updatehw {G:/zynq_7020/ZYNQ_7020_VITISS/design_1_wrapper1229.xsa}
platform clean
platform clean
platform clean
platform config -updatehw {G:/zynq_7020/ZYNQ_7020_VITISS/design_1_wrapper1229.xsa}
platform generate
platform clean
platform active {measure}
platform config -updatehw {G:/zynq_7020/ZYNQ_7020_VITISS/design_1_wrapper1229.xsa}
platform generate
platform active {measure}
platform generate -domains 
