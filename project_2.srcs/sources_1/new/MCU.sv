`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Dylan Leifer-Ives
// 
// Create Date: 02/22/2023 10:17:50 PM
// Design Name: OTTER_MCU
// Module Name: MCU

// Revision:
// Revision 0.01 - File Created
// Additional Comments: A kind of fun puzzle ngl
// 
//////////////////////////////////////////////////////////////////////////////////


//`include "ALU.sv"
//`include "BRANCH.sv"
//`include "CU.sv"
//`include "IMMED_GEN.sv"
//`include "MEMORY.sv"
//`include "PROGRAM_COUNTER.sv"
//`include "REG_FILE.sv"

module OTTER_MCU(
    input CPU_CLK, CPU_RESET, CPU_INTERRUPT,
    input [31:0] CPU_IOBUS_IN,
    
    output CPU_IOBUS_WRITE,
    output [31:0] CPU_IOBUS_OUT, CPU_IOBUS_ADDRESS
    );



    // connections between modules
    logic [31:0] instruction_bus; // holds the value (machine code) of the instruction read from memory

    logic [31:0]pc_bus;
    logic [31:0]pc_sum4_bus;
    assign pc_sum4_bus = pc_bus + 4;

    logic reset_s;
    logic int_taken_s;
    logic fsm2pc_pc_write;
    logic fsm2reg_reg_write;
    logic fsm2mem_mem_we2;
    logic fsm2mem_rd_en1;
    logic fsm2mem_rd_en2;
    logic fsm2csr_csr_we;
    logic fsm2csr_mret_exec;

    logic csr2fsm_mie;

    logic [1:0]dcdr2regmux_rf_wr_sel;
    logic [3:0]dcdr2alu_alu_fun_sel;
    logic [1:0]dcdr2alu_srcA_sel;
    logic [2:0]dcdr2alu_srcB_sel;
    logic [2:0]dcdr2pc_pc_source_sel;

    logic [31:0] regmux2reg_wd;

    logic [31:0] alu_result_bus;
    assign CPU_IOBUS_ADDRESS = alu_result_bus;

    logic [31:0] mem2regmux_dout2;

    logic [31:0] csr_rd_bus;
    logic [31:0] csr2pc_mtvec;
    logic [31:0] csr2pc_mepc;

    

    logic [31:0] rs1_bus;
    logic [31:0] not_rs1_bus;
    logic [31:0] rs2_bus;
    assign CPU_IOBUS_OUT = rs2_bus;
    assign not_rs1_bus = ~rs1_bus;

    logic [31:0] src_a2alu_bus;
    logic [31:0] src_b2alu_bus;

    logic [31:0] i_type_bus;
    logic [31:0] s_type_bus;
    logic [31:0] b_type_bus;
    logic [31:0] u_type_bus;
    logic [31:0] j_type_bus;

    logic [31:0] imm2pcmux_jal;
    logic [31:0] imm2pcmux_jalr;
    logic [31:0] imm2pcmux_branch;

    logic branch_cond2dcdr_br_eq;
    logic branch_cond2dcdr_br_lt;
    logic branch_cond2dcdr_br_ltu;
//    logic alu2fsm_exec_delay;

    // initilize values for simulation
    initial begin
