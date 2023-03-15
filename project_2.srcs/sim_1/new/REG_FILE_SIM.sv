`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/25/2023 11:24:00 AM
// Design Name: 
// Module Name: REG_FILE_SIM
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


module REG_FILE_SIM();
    logic [4:0]rf_adr1;
    logic [4:0]rf_adr2;
    logic [4:0]rf_wa;
    logic [31:0]rf_wd;
    logic rf_en;
    logic clk;

    logic [31:0]rf_rs1;
    logic [31:0]rf_rs2;

    RegisterFile REG_FILE_UUT(
        .rf_adr1(rf_adr1),
        .rf_adr2(rf_adr2),
        .rf_wa(rf_wa),
        .rf_wd(rf_wd),
        .rf_en(rf_en),
        .clk(clk),
    
        .rf_rs1(rf_rs1),
        .rf_rs2(rf_rs2)
    );


initial begin
			// Prove that x0 is always 0
        rf_wd = -1;
        rf_wa = 1;
        rf_en = 1;
        clk 	= 0;
        rf_adr1 = 1;
        rf_adr2 = 1;

		#10;
		#10
		#10
		#10
	   $finish();
	end
	
//    initial begin
//			// Prove that x0 is always 0
//        rf_wd = -1;
//        rf_wa = 1;
//        rf_en = 0;
//        clk 	= 0;
//        rf_adr1 = 1;
//        rf_adr2 = 1;

//		#10;
//		clk = 1;
//		#10 clk = 0;
//		#10;
//		clk = 1;
//		#10 clk = 0;
//	   $finish();
//	end
	
	
//	initial begin
//	rf_wd = -1;
//	rf_wa = 0;
//	rf_en = 1;
//	clk 	= 0;
//	rf_adr1 = 0;
//	rf_adr2 = 0;
//    #10;
//    clk = 1;
//    #10 clk = 0;
//	for(int x =0; x<34; x = x + 1) begin
//			#10 clk = 0;
//				rf_wa = x;
//			#10 clk = 1;
//		end
//	   $finish();
//	end
	
	
	
//		initial begin 
//		// Prove that x0 is always 0
//			rf_wd = -1;
//			rf_wa = 0;
//			rf_en = 1;
//			clk 	= 0;
//			rf_adr1 = 0;
//			rf_adr2 = 1;

//		#10;
//		clk = 1;
//		#10 clk = 0;
		
//		assert(rf_rs1 == 32'd0);
//		rf_wa = 1;
//		#10 clk = 1;
		
		
//		for(int x =2; x<34; x = x + 1) begin
//			#10 clk = 0;
//				rf_wa = x;
//				rf_adr2 = x;
//			#10 clk = 1;
//				assert (rf_adr2 == x);
//			#10 clk = 0;
//				rf_wa = 0;
//			#10 clk = 1;
//				assert (rf_adr1 == 0);
//		end
//		$finish;


//		end


endmodule
