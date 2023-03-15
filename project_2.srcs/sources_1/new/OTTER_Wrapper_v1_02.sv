`timescale 1ns/1ps
/////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer: J. Calllenes
//           P. Hummel
//           D. Leifer-Ives
//
// Create Date: 01/20/2019 10:36:50 AM
// Module Name: OTTER_Wrapper
// Target Devices: OTTER MCU on Basys3
// Description: OTTER_WRAPPER with Switches, LEDs, 7-Segment Display, VGA based PPU
//
// Revision:
// Revision 0.01 - File Created
// Revision 0.02 - Updated MMIO Addresses, signal names
// Revision 0.03 - Implemented PPU
// Revision 0.04 - Updated MMIO to enums and included mmio for ppu
/////////////////////////////////////////////////////////////////////////////

// enum type for MMIO
// Each of the palette registers are 48 bits wide
// each of the registers are broken into 12 bit segemnts
// these segments represent the 4 bit color values for each of the 4 colors
// in some implementations the sp1 and sp2 first 4 bit color value is not used
// and will be masked away, so it can be used for some other storage.
// though im not sure what that would be used for
// TODO - add a comment for the ppu stuff
// TODO - add the other mmio stuff


module OTTER_Wrapper(
    input CLK,
    input logic BTNL,
    input BTNC,
    input[15:0] SWITCHES,
    output logic[15:0] LEDS,
    output[7:0] CATHODES,
    output[3:0] ANODES,
    output logic hsynch,
    output logic vsynch,
    output logic [11:0] VGA_OUT
);

    import MMIOPKG::*;

    logic DB2MCU_INTERRUPT;

    // INPUT PORT IDS ///////////////////////////////////////////////////////
    // Right now, the only possible inputs are the switches
    // In future labs you can add more MMIO, and you'll have
    // to add constants here for the mux below
    localparam SWITCHES_AD = 32'h11000000;

    // OUTPUT PORT IDS //////////////////////////////////////////////////////
    // In future labs you can add more MMIO
    localparam LEDS_AD = 32'h11000020; //32'h11000020
    localparam SSEG_AD = 32'h11000040; //32'h11000040
    // localparam ANNODES_AD = 32'h11000060; //32'h11000060

    // SIGNALS ////////////////////////////////////////////
    logic interrupt;

    // Signals for connecting OTTER_MCU to OTTER_wrapper /////////////////////
    logic clk_50 = 0;

    logic[31:0] IOBUS_out, IOBUS_in, IOBUS_addr;
    logic s_reset, IOBUS_wr;

    // Registers for buffering outputs  /////////////////////////////////////
    logic[15:0] r_SSEG;
    // the ppu has its own memory therefore it does not need to be buffered
    // and the data is piped directly to it

    // Declare OTTER_CPU ////////////////////////////////////////////////////
    OTTER_MCU CPU(.CPU_RESET(s_reset), .CPU_INTERRUPT(DB2MCU_INTERRUPT), .CPU_CLK(clk_50),
        .CPU_IOBUS_OUT(IOBUS_out), .CPU_IOBUS_IN(IOBUS_in),
        .CPU_IOBUS_ADDRESS(IOBUS_addr), .CPU_IOBUS_WRITE(IOBUS_wr));

    // Declare Seven Segment Display /////////////////////////////////////////
    SevSegDisp SSG_DISP(.DATA_IN(r_SSEG), .CLK(CLK), .MODE(1'b0),
        .CATHODES(CATHODES), .ANODES(ANODES));

    // Declare Debouncer //////////////////////////////////////////////////////
    debounce_one_shot debouncer(
        .CLK(clk_50),
        .BTN(BTNL),
        .DB_BTN(DB2MCU_INTERRUPT)
    );


    // PPU wiring ////////////////////////////////////////////////////////////
    logic ppu2wrapper_mmio_writable;
    logic[31:0] ppu2wrapper_mmio_dout;
    // logic[11:0] ppu2wrapper_rgb;

    // Declare PPU ///////////////////////////////////////////////////////////
    PictureProccessingUnit PPU(
        //input
        .clk_100Mhz(CLK),
        .reset(s_reset),
        .mmio_write_enable(IOBUS_wr),
        .mmio_address(IOBUS_addr),
        .mmio_din(IOBUS_out),
        // output
        .mmio_dout(ppu2wrapper_mmio_dout),
        .mmio_writable(ppu2wrapper_mmio_writable),       // to be assigned a memory address via mmio to flag that it is possible to write to the ppu writing enabled
        .hsynch(hsynch),
        .vsynch(vsynch),
        .rgb(VGA_OUT)                  // must get piped to the vga out in constraints
    );


    // Clock Divider to create 50 MHz Clock //////////////////////////////////
    always_ff @(posedge CLK) begin
        clk_50 <= ~clk_50;
    end

    // Connect Signals ///////////////////////////////////////////////////////
    assign s_reset = BTNC;

    // Connect Board input peripherals (Memory Mapped IO devices) to IOBUS
    always_comb begin
        // if the IOBUS is writing to the PPU, then the PPU output is the output
        if ((IOBUS_addr <= MMIO_PPU_VRAM_END) && (IOBUS_addr >= MMIO_PPU_VRAM_START)) begin
            IOBUS_in = ppu2wrapper_mmio_dout;
        end else if ((IOBUS_addr <= MMIO_PPU_REG_END) && (IOBUS_addr >= MMIO_PPU_REG_START)) begin
            IOBUS_in = ppu2wrapper_mmio_dout;
        end else begin
            // otherwise, the IOBUS input is the output of the switch or whatever else is added
            // default is for the input to be 0
            case (IOBUS_addr)
                SWITCHES_AD: IOBUS_in = {16'b0, SWITCHES};
                MMIO_PPU_VRAM_WRITABLE: IOBUS_in = {31'h0, ppu2wrapper_mmio_writable};
                default: IOBUS_in = 32'b0;    // default bus input to 0
            endcase
        end

    end


    // Connect Board output peripherals (Memory Mapped IO devices) to IOBUS
    always_ff @(posedge clk_50) begin
        if (IOBUS_wr) begin
            case (IOBUS_addr)
                LEDS_AD: LEDS <= IOBUS_out[15:0];
                SSEG_AD: r_SSEG <= IOBUS_out[15:0];
                // ANNODES_AD: ANODES <= IOBUS_out
            endcase
         end else begin
            r_SSEG <= VGA_OUT;
         end
        
    end

endmodule
