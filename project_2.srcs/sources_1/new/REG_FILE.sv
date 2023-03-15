`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/25/2023 10:50:24 AM
// Design Name: 
// Module Name: REG_FILE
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


module RegisterFile(
    input logic  [4:0]rf_adr1,
    input logic [4:0]rf_adr2,
    input logic [4:0]rf_wa,
    input logic [31:0]rf_wd,
    input logic rf_en,
    input logic clk,

    output logic [31:0]rf_rs1,
    output logic [31:0]rf_rs2
);


	logic [31:0] register_table [31:0]; // the table of all the registers

//	assign rf_rs1 = register_table[rf_adr1]; // continuously making the output be equal to the register of the promped input
//	assign rf_rs2 = register_table[rf_adr2];

    always_comb begin
        rf_rs1 = (rf_adr1 != 0) ? register_table[rf_adr1] : 32'd0;
        rf_rs2 = (rf_adr2 != 0) ? register_table[rf_adr2] : 32'd0;
    end
	initial begin // for the simulation to make non X state 
			int i;
			for (i =0; i<32; i++)begin
				register_table[i] = 0;
			end
		end
	

	always_ff @ (posedge clk) begin 
	
		if(rf_en) begin
//			if(rf_wa != 5'b00000) begin // disable x0
				register_table[rf_wa] <= rf_wd;
//			end

		end

	end

endmodule
