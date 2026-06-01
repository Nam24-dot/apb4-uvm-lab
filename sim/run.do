if {[file exists work]} {
  vdel -all
}
if {[info exists env(QUESTA_HOME)]} {
  set QUESTA_HOME $env(QUESTA_HOME)
} else {
  set QUESTA_HOME "C:/questasim64_10.2c"
}
set UVM_HOME "$QUESTA_HOME/verilog_src/uvm-1.1d"
set UVM_DPI  "$QUESTA_HOME/uvm-1.1d/win64/uvm_dpi"
vlib work
vlog -sv +incdir+$UVM_HOME/src $UVM_HOME/src/uvm_pkg.sv ../rtl/apb4_slave.sv ../tb/apb4_if.sv ../tb/apb4_pkg.sv ../tb/tb_top.sv
vsim -sv_lib $UVM_DPI tb_top
run -all
quit -f
