`timescale 1ns / 1ps

module tb_rv32i #(
    parameter INIT_FILE = "programs/p1_array_sum.hex",
    parameter EXPECTED_FILE = "programs/expected_p1.hex",
    parameter MEM_START = 0,
    parameter MEM_WORDS = 16,
    parameter TIMEOUT_CYCLES = 1000,
    parameter VCD_FILE = "rv32i.vcd"
);

    reg clk;
    reg rst;

    integer cycles;
    integer passed;
    integer failed;
    integer i;

    reg [31:0] expected [0:31+MEM_WORDS];

    reg [31:0] previous_pc;
    reg [31:0] current_pc;
    reg [1:0]  same_pc_count;
    reg completed;

    rv32i_top #(
        .INIT_FILE(INIT_FILE)
    ) dut (
        .clk(clk),
        .rst(rst)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        rst = 1'b1;

        cycles = 0;
        passed = 0;
        failed = 0;
        completed = 1'b0;

        previous_pc = 32'hxxxxxxxx;
        current_pc = 32'hxxxxxxxx;
        same_pc_count = 0;

        $readmemh(EXPECTED_FILE, expected);

        $dumpfile(VCD_FILE);
        $dumpvars(0, tb_rv32i);

        // Synchronous reset must be sampled high at two rising edges.
        // Deassert on a falling edge to avoid a race with DUT always blocks.
        repeat (2)
            @(posedge clk);

        @(negedge clk);
        rst = 1'b0;

        while (!completed) begin
            @(posedge clk);

            cycles = cycles + 1;

            #1;

            current_pc = dut.u_core.u_pc.pc;

            if ((previous_pc !== 32'hxxxxxxxx) &&
                (current_pc === previous_pc)) begin
                same_pc_count = same_pc_count + 1;
            end
            else begin
                same_pc_count = 0;
            end

            previous_pc = current_pc;

            if (same_pc_count >= 2) begin
                completed = 1'b1;
            end

            if (cycles >= TIMEOUT_CYCLES && !completed) begin
                $display("");
                $display("==========================================");
                $display("              TIMEOUT");
                $display("==========================================");
                $display("Program did not complete within %0d cycles.",
                         TIMEOUT_CYCLES);
                $display("");

                $fatal(1);
            end
        end

        #1;

        $display("");
        $display("==========================================");
        $display("       RV32I PROGRAM VERIFICATION");
        $display("==========================================");

        for (i = 0; i < 32; i = i + 1) begin
            if (dut.u_core.u_regfile.regs[i] === expected[i]) begin
                $display("x%0d : PASS  expected=%08h actual=%08h",
                         i,
                         expected[i],
                         dut.u_core.u_regfile.regs[i]);
                passed = passed + 1;
            end
            else begin
                $display("x%0d : FAIL  expected=%08h actual=%08h",
                         i,
                         expected[i],
                         dut.u_core.u_regfile.regs[i]);
                failed = failed + 1;
            end
        end

        for (i = 0; i < MEM_WORDS; i = i + 1) begin
            if (dut.u_dmem.mem[MEM_START + i] === expected[32 + i]) begin
                $display("MEM[%08h] : PASS  expected=%08h actual=%08h",
                         (MEM_START + i) * 4,
                         expected[32 + i],
                         dut.u_dmem.mem[MEM_START + i]);
                passed = passed + 1;
            end
            else begin
                $display("MEM[%08h] : FAIL  expected=%08h actual=%08h",
                         (MEM_START + i) * 4,
                         expected[32 + i],
                         dut.u_dmem.mem[MEM_START + i]);
                failed = failed + 1;
            end
        end

        $display("");
        $display("==========================================");
        $display("              FINAL SUMMARY");
        $display("==========================================");
        $display("Cycles executed : %0d", cycles);
        $display("Checks passed   : %0d", passed);
        $display("Checks failed   : %0d", failed);
        $display("==========================================");

        if (failed != 0) begin
            $display("RESULT: FAIL");
            $fatal(1);
        end
        else begin
            $display("RESULT: PASS");
            $finish(0);
        end
    end

endmodule
