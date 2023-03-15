module PcRegister(
    input pcreg_reset,
    input pcreg_write,
    input logic [31:0] pcreg_data_in,
    input pcreg_clk,
    
    output logic [31:0] pcreg_data_out
    );

		always_ff @ (posedge pcreg_clk) begin // at every rising clock edge check state
				if(pcreg_reset) begin // restart the program if reset is high, making the cpu go back to reading the first instruction
						pcreg_data_out <= 32'd0;
				end else begin
						if(pcreg_write) begin// update the output of the PC to whatever the mux output -> +4 address, branches, and software resets.
								pcreg_data_out <= pcreg_data_in;
						end
				end
		end
  
endmodule

module PcMux61(
    input logic [2:0] pcmux_sel,
    input logic [31:0] pcmux_address_sum_4,
    input logic [31:0] pcmux_jalr,
    input logic [31:0] pcmux_branch,
    input logic [31:0] pcmux_jal,
    input logic [31:0] pcmux_mtvec,
    input logic [31:0] pcmux_mepc,
    
    output reg [31:0] pcmux_out
    );
    
    
    always_comb begin
        case(pcmux_sel) // using case statment to cover all paths of mux
            3'b000:begin
                pcmux_out = pcmux_address_sum_4;
            end
            3'b001:begin
                pcmux_out = pcmux_jalr;
            end
            3'b010:begin
                pcmux_out = pcmux_branch;
            end
            3'b011:begin
                pcmux_out = pcmux_jal;
            end
            3'b100:begin
                pcmux_out = pcmux_mtvec;
            end
            3'b101:begin
                pcmux_out = pcmux_mepc;
            end
            // fail hard on these last two cases
						// all 32 bits set to one, so that the program counter goes
						// to the full extent of its range, making the program really
						// error
            3'b110:begin
                pcmux_out = 32'hFFFF_FFFF;
            end
            3'b111:begin
                pcmux_out = 32'hFFFF_FFFF;
            end
            default: begin
                pcmux_out = 32'hFFFF_FFFF;
            end
        endcase
    end
    
    
endmodule

module ProgramCounter(
    input pc_reset,
    input pc_write,
    input pc_clk,
    input logic [31:0] pc_jalr,
    input logic [31:0] pc_branch,
    input logic [31:0] pc_jal,
    input logic [31:0] pc_mtvec,
    input logic [31:0]pc_mepc,
    input logic [2:0]pc_source,
    input logic [31:0]pc_address_sum_4,

    output logic [31:0] pc_address

    );

		logic [31:0]mux2reg_address;
    
    PcMux61 MUX(
    .pcmux_sel(pc_source),
    .pcmux_address_sum_4(pc_address_sum_4),
    .pcmux_jalr(pc_jalr),
    .pcmux_branch(pc_branch),
    .pcmux_jal(pc_jal),
    .pcmux_mtvec(pc_mtvec),
    .pcmux_mepc(pc_mepc),
    
    .pcmux_out(mux2reg_address)
    );
    
    PcRegister REGISTER(
    .pcreg_reset(pc_reset),
    .pcreg_write(pc_write),
    .pcreg_data_in(mux2reg_address),
    .pcreg_clk(pc_clk),
    
    .pcreg_data_out(pc_address)
    );
    
    
endmodule
    
    
