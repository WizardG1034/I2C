// encapsulates the bus signals (SCL and SDA) into a single bundle that can be passed throughout the testbench
interface intface();
 
//   cannot use logic with inout
// due to SystemVerilog does not support multiple drivers
  
  
// I2C is an open-drain bus. 'wand' automatically resolves multiple drivers
// if any driver pulls the line to 0, the result is 0. It only stays 1 if all drivers are 1 (or floating)
  wand scl;
  wand sda;
  
// monitor view
// defines the signal directions for the Monitor. The monitor only "listens" to the bus, so both SCL and SDA are set as inputs
  modport m(input scl, sda);
  
//driver view
// defines the signal directions for the Driver. 
// - scl is 'output' because the master (driver) usually controls the clock.
// - sda is 'inout' because I2C data is bidirectional (Master writes, then Slave acknowledges/reads). 
  modport d(output scl, inout sda);
endinterface