`timescale 1ns / 1ps

module OTTER_MCU_tb;

    // Define the inputs and outputs of the module
    logic CPU_CLK, CPU_RESET, CPU_INTERRUPT;
    logic [31:0] CPU_IOBUS_IN, CPU_IOBUS_OUT;
    logic cpu_iobus_write;
    logic [31:0] CPU_IOBUS_ADDRESS;
    
    // Instantiate the module
    OTTER_MCU dut (
        .CPU_CLK(CPU_CLK),
        .CPU_RESET(CPU_RESET),
        .CPU_INTERRUPT(CPU_INTERRUPT),
        .CPU_IOBUS_IN(CPU_IOBUS_IN),
        .CPU_IOBUS_WRITE(cpu_iobus_write),
        .CPU_IOBUS_OUT(CPU_IOBUS_OUT),
        .CPU_IOBUS_ADDRESS(CPU_IOBUS_ADDRESS)
    );
    
    // Define the clock generator
       
    logic [31:0] LED,SWITCHES;
    
    // Reset the module at the beginning of the simulation
    always begin
     #5 CPU_CLK = ~CPU_CLK;
     LED = (CPU_IOBUS_ADDRESS == 32'h11000020) ? CPU_IOBUS_OUT : LED;
        SWITCHES = (CPU_IOBUS_ADDRESS == 32'h11000040) ? CPU_IOBUS_OUT : SWITCHES;
     end
    
    initial begin
        
        CPU_CLK = 1;
        CPU_RESET = 1;
        CPU_INTERRUPT = 0;
        #10;
        CPU_RESET = 0;
        CPU_IOBUS_IN = 16'hAAAA;

    end
    
endmodule


module OTTER_WRAPPER_tb;

    // Define the inputs and outputs of the module
    logic OTT_CLK, OTT_BTNL, OTT_BTNC;
    logic [15:0] OTT_SWITCHES, OTT_LEDS;
    logic [7:0] OTT_CATHODS;
    logic [3:0] OTT_ANNODES;

    OTTER_Wrapper Wrapper(
        .CLK(OTT_CLK),
        .BTNL(OTT_BTNL),
        .BTNC(OTT_BTNC),
        .SWITCHES(OTT_SWITCHES),
        .LEDS(OTT_LEDS),
        .CATHODES(OTT_CATHODS),
        .ANODES(OTT_ANNODES)
    );

    // Define the clock generator


    // Reset the module at the beginning of the simulation
    initial begin
        OTT_CLK = 0;
        
        OTT_BTNC = 1;
        #10;
        OTT_BTNC = 0;
    end

    always #5 OTT_CLK = ~OTT_CLK;


endmodule