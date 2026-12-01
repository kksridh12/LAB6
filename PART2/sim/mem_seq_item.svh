`ifndef MEM_SEQ_ITEM_SVH
`define MEM_SEQ_ITEM_SVH

class mem_seq_item extends uvm_sequence_item;
    `uvm_object_utils(mem_seq_item)

    bit [9:0] addr0, addr1;
    bit [31:0] data0, data1;
    mem_mode_e dir;

    function new(string name = "mem_seq_item");
        super.new(name);
    endfunction
endclass

`endif
