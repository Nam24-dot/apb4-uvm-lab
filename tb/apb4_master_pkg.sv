package apb4_master_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  class apb4_master_item extends uvm_sequence_item;
    rand bit        write;
    rand bit [7:0]  addr;
    rand bit [31:0] wdata;
    rand bit [3:0]  strb;
    rand bit [31:0] slave_rdata;
    rand int unsigned wait_cycles;
    constraint aligned { addr inside {[8'h00:8'h3c]}; addr[1:0] == 0; }
    constraint useful_strobes { strb inside {[4'h1:4'hf]}; }
    constraint short_wait { wait_cycles inside {[0:3]}; }
    `uvm_object_utils(apb4_master_item)
    function new(string name = "apb4_master_item"); super.new(name); endfunction
  endclass

  class apb4_master_sequence extends uvm_sequence #(apb4_master_item);
    `uvm_object_utils(apb4_master_sequence)
    function new(string name = "apb4_master_sequence"); super.new(name); endfunction
    task body();
      repeat (80) begin
        req = apb4_master_item::type_id::create("req");
        start_item(req);
        assert(req.randomize());
        finish_item(req);
      end
    endtask
  endclass

  class apb4_master_driver extends uvm_driver #(apb4_master_item);
    `uvm_component_utils(apb4_master_driver)
    virtual apb4_master_if vif;
    int checks;
    int errors;
    covergroup master_coverage;
      direction: coverpoint req.write;
      address: coverpoint req.addr[5:2];
      wait_states: coverpoint req.wait_cycles;
      direction_x_address: cross direction, address;
    endgroup
    function new(string name, uvm_component parent); super.new(name, parent); master_coverage = new(); endfunction
    function void build_phase(uvm_phase phase);
      if (!uvm_config_db#(virtual apb4_master_if)::get(this, "", "vif", vif))
        `uvm_fatal("NOVIF", "apb4_master_if was not configured")
    endfunction
    task run_phase(uvm_phase phase);
      vif.req_valid <= 0;
      vif.PREADY    <= 0;
      vif.PRDATA    <= 0;
      vif.PSLVERR   <= 0;
      wait (vif.PRESETn);
      @(posedge vif.PCLK);
      forever begin
        seq_item_port.get_next_item(req);
        master_coverage.sample();
        do @(posedge vif.PCLK); while (!vif.req_ready);
        vif.req_valid <= 1;
        vif.req_write <= req.write;
        vif.req_addr  <= req.addr;
        vif.req_wdata <= req.wdata;
        vif.req_strb  <= req.strb;
        @(posedge vif.PCLK);
        vif.req_valid <= 0;
        do @(posedge vif.PCLK); while (!(vif.PSEL && vif.PENABLE));
        checks++;
        if ({vif.PWRITE, vif.PADDR, vif.PWDATA, vif.PSTRB} !==
            {req.write, req.addr, req.wdata, req.strb}) begin
          errors++;
          `uvm_error("MASTER_BUS", "APB4 master output did not match request")
        end
        repeat (req.wait_cycles) @(posedge vif.PCLK);
        vif.PRDATA  <= req.slave_rdata;
        vif.PREADY  <= 1;
        @(posedge vif.PCLK);
        #1ns;
        if (!vif.rsp_valid) begin
          errors++;
          `uvm_error("MASTER_RSP", "APB4 master did not raise rsp_valid")
        end
        if (!req.write && vif.rsp_rdata !== req.slave_rdata) begin
          errors++;
          `uvm_error("MASTER_RSP", "APB4 master read response mismatch")
        end
        vif.PREADY  <= 0;
        vif.PRDATA  <= 0;
        seq_item_port.item_done();
      end
    endtask
  endclass

  class apb4_master_test extends uvm_test;
    `uvm_component_utils(apb4_master_test)
    uvm_sequencer #(apb4_master_item) sequencer;
    apb4_master_driver driver;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void build_phase(uvm_phase phase);
      sequencer = uvm_sequencer#(apb4_master_item)::type_id::create("sequencer", this);
      driver = apb4_master_driver::type_id::create("driver", this);
    endfunction
    function void connect_phase(uvm_phase phase);
      driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction
    task run_phase(uvm_phase phase);
      apb4_master_sequence random_seq;
      phase.raise_objection(this);
      random_seq = apb4_master_sequence::type_id::create("random_seq");
      random_seq.start(sequencer);
      #20ns;
      if (driver.errors == 0)
        `uvm_info("RESULT", $sformatf("APB4_MASTER_DUT_PASS checks=%0d", driver.checks), UVM_NONE)
      else
        `uvm_fatal("RESULT", $sformatf("APB4_MASTER_DUT_FAIL errors=%0d", driver.errors))
      phase.drop_objection(this);
    endtask
  endclass
endpackage