//        alu2fsm_exec_delay =0;
//        csr_rd_bus =0;
//        csr2pc_mtvec =0;
//        csr2pc_mepc =0;
//        csr2fsm_mie =0;
//        instruction_bus =0;
//        pc_bus =0;
//        pc_sum4_bus =0;
//        reset_s =0;
//        int_taken_s =0;
//        fsm2pc_pc_write =0;
//        fsm2reg_reg_write =0;
//        fsm2mem_mem_we2 =0;
//        fsm2mem_rd_en1 =0;
//        fsm2mem_rd_en2 =0;
//        fsm2csr_csr_we =0;
//        fsm2csr_mret_exec =0;
//        dcdr2regmux_rf_wr_sel = 2'b00;
//        dcdr2alu_alu_fun_sel =0;
//        dcdr2alu_srcA_sel =0;
//        dcdr2alu_srcB_sel =0;
//        dcdr2pc_pc_source_sel =0;
//        regmux2reg_wd =0;
//        alu_result_bus =0;
//        mem2regmux_dout2 =0;
//        rs1_bus =0;
//        not_rs1_bus =0;
//        rs2_bus =0;
//        src_a2alu_bus =0;
//        src_b2alu_bus =0;
//        i_type_bus =0;
//        s_type_bus =0;
//        b_type_bus =0;
//        u_type_bus =0;
//        j_type_bus =0;
//        imm2pcmux_jal =0;
//        imm2pcmux_jalr =0;
//        imm2pcmux_branch =0;
//        branch_cond2dcdr_br_eq =0;
//        branch_cond2dcdr_br_lt =0;
    end



    // module linking


    // Control Status and register
    // The control and status register (CSR) is a module that controls various operations associated with the RISC-V OTTER interrupt architecture.
    // The CSR module is responsible for handling the following operations:
    // 1. Handling the interrupt enable and interrupt pending bits.
    // 2. Handling the machine exception program counter (MEPC) and machine exception vector (MTVEC) registers.
    ControlAndStatusRegisters CSR(
        //input
        .csr_reset(reset_s),
        .csr_mret_exec(fsm2csr_mret_exec),
        .csr_int_taken(int_taken_s),
        .csr_adr(instruction_bus[31:20]),
        .csr_we(fsm2csr_csr_we),
        .csr_pc(pc_bus),
        .csr_wd(alu_result_bus),
        .csr_clk(CPU_CLK),
        //output
        .csr_mie(csr2fsm_mie),
        .csr_mepc(csr2pc_mepc),
        .csr_mtvec(csr2pc_mtvec),
        .csr_rd(csr_rd_bus)
    );


    // Register File
    // The register file is a module that stores the 32 32-bit general purpose registers.
    // The register file is responsible for handling the following operations:
    // 1. Reading the values of the source registers.
    // 2. Writing the value of the destination register.
    RegisterFile REG_FILE(
        //input
        .rf_adr1(instruction_bus[19:15]),
        .rf_adr2(instruction_bus[24:20]),
        .rf_wa(instruction_bus[11:7]),
        .rf_wd(regmux2reg_wd),
        .rf_en(fsm2reg_reg_write),
        .clk(CPU_CLK),
        // output
        .rf_rs1(rs1_bus),
        .rf_rs2(rs2_bus)
    );

    // Program Counter
    // The program counter is a module that stores the address of the next instruction to be executed.
    // The program counter is responsible for handling the following operations:
    // 1. Selecting the next instruction address.
    // 2. Writing the value of the destination register.
    // 3. Writing mepc for the processor to return to after an interupt.
     ProgramCounter PC_ (
        // input
        .pc_reset(reset_s),
        .pc_write(fsm2pc_pc_write),
        .pc_clk(CPU_CLK),
        .pc_jalr(imm2pcmux_jalr),
        .pc_branch(imm2pcmux_branch),
        .pc_jal(imm2pcmux_jal),
        .pc_mtvec(csr2pc_mtvec),
        .pc_mepc(csr2pc_mepc),
        .pc_source(dcdr2pc_pc_source_sel),
        .pc_address_sum_4(pc_sum4_bus),
        // output
        .pc_address(pc_bus)
        );

    // Memory
    // The memory is a module that stores the instructions and data of the program.
    // The memory is responsible for handling the following operations:
    // 1. Reading the instruction from the memory.
    // 2. Reading the data from the memory.
    // 3. Writing the data to the memory.
    MEMORY OTTER_MEMORY (
       .MEM_CLK   (CPU_CLK),
       .MEM_RDEN1 (fsm2mem_rd_en1),
       .MEM_RDEN2 (fsm2mem_rd_en2),
       .MEM_WE2   (fsm2mem_mem_we2),
       .MEM_ADDR1 (pc_bus[15:2]),
       .MEM_ADDR2 (alu_result_bus),
       .MEM_DIN2  (rs2_bus),
       .MEM_SIZE  (instruction_bus[13:12]),
       .MEM_SIGN  (instruction_bus[14]),
       .IO_IN     (CPU_IOBUS_IN),
       .IO_WR     (CPU_IOBUS_WRITE),
       .MEM_DOUT1 (instruction_bus),
       .MEM_DOUT2 (mem2regmux_dout2)  );

    // Immediate Generator
    // The immediate generator is a module that generates the immediate values from the instruction.
    // The immediate generator is responsible for handling the following operations:
    // 1. Generating the immediate values for the I-type instructions.
    // 2. Generating the immediate values for the S-type instructions.
    // 3. Generating the immediate values for the B-type instructions.
    // 4. Generating the immediate values for the U-type instructions.
    // 5. Generating the immediate values for the J-type instructions.
    // The immediate values are used by the program counter to select the next instruction address.
    // The immediate values are also used by the ALU to perform the arithmetic operations.
    // The immediate values are also used by the register file to select the source registers.
    // The immediate values are also used by the control unit decoder to select the control signals.
    // The immediate values are also used by the data memory to select the data memory address.
    // The immediate values are also used by the instruction memory to select the instruction memory address.
    ImmediateGenerator IMMED_GEN(
        // input
        .INSTRUCTION(instruction_bus[31:7]),
        // output
        .I_TYPE(i_type_bus),
        .S_TYPE(s_type_bus),
        .B_TYPE(b_type_bus),
        .U_TYPE(u_type_bus),
        .J_TYPE(j_type_bus)
        );

    // Control Unit Decoder
    // The control unit decoder is a module that decodes the instruction and generates the selection signals, aka the control flow.
    // The control unit decoder is responsible for handling the following operations:
    // 1. Decoding the instruction.
    // 2. Generating the selection signals for the ALU.
    // 3. Generating the selection signals for the program counter.
    // 4. Generating the selection signals for the register file.
    ControlUnitDecoder CU_DCDR(
        // input
        .cu_dcdr_int_taken(int_taken_s),
        .cu_dcdr_br_eq(branch_cond2dcdr_br_eq),
        .cu_dcdr_br_lt(branch_cond2dcdr_br_lt),
        .cu_dcdr_br_ltu(branch_cond2dcdr_br_ltu),
        .cu_dcdr_opcode(instruction_bus[6:0]),      // ir[6:0]
        .cu_dcdr_func3_opcode(instruction_bus[14:12]),// ir[14:12]
        .cu_dcdr_func7_opcode(instruction_bus[30]),      // ir[30]
        .cu_dcdr_alu_ex_opcode(instruction_bus[25]),

        // output
        .cu_dcdr_alu_fun(dcdr2alu_alu_fun_sel),
        .cu_dcdr_srcB(dcdr2alu_srcB_sel),
        .cu_dcdr_pcSource(dcdr2pc_pc_source_sel),
        .cu_dcdr_srcA(dcdr2alu_srcA_sel),
        .cu_dcdr_rf_wr_sel(dcdr2regmux_rf_wr_sel)
        );

    // Control Unit FSM
    // The control unit FSM is a module that handles the control flow of the processor. It does so by changing single bit signals.
    // The control unit FSM is responsible for handling the following operations:
    // 1. Handling the control flow of memory.
    // 2. Handling the control flow of the program counter.
    // 3. Handling the control flow of the register file.
    // 4. Handling the control flow for interrupts.
    ControlUnitFSM CU_FSM(
        // input
        .cu_fsm_RST(CPU_RESET),
        .cu_fsm_opcode(instruction_bus[6:0]),
        .cu_fsm_func3_opcode(instruction_bus[14:12]),
//        .cu_fsm_alu_ex_opcode(instruction_bus[25]),
//        .cu_fsm_alu_delay_flag(alu2fsm_exec_delay),
        .cu_fsm_interrupt(CPU_INTERRUPT & csr2fsm_mie),
        .cu_fsm_clk(CPU_CLK),
        //output
        .cu_fsm_pcWrite(fsm2pc_pc_write),
        .cu_fsm_regWrite(fsm2reg_reg_write),
        .cu_fsm_memWE2(fsm2mem_mem_we2),
        .cu_fsm_memRDEN1(fsm2mem_rd_en1),
        .cu_fsm_memRDEN2(fsm2mem_rd_en2),
        .cu_fsm_reset(reset_s),
        .cu_fsm_csr_WE(fsm2csr_csr_we),
        .cu_fsm_int_taken(int_taken_s),
        .cu_fsm_mret_exec(fsm2csr_mret_exec)
    );

    // Branch Address Generator
    // The branch address generator is a module that generates the branch addresses from immediate values, the pc, and a source register.
    // The branch address generator is responsible for handling the following operations:
    // 1. Generating the branch address for the JAL instruction.
    // 2. Generating the branch address for the JALR instruction.
    // 3. Generating the branch address for the BRANCH instructions.
    BranchAddressGenerator BRANCH_ADDR_GEN(
       //input
       .PC(pc_bus),
       .I_TYPE(i_type_bus),
       .J_TYPE(j_type_bus),
       .B_TYPE(b_type_bus),
       .rs1(rs1_bus),
       //output
       .jalr(imm2pcmux_jalr),
       .branch(imm2pcmux_branch),
       .jal(imm2pcmux_jal)
    );

    // Branch Condition Generator
    // The branch condition generator is a module that generates the branch conditions from the source registers, for use in the Control Unit Decoder.
    // The branch condition generator is responsible for handling the following operations:
    // 1. Validating the branch conditions for the BRANCH instructions.
    BranchConditionGenerator BRANCH_COND_GEN(
        //input
        .rs1(rs1_bus),
        .rs2(rs2_bus),
        //output
        .br_eq(branch_cond2dcdr_br_eq),
        .br_lt(branch_cond2dcdr_br_lt),
        .br_ltu(branch_cond2dcdr_br_ltu)
    );

    // Arithmetic Logic Unit
    // The arithmetic logic unit is a module that performs the arithmetic operations and logic operations.
    // The arithmetic logic unit is responsible for handling the following operations:
    // 1. Performing the arithmetic operations.
    // 2. Performing the logic operations.
    ArithmeticLogicUnit ALU(
        // input
        .srcA(src_a2alu_bus),
        .srcB(src_b2alu_bus),
        .alu_fun(dcdr2alu_alu_fun_sel),
//        .alu_clk(CPU_CLK),
        //output
//        .alu_exec_delay(alu2fsm_exec_delay),
        .alu_result(alu_result_bus)
        
    );

    // Register Mux
    // The register mux is a module that selects the data to be written to the register file.
    RegMux REG_MUX(
        // input
        .rfmux_wr_sel(dcdr2regmux_rf_wr_sel),
        .rfmux_pc4(pc_sum4_bus),
        .rfmux_rd(csr_rd_bus),
        .rfmux_mem_result(mem2regmux_dout2),
        .rfmux_alu_result(alu_result_bus),
        // output
        .rfmux_out(regmux2reg_wd)
        );

    // ALU Source A Mux
    // The ALU source A mux is a module that selects the data to be used as the first operand for the ALU.
    AluSourceAMux ALU_SOURCE_A_MUX(
        // input
        .alu_srcA_sel(dcdr2alu_srcA_sel),
        .aluAmux_rs1(rs1_bus),
        .aluAmux_U_TYPE(u_type_bus),
        .aluAmux_notrs1(not_rs1_bus),
        // output
        .aluAmux_srcA_out(src_a2alu_bus)
        );

    // ALU Source B Mux
    // The ALU source B mux is a module that selects the data to be used as the second operand for the ALU.
    AluSourceBMux ALU_SOURCE_B_MUX(
        // input
        .alu_srcB_sel(dcdr2alu_srcB_sel),
        .aluBmux_rs2(rs2_bus),
        .aluBmux_csr_RD(csr_rd_bus),
        .aluBmux_I_TYPE(i_type_bus),
        .aluBmux_pc(pc_bus),
        .aluBmux_S_TYPE(s_type_bus),
        // output
        .aluBmux_srcB_out(src_b2alu_bus)
        );

