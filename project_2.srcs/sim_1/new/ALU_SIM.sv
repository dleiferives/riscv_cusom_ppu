`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/02/2023 07:24:14 PM
// Design Name: 
// Module Name: ALU_SIM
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

`define ALU_RUN_TEST(FUN,A,B)\
srcA = A; srcB =B; alu_fun = FUN; #10;\


module ALU_SIM();

logic [31:0] srcA,srcB,alu_result;
logic [3:0] alu_fun;

ArithmeticLogicUnit ALU_SIM(
    .srcA(srcA),
    .srcB(srcB),
    .alu_fun(alu_fun),
    
    .alu_result(alu_result)
    );


initial begin
    `ALU_RUN_TEST(4'b0000,32'hA50F96C3,32'h5AF0693C);
        `ALU_RUN_TEST(	4'b0000	,	32'hA50F96C3,32'h5AF0693C		);
        `ALU_RUN_TEST(	4'b0000	,	32'h84105F21,32'h7B105FDE		);
        `ALU_RUN_TEST(	4'b0000	,	32'hFFFFFFFF,32'h00000001		);
        `ALU_RUN_TEST(	4'b1000	,	32'h00000000,32'h00000001		);
        `ALU_RUN_TEST(	4'b1000	,	32'hAA806355,32'h550162AA		);
        `ALU_RUN_TEST(	4'b1000	,	32'h550162AA,32'hAA806355		);
        `ALU_RUN_TEST(	4'b0111	,	32'hA55A00FF,32'h5A5AFFFF		);
        `ALU_RUN_TEST(	4'b0111	,	32'hC3C3F966,32'hFF669F5A		);
        `ALU_RUN_TEST(	4'b0110	,	32'h9A9AC300,32'h65A3CC0F		);
        `ALU_RUN_TEST(	4'b0110	,	32'hC3C3F966,32'hFF669F5A		);
        `ALU_RUN_TEST(	4'b0100	,	32'hAA5500FF,32'h5AA50FF0		);
        `ALU_RUN_TEST(	4'b0100	,	32'hA5A56C6C,32'hFF00C6FF		);
        `ALU_RUN_TEST(	4'b1101	,	32'h805A6CF3,32'h00000010		);
        `ALU_RUN_TEST(	4'b1101	,	32'h705A6CF3,32'h00000005		);
        `ALU_RUN_TEST(	4'b1101	,	32'h805A6CF3,32'h00000000		);
        `ALU_RUN_TEST(	4'b1101	,	32'h805A6CF3,32'h00000100		);
        `ALU_RUN_TEST(	4'b0001	,	32'h805A6CF3,32'h00000010		);
        `ALU_RUN_TEST(	4'b0001	,	32'h805A6CF3,32'h00000005		);
        `ALU_RUN_TEST(	4'b0001	,	32'h805A6CF3,32'h00000100		);
        `ALU_RUN_TEST(	4'b1101	,	32'h805A6CF3,32'h00000010		);
        `ALU_RUN_TEST(	4'b1101	,	32'h705A6CF3,32'h00000005		);
        `ALU_RUN_TEST(	4'b1101	,	32'h805A6CF3,32'h00000000		);
        `ALU_RUN_TEST(	4'b1101	,	32'h805A6CF3,32'h00000100		);
        `ALU_RUN_TEST(	4'b0010	,	32'h7FFFFFFF,32'h80000000		);
        `ALU_RUN_TEST(	4'b0010	,	32'h80000000,32'h00000001		);
        `ALU_RUN_TEST(	4'b0010	,	32'h00000000,32'h00000000		);
        `ALU_RUN_TEST(	4'b0010	,	32'h55555555,32'h55555555		);
        `ALU_RUN_TEST(	4'b0011	,	32'h7FFFFFFF,32'h80000000		);
        `ALU_RUN_TEST(	4'b0011	,	32'h80000000,32'h00000001		);
        `ALU_RUN_TEST(	4'b0011	,	32'h00000000,32'h00000000		);
        `ALU_RUN_TEST(	4'b0011	,	32'h55AA55AA,32'h55AA55AA		);
        `ALU_RUN_TEST(	4'b1001	,	32'h01234567,32'h76543210		);
        `ALU_RUN_TEST(	4'b1001	,	32'hFEDCBA98,32'h89ABCDEF		);
    $finish();
end


endmodule
