`timescale 1ns / 1ps

module tb_arith_core;

    reg clk;
    reg rst;

    integer i;
    integer pass_count;
    integer fail_count;

    reg [31:0] expected [0:31];

    arith_core dut (
        .clk(clk),
        .rst(rst)
    );


    // =====================================================
    // Clock
    // =====================================================

    initial begin
        clk = 1'b0;

        forever #5 clk = ~clk;
    end


    // =====================================================
    // Expected register values
    // =====================================================

    initial begin

        for (i = 0; i < 32; i = i + 1)
            expected[i] = 32'd0;

        expected[0]  = 32'd0;
        expected[1]  = 32'd15;
        expected[2]  = -32'sd3;
        expected[3]  = 32'd12;
        expected[4]  = 32'd18;

        // x5 = 15 & (-3)
        expected[5]  = 32'h0000000D;

        // x6 = 15 | (-3)
        expected[6]  = 32'hFFFFFFFF;

        // x7 = 15 ^ (-3)
        expected[7]  = 32'hFFFFFFF2;

        expected[8]  = 32'd1;

        // unsigned: 0xFFFFFFFD > 15
        expected[9]  = 32'd0;

        expected[10] = 32'd240;

        // 0xFFFFFFFD >> 4 logical
        expected[11] = 32'h0FFFFFFF;

        // arithmetic right shift
        expected[12] = 32'hFFFFFFFF;

        expected[13] = 32'd7;

        // x0 must remain zero
        expected[0] = 32'd0;

    end


    // =====================================================
    // Test
    // =====================================================

    initial begin

        pass_count = 0;
        fail_count = 0;

        // Reset
        rst = 1'b1;

        #20;

        rst = 1'b0;

        // Run enough cycles for all instructions
        // 13 instructions + margin
        #180;

        $display("");
        $display("==========================================");
        $display("       ARITH CORE REGISTER CHECK");
        $display("==========================================");

        for (i = 0; i < 32; i = i + 1) begin

            if (dut.u_regfile.regs[i] === expected[i]) begin

                $display(
                    "x%0d : PASS  expected=%h actual=%h",
                    i,
                    expected[i],
                    dut.u_regfile.regs[i]
                );

                pass_count = pass_count + 1;

            end
            else begin

                $display(
                    "x%0d : FAIL  expected=%h actual=%h",
                    i,
                    expected[i],
                    dut.u_regfile.regs[i]
                );

                fail_count = fail_count + 1;

            end

        end

        $display("");
        $display("==========================================");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("==========================================");

        $finish;

    end

endmodule
