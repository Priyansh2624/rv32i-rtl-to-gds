`timescale 1ns / 1ps
`include "rv32i_defines.vh"

module control_unit(
    input  wire [6:0] opcode,

    output reg        reg_write,
    output reg [2:0]  imm_src,
    output reg        alu_src_a,
    output reg        alu_src_b,
    output reg        mem_write,
    output reg        mem_read,
    output reg [1:0]  result_src,
    output reg        branch,
    output reg        jump,
    output reg        jalr,
    output reg [1:0]  alu_op
);

always @(*) begin

    // Safe defaults
    // These also make an unknown opcode behave as a NOP.
    reg_write  = 1'b0;
    imm_src    = `IMM_I;
    alu_src_a  = 1'b0;
    alu_src_b  = 1'b0;
    mem_write  = 1'b0;
    mem_read   = 1'b0;
    result_src = `RES_ALU;
    branch     = 1'b0;
    jump       = 1'b0;
    jalr       = 1'b0;
    alu_op     = `ALUOP_ADD;

    case (opcode)

        // R-type: ADD, SUB, AND, OR, XOR, SLL, SRL,
        //         SRA, SLT, SLTU
        `OP_R: begin
            reg_write  = 1'b1;
            alu_src_a  = 1'b0;
            alu_src_b  = 1'b0;
            result_src = `RES_ALU;
            alu_op     = `ALUOP_FUNCT;
        end

        // I-type ALU: ADDI, SLTI, SLTIU, XORI,
        //             ORI, ANDI, SLLI, SRLI, SRAI
        `OP_I: begin
            reg_write  = 1'b1;
            imm_src    = `IMM_I;
            alu_src_a  = 1'b0;
            alu_src_b  = 1'b1;
            result_src = `RES_ALU;
            alu_op     = `ALUOP_FUNCT;
        end

        // LOAD: LB, LH, LW, LBU, LHU
        `OP_LOAD: begin
            reg_write  = 1'b1;
            imm_src    = `IMM_I;
            alu_src_a  = 1'b0;
            alu_src_b  = 1'b1;
            mem_read   = 1'b1;
            result_src = `RES_MEM;
            alu_op     = `ALUOP_ADD;
        end

        // STORE: SB, SH, SW
        `OP_STORE: begin
            reg_write  = 1'b0;
            imm_src    = `IMM_S;
            alu_src_a  = 1'b0;
            alu_src_b  = 1'b1;
            mem_write  = 1'b1;
            alu_op     = `ALUOP_ADD;
        end

        // BRANCH: BEQ, BNE, BLT, BGE, BLTU, BGEU
        `OP_BRANCH: begin
            reg_write  = 1'b0;
            imm_src    = `IMM_B;
            alu_src_a  = 1'b0;
            alu_src_b  = 1'b0;
            branch     = 1'b1;
            alu_op     = `ALUOP_ADD;
        end

        // JAL
        `OP_JAL: begin
            reg_write  = 1'b1;
            imm_src    = `IMM_J;
            alu_src_a  = 1'b0;
            alu_src_b  = 1'b1;
            result_src = `RES_PC4;
            jump       = 1'b1;
            jalr       = 1'b0;
            alu_op     = `ALUOP_ADD;
        end

        // JALR
        `OP_JALR: begin
            reg_write  = 1'b1;
            imm_src    = `IMM_I;
            alu_src_a  = 1'b0;
            alu_src_b  = 1'b1;
            result_src = `RES_PC4;
            jump       = 1'b1;
            jalr       = 1'b1;
            alu_op     = `ALUOP_ADD;
        end

        // LUI
        `OP_LUI: begin
            reg_write  = 1'b1;
            imm_src    = `IMM_U;
            alu_src_a  = 1'b0;
            alu_src_b  = 1'b1;
            result_src = `RES_ALU;
            alu_op     = `ALUOP_PASSB;
        end

        // AUIPC
        `OP_AUIPC: begin
            reg_write  = 1'b1;
            imm_src    = `IMM_U;
            alu_src_a  = 1'b1;
            alu_src_b  = 1'b1;
            result_src = `RES_ALU;
            alu_op     = `ALUOP_ADD;
        end

        // FENCE -> NOP
        `OP_FENCE: begin
            // Keep defaults
        end

        // ECALL / EBREAK -> NOP
        `OP_SYSTEM: begin
            // Keep defaults
        end

        // Unknown opcode -> NOP
        default: begin
            // Keep defaults
        end

    endcase

end

endmodule
