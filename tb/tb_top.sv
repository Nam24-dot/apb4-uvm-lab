`timescale 1ns/1ps
module tb_top;
  import uvm_pkg::*;
  import apb4_pkg::*;

  logic PCLK = 1'b0;
  apb4_if apb(PCLK);

  always #5ns PCLK = ~PCLK;

  apb4_slave dut (
      .PCLK    (PCLK),
      .PRESETn (apb.PRESETn),
      .PSEL    (apb.PSEL),
      .PENABLE (apb.PENABLE),
      .PWRITE  (apb.PWRITE),
      .PADDR   (apb.PADDR),
      .PWDATA  (apb.PWDATA),
      .PSTRB   (apb.PSTRB),
      .PRDATA  (apb.PRDATA),
      .PREADY  (apb.PREADY),
      .PSLVERR (apb.PSLVERR)
  );
  apb4_checker protocol_checker (
      .PCLK(PCLK), .PRESETn(apb.PRESETn), .PSEL(apb.PSEL), .PENABLE(apb.PENABLE),
      .PREADY(apb.PREADY), .PWRITE(apb.PWRITE), .PADDR(apb.PADDR), .PWDATA(apb.PWDATA)
  );

  initial begin
    apb.PRESETn = 1'b0;
    repeat (4) @(posedge PCLK);
    apb.PRESETn = 1'b1;
  end

  initial begin
    uvm_config_db#(virtual apb4_if)::set(null, "*", "vif", apb);
    run_test("apb4_test");
  end
endmodule
