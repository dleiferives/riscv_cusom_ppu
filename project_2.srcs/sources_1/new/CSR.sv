`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/23/2023 12:38:36 PM
// Design Name: 
// Module Name: CSR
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


module ControlAndStatusRegisters(
    input logic csr_reset, // reset
    input logic csr_clk, // clock
    input logic csr_mret_exec, // masked return exception
    input logic csr_int_taken,// interupt taken
    input logic [11:0] csr_adr, // address to read from inside the csr
    input logic csr_we, // write enable
    input logic [31:0] csr_pc, // program counter
    input logic [31:0] csr_wd, // write data

    output logic csr_mie, // masked interupt enable
    output logic [31:0] csr_mepc = 0, // masked exception program counter
    output logic [31:0] csr_mtvec = 0, // masked trap exception vector code
    output logic [31:0] csr_rd = 0 // read data
    );

    logic [31:0] csr_mstatus;
    
    assign csr_mie = csr_mstatus[3];

    // local parameters for CSR
    // they are used to define the address of the CSR registers
    localparam CSR_MSTATUS = 12'h300,
               CSR_MEPC = 12'h341,
               CSR_MTEVC = 12'h305;

    // read from register
    always_comb begin
        case(csr_adr)
            CSR_MSTATUS: csr_rd = csr_mstatus; // read from mie, however mie is only 1 bit -> padding
            CSR_MEPC: csr_rd = csr_mepc;       // read from mepc
            CSR_MTEVC: csr_rd = csr_mtvec;   // read from mtevc
            default: csr_rd = 32'h0000_0000; // default value
        endcase
    end

    // register writing
    always_ff @ (posedge csr_clk) begin
        // reset when reset is asserted
        if(csr_reset) begin
            csr_mstatus <= 32'h0000_0000;
            csr_mepc <= 32'h0000_0000;
            csr_mtvec <= 32'h0000_0000;
        end else if (csr_mret_exec) begin
            csr_mstatus[3] <= csr_mstatus[7]; // restore the state of mie from mpie
            // also csr_mepc will be written to pc just through the
        end
        else if (csr_int_taken)begin
            csr_mepc <= csr_pc; // write pc to mepc so it can return post interupt
            csr_mstatus[7] <= csr_mstatus[3]; // save state to mpie ("previous interupt enable")
            csr_mstatus[3] <= 1'b0; // disable interupts... since we are in an interupt
        end
        else begin
            if (csr_we) begin
                case (csr_adr)
                    CSR_MSTATUS: csr_mstatus <= csr_wd; // enable or disable interrupts (only 1 bit)
                    CSR_MEPC: csr_mepc <= csr_wd; // write a different program counter to return to
                    CSR_MTEVC: csr_mtvec <= csr_wd; // write a different trap exception vector code
                    default: begin end // do nothing... aka it preserves the data in the register
                endcase
            end
        end
    end




endmodule
