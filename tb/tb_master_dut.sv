`timescale 1ns/1ps
module tb_master_dut;
  import uvm_pkg::*;
  import apb4_master_pkg::*;
  logic PCLK = 0;
  apb4_master_if apb(PCLK);
  always #5ns PCLK = ~PCLK;
  apb4_master dut (
    .PCLK(PCLK), .PRESETn(apb.PRESETn),
    .req_valid(apb.req_valid), .req_ready(apb.req_ready),
    .req_write(apb.req_write), .req_addr(apb.req_addr),
    .req_wdata(apb.req_wdata), .req_strb(apb.req_strb),
    .rsp_valid(apb.rsp_valid), .rsp_rdata(apb.rsp_rdata), .rsp_error(apb.rsp_error),
    .PSEL(apb.PSEL), .PENABLE(apb.PENABLE), .PWRITE(apb.PWRITE), .PADDR(apb.PADDR),
    .PWDATA(apb.PWDATA), .PSTRB(apb.PSTRB), .PRDATA(apb.PRDATA), .PREADY(apb.PREADY),
    .PSLVERR(apb.PSLVERR)
  );
  apb4_checker protocol_checker (
    .PCLK(PCLK), .PRESETn(apb.PRESETn), .PSEL(apb.PSEL), .PENABLE(apb.PENABLE),
    .PREADY(apb.PREADY), .PWRITE(apb.PWRITE), .PADDR(apb.PADDR), .PWDATA(apb.PWDATA)
  );
  initial begin apb.PRESETn = 0; repeat (4) @(posedge PCLK); apb.PRESETn = 1; end
  initial begin uvm_config_db#(virtual apb4_master_if)::set(null, "*", "vif", apb); run_test("apb4_master_test"); end
  initial begin
    #100us;
    $display("WATCHDOG req_valid=%b req_ready=%b PSEL=%b PENABLE=%b PREADY=%b rsp_valid=%b",
             apb.req_valid, apb.req_ready, apb.PSEL, apb.PENABLE, apb.PREADY, apb.rsp_valid);
    $fatal(1, "APB4 master DUT watchdog timeout");
  end
endmodule
