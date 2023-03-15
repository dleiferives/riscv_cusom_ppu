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


module PC_SIM();

    // Inputs
reg pc_reset;
reg pc_write;
reg [3:0] pc_source;
reg [32:0] jalr;
reg [32:0] branch;
reg [32:0] jal;
reg [32:0] mtvec;
reg [32:0] mepc;

// Outputs
wire [32:0] address_bus;

logic clk;

// Instantiate the PC module
ProgramCounter PC_inst(
.pc_reset(pc_reset),
.pc_write(pc_write),
.clk_100MHZ(clk),
.pc_jalr(jalr),
.pc_branch(branch),
.pc_jal(jal),
.pc_mtvec(mtvec),
.pc_mepc(mepc),
.pc_source(pc_source),
.pc_address(address_bus)
);

initial begin
// test #1: testing that the connections between the two sub modules work
pc_source = 3'b001;
clk = 1'b0;
pc_write = 1'b1;
jalr = 32'hDEAD_AAAA;
//address_bus = 32'd0;
#10
clk = 1'b1;
assert(jalr == address_bus);
#10;
clk = 1'b0;
pc_source = 3'b000;
#10
clk = 1'b1;
#10;
clk = 1'b0;
#10
clk = 1'b1;
#10;
clk = 1'b0;
#10
clk = 1'b1;
#10;
clk = 1'b0;
#10
clk = 1'b1;
#10;
clk = 1'b0;

$finish;
end


endmodule

