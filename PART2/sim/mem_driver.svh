`ifndef MEM_DRIVER_SVH
`define MEM_DRIVER_SVH

class mem_driver extends uvm_driver #(mem_seq_item);
    `uvm_component_utils(mem_driver)

    virtual mem_if vif;
    mem_mode_e mode;
    bit [31:0] mem0[int unsigned];
    bit [31:0] mem1[int unsigned];
    mem_seq_item tr;

    function new(string name = "mem_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual mem_if)::get(this, "", "vif", vif))
            `uvm_fatal("NO_MEM_VIF", "mem_driver requires a virtual mem_if")
        if (!uvm_config_db#(mem_mode_e)::get(this, "", "mode", mode))
            `uvm_fatal("NO_MEM_MODE", "mem_driver requires READ or WRITE mode")
    endfunction

    task init_signals();
        if (mode == READ) begin
            vif.rdata0 <= '0;
            vif.rdata1 <= '0;
        end
    endtask

    task wait_for_reset();
        wait (vif.reset === 1'b0);
    endtask

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        init_signals();
        wait_for_reset();
        get_and_drive();
    endtask

    task get_and_drive();
        forever begin
            // The original ram.sv samples both address ports at each posedge.
            @(posedge vif.clk);
            if (vif.reset)
                continue;

            if (mode == WRITE &&
                !(vif.write_enable0 || vif.write_enable1))
                continue;

            seq_item_port.get_next_item(tr);
            tr.addr0 = vif.addr0;
            tr.addr1 = vif.addr1;
            tr.dir = mode;

            if (mode == WRITE) begin
                if (vif.write_enable0) begin
                    mem0[int'(vif.addr0)] = vif.wdata0;
                    tr.data0 = vif.wdata0;
                end
                if (vif.write_enable1) begin
                    mem1[int'(vif.addr1)] = vif.wdata1;
                    tr.data1 = vif.wdata1;
                end
            end
            else begin
                // Match the synchronous one-cycle RAM read behavior.
                // A and B use separate logical banks in the interface.
                tr.data0 = mem0.exists(int'(vif.addr0)) ? mem0[int'(vif.addr0)] : '0;
                tr.data1 = mem1.exists(int'(vif.addr1)) ? mem1[int'(vif.addr1)] : '0;
                vif.rdata0 <= tr.data0;
                vif.rdata1 <= tr.data1;
            end

            seq_item_port.item_done();
        end
    endtask
endclass

`endif
