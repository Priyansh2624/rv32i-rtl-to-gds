`timescale 1ns / 1ps

module imem #(
    parameter DEPTH = 256,
    parameter INIT_FILE = "program.hex"
)(
    input  wire [31:0] addr,
    output wire [31:0] rdata
);

    // 32-bit instruction memory
    reg [31:0] mem [0:DEPTH-1];

    // Initialize memory from HEX file
    initial begin
        $readmemh(INIT_FILE, mem);
    end

    // Combinational read
    assign rdata = mem[addr[31:2]];

endmodule
