`timescale 1ns / 1ps

module rv32i_core (
    input  wire        clk,
    input  wire        rst,

    // instruction memory
    output wire [31:0] imem_addr,
    input  wire [31:0] imem_rdata,

    // data memory
    output wire [31:0] dmem_addr,
    output wire [31:0] dmem_wdata,
    output wire [3:0]  dmem_wstrb,
    input  wire [31:0] dmem_rdata
);

    // instruction fields
    wire [6:0] opcode;
    wire [4:0] rd;
    wire [2:0] funct3;
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [6:0] funct7;

    assign opcode = imem_rdata[6:0];
    assign rd     = imem_rdata[11:7];
    assign funct3 = imem_rdata[14:12];
    assign rs1    = imem_rdata[19:15];
    assign rs2    = imem_rdata[24:20];
    assign funct7 = imem_rdata[31:25];

    // pc
    wire [31:0] pc;
    wire [31:0] pc_next;
    wire [31:0] pc_plus4;

    assign imem_addr = pc;

    pc_reg u_pc (
        .clk(clk),
        .rst(rst),
        .pc_next(pc_next),
        .pc(pc)
    );

    // control unit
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
        .opcode(opcode),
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

    // register file
    wire [31:0] rs1_data;
    wire [31:0] rs2_data;
    wire [31:0] rd_data;

    regfile u_regfile (
        .clk(clk),
        .rst(rst),
        .rs1_addr(rs1),
        .rs2_addr(rs2),
        .reg_write(reg_write),
        .rd_addr(rd),
        .rd_data(rd_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    // immediate generator
    wire [31:0] imm;

    imm_gen u_imm_gen (
        .imm_src(imm_src),
        .instruction(imem_rdata),
        .imm(imm)
    );

    // alu input mux
    wire [31:0] alu_a;

    mux2 u_alu_a_mux (
        .a(rs1_data),
        .b(pc),
        .sel(alu_src_a),
        .y(alu_a)
    );

    // alu input mux
    wire [31:0] alu_b;

    mux2 u_alu_b_mux (
        .a(rs2_data),
        .b(imm),
        .sel(alu_src_b),
        .y(alu_b)
    );

    // alu decoder
    wire [3:0] alu_ctrl;

    alu_decoder u_alu_decoder (
        .alu_op(alu_op),
        .funct3(funct3),
        .funct7_5(funct7[5]),
        .opcode_5(opcode[5]),
        .alu_ctrl(alu_ctrl)
    );

    // alu
    wire [31:0] alu_result;

    alu u_alu (
        .a(alu_a),
        .b(alu_b),
        .ctrl(alu_ctrl),
        .result(alu_result)
    );

    // branch unit
    wire branch_taken;

    branch_unit u_branch_unit (
        .branch(branch),
        .funct3(funct3),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .branch_taken(branch_taken)
    );

    // lsu
    wire [31:0] mem_wdata;
    wire [3:0] wstrb;
    wire [31:0] load_data;

    lsu u_lsu (
        .store_data(rs2_data),
        .mem_rdata(dmem_rdata),
        .funct3(funct3),
        .addr_lsb(alu_result[1:0]),
        .mem_write(mem_write),
        .mem_wdata(mem_wdata),
        .wstrb(wstrb),
        .load_data(load_data)
    );

    assign dmem_addr  = alu_result;
    assign dmem_wdata = mem_wdata;
    assign dmem_wstrb = wstrb;

    // next pc
    next_pc u_next_pc (
        .pc(pc),
        .imm(imm),
        .rs1_data(rs1_data),
        .branch_taken(branch_taken),
        .jump(jump),
        .jalr(jalr),
        .pc_next(pc_next),
        .pc_plus4(pc_plus4)
    );

    // writeback
    mux4 u_result_mux (
        .a(alu_result),
        .b(load_data),
        .c(pc_plus4),
        .d(32'd0),
        .sel(result_src),
        .y(rd_data)
    );

endmodule
