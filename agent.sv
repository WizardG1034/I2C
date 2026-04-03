//------------------------------------------------------------------------------
// Agent
// - Groups sequencer(s), driver(s), and monitor
// - Controls whether the agent is ACTIVE or PASSIVE
// ------------------------------------------------------------------------------

class agent extends uvm_agent;
  // Register agent with UVM factor
  `uvm_component_utils(agent)

  
  //--------------------------------------------------------------------------
  // Component declarations
  //--------------------------------------------------------------------------
  sequencer sqnr,sqnr2; // Sequencers for driving sequences
  driver dri,dri2;		// Drivers that send transactions to the DUT
  monitor mon;			// Monitor that observes DUT activity
  

  //--------------------------------------------------------------------------
  // Constructor
  //--------------------------------------------------------------------------
  function new(string name="Monitor", uvm_component parent=null);
    super.new(name,parent);
  endfunction
 

  //--------------------------------------------------------------------------
  // build_phase
  // - Creates sub-components
  // - Active agent creates drivers + sequencers
  // - Passive agent creates only monitor
  //--------------------------------------------------------------------------  
  function void build_phase (uvm_phase phase);
    super.build_phase(phase);
    // Check if agent is configured as ACTIVE
    if(get_is_active==UVM_ACTIVE) begin
      // Create first sequencer and driver
      sqnr=sequencer::type_id::create("Sequencer",this);
      dri=driver::type_id::create("Driver",this);
      // Create second sequencer and driver
      sqnr2=sequencer::type_id::create("Sequencer2",this);
      dri2=driver::type_id::create("Driver2",this);
    end
    // Monitor is always created (ACTIVE or PASSIVE agent)
    mon=monitor::type_id::create("Monitor",this);
  endfunction


  //--------------------------------------------------------------------------
  // connect_phase
  // - Connects sequencer(s) to driver(s)
  //--------------------------------------------------------------------------  
  function void connect_phase (uvm_phase phase);
    // Only connect sequencer-driver ports if agent is ACTIVE
    if(get_is_active==UVM_ACTIVE) begin
      // Connect first driver to first sequencer
      dri.seq_item_port.connect(sqnr.seq_item_export);
      // Connect second driver to second sequence
      dri2.seq_item_port.connect(sqnr2.seq_item_export);
    end
  endfunction
  
endclass