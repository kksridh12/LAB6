`ifndef MEM_SLAVE_SEQ_SVH
`define MEM_SLAVE_SEQ_SVH

class mem_slave_seq extends uvm_sequence #(mem_seq_item);
    `uvm_object_utils(mem_slave_seq)

    function new(string name = "mem_slave_seq");
        super.new(name);
    endfunction

    virtual task body();
        mem_seq_item tr;
        forever begin
            tr = mem_seq_item::type_id::create("tr");
            start_item(tr);
            finish_item(tr);
        end
    endtask
endclass

`endif
