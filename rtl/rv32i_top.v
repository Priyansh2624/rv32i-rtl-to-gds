`timescale 1ns / 1ps

module rv32i_top #(
    parameter INIT_FILE = "program.hex"
)(
    input wire clk,
    input wire rst
);

    wire [31:0] imem_addr;
    wire [31:0] imem_rdata;

    wire [31:0] dmem_addr;
    wire [31:0] dmem_wdata;
    wire [3:0]  dmem_wstrb;
    wire [31:0] dmem_rdata;
    wire        dmem_mem_write;

    rv32i_core u_core (
        .clk(clk),
        .rst(rst),
        .imem_addr(imem_addr),
        .imem_rdata(imem_rdata),
        .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata),
        .dmem_wstrb(dmem_wstrb),
        .dmem_rdata(dmem_rdata)
    );

    assign dmem_mem_write = |dmem_wstrb;

    imem #(
        .DEPTH(1024),
        .INIT_FILE(INIT_FILE)
    ) u_imem (
        .addr(imem_addr),
        .rdata(imem_rdata)
    );

    dmem #(
        .DEPTH(1024)
    ) u_dmem (
        .clk(clk),
        .mem_write(dmem_mem_write),
        .addr(dmem_addr),
        .wdata(dmem_wdata),
        .wstrb(dmem_wstrb),
        .rdata(dmem_rdata)
    );

endmodule
