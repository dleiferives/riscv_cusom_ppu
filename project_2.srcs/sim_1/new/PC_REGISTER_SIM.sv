`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/20/2023 02:57:29 PM
// Design Name: 
// Module Name: PC_SIM
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module PC_REG_SIM();

    reg pc_reset;
    reg pc_write;
    reg [32:0] reg_from_mux_address;
    reg clk_100MHZ;
    wire [32:0] address_bus;

    PcRegister uut(
        .pcreg_reset(pc_reset),
        .pcreg_write(pc_write),
        .pcreg_data_in(reg_from_mux_address),
        .clk_100MHZ(clk_100MHZ),
        .pcreg_data_out(address_bus)
    );

    initial begin
        // Test case 1: pc_reset high, address_bus should be set to 0
        pc_reset = 1;
        pc_write = 0;
        reg_from_mux_address = 32'h12345678;
        clk_100MHZ = 0;
        #1;
        clk_100MHZ = 1;
        #1;
        clk_100MHZ = 0;
        #1;
        clk_100MHZ = 1;
        #1;
        assert(address_bus == 32'h00000000);
        
        // Test case 2: pc_write high, address_bus should be set to reg_from_mux_address
        pc_reset = 0;
        pc_write = 1;
        reg_from_mux_address = 32'h12345678;
        clk_100MHZ = 0;
        #1;
        clk_100MHZ = 1;
        #1;
        clk_100MHZ = 0;
        #1;
        clk_100MHZ = 1;
        #1;
        assert(address_bus == 32'h12345678);
        
        // Test case 3: pc_reset low and pc_write low, address_bus should retain previous value
        pc_reset = 0;
        pc_write = 0;
        reg_from_mux_address = 32'h87654321;
        clk_100MHZ = 0;
        #1;
        clk_100MHZ = 1;
        #1;
        clk_100MHZ = 0;
        #1;
        clk_100MHZ = 1;
        #1;
        assert(address_bus == 32'h12345678);

        // Test case 4: clk_100MHZ low, address_bus should retain previous value
        pc_reset = 1;
        pc_write = 1;
        reg_from_mux_address = 32'h87654321;
        clk_100MHZ = 0;
        #1;
        assert(address_bus == 32'h12345678);
        
        $finish;
    end

endmodule

