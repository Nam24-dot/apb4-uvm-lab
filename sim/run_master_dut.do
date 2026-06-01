do common.tcl
vlog -sv +incdir+$UVM_HOME/src $UVM_HOME/src/uvm_pkg.sv ../rtl/apb4_master.sv ../rtl/apb4_checker.sv ../tb/apb4_master_if.sv ../tb/apb4_master_pkg.sv ../tb/tb_master_dut.sv
vsim -sv_lib $UVM_DPI tb_master_dut
run -all
quit -f
