`timescale 1ns / 1ps
`include "rv32i_defines.vh"

module alu_decoder(
    input  wire [1:0] alu_op,
    input  wire [2:0] funct3,
    input  wire       funct7_5,
    input  wire       opcode_5,

    output reg [3:0] alu_ctrl
);

always @(*) begin

    // Safe default
    alu_ctrl = `ALU_ADD;

    case (alu_op)

        // Loads, stores, branches, JAL, JALR, AUIPC
        `ALUOP_ADD: begin
            alu_ctrl = `ALU_ADD;
        end

        // LUI
        `ALUOP_PASSB: begin
            alu_ctrl = `ALU_PASS_B;
        end

        // R-type and I-type ALU instructions
        `ALUOP_FUNCT: begin

            case (funct3)

                3'b000: begin
                    // R-type:
                    // ADD when funct7_5 = 0
                    // SUB when funct7_5 = 1
                    //
                    // I-type:
                    // ADDI always
                    if (opcode_5) begin
                        if (funct7_5)
                            alu_ctrl = `ALU_SUB;
                        else
                            alu_ctrl = `ALU_ADD;
                    end
                    else begin
                        alu_ctrl = `ALU_ADD;
                    end
                end

                3'b001: begin
                    alu_ctrl = `ALU_SLL;
                end

                3'b010: begin
                    alu_ctrl = `ALU_SLT;
                end

                3'b011: begin
                    alu_ctrl = `ALU_SLTU;
                end

                3'b100: begin
                    alu_ctrl = `ALU_XOR;
                end

                3'b101: begin
                    // SRL / SRA
                    // Applies to both SRLI/SRAI and SRL/SRA
                    if (funct7_5)
                        alu_ctrl = `ALU_SRA;
                    else
                        alu_ctrl = `ALU_SRL;
                end

                3'b110: begin
                    alu_ctrl = `ALU_OR;
                end

                3'b111: begin
                    alu_ctrl = `ALU_AND;
                end

                default: begin
                    alu_ctrl = `ALU_ADD;
                end

            endcase
        end

        default: begin
            alu_ctrl = `ALU_ADD;
        end

    endcase

end

endmodule
