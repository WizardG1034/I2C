class seq extends uvm_sequence #(seq_item);
// Register this sequence with the UVM factory
  `uvm_object_utils(seq)
  

// Constructor
// name : instance name of the sequence  
  function new(string name="sequence");
    super.new(name);
  endfunction


// Local variables used to store address values
// byte a; Stores randomized slave address
// byte i; Used as internal address / helper variable
  byte a,i;

  
// sequence items are generated and sent to the driver  
  task body();
    `uvm_info("Random","Sequence",UVM_LOW);
//     `uvm_do_with(req,{slv_addr==7'b0000000; rd_wr==0;})
    repeat(1) begin
      // Informational message indicating sequence star
      `uvm_info("Random","Sequence",UVM_LOW);

	  // Transaction 1
      // Create and send a sequence item with constrained fields
      `uvm_do_with(req,{slv_addr inside {`bit7,`bit10}; rd_wr==0; rpt==1;})
      i=req.int_addr;
      a=req.slv_addr;
      
      // Transaction 2
      // Often used for read-after-write or dependent transactions
      `uvm_do_with(req,{slv_addr==a; rd_wr==1; int_addr==i; rpt==1;})
    end
    `uvm_do_with(req,{slv_addr==7'b0000000; rpt==0;})
  endtask
  
endclass