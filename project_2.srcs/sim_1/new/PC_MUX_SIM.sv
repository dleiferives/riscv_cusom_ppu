`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/20/2023 03:37:17 PM
// Design Name: 
// Module Name: PC_MUX_SIM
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


module PC_MUX_SIM();
  reg [3:0] pc_source;
  reg [32:0] pc_address_sum_4;
  reg [32:0] jalr;
  reg [32:0] branch;
  reg [32:0] jal;
  reg [32:0] mtvec;
  reg [32:0] mepc;
  wire [32:0] mux2reg_address;
  
  PcMux61 uut(
    .pcmux_sel(pc_source),
    .pcmux_address_sum_4(pc_address_sum_4),
    .pcmux_jalr(jalr),
    .pcmux_branch(branch),
    .pcmux_jal(jal),
    .pcmux_mtvec(mtvec),
    .pcmux_mepc(mepc),
    .pcmux_out(mux2reg_address)
  );
  
  initial begin
    // Test the pc_address_sum_4 input
    pc_source = 3'b000;
    pc_address_sum_4 = 32'h0000_0001;
    #10;
    assert(mux2reg_address == pc_address_sum_4);
    
    // Test the jalr input
    pc_source = 3'b001;
    jalr = 32'h0000_0002;
    #10;
    assert(mux2reg_address == jalr);
    
    // Test the branch input
    pc_source = 3'b010;
    branch = 32'h0000_0003;
    #10;
    assert(mux2reg_address == branch);
    
    // Test the jal input
    pc_source = 3'b011;
    jal = 32'h0000_0004;
    #10;
    assert(mux2reg_address == jal);
    
    // Test the mtvec input
    pc_source = 3'b100;
    mtvec = 32'h0000_0005;
    #10;
    assert(mux2reg_address == mtvec);
    
    // Test the mepc input
    pc_source = 3'b101;
    mepc = 32'h0000_0006;
    #10;
    assert(mux2reg_address == mepc);
    
    // Test the default case
    pc_source = 3'b110;
    #10;
    assert(mux2reg_address == 32'hFFFF_FFFF);
    
    // Test the default case
    pc_source = 3'b111;
    #10;
    assert(mux2reg_address == 32'hFFFF_FFFF);
    
    // End the simulation
    $finish;
  end
endmodule