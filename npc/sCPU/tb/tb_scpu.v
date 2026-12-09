`timescale 1ns/1ps

module tb_scpu;

    reg clk;
    reg reset;

    wire [7:0] led;

    wire [7:0] debug_pc;
    wire [7:0] debug_inst;

    wire [7:0] debug_r0;
    wire [7:0] debug_r1;
    wire [7:0] debug_r2;
    wire [7:0] debug_r3;

    integer expected_sum;
    integer add_count;
    integer cycle_count;

    // =====================================
    // DUT
    // =====================================

    scpu dut (
        .clk        (clk),
        .reset      (reset),

        .led        (led),

        .debug_pc   (debug_pc),
        .debug_inst (debug_inst),

        .debug_r0   (debug_r0),
        .debug_r1   (debug_r1),
        .debug_r2   (debug_r2),
        .debug_r3   (debug_r3)
    );

    // =====================================
    // Clock
    // =====================================

    initial clk = 0;

    always #5 clk = ~clk;

    // =====================================
    // Check every accumulation
    // =====================================

    always @(negedge clk) begin
        if (!reset && debug_pc == 8'd5) begin

            expected_sum = expected_sum + debug_r0;
            add_count = add_count + 1;

            $display(
                "[ADD %0d] R0=%0d R1=%0d",
                add_count,
                debug_r0,
                debug_r1
            );

            if (debug_r1 !== expected_sum[7:0]) begin
                $fatal(
                    1,
                    "ADD ERROR: expected R1=%0d, actual=%0d",
                    expected_sum,
                    debug_r1
                );
            end

        end
    end

    // =====================================
    // Main Test
    // =====================================

    initial begin

        reset = 1'b1;

        expected_sum = 0;
        add_count = 0;
        cycle_count = 0;

        $display("================================");
        $display("        sCPU TEST START");
        $display("================================");

        // Synchronous reset
        repeat (2) @(negedge clk);
        reset = 1'b0;

        // Wait for CPU to reach invalid instruction
        while (debug_pc != 8'd7 && cycle_count < 100) begin
            @(negedge clk);
            cycle_count = cycle_count + 1;
        end

        // =================================
        // Final Checks
        // =================================

        if (debug_pc !== 8'd7)
            $fatal(1, "PC ERROR: CPU did not stop");

        if (add_count != 10)
            $fatal(1, "ADD COUNT ERROR: expected 10, got %0d",
                   add_count);

        if (debug_r0 !== 8'd11)
            $fatal(1, "R0 ERROR");

        if (debug_r1 !== 8'd55)
            $fatal(1, "R1 ERROR");

        if (debug_r2 !== 8'd1)
            $fatal(1, "R2 ERROR");

        if (debug_r3 !== 8'd11)
            $fatal(1, "R3 ERROR");

        if (led !== 8'd55)
            $fatal(1, "LED ERROR");

        $display("================================");
        $display("         sCPU TEST PASS");
        $display("================================");

        $display("PC  = %0d", debug_pc);
        $display("R0  = %0d", debug_r0);
        $display("R1  = %0d", debug_r1);
        $display("R2  = %0d", debug_r2);
        $display("R3  = %0d", debug_r3);
        $display("LED = %0d", led);

        $finish;

    end

endmodule

