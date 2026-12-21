`timescale 1ns/1ps
`include "rv32i_defines.vh"

module imm_gen (
    input  wire [2:0]  imm_src,
    input  wire [31:0] instruction,
    output reg  [31:0] imm
);

always @(*) begin
    // Safe default prevents an inferred latch for an unsupported imm_src.
    imm = 32'd0;

    case (imm_src)
        `IMM_I: imm = {{20{instruction[31]}}, instruction[31:20]};
        `IMM_S: imm = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
        `IMM_B: imm = {{19{instruction[31]}}, instruction[31], instruction[7],
                       instruction[30:25], instruction[11:8], 1'b0};
        `IMM_U: imm = {instruction[31:12], 12'b0};
        `IMM_J: imm = {{11{instruction[31]}}, instruction[31], instruction[19:12],
                       instruction[20], instruction[30:21], 1'b0};
        default: imm = 32'd0;
    endcase
end

endmodule
