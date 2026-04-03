// Acts as an arbitration point between sequences and the driver
// Controls the flow of sequence items to the driver
class sequencer extends uvm_sequencer #(seq_item);
  `uvm_component_utils(sequencer)

// constructor 
  // name   : instance name of the sequencer
  // parent : parent component in the UVM hierarchy 
  function new(string name="Sequencer", uvm_component parent=null);
    super.new(name,parent);
  endfunction
  
endclass