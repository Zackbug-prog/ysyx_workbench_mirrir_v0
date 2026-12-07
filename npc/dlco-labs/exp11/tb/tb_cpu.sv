
`timescale 1ns/1ps

module tb_cpu;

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
    // Clock: 10ns period
    // =====================================
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // =====================================
    // Instruction Memory Initialization
    // =====================================
    initial begin
        imemdataout = 32'b0;

        for (i = 0; i < 256; i = i + 1) begin
            imem[i] = 32'h00000013; // NOP
        end

        // =================================
        // Initialize registers and data
        // =================================

        // addi x1, x0, 0x100
        imem[0] = 32'h10000093;

        // lui x2, 0x80ff8
        // x2 = 0x80ff8000
        imem[1] = 32'h80ff8137;

        // addi x2, x2, -255
        // x2 = 0x80ff7f01
        imem[2] = 32'hf0110113;

        // =================================
        // Initial Store
        // =================================

        // sw x2, 0(x1)
        imem[3] = 32'h0020a023;

        // =================================
        // Load: LB
        // =================================

        // lb x5, 0(x1)
        imem[4] = 32'h00008283;

        // lb x6, 1(x1)
        imem[5] = 32'h00108303;

        // lb x7, 2(x1)
        imem[6] = 32'h00208383;

        // lb x8, 3(x1)
        imem[7] = 32'h00308403;

        // =================================
        // Load: LBU
        // =================================

        // lbu x9, 2(x1)
        imem[8] = 32'h0020c483;

        // =================================
        // Load: LH
        // =================================

        // lh x10, 0(x1)
        imem[9] = 32'h00009503;

        // lh x11, 2(x1)
        imem[10] = 32'h00209583;

        // =================================
        // Load: LHU
        // =================================

        // lhu x12, 2(x1)
        imem[11] = 32'h0020d603;

        // =================================
        // Load: LW
        // =================================

        // lw x13, 0(x1)
        imem[12] = 32'h0000a683;

        // =================================
        // Store: SB
        // =================================

        // addi x3, x0, 0xaa
        imem[13] = 32'h0aa00193;

        // sb x3, 1(x1)
        imem[14] = 32'h003080a3;

        // =================================
        // Store: SH
        // =================================

        // addi x4, x0, 0x123
        imem[15] = 32'h12300213;

        // sh x4, 2(x1)
        imem[16] = 32'h00409123;

        // =================================
        // Store: SW
        // =================================

        // sw x2, 4(x1)
        imem[17] = 32'h0020a223;

        // =================================
        // Load after Store
        // =================================

        // lw x14, 0(x1)
        // Expected: 0x0123aa01
        imem[18] = 32'h0000a703;

        // lw x15, 4(x1)
        // Expected: 0x80ff7f01
        imem[19] = 32'h0040a783;

        // lbu x16, 1(x1)
        // Expected: 0x000000aa
        imem[20] = 32'h0010c803;

        // lhu x17, 2(x1)
        // Expected: 0x00000123
        imem[21] = 32'h0020d883;

        // lb x18, 3(x1)
        // Expected: 0x00000001
        imem[22] = 32'h00308903;

    end

    // =====================================
    // Synchronous Instruction Memory
    // Read at falling edge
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
    // Test
    // =====================================
    initial begin

        // Reset
        reset = 1'b1;

        // Initialize register file
        for (j = 0; j < 32; j = j + 1) begin
            dut.u_regfile.regs[j] = 32'b0;
        end

        repeat (2) @(negedge clk);

        @(posedge clk);
        #1 reset = 1'b0;

        // Execute 23 instructions
        repeat (23) @(negedge clk);
        #1;

        // =================================
        // Display Results
        // =================================

        $display("");
        $display("================================");
        $display("       LOAD/STORE TEST RESULT");
        $display("================================");

        $display("PC  = %h", debug_pc);

        $display("x1  = %h", dut.u_regfile.regs[1]);
        $display("x2  = %h", dut.u_regfile.regs[2]);

        $display("x5  = %h", dut.u_regfile.regs[5]);
        $display("x6  = %h", dut.u_regfile.regs[6]);
        $display("x7  = %h", dut.u_regfile.regs[7]);
        $display("x8  = %h", dut.u_regfile.regs[8]);
        $display("x9  = %h", dut.u_regfile.regs[9]);

        $display("x10 = %h", dut.u_regfile.regs[10]);
        $display("x11 = %h", dut.u_regfile.regs[11]);
        $display("x12 = %h", dut.u_regfile.regs[12]);
        $display("x13 = %h", dut.u_regfile.regs[13]);

        $display("x14 = %h", dut.u_regfile.regs[14]);
        $display("x15 = %h", dut.u_regfile.regs[15]);
        $display("x16 = %h", dut.u_regfile.regs[16]);
        $display("x17 = %h", dut.u_regfile.regs[17]);
        $display("x18 = %h", dut.u_regfile.regs[18]);

        $display("--------------------------------");
        $display("Memory [0x100] = %h", u_dmem.mem[17'h00100]);
        $display("Memory [0x101] = %h", u_dmem.mem[17'h00101]);
        $display("Memory [0x102] = %h", u_dmem.mem[17'h00102]);
        $display("Memory [0x103] = %h", u_dmem.mem[17'h00103]);
        $display("Memory [0x104] = %h", u_dmem.mem[17'h00104]);
        $display("Memory [0x105] = %h", u_dmem.mem[17'h00105]);
        $display("Memory [0x106] = %h", u_dmem.mem[17'h00106]);
        $display("Memory [0x107] = %h", u_dmem.mem[17'h00107]);

        $display("--------------------------------");

        // =================================
        // Check address and initial data
        // =================================

        if (dut.u_regfile.regs[1] !== 32'h00000100)
            $fatal(1, "FAIL: Base address");

        if (dut.u_regfile.regs[2] !== 32'h80ff7f01)
            $fatal(1, "FAIL: Initial data");

        // =================================
        // Check LB
        // =================================

        if (dut.u_regfile.regs[5] !== 32'h00000001)
            $fatal(1, "FAIL: LB byte 0");

        if (dut.u_regfile.regs[6] !== 32'h0000007f)
            $fatal(1, "FAIL: LB byte 1");

        if (dut.u_regfile.regs[7] !== 32'hffffffff)
            $fatal(1, "FAIL: LB byte 2 sign extension");

        if (dut.u_regfile.regs[8] !== 32'hffffff80)
            $fatal(1, "FAIL: LB byte 3 sign extension");

        $display("LB PASS");

        // =================================
        // Check LBU
        // =================================

        if (dut.u_regfile.regs[9] !== 32'h000000ff)
            $fatal(1, "FAIL: LBU zero extension");

        $display("LBU PASS");

        // =================================
        // Check LH
        // =================================

        if (dut.u_regfile.regs[10] !== 32'h00007f01)
            $fatal(1, "FAIL: LH halfword 0");

        if (dut.u_regfile.regs[11] !== 32'hffff80ff)
            $fatal(1, "FAIL: LH sign extension");

        $display("LH PASS");

        // =================================
        // Check LHU
        // =================================

        if (dut.u_regfile.regs[12] !== 32'h000080ff)
            $fatal(1, "FAIL: LHU zero extension");

        $display("LHU PASS");

        // =================================
        // Check LW
        // =================================

        if (dut.u_regfile.regs[13] !== 32'h80ff7f01)
            $fatal(1, "FAIL: LW");

        $display("LW PASS");

        // =================================
        // Check SB / SH / SW
        // =================================

        if (u_dmem.mem[17'h00100] !== 8'h01)
            $fatal(1, "FAIL: SB should preserve byte 0");

        if (u_dmem.mem[17'h00101] !== 8'haa)
            $fatal(1, "FAIL: SB byte 1");

        if (u_dmem.mem[17'h00102] !== 8'h23)
            $fatal(1, "FAIL: SH byte 0");

        if (u_dmem.mem[17'h00103] !== 8'h01)
            $fatal(1, "FAIL: SH byte 1");

        if (u_dmem.mem[17'h00104] !== 8'h01)
            $fatal(1, "FAIL: SW byte 0");

        if (u_dmem.mem[17'h00105] !== 8'h7f)
            $fatal(1, "FAIL: SW byte 1");

        if (u_dmem.mem[17'h00106] !== 8'hff)
            $fatal(1, "FAIL: SW byte 2");

        if (u_dmem.mem[17'h00107] !== 8'h80)
            $fatal(1, "FAIL: SW byte 3");

        $display("SB PASS");
        $display("SH PASS");
        $display("SW PASS");

        // =================================
        // Check Load after Store
        // =================================

        if (dut.u_regfile.regs[14] !== 32'h0123aa01)
            $fatal(1, "FAIL: LW after SB/SH");

        if (dut.u_regfile.regs[15] !== 32'h80ff7f01)
            $fatal(1, "FAIL: LW after SW");

        if (dut.u_regfile.regs[16] !== 32'h000000aa)
            $fatal(1, "FAIL: LBU after SB");

        if (dut.u_regfile.regs[17] !== 32'h00000123)
            $fatal(1, "FAIL: LHU after SH");

        if (dut.u_regfile.regs[18] !== 32'h00000001)
            $fatal(1, "FAIL: LB after SH");

        $display("LOAD AFTER STORE PASS");

        // =================================
        // Final PC
        // =================================

        if (debug_pc !== 32'h0000005c)
            $fatal(1, "FAIL: Final PC should be 0x5c");

        $display("--------------------------------");
        $display("ALL LOAD/STORE TESTS PASSED!");
        $display("================================");

        $finish;
    end

    // =====================================
    // Timeout Protection
    // =====================================
    initial begin
        #1000;
        $fatal(1, "TIMEOUT: LOAD/STORE test did not finish");
    end

endmodule

