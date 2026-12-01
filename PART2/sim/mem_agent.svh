`ifndef MEM_AGENT_SVH
`define MEM_AGENT_SVH

class mem_agent extends uvm_agent;
    `uvm_component_utils(mem_agent)

    mem_driver driver;
    mem_sequencer sequencer;
    virtual mem_if vif;
    mem_mode_e mode;

    function new(string name = "mem_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual mem_if)::get(this, "", "vif", vif))
            `uvm_fatal("NO_MEM_VIF", "mem_agent requires a virtual mem_if")
        if (!uvm_config_db#(mem_mode_e)::get(this, "", "mode", mode))
            `uvm_fatal("NO_MEM_MODE", "mem_agent requires READ or WRITE mode")

        uvm_config_db#(virtual mem_if)::set(this, "driver", "vif", vif);
        uvm_config_db#(mem_mode_e)::set(this, "driver", "mode", mode);

        sequencer = mem_sequencer::type_id::create("sequencer", this);
        driver = mem_driver::type_id::create("driver", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction
endclass

`endif
