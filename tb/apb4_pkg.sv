package apb4_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  class apb4_item extends uvm_sequence_item;
    rand bit        write;
    rand bit [7:0]  addr;
    rand bit [31:0] wdata;
    rand bit [3:0]  strb;
         bit [31:0] rdata;
         bit        slverr;

    constraint aligned_registers { addr inside {[8'h00:8'h3c]}; addr[1:0] == 2'b00; }
    constraint useful_strobes    { strb inside {[4'h1:4'hf]}; }

    `uvm_object_utils_begin(apb4_item)
      `uvm_field_int(write,  UVM_ALL_ON)
      `uvm_field_int(addr,   UVM_ALL_ON)
      `uvm_field_int(wdata,  UVM_ALL_ON)
      `uvm_field_int(strb,   UVM_ALL_ON)
      `uvm_field_int(rdata,  UVM_ALL_ON)
      `uvm_field_int(slverr, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "apb4_item");
      super.new(name);
    endfunction
  endclass

  class apb4_random_sequence extends uvm_sequence #(apb4_item);
    `uvm_object_utils(apb4_random_sequence)

    function new(string name = "apb4_random_sequence");
      super.new(name);
    endfunction

    task body();
      repeat (100) begin
        req = apb4_item::type_id::create("req");
        start_item(req);
        assert(req.randomize());
        finish_item(req);
      end
    endtask
  endclass

  class apb4_driver extends uvm_driver #(apb4_item);
    `uvm_component_utils(apb4_driver)
    virtual apb4_if vif;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(virtual apb4_if)::get(this, "", "vif", vif))
        `uvm_fatal("NOVIF", "apb4_if was not configured")
    endfunction

    task run_phase(uvm_phase phase);
      vif.PSEL    <= 1'b0;
      vif.PENABLE <= 1'b0;
      vif.PWRITE  <= 1'b0;
      vif.PADDR   <= '0;
      vif.PWDATA  <= '0;
      vif.PSTRB   <= '0;
      forever begin
        seq_item_port.get_next_item(req);
        @(posedge vif.PCLK);
        vif.PSEL    <= 1'b1;
        vif.PENABLE <= 1'b0;
        vif.PWRITE  <= req.write;
        vif.PADDR   <= req.addr;
        vif.PWDATA  <= req.wdata;
        vif.PSTRB   <= req.strb;
        @(posedge vif.PCLK);
        vif.PENABLE <= 1'b1;
        do @(posedge vif.PCLK); while (!vif.PREADY);
        vif.PSEL    <= 1'b0;
        vif.PENABLE <= 1'b0;
        seq_item_port.item_done();
      end
    endtask
  endclass

  class apb4_monitor extends uvm_monitor;
    `uvm_component_utils(apb4_monitor)
    virtual apb4_if vif;
    uvm_analysis_port #(apb4_item) analysis_port;
    apb4_item sampled_item;

    covergroup apb4_coverage;
      direction: coverpoint sampled_item.write;
      address:   coverpoint sampled_item.addr[5:2];
      response:  coverpoint sampled_item.slverr;
      direction_x_address: cross direction, address;
    endgroup

    function new(string name, uvm_component parent);
      super.new(name, parent);
      analysis_port = new("analysis_port", this);
      apb4_coverage = new();
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(virtual apb4_if)::get(this, "", "vif", vif))
        `uvm_fatal("NOVIF", "apb4_if was not configured")
    endfunction

    task run_phase(uvm_phase phase);
      forever begin
        @(posedge vif.PCLK);
        if (vif.PSEL && vif.PENABLE && vif.PREADY) begin
          sampled_item = apb4_item::type_id::create("sampled_item");
          sampled_item.write  = vif.PWRITE;
          sampled_item.addr   = vif.PADDR;
          sampled_item.wdata  = vif.PWDATA;
          sampled_item.strb   = vif.PSTRB;
          sampled_item.rdata  = vif.PRDATA;
          sampled_item.slverr = vif.PSLVERR;
          apb4_coverage.sample();
          analysis_port.write(sampled_item);
        end
      end
    endtask
  endclass

  class apb4_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(apb4_scoreboard)
    uvm_analysis_imp #(apb4_item, apb4_scoreboard) analysis_export;
    bit [31:0] model [0:15];
    int checks;
    int errors;

    function new(string name, uvm_component parent);
      super.new(name, parent);
      analysis_export = new("analysis_export", this);
    endfunction

    function void write(apb4_item item);
      int register_index = item.addr[5:2];
      if (item.slverr)
        return;
      if (item.write) begin
        if (item.strb[0]) model[register_index][7:0]   = item.wdata[7:0];
        if (item.strb[1]) model[register_index][15:8]  = item.wdata[15:8];
        if (item.strb[2]) model[register_index][23:16] = item.wdata[23:16];
        if (item.strb[3]) model[register_index][31:24] = item.wdata[31:24];
      end else begin
        checks++;
        if (item.rdata !== model[register_index]) begin
          errors++;
          `uvm_error("MISMATCH", $sformatf("addr=0x%02h expected=0x%08h actual=0x%08h",
                     item.addr, model[register_index], item.rdata))
        end
      end
    endfunction
  endclass

  class apb4_agent extends uvm_agent;
    `uvm_component_utils(apb4_agent)
    uvm_sequencer #(apb4_item) sequencer;
    apb4_driver driver;
    apb4_monitor monitor;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      sequencer = uvm_sequencer#(apb4_item)::type_id::create("sequencer", this);
      driver    = apb4_driver::type_id::create("driver", this);
      monitor   = apb4_monitor::type_id::create("monitor", this);
    endfunction

    function void connect_phase(uvm_phase phase);
      driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction
  endclass

  class apb4_env extends uvm_env;
    `uvm_component_utils(apb4_env)
    apb4_agent agent;
    apb4_scoreboard scoreboard;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      agent      = apb4_agent::type_id::create("agent", this);
      scoreboard = apb4_scoreboard::type_id::create("scoreboard", this);
    endfunction

    function void connect_phase(uvm_phase phase);
      agent.monitor.analysis_port.connect(scoreboard.analysis_export);
    endfunction
  endclass

  class apb4_test extends uvm_test;
    `uvm_component_utils(apb4_test)
    apb4_env env;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      env = apb4_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
      apb4_random_sequence random_seq;
      phase.raise_objection(this);
      random_seq = apb4_random_sequence::type_id::create("random_seq");
      random_seq.start(env.agent.sequencer);
      #20ns;
      if (env.scoreboard.errors == 0)
        `uvm_info("RESULT", $sformatf("APB4_UVM_LAB_PASS checks=%0d", env.scoreboard.checks), UVM_NONE)
      else
        `uvm_fatal("RESULT", $sformatf("APB4_UVM_LAB_FAIL errors=%0d", env.scoreboard.errors))
      phase.drop_objection(this);
    endtask
  endclass
endpackage
