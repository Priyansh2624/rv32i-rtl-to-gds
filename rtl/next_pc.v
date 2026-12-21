`timescale 1ns / 1ps

module next_pc(
    input  wire [31:0] pc,
    input  wire [31:0] rs1_data,
    input  wire [31:0] imm,

    input  wire        branch_taken,
    input  wire        jump,
    input  wire        jalr,

    output wire [31:0] pc_plus4,
    output wire [31:0] pc_next
);

wire [31:0] pc_imm;
wire [31:0] jalr_raw;
wire [31:0] jalr_target;

wire [31:0] branch_or_seq;
wire [31:0] jump_or_branch;
wire [31:0] jalr_or_final;

// PC + 4
adder u_pc_plus4 (
    .a(pc),
    .b(32'd4),
    .y(pc_plus4)
);

// PC + immediate
adder u_pc_imm (
    .a(pc),
    .b(imm),
    .y(pc_imm)
);

// rs1 + immediate for JALR
adder u_jalr (
    .a(rs1_data),
    .b(imm),
    .y(jalr_raw)
);

// RISC-V JALR clears bit 0
assign jalr_target = {jalr_raw[31:1], 1'b0};

// If branch_taken = 1 -> PC + imm
// Otherwise -> PC + 4
mux2 u_branch_mux (
    .a(pc_plus4),
    .b(pc_imm),
    .sel(branch_taken),
    .y(branch_or_seq)
);

// If jump = 1 -> PC + imm
// Otherwise -> previous result
mux2 u_jump_mux (
    .a(branch_or_seq),
    .b(pc_imm),
    .sel(jump),
    .y(jump_or_branch)
);

// JALR has highest priority
mux2 u_jalr_mux (
    .a(jump_or_branch),
    .b(jalr_target),
    .sel(jalr),
    .y(jalr_or_final)
);

assign pc_next = jalr_or_final;

endmodule

