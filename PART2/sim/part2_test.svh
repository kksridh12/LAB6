`ifndef PART2_TEST_SVH
`define PART2_TEST_SVH

class part2_test extends uvm_test;
    `uvm_component_utils(part2_test)

    part2_env env;
    apb_master_config apb_cfg;
    virtual apb_if apb_vif;
    byte unsigned a_value, b_value;
    byte unsigned expected_entry;
    bit [31:0] expected_word;

    function new(string name = "part2_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        apb_cfg = apb_master_config::type_id::create("apb_cfg");
        uvm_config_db#(apb_master_config)::set(null, "", "apb_master_config", apb_cfg);
        if (!uvm_config_db#(virtual apb_if)::get(this, "", "apb_vif", apb_vif))
            `uvm_fatal("APB_VIF", "APB interface not configured")
        env = part2_env::type_id::create("env", this);
    endfunction

    // Populate the A and B matrices with random values, and compute the expected C matrix value.
    // The matrices are 8x8, and each element is a 4-bit value. The expected C matrix value is computed as the dot product of the A and B matrices.
    function void populate_matrices();
        bit [31:0] a_word, b_word;
        a_value = $urandom_range(1, 3);
        b_value = $urandom_range(1, 3);
        a_word = {4{a_value}};
        b_word = {4{b_value}};
        expected_entry = 8 * a_value * b_value;
        expected_word = {4{expected_entry}};

        for (int addr = 0; addr < 1024; addr++) begin
            env.a_agent.driver.mem0[addr] = '0;
            env.a_agent.driver.mem1[addr] = '0;
            env.b_agent.driver.mem0[addr] = '0;
            env.b_agent.driver.mem1[addr] = '0;
        end
        for (int addr = 0; addr < 8; addr++) begin
            env.a_agent.driver.mem0[addr] = a_word;
            env.a_agent.driver.mem1[addr] = a_word;
            env.b_agent.driver.mem0[addr] = b_word;
            env.b_agent.driver.mem1[addr] = b_word;
        end
        `uvm_info("MATRIX_INPUT", $sformatf("A=%0d B=%0d, expected C element=%0d", a_value, b_value, expected_entry), UVM_LOW)
    endfunction

    task run_phase(uvm_phase phase);
        apb_master_seq apb_seq;
        mem_slave_seq a_seq, b_seq, c_seq;
        int checked;
        phase.raise_objection(this);
        wait (apb_vif.PRESET_N === 1'b1);
        populate_matrices();

        apb_seq = apb_master_seq::type_id::create("apb_seq");
        a_seq = mem_slave_seq::type_id::create("a_seq");
        b_seq = mem_slave_seq::type_id::create("b_seq");
        c_seq = mem_slave_seq::type_id::create("c_seq");

        fork
            a_seq.start(env.a_agent.sequencer);
            b_seq.start(env.b_agent.sequencer);
            c_seq.start(env.c_agent.sequencer);
            apb_seq.start(env.master_agent.m_sequencer);
        join_any
        disable fork;

        // Wait for the APB sequence to complete, then check the C memory contents.
        @(negedge apb_vif.PCLK);
        // The 8x8 result is emitted as eight packed words per C bank.
        // With the current APB base/stride settings, result addresses are 2..9.
        // Later writes at 10..15 are pipeline-drain padding, not matrix entries.
        checked = 0;
        for (int addr = 2; addr < 10; addr++) begin
            if (!env.c_agent.driver.mem0.exists(addr))
                `uvm_error("C_MISSING", $sformatf("C bank0[%0d] was not written", addr))
            else begin
                checked++;
                if (env.c_agent.driver.mem0[addr] !== expected_word)
                    `uvm_error("C_MISMATCH", $sformatf("C bank0[%0d] got %08h, expected %08h", addr, env.c_agent.driver.mem0[addr], expected_word))
            end
            if (!env.c_agent.driver.mem1.exists(addr))
                `uvm_error("C_MISSING", $sformatf("C bank1[%0d] was not written", addr))
            else begin
                checked++;
                if (env.c_agent.driver.mem1[addr] !== expected_word)
                    `uvm_error("C_MISMATCH", $sformatf("C bank1[%0d] got %08h, expected %08h", addr, env.c_agent.driver.mem1[addr], expected_word))
            end
        end
        if (checked == 16)
            `uvm_info("C_CHECK", "Checked all 16 C result words (8 per bank)", UVM_LOW)
        phase.drop_objection(this);
    endtask
endclass

`endif
