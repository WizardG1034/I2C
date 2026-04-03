// brings in the standard UVM library 
import uvm_pkg::*;
`include "uvm_macros.svh"

// these establish the I2C addresses for your slaves. For example, bit7 defines two addresses: 4 and 14
`define bit7 4,14
`define bit10 8,18 

`include "interface.sv"
`include "tb_pkg.sv"

module top;

// creates an instance of the I2C interface. This acts as the "wiring bundle" containing the sda and scl signals
  intface intf();
  // Instantiate 7-bit Slaves using addresses from the `bit7 list
  // Syntax: ModuleName #(ParameterValue) InstanceName (Ports);
  Slave_7b #(4) sl7_1(intf.sda, intf.scl);
  Slave_7b #(14) sl7_2(intf.sda, intf.scl);
  // 3. Instantiate 10-bit Slaves using addresses from the `bit10 list
  Slave_10b #(8) sl10_1(intf.sda, intf.scl);
  Slave_10b #(18) sl10_2(intf.sda, intf.scl);
  // Pull-up resistors. Default to a high state (1) when no one is driving it low (I2C bus pull-ups)
  assign intf.sda=1;
  assign intf.scl=1;
  initial begin
// it "packages" the physical interface (intf) into a virtual handle and places it in a global database.The driver and monitor components inside your UVM environment will later "get" this interface from the database so they can drive or observe the actual pins.
    uvm_config_db#(virtual intface)::set(uvm_root::get(),"*","driver",intf);
    uvm_config_db#(virtual intface)::set(uvm_root::get(),"*","monitor",intf);
  end

// entry point for UVM. It looks for a class named test, builds the environment hierarchy and starts the simulation phases  
  initial run_test("test");

// waveform generation  
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;
//     #5000 $finish;
  end
  
// To check clock streching
// manually force the scl line to 0 at specific times. This simulates a "slow" slave holding the clock low to tell the master to wait (Clock Stretching); common I2C error-handling test.
  
//   initial begin
//     #62 @(negedge intf.scl);
//     force intf.scl=0;
//     #11 release intf.scl;
//     #185 @(negedge intf.scl);
//     force intf.scl=0;
//     #16 release intf.scl;
//   end
  
endmodule