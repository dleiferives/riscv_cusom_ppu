`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/10/2023 09:55:55 PM
// Design Name: 
// Module Name: BRANCH_SIM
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


module BRANCH_SIM;

reg [31:0] PC,I_TYPE,J_TYPE,B_TYPE,rs1;
  wire [31:0] jalr,branch,jal;
  
  BranchAddressGenerator uut(
    .PC(ProgramCounter),
    .I_TYPE(I_TYPE),
    .J_TYPE(J_TYPE),
    .B_TYPE(B_TYPE),
    .rs1(rs1),
    .jalr(jalr),
    .branch(branch),
    .jal(jal)
  );
  
  initial begin
    // Test with all positive inputs
    PC = 32'h00000001;
    I_TYPE = 32'h00000001;
    J_TYPE = 32'h00000001;
    B_TYPE = 32'h00000001;
    rs1 = 32'h00000001;
    #10;
    assert(jal == 32'h00000002);
    assert(branch == 32'h00000002);
    assert(jalr == 32'h00000002);
    
    // Test with all negative inputs
    PC = 32'hffffffff;
    I_TYPE = 32'hffffffff;
    J_TYPE = 32'hffffffff;
    B_TYPE = 32'hffffffff;
    rs1 = 32'hffffffff;
    #10;
    assert(jal == 32'hfffffffe);
    assert(branch == 32'hfffffffe);
    assert(jalr == 32'hfffffffe);
    
    // Test with PC as zero
    PC = 32'h00000000;
    I_TYPE = 32'h00000001;
    J_TYPE = 32'h00000001;
    B_TYPE = 32'h00000001;
    rs1 = 32'h00000001;
    #10;
    assert(jal == 32'h00000001);
    assert(branch == 32'h00000001);
    assert(jalr == 32'h00000002);
    
    // Test with max PC value
    PC = 32'hffffffff;
    I_TYPE = 32'h00000001;
    J_TYPE = 32'h00000001;
    B_TYPE = 32'h00000001;
    rs1 = 32'h00000001;
    #10;
    assert(jal == 32'h00000000);
    assert(branch == 32'h00000000);
    assert(jalr == 32'h00000002);
    
    // Test with all inputs as zero
    PC = 32'h00000000;
    I_TYPE = 32'h00000000;
    J_TYPE = 32'h00000000;
    B_TYPE = 32'h00000000;
    rs1 = 32'h00000000;
    #10;
    assert(jal == 32'h00000000);
    assert(branch == 32'h00000000);
    assert(jalr == 32'h00000000);
    
    // Test with max I_TYPE, J_TYPE, and B_TYPE values
    PC = 32'h00000001;
    I_TYPE = 32'hffffffff;
    J_TYPE = 32'hffffffff;
    B_TYPE = 32'hffffffff;
    rs1 = 32'h00000001;
    #10;
    assert(jal == 32'h00000000);
    assert(branch == 32'h00000000);
    assert(jalr == 32'h00000000);
    
    // Test with max rs1 value
    PC = 32'h00000001;
    I_TYPE = 32'h00000001;
    J_TYPE = 32'h00000001;
    B_TYPE = 32'h00000001;
    rs1 = 32'hffffffff;
    #10;
    assert(jal == 32'h00000002);
    assert(branch == 32'h00000002);
    assert(jalr == 32'h00000000);
    $finish();
    end


//  reg [31:0] rs1, rs2;
//  wire br_eq, br_lt, br_ltu;

//  BRANCH_COND_GEN BRANCH_COND_GEN_SIM (
//    .rs1(rs1),
//    .rs2(rs2),
//    .br_eq(br_eq),
//    .br_lt(br_lt),
//    .br_ltu(br_ltu)
//  );

//  initial begin
//    // Edge case 1: equal numbers
//    rs1 = 32'b00000000000000000000000000000000;
//    rs2 = 32'b00000000000000000000000000000000;
//    #1;
//    assert(br_eq == 1'b1);
//    assert(br_lt == 1'b0);
//    assert(br_ltu == 1'b0);

//    // Edge case 2: signed greater number
//    rs1 = 32'b01111111111111111111111111111111;
//    rs2 = 32'b10000000000000000000000000000000;
//    #1;
//    assert(br_eq == 1'b0);
//    assert(br_lt == 1'b1);
//    assert(br_ltu == 1'b0);

//    // Edge case 3: unsigned greater number
//    rs1 = 32'b01111111111111111111111111111111;
//    rs2 = 32'b00000000000000000000000000000001;
//    #1;
//    assert(br_eq == 1'b0);
//    assert(br_lt == 1'b0);
//    assert(br_ltu == 1'b1);

//    // Edge case 4: maximum positive signed number
//    rs1 = 32'b01111111111111111111111111111111;
//    rs2 = 32'b01111111111111111111111111111110;
//    #1;
//    assert(br_eq == 1'b0);
//    assert(br_lt == 1'b0);
//    assert(br_ltu == 1'b1);

//    // Edge case 5: minimum negative signed number
//    rs1 = 32'b10000000000000000000000000000000;
//    rs2 = 32'b01111111111111111111111111111111;
//    #1;
//    assert(br_eq == 1'b0);
//    assert(br_lt == 1'b1);
//    assert(br_ltu == 1'b0);
//    $finish();
//  end
  
  
endmodule