endmodule



// mux moduels for the MCU_OTTER cpu
// Register Mux Module
// The register mux is a module that selects the data to be written to the register file.
module RegMux(
    input logic [1:0] rfmux_wr_sel,
    input logic [31:0] rfmux_pc4,
    input logic [31:0] rfmux_rd,
    input logic [31:0] rfmux_mem_result,
    input logic [31:0] rfmux_alu_result,
    output logic [31:0] rfmux_out
    );

    // Mux options per the OTTER RISK-V Manual
    always_comb begin
        case (rfmux_wr_sel)
            2'b00: rfmux_out = rfmux_pc4;
            2'b01: rfmux_out = rfmux_rd;
            2'b10: rfmux_out = rfmux_mem_result;
            2'b11: rfmux_out = rfmux_alu_result;
            default: rfmux_out = 32'b0;
        endcase
    end

endmodule : RegMux

// ALU Source A Mux Module
// The ALU source A mux is a module that selects the data to be used as the first operand for the ALU.
module AluSourceAMux(
    input logic [1:0] alu_srcA_sel,
    input logic [31:0] aluAmux_rs1,
    input logic [31:0] aluAmux_U_TYPE,
    input logic [31:0] aluAmux_notrs1,
    output logic [31:0] aluAmux_srcA_out
    );

    // Mux options per the OTTER RISK-V Manual
   always_comb begin
        case (alu_srcA_sel)
            2'b00: aluAmux_srcA_out = aluAmux_rs1;
            2'b01: aluAmux_srcA_out = aluAmux_U_TYPE;
            2'b10: aluAmux_srcA_out = aluAmux_notrs1;
            default: aluAmux_srcA_out = 32'b0;
        endcase
   end
endmodule : AluSourceAMux

// ALU Source B Mux Module
// The ALU source B mux is a module that selects the data to be used as the second operand for the ALU.
module AluSourceBMux(
    input logic [2:0] alu_srcB_sel,
    input logic [31:0] aluBmux_rs2,
    input logic [31:0] aluBmux_I_TYPE,
    input logic [31:0] aluBmux_S_TYPE,
    input logic [31:0] aluBmux_pc,
    input logic [31:0] aluBmux_csr_RD,
    output logic [31:0] aluBmux_srcB_out
    );

    // Mux options per the OTTER RISK-V Manual
    always_comb begin
        case (alu_srcB_sel)
            3'b000: aluBmux_srcB_out = aluBmux_rs2;
            3'b001: aluBmux_srcB_out = aluBmux_I_TYPE;
            3'b010: aluBmux_srcB_out = aluBmux_S_TYPE;
            3'b011: aluBmux_srcB_out = aluBmux_pc;
            3'b100: aluBmux_srcB_out = aluBmux_csr_RD;
            default: aluBmux_srcB_out = 32'b0;
        endcase
    end
endmodule : AluSourceBMux