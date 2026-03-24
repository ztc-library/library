# 
# Usage: To re-create this platform project launch xsct with below options.
# xsct G:\zynq_7020\vitis\measure\platform.tcl
# 
# OR launch xsct and run below command.
# source G:\zynq_7020\vitis\measure\platform.tcl
# 
# To create the platform in a different location, modify the -out option of "platform create" command.
# -out option specifies the output directory of the platform project.

platform create -name {measure}\
-hw {G:\zynq_7020\vitis\design_1_wrapper1229.xsa}\
-proc {ps7_cortexa9_0} -os {standalone} -out {G:/zynq_7020/vitis}

platform write
platform generate -domains 
platform active {measure}
domain active {zynq_fsbl}
bsp reload
domain active {standalone_domain}
bsp reload
bsp config stdin "ps7_uart_1"
bsp config stdout "ps7_uart_1"
bsp reload
platform generate
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper12299.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1230.xsa}
platform generate -domains 
platform clean
platform generate
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1230.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper12300.xsa}
platform generate -domains 
platform clean
platform generate
platform clean
platform generate
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper116.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1166.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper11666.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1516.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1238.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper119.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper121.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper122.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper121.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1549.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper121.xsa}
platform generate
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1549.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper121.xsa}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper121.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1549.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper127.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1910.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1918.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper128.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1448.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper129.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1556.xsa}
platform generate -domains 
platform generate -domains 
platform clean
platform generate
platform clean
platform clean
platform generate
platform clean
platform generate
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper129.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper130.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1301622.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1301749.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper22.xsa}
platform generate -domains 
domain active {zynq_fsbl}
bsp reload
bsp config stdin "ps7_uart_1"
bsp reload
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1301749.xsa}
platform generate -domains 
platform active {measure}
platform clean
platform clean
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper1301749.xsa}
platform generate
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper22.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper221514.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper221514.xsa}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper221755.xsa}
platform generate -domains 
platform clean
platform clean
platform clean
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper231415.xsa}
platform generate
platform clean
platform generate
platform active {measure}
platform generate -domains 
platform active {measure}
bsp reload
bsp config stdin "none"
bsp config stdout "none"
bsp write
bsp reload
catch {bsp regenerate}
domain active {standalone_domain}
platform generate -domains zynq_fsbl 
bsp reload
bsp reload
domain active {zynq_fsbl}
bsp config stdin "ps7_uart_1"
bsp config sleep_timer "ps7_globaltimer_0"
bsp reload
bsp reload
bsp config sleep_timer "none"
bsp config stdin "none"
bsp config stdin "ps7_uart_1"
bsp config stdout "ps7_uart_1"
bsp config sleep_timer "ps7_globaltimer_0"
bsp reload
catch {bsp regenerate}
bsp config stdin "ps7_uart_1"
bsp config stdout "ps7_uart_1"
bsp write
bsp reload
catch {bsp regenerate}
bsp reload
platform generate -domains zynq_fsbl 
bsp reload
bsp reload
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper341814.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper351554.xsa}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper351554.xsa}
platform generate -domains 
platform clean
platform generate
platform clean
platform clean
platform clean
platform clean
platform generate
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper361350.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper361449.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020_copy/zynq_7020/design_1_wrapper_test.xsa}
platform generate -domains 
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper361449.xsa}
platform generate -domains 
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper391241.xsa}
platform generate -domains 
platform generate
platform active {measure}
platform config -updatehw {G:/zynq_7020/vitis/design_1_wrapper361449.xsa}
platform generate -domains 
