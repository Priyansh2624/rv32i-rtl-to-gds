`timescale 1ns / 1ps

// Select one wrapper as the simulator top-level: tb_p1, tb_p2, tb_p3, or tb_p4.
module tb_p1;
    tb_rv32i #(
        .INIT_FILE("programs/p1_array_sum.hex"),
        .EXPECTED_FILE("programs/expected_p1.hex"),
        .MEM_START(0),
        .MEM_WORDS(16),
        .TIMEOUT_CYCLES(1000),
        .VCD_FILE("build/p1_rv32i.vcd")
    ) test();
endmodule

module tb_p2;
    tb_rv32i #(
        .INIT_FILE("programs/p2_gcd.hex"),
        .EXPECTED_FILE("programs/expected_p2.hex"),
        .MEM_START(0),
        .MEM_WORDS(16),
        .TIMEOUT_CYCLES(1000),
        .VCD_FILE("build/p2_rv32i.vcd")
    ) test();
endmodule

module tb_p3;
    tb_rv32i #(
        .INIT_FILE("programs/p3_fibonacci.hex"),
        .EXPECTED_FILE("programs/expected_p3.hex"),
        .MEM_START(16),
        .MEM_WORDS(15),
        .TIMEOUT_CYCLES(1000),
        .VCD_FILE("build/p3_rv32i.vcd")
    ) test();
endmodule

module tb_p4;
    tb_rv32i #(
        .INIT_FILE("programs/p4_memcpy.hex"),
        .EXPECTED_FILE("programs/expected_p4.hex"),
        .MEM_START(0),
        .MEM_WORDS(68),
        .TIMEOUT_CYCLES(1000),
        .VCD_FILE("build/p4_rv32i.vcd")
    ) test();
endmodule
