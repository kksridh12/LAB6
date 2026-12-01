`ifndef PART2_ENV_SVH
`define PART2_ENV_SVH

class part2_env extends uvm_env;
    `uvm_component_utils(part2_env)

    apb_master_agent master_agent;
    mem_agent a_agent;
    mem_agent b_agent;
    mem_agent c_agent;

    virtual mem_if a_vif;
    virtual mem_if b_vif;
    virtual mem_if c_vif;

    function new(string name = "part2_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual mem_if)::get(this, "", "a_mem_vif", a_vif))
            `uvm_fatal("NO_A_VIF", "Matrix A memory interface not configured")
        if (!uvm_config_db#(virtual mem_if)::get(this, "", "b_mem_vif", b_vif))
            `uvm_fatal("NO_B_VIF", "Matrix B memory interface not configured")
        if (!uvm_config_db#(virtual mem_if)::get(this, "", "c_mem_vif", c_vif))
            `uvm_fatal("NO_C_VIF", "Matrix C memory interface not configured")

        uvm_config_db#(virtual mem_if)::set(this, "a_agent", "vif", a_vif);
        uvm_config_db#(virtual mem_if)::set(this, "b_agent", "vif", b_vif);
        uvm_config_db#(virtual mem_if)::set(this, "c_agent", "vif", c_vif);

        uvm_config_db#(mem_mode_e)::set(this, "a_agent", "mode", READ);
        uvm_config_db#(mem_mode_e)::set(this, "b_agent", "mode", READ);
        uvm_config_db#(mem_mode_e)::set(this, "c_agent", "mode", WRITE);

        master_agent = apb_master_agent::type_id::create("master_agent", this);
        a_agent = mem_agent::type_id::create("a_agent", this);
        b_agent = mem_agent::type_id::create("b_agent", this);
        c_agent = mem_agent::type_id::create("c_agent", this);
    endfunction
endclass

`endif
