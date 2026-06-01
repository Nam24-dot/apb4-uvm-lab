do common.tcl
vlog -sv +incdir+$UVM_HOME/src $UVM_HOME/src/uvm_pkg.sv ../rtl/apb4_slave.sv ../rtl/apb4_checker.sv ../tb/apb4_if.sv ../tb/apb4_pkg.sv ../tb/tb_top.sv
vsim -sv_lib $UVM_DPI tb_top
run -all
quit -f
