module apb4_slave (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic        PWRITE,
    input  logic [7:0]  PADDR,
    input  logic [31:0] PWDATA,
    input  logic [3:0]  PSTRB,
    output logic [31:0] PRDATA,
    output logic        PREADY,
    output logic        PSLVERR
);
  logic [31:0] registers [0:15];
  logic        access;
  logic        valid_address;
  integer      index;

  assign access        = PSEL && PENABLE;
  assign valid_address = (PADDR[7:6] == 2'b00) && (PADDR[1:0] == 2'b00);
  assign PREADY        = 1'b1;
  assign PSLVERR       = access && !valid_address;
  assign PRDATA        = valid_address ? registers[PADDR[5:2]] : 32'h0000_0000;

  always_ff @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn) begin
      for (index = 0; index < 16; index = index + 1)
        registers[index] <= 32'h0000_0000;
    end else if (access && PWRITE && valid_address) begin
      if (PSTRB[0]) registers[PADDR[5:2]][7:0]   <= PWDATA[7:0];
      if (PSTRB[1]) registers[PADDR[5:2]][15:8]  <= PWDATA[15:8];
      if (PSTRB[2]) registers[PADDR[5:2]][23:16] <= PWDATA[23:16];
      if (PSTRB[3]) registers[PADDR[5:2]][31:24] <= PWDATA[31:24];
    end
  end
endmodule

