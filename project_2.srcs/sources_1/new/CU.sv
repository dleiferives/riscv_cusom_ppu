`timescale 1ns/1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Dylan Leifer-Ives
// 
// Create Date: 02/22/2023 10:21:23 PM
// Project Name: OTTER_MCU
// Target Devices: Basys3
//////////////////////////////////////////////////////////////////////////////////

// Control Unit Decoder
// This module is responsible for decoding the instruction and setting the control signals, specifically the select signals for the ALU, register file, and the PC source

module ControlUnitDecoder(
    input logic cu_dcdr_int_taken, cu_dcdr_br_eq, cu_dcdr_br_lt, cu_dcdr_br_ltu,
    input logic[6:0] cu_dcdr_opcode,      // ir[6:0]
    input logic[2:0] cu_dcdr_func3_opcode,// ir[14:12]
    input logic cu_dcdr_func7_opcode,      // ir[30]
    input logic cu_dcdr_alu_ex_opcode,     // ir[25]

    output logic[3:0] cu_dcdr_alu_fun,
    output logic[2:0] cu_dcdr_srcB, cu_dcdr_pcSource,
    output logic[1:0] cu_dcdr_srcA, cu_dcdr_rf_wr_sel
);

    // alu fun paths
    // add 0000
    // sub 1000
    // or  0110
    // and 0111
    // xor 0100
    // srl 0101
    // sll 0001
    // sra 1101
    // slt 0010
    // sltu 0011
    // lui-copy 1001

    // Local parameters for the opcodes
    // this is done to make the code more readable
    // and to make it easier to change the opcodes if needed
    localparam OPCODE_LOAD = 7'b000_0011,
               OPCODE_ALU_IMM = 7'b001_0011,
               OPCODE_STORE = 7'b010_0011,
               OPCODE_AUIPC = 7'b001_0111,
               OPCODE_ALU = 7'b011_0011,
               OPCODE_LUI = 7'b011_0111,
               OPCODE_BRANCH = 7'b110_0011,
               OPCODE_JALR = 7'b110_0111,
               OPCODE_JAL = 7'b110_1111,
               OPCODE_SYS = 7'b111_0011;

    // opcodes for the func3 field
    // this field is used to determine which operation to perform within the subset of instructions
    localparam OPCODE_F3_ADD_SUB = 3'b0,
               OPCODE_F3_SLL = 3'b1,
               OPCODE_F3_SLT = 3'b10,
               OPCODE_F3_SLTU = 3'b11,
               OPCODE_F3_XOR = 3'b100,
               OPCODE_F3_SRL_SRA = 3'b101,
               OPCODE_F3_OR = 3'b110,
               OPCODE_F3_AND = 3'b111;

    localparam OPCODE_F3_BEQ = 3'b0,
               OPCODE_F3_BNE = 3'b1,
               OPCODE_F3_BLT = 3'b100,
               OPCODE_F3_BGE = 3'b101,
               OPCODE_F3_BLTU = 3'b110,
               OPCODE_F3_BGEU = 3'b111;

    localparam OPCODE_F3_MRET = 3'b000,
               OPCODE_F3_CSSRW = 3'b001,
               OPCODE_F3_CSSRS = 3'b010,
               OPCODE_F3_CSSRC = 3'b011;



    // main control logic block for the control unit decoder
    always_comb begin
        // default values for the control signals
        // these are the values that will be used if the instruction is not recognized
        // or if the instruction is not implemented
        // this is done to prevent the control signals from being set to random values
        // and to prevent the control signals from being set to values that are not valid
        // and to prevent latches
        cu_dcdr_alu_fun = 4'b0000;
        cu_dcdr_srcB = 3'b000;
        cu_dcdr_srcA = 2'b00; cu_dcdr_rf_wr_sel = 2'b00;

        // nested ternary operator to determine the pc source
        // this is done to save space and to make the code more readable
        // for the mret, the value is also writtn in the sub case statment for testing purposes
        cu_dcdr_pcSource = (cu_dcdr_int_taken) ? 3'b100:   // loads the trap vetor to the pc counter
            (cu_dcdr_opcode == OPCODE_JALR) ? 3'b001:
                (cu_dcdr_opcode == OPCODE_JAL) ? 3'b011:
                    ((cu_dcdr_opcode == OPCODE_SYS) && (cu_dcdr_func3_opcode == 3'b000)) ? 3'b101:
                        // ((opcode == OPCODE_SYS) && (func3_opcode == 3'b001)) ? 3'b101 : TODO: double check this, I think this is wrong after reading more of the textbook
                        3'b000;
        
        
        
        
        // case statement to determine the control signals based on the opcode
        case (cu_dcdr_opcode)
            // case for the load upper immediate
            // load upper immediate only uses the upper 12 bits, and srcA therefore is set to 2'b01
            // which is written to a register from the alu
            OPCODE_LUI: begin
                cu_dcdr_alu_fun = 4'b1001;
                cu_dcdr_srcB = 3'b0; cu_dcdr_srcA = 2'b1;
                cu_dcdr_rf_wr_sel = 2'b11;
            end
            OPCODE_AUIPC: begin
                cu_dcdr_rf_wr_sel = 2'b11;
                cu_dcdr_alu_fun = 4'b0000;
                cu_dcdr_srcB = 3'b11; cu_dcdr_srcA = 2'b1;
                cu_dcdr_pcSource = 3'b000;
            end
            // case for the load instructions
            // the load instructions use the alu to add the immediate to the register, for offsets
            // the value goes into memory, and then the value from memory is written to the register file
            OPCODE_LOAD: begin
                // since all cases for the sub opcode are the same we can use the one def to save space
                // and not have to repeat the same code inside of a case statement
                cu_dcdr_alu_fun = 4'b0000;
                cu_dcdr_srcB = 3'b1; cu_dcdr_srcA = 2'b0;
                cu_dcdr_rf_wr_sel = 2'b10;
            end
            // case for the alu instructions
            OPCODE_ALU: begin
                // sub case statement to determine the alu function
                // many of these cases could be reduced with a macro, but I chose not to do that,
                // because I wanted to make the code more readable, and have the code be more explicit with consisten formatting
                case (cu_dcdr_func3_opcode)
                    // case for the add and sub instructions
                    // the add and sub instructions use the same func3 opcode
                    // the only difference is the func7 field
                    OPCODE_F3_ADD_SUB: begin
                        // ternary operator to check if the func7 is set
                        // if it is set then we know we are doing a sub
                        // adding in multiplication
                        cu_dcdr_alu_fun = ((cu_dcdr_alu_ex_opcode == 1'b1) && (cu_dcdr_func7_opcode == 1'b0)) ? 4'b1010 :
                                          (cu_dcdr_func7_opcode) ? 4'b1000:4'b0000;
                        cu_dcdr_srcB = 3'b0; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    // case for the shift left logical instruction
                    OPCODE_F3_SLL: begin
                        cu_dcdr_alu_fun = 4'b0001;
                        cu_dcdr_srcB = 3'b0; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    // case for the set less than instruction
                    // modified to include multiplication
                    OPCODE_F3_SLT: begin
                        cu_dcdr_alu_fun = 4'b0010;
                        cu_dcdr_srcB = 3'b0; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    // case for the set less than unsigned instruction
                    // modified to include unsigned mult
                    OPCODE_F3_SLTU: begin
                        cu_dcdr_alu_fun = 4'b0011;
                        cu_dcdr_srcB = 3'b0; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    // case for the xor instruction
                    OPCODE_F3_XOR: begin// adding in division
                        cu_dcdr_alu_fun = (cu_dcdr_alu_ex_opcode) ? 4'b1011 : 4'b0100;
                        cu_dcdr_srcB = 3'b0; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    // case for the shift right logical and arithmetic instructions
                    // the shift right logical and arithmetic instructions use the same func3 opcode
                    // the only difference is the func7 field
                    OPCODE_F3_SRL_SRA: begin
                        // split between srl and sra based on func7
                        cu_dcdr_alu_fun = (cu_dcdr_func7_opcode) ? 4'b1101:4'b0101;
                        cu_dcdr_srcB = 3'b0; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    // case for the or instruction
                    OPCODE_F3_OR: begin
                        cu_dcdr_alu_fun = 4'b0110;
                        cu_dcdr_srcB = 3'b0; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    // case for the and instruction
                    OPCODE_F3_AND: begin
                        cu_dcdr_alu_fun = 4'b0111;
                        cu_dcdr_srcB = 3'b0; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    default: begin
                        // if we get here we have an invalid opcode
                        // this should never happen but if it does we will just do addition and prevent a latch ( I hope )
                        cu_dcdr_alu_fun = 4'b0;
                        cu_dcdr_srcB = 3'b0;
                        cu_dcdr_srcA = 2'b0; cu_dcdr_rf_wr_sel = 2'b0;
                    end
                endcase
            end
            // case for the store instructions
            // the store instructions use the alu to add the immediate to the register, for offsets
            // that value goes into memory as the address, and the second register is written to memory
            OPCODE_STORE: begin
                // since the actuall distinction between the store types (at least for our outputs) is done in memory
                // we can just use the same alu function for all of them
                cu_dcdr_alu_fun = 4'b0000;
                cu_dcdr_srcB = 3'b10; cu_dcdr_srcA = 2'b00;
            end
            // case for the alu immediate instructions
            OPCODE_ALU_IMM: begin
                // sub case statement to determine the alu function
                // all operations are the same for the alu immediate instructions as the alu instructions, since
                case (cu_dcdr_func3_opcode)
                    // case for the add and sub immediate instructions
                    // the add and sub immediate instructions use the same func3 opcode
                    // the only difference is the func7 field
                    OPCODE_F3_ADD_SUB
                        : begin
                        // ternary operator to check if the func7 is set
                        // it is set then we know we are doing a s
                        cu_dcdr_alu_fun = 4'b0000;
                        cu_dcdr_srcB = 3'b1; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    // case for the shift left logical immediate instruction
                    OPCODE_F3_SLL: begin
                        cu_dcdr_alu_fun = 4'b0001;
                        cu_dcdr_srcB = 3'b1; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    // case for the set less than immediate instruction
                    OPCODE_F3_SLT: begin
                        cu_dcdr_alu_fun = 4'b0010;
                        cu_dcdr_srcB = 3'b1; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    // case for the set less than unsigned immediate instruction
                    OPCODE_F3_SLTU: begin
                        cu_dcdr_alu_fun = 4'b0011;
                        cu_dcdr_srcB = 3'b1; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    // case for the xor immediate instruction
                    OPCODE_F3_XOR: begin
                        cu_dcdr_alu_fun = 4'b0100;
                        cu_dcdr_srcB = 3'b1; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    // case for the shift right logical and arithmetic immediate instructions
                    // the shift right logical and arithmetic immediate instructions use the same func3 opcode
                    // the only difference is the func7 field
                    OPCODE_F3_SRL_SRA: begin
                        // split between srl and sra based on func7
                        cu_dcdr_alu_fun = (cu_dcdr_func7_opcode) ? 4'b1101:4'b0101;
                        cu_dcdr_srcB = 3'b1; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    // case for the or immediate instruction
                    OPCODE_F3_OR: begin
                        cu_dcdr_alu_fun = 4'b0110;
                        cu_dcdr_srcB = 3'b1; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    // case for the and immediate instruction
                    OPCODE_F3_AND: begin
                        cu_dcdr_alu_fun = 4'b0111;
                        cu_dcdr_srcB = 3'b1; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b11;
                    end
                    default: begin
                        // if we get here we have an invalid opcode
                        // this should never happen but if it does we will just do addition and prevent a latch ( I hope )
                        cu_dcdr_alu_fun = 4'b0;
                        cu_dcdr_srcB = 3'b1; cu_dcdr_srcA = 2'b0;
                        cu_dcdr_rf_wr_sel = 2'b0;
                    end
                endcase
            end
            // case for the branch instructions
            OPCODE_BRANCH: begin
                // sub case statement to determine the branching conditions, to update the pc to either the branch or the next instruction
                case (cu_dcdr_func3_opcode)
                    OPCODE_F3_BEQ: cu_dcdr_pcSource = (cu_dcdr_br_eq == 1) ? 3'b010:3'b000;
                    OPCODE_F3_BNE: cu_dcdr_pcSource = (cu_dcdr_br_eq == 0) ? 3'b010:3'b000; // maybe change how written
                    OPCODE_F3_BLT: cu_dcdr_pcSource = (cu_dcdr_br_lt == 1) ? 3'b010:3'b000;
                    OPCODE_F3_BGE: cu_dcdr_pcSource = (cu_dcdr_br_lt == 0) ? 3'b010:3'b000;
                    OPCODE_F3_BLTU: cu_dcdr_pcSource = (cu_dcdr_br_ltu == 1) ? 3'b010:3'b000;
                    OPCODE_F3_BGEU: cu_dcdr_pcSource = (cu_dcdr_br_ltu == 0) ? 3'b010:3'b000;
                    default: begin
                        // no clue how you got here....
                        cu_dcdr_pcSource = 3'b000;
                    end
                endcase
            end
            // case for the jump and link instructions
            OPCODE_JAL: begin
                cu_dcdr_rf_wr_sel = 2'b00;
                cu_dcdr_pcSource = 3'b011;
            end
            // case for the jump and link register instructions
            OPCODE_JALR: begin
                cu_dcdr_rf_wr_sel = 2'b00;
                cu_dcdr_pcSource = 3'b001;
            end
            OPCODE_SYS: begin
                case (cu_dcdr_func3_opcode)
                    OPCODE_F3_MRET: cu_dcdr_pcSource = 3'b101; // mret // just ensuring that the return value is set here, even though it should done in the nested ternary
                    OPCODE_F3_CSSRW: begin // m
                        cu_dcdr_alu_fun = 4'b1001; // lui
                        cu_dcdr_srcA = 2'b00;
                        cu_dcdr_srcB = 3'd4;
                        cu_dcdr_rf_wr_sel = 2'd1;
                    end
                    OPCODE_F3_CSSRC: begin
                        cu_dcdr_alu_fun = 4'b0111; // and
                        cu_dcdr_srcA = 2'b10;      // inverted rs1
                        cu_dcdr_srcB = 3'd4;
                        cu_dcdr_rf_wr_sel = 2'd1;
                    end
                    OPCODE_F3_CSSRS: begin
                        cu_dcdr_alu_fun = 4'b0110; // or
                        cu_dcdr_srcA = 2'b00; // normal source A
                        cu_dcdr_srcB = 3'd4;
                        cu_dcdr_rf_wr_sel = 2'd1;
                    end
                    default: cu_dcdr_pcSource = 3'b000;
                endcase
            end
            // default to the main
            default: begin
                cu_dcdr_alu_fun = 4'b0;
                cu_dcdr_srcB = 3'b0;
                cu_dcdr_srcA = 2'b0; cu_dcdr_rf_wr_sel = 2'b0;
            end
        endcase
        
        if(cu_dcdr_int_taken == 1'b1) begin
            cu_dcdr_pcSource = 3'b100;
        end

    end


endmodule

/* 0	11	LB	I
   1	11	LH	I
   10	11	LW	I
   100	11	LBU	I
   101	11	LHU	I
   0	10011	ADDI	I
   1	10011	SLLI	I
   10	10011	SLTI	I
   11	10011	SLTIU	I
   100	10011	XORI	I
   101	10011	SRLI	I
   101	10011	SRAI	I
   110	10011	ORI	I
   111	10011	ANDI	I
   	10111	AUIPC	U
   0	100011	SB	S
   1	100011	SH	S
   10	100011	SW	S
   0	110011	ADD	R
   0	110011	SUB	R
   1	110011	SLL	R
   10	110011	SLT	R
   11	110011	SLTU	R
   100	110011	XOR	R
   101	110011	SRL	R
   101	110011	SRA	R
   110	110011	OR	R
   111	110011	AND	R
   	110111	LUI	U
   0	1100011	BEQ	B
   1	1100011	BNE	B
   100	1100011	BLT	B
   101	1100011	BGE	B
   110	1100011	BLTU	B
   111	1100011	BGEU	B
   0	1100111	JALR	I
   	1101111	JAL	J
   0	1110011	MRET	sys
   1	1110011	CSRRW	sys
   10	1110011	CSRRS	sys
   11	1110011	CSRRC	sys
   */
// Control Unit Finite State Machine (FSM)
// The Control Unit FSM is responsible for decoding the instruction and setting the control signals for the rest of the processor
// The control signals are used to determine the next state of the processor
// The control signals are also used to deal with interrupts
module ControlUnitFSM(
    input reg cu_fsm_RST,
    input logic[6:0] cu_fsm_opcode,
    input logic[2:0] cu_fsm_func3_opcode,
//    input logic cu_fsm_alu_ex_opcode,     // ir[25]
//    input logic cu_fsm_alu_delay_flag,
    input logic cu_fsm_interrupt,
    input logic cu_fsm_clk,

    output logic cu_fsm_pcWrite, cu_fsm_regWrite, cu_fsm_memWE2, cu_fsm_memRDEN1, cu_fsm_memRDEN2, cu_fsm_reset, cu_fsm_csr_WE, cu_fsm_int_taken, cu_fsm_mret_exec
);

// local parameters for the control signals
// these are used to make the code more readable
// these are also used to make the code more maintainable
    localparam OPCODE_LOAD = 7'b000_0011,
               OPCODE_ALU_IMM = 7'b001_0011,
               OPCODE_STORE = 7'b010_0011,
               OPCODE_ALU = 7'b011_0011,
               OPCODE_AUIPC = 7'b001_0111,
               OPCODE_LUI = 7'b011_0111,
               OPCODE_BRANCH = 7'b110_0011,
               OPCODE_JALR = 7'b110_0111,
               OPCODE_JAL = 7'b110_1111,
               OPCODE_SYS = 7'b111_0011;

// local parameters for the control signals (func3)
// these are used for the sys opcodes
    localparam OPCODE_F3_MEMRET = 3'b0,
               OPCODE_F3_CSRRC = 3'b11,
               OPCODE_F3_CSRRS = 3'b10,
               OPCODE_F3_CSRRW = 3'b01;

// enum for the control unit finite state machine states
    typedef enum {
        CU_FSM_INIT,    // initial state, used to reset the state machine, and to initialize the state machine, this state is the default state, and is only returned to with reset
        CU_FSM_FETCH,  // fetch state, used to fetch the instruction from memory
        CU_FSM_EXEC,  // execute state, used to execute the instruction and set the control signals
        CU_FSM_EXEC_DELAY,
        CU_FSM_WRITEBACK, // writeback state, used to writeback the results of the instruction, this only happens with load instructions
        CU_FSM_INTERRUPT // interrupt state, used to handle interrupts, this state is only entered if an interrupt is taken
    } CU_FSM_STATE_t;
    CU_FSM_STATE_t STATE, NEXT_STATE;

// updating the state machine on the clock edge
    always_ff @(posedge cu_fsm_clk) begin
        if (cu_fsm_RST) begin
            STATE <= CU_FSM_INIT;
        end
        else begin
            STATE <= NEXT_STATE;
        end
    end

// main control logic block for the control unit finite state machine
    always_comb begin
        // default values for the control signals
        // these are the values that will be used if the instruction is not recognized
        // these are also the values that will be used if the instruction is not implemented
        // this is also to prevent latches and make the code more readable
        NEXT_STATE = STATE;
        cu_fsm_pcWrite = 1'b0;
        cu_fsm_regWrite = 1'b0;
        cu_fsm_memWE2 = 1'b0;
        cu_fsm_memRDEN1 = 1'b0;
        cu_fsm_memRDEN2 = 1'b0;
        cu_fsm_csr_WE = 1'b0;
        cu_fsm_int_taken = 1'b0;
        cu_fsm_mret_exec = 1'b0;
        cu_fsm_reset = 1'b0;

        // case statment determines the next state of the state machine given the current state
        case (STATE)
            // initial state, unconditially jumps to the fetch state
            CU_FSM_INIT: begin
                cu_fsm_reset = 1'b1;
                NEXT_STATE = CU_FSM_FETCH;
            end
            // fetch state, unconditionally jumps to the execute state
            CU_FSM_FETCH: begin
                cu_fsm_pcWrite = 1'b0;
                cu_fsm_regWrite = 1'b0;
                cu_fsm_memWE2 = 1'b0;
                cu_fsm_memRDEN1 = 1'b1;
                cu_fsm_memRDEN2 = 1'b0;
                NEXT_STATE = CU_FSM_EXEC;
            end
            // execute state, determines the next state based on the instruction
            // in addition can go to the interrupt state if an interrupt is taken
            CU_FSM_EXEC: begin
                cu_fsm_memRDEN1 = 1'b0;
                case (cu_fsm_opcode)
                    // load immediate instructions
                    OPCODE_LUI: begin
                        cu_fsm_regWrite = 1'b1;
                        cu_fsm_pcWrite = 1'b1;
                        NEXT_STATE = CU_FSM_FETCH;
                    end
                    // aui pc instruction
                    OPCODE_AUIPC: begin
                        cu_fsm_regWrite = 1'b1;
                        cu_fsm_pcWrite = 1'b1;
                        NEXT_STATE = CU_FSM_FETCH;
                    end
                    // jump and link instruction
                    OPCODE_JAL: begin
                        cu_fsm_regWrite = 1'b1;
                        cu_fsm_pcWrite = 1'b1;
                        cu_fsm_memRDEN2 = 1'b0;
                        NEXT_STATE = CU_FSM_FETCH;
                    end
                    // jump and link register instruction
                    OPCODE_JALR: begin
                        cu_fsm_pcWrite = 1'b1;
                        cu_fsm_regWrite = 1'b1;
                        cu_fsm_memRDEN2 = 1'b0;
                        NEXT_STATE = CU_FSM_FETCH;
                    end
                    // for all "alu" based instructions (add, sub, and, or, xor, sll, srl, sra, slt, sltu)
                    OPCODE_ALU: begin
//                        if ((cu_fsm_func3_opcode == 3'b100)&&(cu_fsm_alu_ex_opcode == 1'b1)) begin
//                            cu_fsm_regWrite = 1'b1;
//                            cu_fsm_pcWrite = 1'b0;
//                            cu_fsm_memRDEN2 = 1'b0;
//                            NEXT_STATE = CU_FSM_EXEC_DELAY;
//                        end else begin
                            cu_fsm_regWrite = 1'b1;
                            cu_fsm_pcWrite = 1'b1;
                            cu_fsm_memRDEN2 = 1'b0;
                            NEXT_STATE = CU_FSM_FETCH;
//                        end
                    end
                    // for all "alu immediate" based instructions (addi, andi, ori, xori, slli, srli, srai, slti, sltiu)
                    OPCODE_ALU_IMM: begin
                        cu_fsm_regWrite = 1'b1;
                        cu_fsm_pcWrite = 1'b1;
                        cu_fsm_memRDEN2 = 1'b0;
                        NEXT_STATE = CU_FSM_FETCH;
                    end
                    // for all "store" based instructions (sb, sh, sw)
                    OPCODE_STORE: begin
                        cu_fsm_regWrite = 1'b0;
                        cu_fsm_pcWrite = 1'b1;
                        cu_fsm_memWE2 = 1'b1;
                        NEXT_STATE = CU_FSM_FETCH;
                    end
                    // for all "branch" based instructions (beq, bne, blt, bge, bltu, bgeu)
                    OPCODE_BRANCH: begin
                        cu_fsm_regWrite = 1'b0;
                        cu_fsm_pcWrite = 1'b1;
                        NEXT_STATE = CU_FSM_FETCH;
                    end
                    // for all "load" based instructions (lb, lh, lw, lbu, lhu)
                    // this the main reason for the fsm, to allow for the writeback stage and allows for the extra time to read from memory
                    // an interupt will not activate off of this state
                    OPCODE_LOAD: begin
                        cu_fsm_regWrite = 1'b0;
                        cu_fsm_pcWrite = 1'b0;
                        cu_fsm_memRDEN2 = 1'b1;
                        NEXT_STATE = CU_FSM_WRITEBACK;
                    end
                    // for all "system" based instructions (mret, csrrc, csrrs, csrrw)
                    OPCODE_SYS: begin // TODO: add all syscalls, for now just mret
                        case (cu_fsm_func3_opcode)
                            // mret instruction
                            // mret is a special instruction that will return from an interrupt
                            // it resets the pc to the value stored in the mepc register
                            // and most specifically mie, gets set from mpie.
                            OPCODE_F3_MEMRET: begin
                                cu_fsm_mret_exec = 1'b1;
                                cu_fsm_pcWrite = 1'b1;
                                
                                NEXT_STATE = CU_FSM_FETCH;
                            end
                            // csrrc instruction
                            OPCODE_F3_CSRRC: begin
                                cu_fsm_csr_WE = 1'b1;
                                cu_fsm_regWrite = 1'b1;
                                cu_fsm_memRDEN1 = 1'b0;
                                cu_fsm_pcWrite = 1'b1;
                                
                                NEXT_STATE = CU_FSM_FETCH;
                            end
                            // csrrs instruction
                            OPCODE_F3_CSRRS: begin
                                cu_fsm_csr_WE = 1'b1;
                                cu_fsm_regWrite = 1'b1;
                                cu_fsm_memRDEN1 = 1'b0;
                                cu_fsm_pcWrite = 1'b1;
                                
                                NEXT_STATE = CU_FSM_FETCH;
                            end
                            // csrrw instruction
                            OPCODE_F3_CSRRW: begin
                                cu_fsm_csr_WE = 1'b1;
                                cu_fsm_regWrite = 1'b1;
                                cu_fsm_memRDEN1 = 1'b0;
                                cu_fsm_pcWrite = 1'b1;
                                
                                NEXT_STATE = CU_FSM_FETCH;
                            end
                            // default : do nothing aka prevent latch
                            default: NEXT_STATE = CU_FSM_FETCH;
                        endcase
                    end
                    // default : do nothing aka prevent latch
                    default: NEXT_STATE = CU_FSM_FETCH;
                endcase

                // just covering all cases here... if this does not work, will have to place into EVERY exec case
                if (((NEXT_STATE != CU_FSM_WRITEBACK) || (NEXT_STATE != CU_FSM_EXEC_DELAY)) && cu_fsm_interrupt) begin
                    NEXT_STATE = CU_FSM_INTERRUPT;
                end
            end
            // writeback state, jumps to the fetch state, if there is no interrupt
            // if there is an interrupt, it will jump to the interrupt state
            CU_FSM_WRITEBACK: begin
                cu_fsm_regWrite = 1'b1;
                cu_fsm_pcWrite = 1'b1;
                cu_fsm_memRDEN2 = 1'b0;
                NEXT_STATE = (cu_fsm_interrupt) ? CU_FSM_INTERRUPT:CU_FSM_FETCH;
            end
//            CU_FSM_EXEC_DELAY: begin
//                if (cu_fsm_alu_delay_flag == 1'b1) begin
//                    cu_fsm_regWrite = 1'b1;
//                    cu_fsm_pcWrite = 1'b1;
//                    cu_fsm_memRDEN2 = 1'b0;
//                    NEXT_STATE = (cu_fsm_interrupt) ? CU_FSM_INTERRUPT:CU_FSM_FETCH;
//                end else begin
//                    cu_fsm_regWrite = 1'b0;
//                    cu_fsm_pcWrite = 1'b0;
//                    cu_fsm_memRDEN2 = 1'b0;
//                    NEXT_STATE = CU_FSM_EXEC_DELAY;
//                end
                
//            end
            // interrupt state, jumps to the fetch state unconditionally
            CU_FSM_INTERRUPT: begin
                cu_fsm_int_taken = 1'b1;
                cu_fsm_csr_WE = 1'b1;
                cu_fsm_pcWrite = 1'b1;
                NEXT_STATE = CU_FSM_FETCH;
            end
            // default : do nothing aka prevent latch
            default: NEXT_STATE = CU_FSM_FETCH;
        endcase
    end
endmodule