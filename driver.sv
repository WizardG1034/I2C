//------------------------------------------------------------------------------
// Driver
// - Receives sequence items from the sequencer
// - Converts transactions into signal-level activity on the DUT interface
// - Handles protocol operations such as start, stop, data, and acknowledge
//------------------------------------------------------------------------------

class driver extends uvm_driver #(seq_item);
  // Register driver with the UVM factory
  `uvm_component_utils(driver)


//--------------------------------------------------------------------------
// Constructor
//--------------------------------------------------------------------------
  
  function new(string name="Driver", uvm_component parent=null);
    super.new(name,parent);
  endfunction


//--------------------------------------------------------------------------
// Virtual interface to drive DUT signals
//--------------------------------------------------------------------------
  
  virtual intface vif;

//--------------------------------------------------------------------------
// build_phase
// Retrieves the virtual interface handle from the UVM configuration database
//--------------------------------------------------------------------------
  
  function void build_phase(uvm_phase phase);
    if(!uvm_config_db#(virtual intface)::get(this,"","driver",vif))
      `uvm_fatal("No_Vif","Virtual interface not found");
  endfunction

//--------------------------------------------------------------------------
// reset_phase
// Drives the interface to its idle state during reset
//-------------------------------------------------------------------------
  
  task reset_phase(uvm_phase phase);
    vif.sda=1; // Data line idle high
    vif.scl=1; // Clock line idle high
  endtask
 
 
//--------------------------------------------------------------------------
// Internal state variables
//--------------------------------------------------------------------------
  

  bit  bus_busy = 0;  // Indicates if bus is currently in use
  bit  clk      = 0;  // Enables internal clock generation
  bit  lost     = 0;  // Indicates arbitration loss
  byte byte_1;        // Address/control byte to be driven

 
//--------------------------------------------------------------------------
// run_phase
// Main driver execution loop
//--------------------------------------------------------------------------
  
  virtual task run_phase(uvm_phase phase);
    // Run bus monitoring and clock generation in parallel
    fork
      bus_monitor();
      clock();
    join_none
    
    // Driver runs continuousl
    forever begin
      `uvm_info(get_full_name,"Waiting ",UVM_MEDIUM)
      // Handle one transaction at a time
      repeat(1) begin
        // Get the next transaction from the sequencer
        if(!lost) seq_item_port.get_next_item(req);
        // Wait until the bus is fre
        wait(!bus_busy);
        // Generate START condition
        strt();
        // Enable clock generation
        clk=1;
        lost=0;
        
        // Form address byte depending on addressing mode
        if(req.bit_10)
          // 10-bit addressing format
          byte_1={5'b11110,req.slv_addr[9:8],req.rd_wr};
        else
          // 7-bit addressing forma
          byte_1={req.slv_addr[6:0],req.rd_wr};
        
        // Drive address byte
        drive_byte(byte_1);
        if(lost) break;
        // Check acknowledge for address phase
        get_ack(req.a_ack);
        if(!req.a_ack==0) break;
        
        // Second address byte for 10-bit addressing
        if(req.bit_10) begin
          drive_byte({req.slv_addr[7:0]});
          if(lost) break;
          get_ack(req.a_ack);
          if(!req.a_ack==0) break;
        end
        
        // Drive internal register address
        drive_byte({req.int_addr});
        if(lost) break;
        // Check acknowledge for internal address
        get_ack(req.i_ack);
        if(!req.i_ack==0) break;
        
        // READ operation
        if(req.rd_wr) begin
        drive_byte(8'bz); // Release SDA line
        put_ack(); end    // Master sends ACK
        
        // WRITE operation
        else begin
          drive_byte(req.wdata);  // Drive write data
          if(lost) break;
          get_ack(req.s_ack); end // Get slave ACK
        
//         break;
      end
      // Retry if arbitration was lost
      if(lost) continue;
      // Generate STOP if repeat mode is disabled
      if(!req.rpt) stp();
      
      else begin
        // Handle repeated start behavior
        @(negedge vif.d.scl); vif.d.sda=1;
        @(posedge vif.d.scl);
        clk=0;
        if(!lost) bus_busy=0;
      end
      // Notify sequencer that item processing is complete
      #2 seq_item_port.item_done();
    end
  endtask

  
  //--------------------------------------------------------------------------
  // drive_byte
  // Drives 8 bits serially on SDA and checks for arbitration loss
  //--------------------------------------------------------------------------
  
  task drive_byte(logic [7:0]dr);
    `uvm_info($sformatf({"Drive @",get_name}),$sformatf("driving %b",dr),UVM_MEDIUM)
    repeat(8) begin
      // Drive MSB on falling clock edge
      @(negedge vif.d.scl); vif.d.sda=dr[7];
      // Sample arbitration on rising edge
//       if(!dr[7]==1'bz) begin
      @(posedge vif.d.scl);
      if(!vif.d.sda==dr[7]) begin
        `uvm_info($sformatf({"Lost _Arb @",get_name}),"Lost arbitration",UVM_LOW)
        lost=1; break;
      end
      // Shift to the next bit
      dr=dr<<1;
    end
  endtask
 
  
  //--------------------------------------------------------------------------
  // get_ack
  // Samples acknowledge bit from the slave
  //--------------------------------------------------------------------------
 
  task get_ack(output logic ack);
    @(negedge vif.d.scl); vif.d.sda=1'bz;
    @(posedge vif.d.scl); ack=vif.d.sda;
  endtask


  //--------------------------------------------------------------------------
  // put_ack
  // Drives acknowledge bit from the master
  //--------------------------------------------------------------------------
  
  task put_ack();
    @(negedge vif.d.scl); vif.d.sda=1'b0;
    @(posedge vif.d.scl); req.m_ack=vif.d.sda;
  endtask

  
  //--------------------------------------------------------------------------
  // strt
  // Generates START condition on the bus
  //-------------------------------------------------------------------------
  
  task strt();
    `uvm_info($sformatf({"Start @",get_name}),"Start",UVM_MEDIUM)
    if(!vif.d.sda) vif.d.scl=1;
    vif.d.scl=1; #1 vif.d.sda=0;
  endtask


  
  //--------------------------------------------------------------------------
  // stp
  // Generates STOP condition on the bus
  //--------------------------------------------------------------------------
  
  task stp();
//     if(lost) return;
    @(negedge vif.d.scl); vif.d.sda=0;
    @(posedge vif.d.scl); clk=0; #1 vif.d.sda=1;
    `uvm_info(get_full_name,"Stop",UVM_MEDIUM)
  endtask


  //--------------------------------------------------------------------------
  // clock
  // Clock generator controlled by internal enable signal
  //--------------------------------------------------------------------------
  
  task clock();
    forever begin
      wait(clk);
      #2 vif.d.scl<=0;
      #2 vif.d.scl<=1;
      wait(vif.d.scl);
    end
  endtask


  //--------------------------------------------------------------------------
  // bus_monitor
  // Monitors START and STOP conditions to track bus busy status
  //--------------------------------------------------------------------------
  
  task bus_monitor();
    forever
      begin
        fork
          // Detect START condition (bus becomes busy)
          begin
            @(negedge vif.m.sda);
            if(vif.m.scl) begin bus_busy=1;
              `uvm_info(get_full_name,"bus occupied",UVM_MEDIUM) end
          end
          // Detect STOP condition (bus released)
          begin
            @(posedge vif.m.sda);
            if(vif.m.scl) begin bus_busy=0;
              `uvm_info(get_full_name,"bus released",UVM_MEDIUM) end
          end
        join
      end
  endtask
  
endclass