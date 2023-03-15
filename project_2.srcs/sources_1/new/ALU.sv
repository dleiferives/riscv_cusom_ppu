`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/02/2023 11:59:57 AM
// Design Name: 
// Module Name: ALU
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


module ArithmeticLogicUnit(
    input logic [31:0] srcA,
    input logic [31:0] srcB,
    input [3:0]  alu_fun,
//    input logic alu_clk,
//    output logic alu_exec_delay    
    output logic [31:0] alu_result

    );
    
    
    
//    logic [31:0] div_gen_output;
//    logic divisor_ready,dividend_ready;
//    ALU_DIV_GEN div_gen(
//        .s_axis_divisor_tdata(srcA[15:0]),
//        .s_axis_divisor_tvalid(divisor_ready),
//        .s_axis_dividend_tdata(srcB[15:0]),
//        .s_axis_dividend_tvalid(dividend_ready),
//        .m_axis_dout_tdata(div_gen_output),
//        .m_axis_dout_tvalid(alu_exec_delay),
//        .aclk(alu_clk)
//    );
    
    
    always_comb begin
//    divisor_ready =1'b0;
//    dividend_ready=1'b0;
        case (alu_fun) 
            4'b0000: begin // addition
                alu_result = srcA + srcB;
            end
            4'b1000: begin // subtraction
                alu_result = srcA - srcB;
            end
            4'b0110: begin // or
                alu_result = srcA | srcB;
            end
            4'b0111: begin // and
                alu_result = srcA & srcB;
            end
            4'b0100: begin // xor
                alu_result = srcA ^ srcB;
            end
            4'b0101: begin // srl
                alu_result = srcA >> srcB[4:0];
            end
            4'b0001: begin // sll
                alu_result = srcA << srcB[4:0];
            end
            4'b1101: begin // sra
                alu_result = $signed(srcA) >>> srcB[4:0]; //unborked
            end
            4'b0010: begin // slt set less than
                alu_result = ($signed(srcA) < $signed(srcB)) ? 32'd1 : 32'd0;
            end
            4'b0011: begin // set less than unsigned
                alu_result = (srcA < srcB) ? 32'd1 : 32'd0;
            end
            4'b1001: begin // lui copy
                alu_result = srcA;
            end
//            4'b1010: begin // mult (signed)
//                alu_result = $signed(srcA) * $signed(srcB);
//            end
//            4'b1011: begin // division
//                alu_result = div_gen_output;
//                divisor_ready = 1'b1;
//                dividend_ready =1'b1;
//            end
            default: begin // set all 1's for now 
                alu_result = 32'hFFFF_FFFF;
            end
            
        endcase
    end
    
    
endmodule
