module apb4_checker (
  input logic PCLK, input logic PRESETn, input logic PSEL, input logic PENABLE,
  input logic PREADY, input logic PWRITE, input logic [7:0] PADDR, input logic [31:0] PWDATA
);
  default clocking cb @(posedge PCLK); endclocking
  default disable iff (!PRESETn);
  assert property (PENABLE |-> PSEL) else $error("APB4: PENABLE requires PSEL");
  assert property (PSEL && !PENABLE |=> PSEL && PENABLE) else $error("APB4: setup must advance to access");
  assert property (PSEL && PENABLE && !PREADY |=> $stable({PADDR,PWRITE,PWDATA}))
    else $error("APB4: controls changed while waiting");
endmodule

