// sequence item (transaction)

// class seq_item extends uvm_sequence_item;
// Defines the data structure for a single I2C transaction. 
// It includes fields for addresses, data, and control bits.

// rand:
// Fields marked 'rand' can be randomized by the UVM sequence 
// to generate diverse test cases (e.g., random addresses/data).

// rdata / ack bits:
// These are not 'rand' because they are driven by the Slave (DUT) 
// or updated by the Monitor/Driver during the simulation.

class seq_item extends uvm_sequence_item;
  rand bit [9:0]slv_addr;	// slave address
  rand bit [7:0]int_addr;	// internal register address within the slave
  rand bit [7:0]wdata;		// data to slave
  bit [7:0]rdata;			// data from slave
  rand bit rd_wr;			// read or write
  rand bit rpt;				// repeated start
  bit m_ack;				// master read acknowledge
  bit a_ack;				// slave address acknowledge
  bit i_ack;				// register address acknowledge
  bit s_ack;				// write ackacknowledge
  rand bit bit_10;			// 10- bit addressing

// constraints  
// soft int_addr < 16:
// Suggests keeping register addresses low by default, but allows 
// the sequence to override this value if needed.

// constraint slave_addr:
// Ensures that if we are using 7-bit addressing (!bit_10), 
// we avoid specific illegal or reserved address ranges (120-123).
  
  constraint reg_addr {soft int_addr<16;}
  constraint slave_addr {if(!bit_10) !(slv_addr inside {[120:123]});}
//   constraint mode7 {soft if(slv_addr inside {`bit7}) bit_10==0;}
//   constraint mode10 {if(slv_addr inside {`bit10}) bit_10==1;}

// UVM factory macros  
// `uvm_object_utils_begin / end:
// Registers the class with the UVM Factory. This enables 
// features like printing, copying, and comparing the transaction.
// `uvm_field_int macros automate these operations for each field.  
  
  `uvm_object_utils_begin(seq_item)
  `uvm_field_int(slv_addr,UVM_ALL_ON)
  `uvm_field_int(int_addr,UVM_ALL_ON)
  `uvm_field_int(wdata,UVM_ALL_ON)
  `uvm_field_int(rdata,UVM_ALL_ON)
  `uvm_field_int(rd_wr,UVM_ALL_ON)
  `uvm_field_int(m_ack,UVM_ALL_ON)
  `uvm_field_int(a_ack,UVM_ALL_ON)
  `uvm_field_int(i_ack,UVM_ALL_ON)
  `uvm_field_int(s_ack,UVM_ALL_ON)
  `uvm_field_int(rpt,UVM_ALL_ON)
  `uvm_field_int(bit_10,UVM_ALL_ON)
  `uvm_object_utils_end

// constructor  
// standard UVM constructor used to initialize the class instance.
  
  function new(string name="seq_item");
    super.new(name);
  endfunction
  
endclass