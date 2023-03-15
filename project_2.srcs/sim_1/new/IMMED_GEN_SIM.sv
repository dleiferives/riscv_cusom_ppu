`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/02/2023 01:09:54 PM
// Design Name: 
// Module Name: IMMED_GEN_SIM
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


module IMMED_GEN_SIM(
    );
    
    logic [31:0] INSTRUCTION;
    
    logic [31:0] I_TYPE, S_TYPE, B_TYPE, U_TYPE, J_TYPE;
    
   ImmediateGenerator IMMED_GEN_SIM(
    .INSTRUCTION(INSTRUCTION),
    
    .I_TYPE(I_TYPE),
    .S_TYPE(S_TYPE),
    .B_TYPE(B_TYPE),
    .U_TYPE(U_TYPE),
    .J_TYPE(J_TYPE)
    );
    
    initial begin
    INSTRUCTION = 32'hfff00067;
    #10;
    INSTRUCTION = 32'h000f8fe7;

    #10;
    INSTRUCTION = 32'hfe000fa3;
    #10;
    INSTRUCTION = 32'h01f00023;
    #10;
    INSTRUCTION = 32'hfe000ee3;
    #10;
    INSTRUCTION = 32'h01ff8063;
    #10;
    INSTRUCTION = 32'hfffff037;
    #10;
    INSTRUCTION = 32'h00000fb7;
    #10;
    INSTRUCTION = 32'hffdff0ef;
    #10;
    INSTRUCTION = 32'h000000ef;
    #10;
    $finish();
    
    
    
    end
    
    
endmodule
