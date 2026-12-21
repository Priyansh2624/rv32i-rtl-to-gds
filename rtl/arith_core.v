`timescale 1ns / 1ps

module arith_core(
    input wire clk,
    input wire rst
);

    // =====================================================
    // PC
    // =====================================================

    wire [31:0] pc;
    wire [31:0] pc_next;
    wire [31:0] pc_plus4;

    assign pc_next = pc_plus4;

    pc_reg u_pc_reg (
        .clk(clk),
        .rst(rst),
        .pc_next(pc_next),
        .pc(pc)
    );

    adder u_pc_adder (
        .a(pc),
        .b(32'd4),
        .y(pc_plus4)
    );


    // =====================================================
    // Instruction Memory
    // =====================================================

    wire [31:0] instruction;

    imem #(
        .INIT_FILE("arith.hex")
    ) u_imem (
        .addr(pc),
        .rdata(instruction)
    );


    // =====================================================
    // Main Decoder
    // =====================================================

    wire       reg_write;
    wire [2:0] imm_src;
    wire       alu_src_a;
    wire       alu_src_b;
    wire       mem_write;
    wire       mem_read;
    wire [1:0] result_src;
    wire       branch;
    wire       jump;
    wire       jalr;
    wire [1:0] alu_op;

    control_unit u_control_unit (
        .opcode(instruction[6:0]),

        .reg_write(reg_write),
        .imm_src(imm_src),
        .alu_src_a(alu_src_a),
        .alu_src_b(alu_src_b),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .result_src(result_src),
        .branch(branch),
        .jump(jump),
        .jalr(jalr),
        .alu_op(alu_op)
    );


    // =====================================================
    // Register File
    // =====================================================

    wire [31:0] rs1_data;
    wire [31:0] rs2_data;
    wire [31:0] rd_data;

    regfile u_regfile (
        .clk(clk),
        .rst(rst),

        .rs1_addr(instruction[19:15]),
        .rs2_addr(instruction[24:20]),

        .reg_write(reg_write),

        .rd_addr(instruction[11:7]),
        .rd_data(rd_data),

        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );


    // =====================================================
    // Immediate Generator
    // =====================================================

    wire [31:0] imm;

    imm_gen u_imm_gen (
        .imm_src(imm_src),
        .instruction(instruction),
        .imm(imm)
    );


    // =====================================================
    // ALU Input MUX A
    // =====================================================

    wire [31:0] alu_a;

    mux2 u_alu_a_mux (
        .a(rs1_data),
        .b(pc),
        .sel(alu_src_a),
        .y(alu_a)
    );


    // =====================================================
    // ALU Input MUX B
    // =====================================================

    wire [31:0] alu_b;

    mux2 u_alu_b_mux (
        .a(rs2_data),
        .b(imm),
        .sel(alu_src_b),
        .y(alu_b)
    );


    // =====================================================
    // ALU Decoder
    // =====================================================

    wire [3:0] alu_ctrl;

    alu_decoder u_alu_decoder (
        .alu_op(alu_op),
        .funct3(instruction[14:12]),
        .funct7_5(instruction[30]),
        .opcode_5(instruction[5]),

        .alu_ctrl(alu_ctrl)
    );


    // =====================================================
    // ALU
    // =====================================================

    wire [31:0] alu_result;

    alu u_alu (
        .a(alu_a),
        .b(alu_b),
        .ctrl(alu_ctrl),
        .result(alu_result)
    );


    // =====================================================
    // Writeback MUX
    // =====================================================

    // For this partial core, only ALU result is required.
    // RES_ALU = 2'b00

    mux2 u_writeback_mux (
        .a(alu_result),
        .b(32'b0),
        .sel(1'b0),
        .y(rd_data)
    );

endmodule
