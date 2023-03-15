`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/02/2023 12:18:30 PM
// Design Name: 
// Module Name: IMMED_GEN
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


module ImmediateGenerator(
    input logic [24:0] INSTRUCTION,
    
    output logic [31:0] I_TYPE,
    output logic [31:0] S_TYPE,
    output logic [31:0] B_TYPE,
    output logic [31:0] U_TYPE,
    output logic [31:0] J_TYPE
    );
    
                    // 21                    11
    assign I_TYPE = {{21{INSTRUCTION[24]}}, INSTRUCTION[23:13]};
    //assign I_TYPE = {{32{INSTRUCTION[31]}}};
                    // 21                   6                   5
    assign S_TYPE = {{21{INSTRUCTION[24]}}, INSTRUCTION[23:18],INSTRUCTION[4:0]};
    //assign S_TYPE = {{32{INSTRUCTION[31]}}};
                    // 21                   1               5                   4                   1
    assign B_TYPE = {{21{INSTRUCTION[24]}}, INSTRUCTION[0], INSTRUCTION[23:18], INSTRUCTION[4:1], 1'b0};
    //assign B_TYPE = {{32{INSTRUCTION[31]}}};
                    // 20               12
    assign U_TYPE = {INSTRUCTION[24:5], 12'd0};
    //assign U_TYPE = {{32{INSTRUCTION[31]}}};
                    // 12                   8                   1               10                   1
    assign J_TYPE = {{12{INSTRUCTION[24]}},INSTRUCTION[12:5],INSTRUCTION[13],INSTRUCTION[23:14], 1'b0};
    //assign J_TYPE = {{32{INSTRUCTION[31]}}};
    
    
endmodule
