/*--------------------------------------------------------------
 *  File Name 	: apb_master_seq.svh
 *  Title 		: APB master default sequence (write and read tr.) 	
 *  Author		: sefaveske@gmail.com	
 *  Date		: 08/19/2018
 *
 *               ##     ####   #    #
 *              #  #   #       #    #
 *             #    #   ####   #    #
 *             ######       #  #    #
 *             #    #  #    #   #  #
 *             #    #   ####     ##
 * ------------------------------------------------------------*/

`ifndef _APB_MASTER_SEQ_
`define _APB_MASTER_SEQ_

class apb_master_seq extends uvm_sequence#(apb_master_seq_item);

	`uvm_object_utils(apb_master_seq)

	//--------------------------------------------------------------------
	//	Methods
	//--------------------------------------------------------------------
	extern function new (string name = "apb_master_seq");
	extern task body();
endclass

// Function: new
// Definition: class constructor	
function apb_master_seq::new(string name ="apb_master_seq");
	super.new(name);
endfunction

// Function: body
// Definition: body method that gets executed once sequence is started 
task apb_master_seq::body();
	apb_master_seq_item m_apb_master_seq_item;
	bit [`ADDR_WIDTH-1:0] ram_addrs[$]    = '{'h4, 'h6, 'h8};
	bit [`ADDR_WIDTH-1:0] stride_addrs[$] = '{'hA, 'hC, 'hE};
	bit [`ADDR_WIDTH-1:0] next_addr;
	uvm_event done;

	done = uvm_event_pool::get_global("done_set");

	// Pick the address orders.
	// Use shuffle because Verilator solver is not included and without it
	// constraint randomization gives out errors when randomization fails.
	ram_addrs.shuffle();
	stride_addrs.shuffle();

	// initialize address bits for RAM A,B,C 
	foreach (ram_addrs[i]) begin
	   next_addr = ram_addrs[i];
	   m_apb_master_seq_item = apb_master_seq_item::type_id::create("m_apb_master_seq_item");
	   start_item(m_apb_master_seq_item);
	   m_apb_master_seq_item.apb_tr = apb_master_seq_item::WRITE;
	   m_apb_master_seq_item.addr   = next_addr;
	   m_apb_master_seq_item.data   = 0;
	   m_apb_master_seq_item.delay  = $urandom_range(1, 2); // same range as c_delay
	   finish_item(m_apb_master_seq_item);
	   `uvm_info(get_type_name(), $sformatf("%s addr=0x%0h data=0x%0h",
                               m_apb_master_seq_item.apb_tr.name(), m_apb_master_seq_item.addr,
                               m_apb_master_seq_item.data), UVM_HIGH)
           m_apb_master_seq_item.print();
        end
	// initialize stribe bits
	foreach(stride_addrs[i]) begin
  	   next_addr = stride_addrs[i];
           m_apb_master_seq_item = apb_master_seq_item::type_id::create("m_apb_master_seq_item");
	   start_item(m_apb_master_seq_item);
	   m_apb_master_seq_item.apb_tr = apb_master_seq_item::WRITE;
	   m_apb_master_seq_item.addr   = next_addr;
	   m_apb_master_seq_item.data   = 1;
	   m_apb_master_seq_item.delay  = $urandom_range(1, 2); // same range as c_delay
	   finish_item(m_apb_master_seq_item);
	   `uvm_info(get_type_name(), $sformatf("%s addr=0x%0h data=0x%0h",
                               m_apb_master_seq_item.apb_tr.name(), m_apb_master_seq_item.addr,
                               m_apb_master_seq_item.data), UVM_HIGH)
	   m_apb_master_seq_item.print();
	end
	// read back the stride bits
	foreach(stride_addrs[i]) begin
	   next_addr = stride_addrs[i];
	   m_apb_master_seq_item = apb_master_seq_item::type_id::create("m_apb_master_seq_item");
	   start_item(m_apb_master_seq_item);
	   m_apb_master_seq_item.apb_tr = apb_master_seq_item::READ;
	   m_apb_master_seq_item.addr   = next_addr;
	   m_apb_master_seq_item.delay  = $urandom_range(1, 2); // same range as c_delay
	   finish_item(m_apb_master_seq_item);
	   `uvm_info(get_type_name(), $sformatf("%s addr=0x%0h data=0x%0h",
                               m_apb_master_seq_item.apb_tr.name(), m_apb_master_seq_item.addr,
                               m_apb_master_seq_item.data), UVM_HIGH)
	   m_apb_master_seq_item.print();
	end
	// read the busy and done bit and make sure it is 0
	m_apb_master_seq_item = apb_master_seq_item::type_id::create("m_apb_master_seq_item");
	start_item(m_apb_master_seq_item);
	m_apb_master_seq_item.apb_tr = apb_master_seq_item::READ;
	m_apb_master_seq_item.addr   = 'h0;
	m_apb_master_seq_item.delay  = $urandom_range(1, 2); // same range as c_delay
	finish_item(m_apb_master_seq_item);
	`uvm_info(get_type_name(), $sformatf("%s addr=0x%0h data=0x%0h",
                            m_apb_master_seq_item.apb_tr.name(), m_apb_master_seq_item.addr,
                            m_apb_master_seq_item.data), UVM_HIGH)
        m_apb_master_seq_item.print();
	m_apb_master_seq_item = apb_master_seq_item::type_id::create("m_apb_master_seq_item");
	start_item(m_apb_master_seq_item);
	m_apb_master_seq_item.apb_tr = apb_master_seq_item::READ;
	m_apb_master_seq_item.addr   = 'h2;
	m_apb_master_seq_item.delay  = $urandom_range(1, 2); // same range as c_delay
	finish_item(m_apb_master_seq_item);	
	`uvm_info(get_type_name(), $sformatf("%s addr=0x%0h data=0x%0h",
                            m_apb_master_seq_item.apb_tr.name(), m_apb_master_seq_item.addr,
                            m_apb_master_seq_item.data), UVM_HIGH)
        m_apb_master_seq_item.print();

        // Write start bit
        m_apb_master_seq_item = apb_master_seq_item::type_id::create("m_apb_master_seq_item");
	start_item(m_apb_master_seq_item);
	m_apb_master_seq_item.apb_tr = apb_master_seq_item::WRITE;
	m_apb_master_seq_item.addr   = 'h0;
	m_apb_master_seq_item.data   = 16'h0001;
	m_apb_master_seq_item.delay  = $urandom_range(1, 2); // same range as c_delay
	finish_item(m_apb_master_seq_item);
	`uvm_info(get_type_name(), $sformatf("%s addr=0x%0h data=0x%0h",
                            m_apb_master_seq_item.apb_tr.name(), m_apb_master_seq_item.addr,
                            m_apb_master_seq_item.data), UVM_HIGH)
	m_apb_master_seq_item.print();
 
	while(!done.is_on()) begin
           m_apb_master_seq_item = apb_master_seq_item::type_id::create("m_apb_master_seq_item");
	   start_item(m_apb_master_seq_item);
	   m_apb_master_seq_item.apb_tr = apb_master_seq_item::READ;
	   m_apb_master_seq_item.addr   = 'h2;
	   m_apb_master_seq_item.delay  = $urandom_range(1, 2); // same range as c_delay
	   finish_item(m_apb_master_seq_item);
	   `uvm_info(get_type_name(), $sformatf("%s addr=0x%0h data=0x%0h",
                               m_apb_master_seq_item.apb_tr.name(), m_apb_master_seq_item.addr,
                               m_apb_master_seq_item.data), UVM_HIGH)
	   m_apb_master_seq_item.print();
 	end
	done.reset();
endtask
	
`endif
