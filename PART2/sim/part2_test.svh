`ifndef PART2_TEST_SVH
`define PART2_TEST_SVH

class part2_test extends uvm_test;
    `uvm_component_utils(part2_test)

    part2_env env;
    apb_master_config apb_cfg;
    virtual apb_if apb_vif;

    byte unsigned matrix_a[8][8];
    byte unsigned matrix_b[8][8];
    byte unsigned matrix_c[8][8];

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

    function void populate_matrices();
        bit [31:0] a0_word, a1_word, b0_word, b1_word;
        int unsigned sum;

        // Independently randomize every element
        for (int r = 0; r < 8; r++) begin
            for (int c = 0; c < 8; c++) begin
                matrix_a[r][c] = 8'($urandom_range(0, 3));
                matrix_b[r][c] = 8'($urandom_range(0, 3));
            end
        end

        for (int r = 0; r < 8; r++) begin
            for (int c = 0; c < 8; c++) begin
                sum = 0;
                for (int k = 0; k < 8; k++)
                    sum += int'(matrix_a[r][k]) * int'(matrix_b[k][c]);
                matrix_c[r][c] = 8'(sum);
            end
        end

        // A banks each supply four rows; B banks each supply four columns.
        // Each 32-bit word packs four 8-bit lanes, with lane 0 in bits [7:0].
        for (int addr = 0; addr < 1024; addr++) begin
            env.a_agent.driver.mem0[addr] = '0;
            env.a_agent.driver.mem1[addr] = '0;
            env.b_agent.driver.mem0[addr] = '0;
            env.b_agent.driver.mem1[addr] = '0;
        end
        for (int k = 0; k < 8; k++) begin
            a0_word = '0;
            a1_word = '0;
            b0_word = '0;
            b1_word = '0;
            for (int lane = 0; lane < 4; lane++) begin
                a0_word[lane*8 +: 8] = matrix_a[lane][k];
                a1_word[lane*8 +: 8] = matrix_a[lane+4][k];
                b0_word[lane*8 +: 8] = matrix_b[k][lane];
                b1_word[lane*8 +: 8] = matrix_b[k][lane+4];
            end
            env.a_agent.driver.mem0[k] = a0_word;
            env.a_agent.driver.mem1[k] = a1_word;
            env.b_agent.driver.mem0[k] = b0_word;
            env.b_agent.driver.mem1[k] = b1_word;
        end
        `uvm_info("MATRIX_INPUT", "Generated independently randomized 8x8 A/B matrices and calculated expected C=A*B", UVM_LOW)

        $display("\n========== MATRIX A ==========");
        for (int r = 0; r < 8; r++) begin
            $write("A[%0d]: ", r);
            for (int c = 0; c < 8; c++)
                $write("%3d ", matrix_a[r][c]);
            $write("\n");
        end

        $display("\n========== MATRIX B ==========");
        for (int r = 0; r < 8; r++) begin
            $write("B[%0d]: ", r);
            for (int c = 0; c < 8; c++)
                $write("%3d ", matrix_b[r][c]);
            $write("\n");
        end

        $display("\n========== EXPECTED C = A x B ==========");
        for (int r = 0; r < 8; r++) begin
            $write("C[%0d]: ", r);
            for (int c = 0; c < 8; c++)
                $write("%3d ", matrix_c[r][c]);
            $write("\n");
        end
    endfunction

    // Return the expected 32-bit word from the independently computed C matrix.
    function automatic bit [31:0] expected_c_word(int bank, int addr);
        bit [31:0] word;
        int row_base;
        int col;
        row_base = (addr < 6) ? 4 : 0;
        col = ((addr - 2) % 4) + ((bank == 0) ? 4 : 0);
        word = '0;
        for (int lane = 0; lane < 4; lane++)
            word[lane*8 +: 8] = matrix_c[row_base + lane][col];
        return word;
    endfunction

    task run_phase(uvm_phase phase);
        apb_master_seq apb_seq;
        mem_slave_seq a_seq, b_seq, c_seq;
        int checked;
        bit [31:0] expected0, expected1;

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

        @(negedge apb_vif.PCLK);
        checked = 0;
        for (int addr = 2; addr < 10; addr++) begin
            expected0 = expected_c_word(0, addr);
            expected1 = expected_c_word(1, addr);
            $display("C bank0[%0d]: actual=%08h expected=%08h", addr,
                     env.c_agent.driver.mem0.exists(addr) ? env.c_agent.driver.mem0[addr] : 32'hxxxxxxxx,
                     expected0);
            $display("C bank1[%0d]: actual=%08h expected=%08h", addr,
                     env.c_agent.driver.mem1.exists(addr) ? env.c_agent.driver.mem1[addr] : 32'hxxxxxxxx,
                     expected1);
            if (!env.c_agent.driver.mem0.exists(addr))
                `uvm_error("C_MISSING", $sformatf("C bank0[%0d] was not written", addr))
            else begin
                checked++;
                if (env.c_agent.driver.mem0[addr] !== expected0)
                    `uvm_error("C_MISMATCH", $sformatf("C bank0[%0d] got %08h, expected %08h", addr, env.c_agent.driver.mem0[addr], expected0))
            end
            if (!env.c_agent.driver.mem1.exists(addr))
                `uvm_error("C_MISSING", $sformatf("C bank1[%0d] was not written", addr))
            else begin
                checked++;
                if (env.c_agent.driver.mem1[addr] !== expected1)
                    `uvm_error("C_MISMATCH", $sformatf("C bank1[%0d] got %08h, expected %08h", addr, env.c_agent.driver.mem1[addr], expected1))
            end
        end
        `uvm_info("C_CHECK", $sformatf("Checked %0d/16 C result words against independently computed 8x8 matrix multiplication", checked), UVM_LOW)
        phase.drop_objection(this);
    endtask
endclass

`endif
