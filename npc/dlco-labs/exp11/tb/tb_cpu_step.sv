
`timescale 1ns/1ps

module tb_cpu_step;

    reg clk;
    reg reset;

    // =====================================
    // Instruction Memory
    // =====================================
    wire [31:0] imemaddr;
    wire imemclk;
    reg  [31:0] imemdataout;

    reg [31:0] imem [0:255];

    // =====================================
    // Data Memory
    // =====================================
    wire [16:0] dmemrdaddr;
    wire [16:0] dmemwraddr;

    wire [31:0] dmemdataout;
    wire [31:0] dmemdatain;

    wire dmemrdclk;
    wire dmemwrclk;

    wire dmemrden;
    wire dmemwren;

    wire [2:0] dmemop;

    // =====================================
    // Debug
    // =====================================
    wire [31:0] debug_pc;

    integer i;
    integer j;

    // =====================================
    // Manual Clock
    // =====================================
    initial begin
        clk = 1'b0;
    end

    // =====================================
    // Instruction Memory Initialization
    // =====================================
    initial begin
        imemdataout = 32'b0;

        for (i = 0; i < 256; i = i + 1)
            imem[i] = 32'h00000013; // NOP

        // =================================
        // 1. Arithmetic Instructions
        // =================================

        // addi x1, x0, 10
        imem[0] = 32'h00a00093;

        // addi x2, x0, 20
        imem[1] = 32'h01400113;

        // add x3, x1, x2
        // x3 = 30
        imem[2] = 32'h002081b3;

        // =================================
        // 2. Store / Load
        // =================================

        // sw x3, 0(x0)
        imem[3] = 32'h00302023;

        // lw x4, 0(x0)
        // x4 = 30
        imem[4] = 32'h00002203;

        // =================================
        // 3. Branch
        // =================================

        // beq x3, x4, +8
        // Taken: PC = 0x1c
        imem[5] = 32'h00418463;

        // addi x5, x0, 99
        // Should be skipped
        imem[6] = 32'h06300293;

        // =================================
        // 4. U-Type
        // =================================

        // lui x6, 0x12345
        // x6 = 0x12345000
        imem[7] = 32'h12345337;

        // =================================
        // 5. JAL
        // =================================

        // jal x7, +8
        // PC = 0x20
        // Target = 0x28
        // x7 = 0x24
        imem[8] = 32'h008003ef;

        // addi x8, x0, 99
        // Should be skipped
        imem[9] = 32'h06300413;

        // =================================
        // 6. Final Instruction
        // =================================

        // addi x9, x0, 1
        imem[10] = 32'h00100493;

    end

    // =====================================
    // Instruction Memory
    // Synchronous read, falling edge
    // =====================================
    always @(negedge imemclk) begin
        if (imemaddr[31:10] == 0)
            imemdataout <= imem[imemaddr[9:2]];
        else
            imemdataout <= 32'h00000013;
    end

    // =====================================
    // CPU
    // =====================================
    cpu dut (
        .clock(clk),
        .reset(reset),

        .imemaddr(imemaddr),
        .imemdataout(imemdataout),
        .imemclk(imemclk),

        .dmemrdaddr(dmemrdaddr),
        .dmemwraddr(dmemwraddr),
        .dmemdataout(dmemdataout),
        .dmemdatain(dmemdatain),

        .dmemrdclk(dmemrdclk),
        .dmemwrclk(dmemwrclk),

        .dmemrden(dmemrden),
        .dmemwren(dmemwren),
        .dmemop(dmemop),

        .debug_pc(debug_pc)
    );

    // =====================================
    // Data Memory
    // =====================================
    dmem u_dmem (
        .rd_clk(dmemrdclk),
        .wr_clk(dmemwrclk),

        .rd_en(dmemrden),
        .wr_en(dmemwren),

        .rd_addr(dmemrdaddr),
        .wr_addr(dmemwraddr),

        .wdata(dmemdatain),
        .MemOP(dmemop),

        .rdata(dmemdataout)
    );

    // =====================================
    // Task: Reset CPU
    // =====================================
    task resetcpu;
        integer k;

        begin
            clk = 1'b0;
            reset = 1'b1;

            // Initialize RegFile
            for (k = 0; k < 32; k = k + 1)
                dut.u_regfile.regs[k] = 32'b0;

            // Initialize Data Memory
            for (k = 0; k < 131072; k = k + 1)
                u_dmem.mem[k] = 8'b0;

            // Two complete reset cycles
            repeat (2) begin
                clk = 1'b1;
                #5;

                clk = 1'b0;
                #5;
            end

            // Release reset
            reset = 1'b0;
            #1;

            $display("");
            $display("================================");
            $display("       CPU RESET COMPLETE");
            $display("================================");
            $display("PC = %08h", debug_pc);
            $display("");

        end
    endtask

    // =====================================
    // Task: Execute One Instruction
    // =====================================
    task step;

        reg [31:0] pc_before;
        reg [31:0] instr_before;

        reg [16:0] rdaddr_before;
        reg [16:0] wraddr_before;

        reg [31:0] wdata_before;

        reg rd_en_before;
        reg wr_en_before;

        reg [2:0] op_before;

        begin

            // Capture current instruction
            pc_before = debug_pc;
            instr_before = imemdataout;

            // Capture memory interface
            rdaddr_before = dmemrdaddr;
            wraddr_before = dmemwraddr;

            rd_en_before = dmemrden;
            wr_en_before = dmemwren;

            wdata_before = dmemdatain;
            op_before = dmemop;

            // =================================
            // Rising edge
            // =================================
            clk = 1'b1;
            #5;

            // =================================
            // Falling edge
            // PC update / RegFile write / IMem read
            // =================================
            clk = 1'b0;
            #1;

            // =================================
            // Display Execution Trace
            // =================================
            $display("");
            $display("--------------------------------");
            $display("PC       : %08h", pc_before);
            $display("INSTR    : %08h", instr_before);
            $display("NEXT PC  : %08h", debug_pc);

            if (rd_en_before) begin
                $display(
                    "MEM READ : addr=%08h data=%08h OP=%03b",
                    rdaddr_before,
                    dmemdataout,
                    op_before
                );
            end

            if (wr_en_before) begin
                $display(
                    "MEM WRITE: addr=%08h data=%08h OP=%03b",
                    wraddr_before,
                    wdata_before,
                    op_before
                );
            end

            $display("--------------------------------");

        end
    endtask

    // =====================================
    // Task: Execute N Instructions
    // =====================================
    task stepn;
        input integer n;

        integer k;

        begin
            $display("Executing %0d instructions...", n);

            for (k = 0; k < n; k = k + 1)
                step();

            $display("Finished executing %0d instructions.", n);
        end
    endtask

    // =====================================
    // Task: Check Register
    // =====================================
    task checkreg;
        input [4:0] regid;
        input [31:0] expected;

        reg [31:0] actual;

        begin

            if (regid == 0)
                actual = 32'b0;
            else
                actual = dut.u_regfile.regs[regid];

            if (actual !== expected) begin
                $fatal(
                    1,
                    "REG ERROR: x%0d expected=%08h actual=%08h",
                    regid,
                    expected,
                    actual
                );
            end
            else begin
                $display(
                    "PASS: x%0d = %08h",
                    regid,
                    actual
                );
            end

        end
    endtask

    // =====================================
    // Task: Print Register File
    // =====================================
    task printreg;
        integer k;

        begin

            $display("");
            $display("================================");
            $display("          REGISTER FILE");
            $display("================================");

            for (k = 0; k < 32; k = k + 1) begin

                if (k == 0)
                    $display("x%02d = %08h", k, 32'b0);
                else
                    $display(
                        "x%02d = %08h",
                        k,
                        dut.u_regfile.regs[k]
                    );

            end

            $display("================================");

        end
    endtask

    // =====================================
    // Task: Check One Byte
    // =====================================
    task checkmem;
        input [16:0] addr;
        input [7:0] expected;

        reg [7:0] actual;

        begin

            actual = u_dmem.mem[addr];

            if (actual !== expected) begin
                $fatal(
                    1,
                    "MEM ERROR: addr=%08h expected=%02h actual=%02h",
                    addr,
                    expected,
                    actual
                );
            end
            else begin
                $display(
                    "PASS: MEM[%08h] = %02h",
                    addr,
                    actual
                );
            end

        end
    endtask

    // =====================================
    // Task: Check One 32-bit Word
    // Little Endian
    // =====================================
    task checkword;
        input [16:0] addr;
        input [31:0] expected;

        reg [31:0] actual;

        begin

            actual = {
                u_dmem.mem[addr + 3],
                u_dmem.mem[addr + 2],
                u_dmem.mem[addr + 1],
                u_dmem.mem[addr]
            };

            if (actual !== expected) begin
                $fatal(
                    1,
                    "WORD ERROR: addr=%08h expected=%08h actual=%08h",
                    addr,
                    expected,
                    actual
                );
            end
            else begin
                $display(
                    "PASS: MEM[%08h] = %08h",
                    addr,
                    actual
                );
            end

        end
    endtask

    // =====================================
    // Task: Print Memory
    // =====================================
    task printmem;
        input [16:0] start_addr;
        input integer count;

        integer k;

        begin

            $display("");
            $display("================================");
            $display("           DATA MEMORY");
            $display("================================");

            for (k = 0; k < count; k = k + 1) begin

                $display(
                    "MEM[%08h] = %02h",
                    start_addr + k,
                    u_dmem.mem[start_addr + k]
                );

            end

            $display("================================");

        end
    endtask

    // =====================================
    // Main Test
    // =====================================
    initial begin

        reset = 1'b1;
        clk = 1'b0;

        resetcpu();

        $display("");
        $display("================================");
        $display("   INTEGRATED CPU STEP TEST");
        $display("================================");

        // =================================
        // Step 1: ADDI x1, x0, 10
        // =================================
        step();

        checkreg(5'd1, 32'd10);

        if (debug_pc !== 32'h00000004)
            $fatal(1, "FAIL: PC after instruction 1");

        // =================================
        // Step 2: ADDI x2, x0, 20
        // =================================
        step();

        checkreg(5'd2, 32'd20);

        if (debug_pc !== 32'h00000008)
            $fatal(1, "FAIL: PC after instruction 2");

        // =================================
        // Step 3: ADD x3, x1, x2
        // =================================
        step();

        checkreg(5'd3, 32'd30);

        if (debug_pc !== 32'h0000000c)
            $fatal(1, "FAIL: PC after instruction 3");

        // =================================
        // Step 4: SW x3, 0(x0)
        // =================================
        step();

        checkword(17'h00000, 32'd30);

        if (debug_pc !== 32'h00000010)
            $fatal(1, "FAIL: PC after SW");

        // =================================
        // Step 5: LW x4, 0(x0)
        // =================================
        step();

        checkreg(5'd4, 32'd30);

        if (debug_pc !== 32'h00000014)
            $fatal(1, "FAIL: PC after LW");

        // =================================
        // Step 6: BEQ x3, x4, +8
        // =================================
        step();

        if (debug_pc !== 32'h0000001c)
            $fatal(1, "FAIL: BEQ target");

        checkreg(5'd5, 32'd0);

        // =================================
        // Step 7: LUI x6, 0x12345
        // =================================
        step();

        checkreg(5'd6, 32'h12345000);

        if (debug_pc !== 32'h00000020)
            $fatal(1, "FAIL: PC after LUI");

        // =================================
        // Step 8: JAL x7, +8
        // =================================
        step();

        checkreg(5'd7, 32'h00000024);

        if (debug_pc !== 32'h00000028)
            $fatal(1, "FAIL: JAL target");

        checkreg(5'd8, 32'd0);

        // =================================
        // Step 9: ADDI x9, x0, 1
        // =================================
        step();

        checkreg(5'd9, 32'd1);

        if (debug_pc !== 32'h0000002c)
            $fatal(1, "FAIL: Final PC");

        // =================================
        // Final Register State
        // =================================
        $display("");
        $display("================================");
        $display("        FINAL CPU STATE");
        $display("================================");

        printreg();

        // =================================
        // Final Memory State
        // =================================
        printmem(17'h00000, 4);

        checkmem(17'h00000, 8'h1e);
        checkmem(17'h00001, 8'h00);
        checkmem(17'h00002, 8'h00);
        checkmem(17'h00003, 8'h00);

        checkword(17'h00000, 32'd30);

        // =================================
        // Final PC
        // =================================
        if (debug_pc !== 32'h0000002c)
            $fatal(1, "FAIL: Final PC");

        // =================================
        // All Tests Passed
        // =================================
        $display("");
        $display("================================");
        $display(" ALL INTEGRATED TESTS PASSED!");
        $display("================================");

        $finish;

    end

    // =====================================
    // Timeout Protection
    // =====================================
    initial begin
        #1000;
        $fatal(1, "TIMEOUT: CPU STEP TEST");
    end

endmodule

