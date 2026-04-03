//------------------------------------------------------------------------------
// Environment
// - Top-level UVM environment
// - Instantiates agent, scoreboard, and coverage components
// - Connects monitored transactions to checking and coverage logic
//------------------------------------------------------------------------------
class environment extends uvm_env;
  // Register environment with UVM facto
  `uvm_component_utils(environment)


  //--------------------------------------------------------------------------
  // Component declarations
  //-------------------------------------------------------------------------  
  agent      ag;   // Agent containing driver(s), sequencer(s), and monitor
  scoreboard sb;   // Scoreboard for functional checking
  coverage   cv;   // Coverage collector


  //--------------------------------------------------------------------------
  // Constructor
  //--------------------------------------------------------------------------  
  function new(string name="Environment", uvm_component parent=null);
    super.new(name,parent);
  endfunction


  //--------------------------------------------------------------------------
  // build_phase
  // - Creates all environment-level components
  //--------------------------------------------------------------------------  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    // Create agent
    ag=agent::type_id::create("Agent",this);
    // Create scoreboard
    sb=scoreboard::type_id::create("Scoreboard",this);
    // Create coverage component
    cv=coverage::type_id::create("Coverage",this);
  endfunction

  //--------------------------------------------------------------------------
  // connect_phase
  // - Connects monitor outputs to scoreboard and coverage
  //--------------------------------------------------------------------------  
  function void connect_phase(uvm_phase phase);
    // Connect monitor analysis port to scoreboar
    ag.mon.mnport.connect(sb.sbport);
    // Connect monitor analysis port to coverage
    ag.mon.mnport.connect(cv.cvport);
  endfunction
  
endclass