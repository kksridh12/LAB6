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

	randc bit [`ADDR_WIDTH-1:0] ram_addr;       // RAM A/B/C pointer writes
	randc bit [`ADDR_WIDTH-1:0] stride_wr_addr; // stride writes
	randc bit [`ADDR_WIDTH-1:0] stride_rd_addr; // stride read-back

	constraint c_ram_addr {
		ram_addr >= 'h4;
		ram_addr <= 'h8;
		ram_addr[0] == 1'b0;
	}

	constraint c_stride_addr {
		stride_wr_addr >= 'hA;
		stride_wr_addr <= 'hE;
		stride_wr_addr[0] == 1'b0;
		stride_rd_addr >= 'hA;
		stride_rd_addr <= 'hE;
		stride_rd_addr[0] == 1'b0;
	}

	// Filled from three randomize() calls at the start of body().
	bit [`ADDR_WIDTH-1:0] ram_addrs[3];
	bit [`ADDR_WIDTH-1:0] stride_wr_addrs[3];
	bit [`ADDR_WIDTH-1:0] stride_rd_addrs[3];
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
	bit [`ADDR_WIDTH-1:0] next_addr;
	uvm_event done;

	done = uvm_event_pool::get_global("done_set");

	// Pick the address orders: one full randc cycle (three calls) per group.
	foreach (ram_addrs[i]) begin
            if (!this.randomize())
		`uvm_fatal(get_type_name(), "Failed to randomize address orders")
	    ram_addrs[i]       = ram_addr;
	    stride_wr_addrs[i] = stride_wr_addr;
	    stride_rd_addrs[i] = stride_rd_addr;
	end
	// initialize address bits for RAM A,B,C 
	foreach (ram_addrs[i]) begin
	next_addr = ram_addrs[i];
        `uvm_do_with(m_apb_master_seq_item, 
		 {apb_tr == WRITE;
		  addr == next_addr;
	          data==0;
	         });
		 m_apb_master_seq_item.print();
        end
	// initialize stribe bits
	foreach(stride_wr_addrs[i]) begin
	next_addr = stride_wr_addrs[i];
        `uvm_do_with(m_apb_master_seq_item, 
		 {apb_tr == WRITE;
		  addr == next_addr; 
	          data==1;
	         });
		 m_apb_master_seq_item.print();
	end
	// read back the stride bits
	foreach(stride_rd_addrs[i]) begin
	next_addr = stride_rd_addrs[i];
        `uvm_do_with(m_apb_master_seq_item, 
		 {apb_tr == READ;
		  addr == next_addr; 
	         });
		 m_apb_master_seq_item.print();
	end
	// read the busy and done bit and make sure it is 0
        `uvm_do_with(m_apb_master_seq_item, 
		 {apb_tr == READ;
		  addr == 'h0; 
	         });
		 m_apb_master_seq_item.print();
	`uvm_do_with(m_apb_master_seq_item, 
		 {apb_tr == READ;
		  addr == 'h2; 
	         });
		 m_apb_master_seq_item.print();

        // Write start bit 
        `uvm_do_with(m_apb_master_seq_item, 
		 {apb_tr == WRITE;
		  addr == 'h0; 
	          data ==16'h0001;
	         });
		 m_apb_master_seq_item.print();
        
	while(!done.is_on()) begin
	   `uvm_do_with(m_apb_master_seq_item, 
		 {apb_tr == READ;
		  addr == 'h2; 
	         });
		 m_apb_master_seq_item.print();
 	end
	done.reset();
endtask
	
`endif
