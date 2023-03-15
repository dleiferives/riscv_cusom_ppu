`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/10/2023 09:34:19 PM
// Design Name: 
// Module Name: BRANCH_ADDR_GEN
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


module BranchAddressGenerator(
    input logic [31:0] PC ,I_TYPE,J_TYPE,B_TYPE,rs1,
    output logic [31:0] jalr,branch,jal
    );

    assign jal = PC + $signed(J_TYPE);
    assign branch = PC + $signed(B_TYPE);
    assign jalr = rs1 + $signed(I_TYPE);
    
endmodule

module BranchConditionGenerator(
    input logic [31:0] rs1,rs2,
    output logic br_eq,br_lt,br_ltu
    );
    
    assign br_eq = (rs1 == rs2) ? 1'b1 : 1'b0;
    assign br_lt = ($signed(rs1) < $signed(rs2)) ? 1'b1 : 1'b0;
    assign br_ltu = (rs1 < rs2) ? 1'b1 : 1'b0;
    
endmodule
