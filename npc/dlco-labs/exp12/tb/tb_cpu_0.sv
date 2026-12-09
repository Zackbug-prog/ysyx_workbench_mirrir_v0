`timescale 1ns/1ps

module tb_cpu;

    reg clk;
    reg reset;

    // ==============================
    // Instruction Memory interface
    // ==============================
    wire [31:0] imemaddr;
    wire imemclk;
    reg  [31:0] imemdataout;

    reg [31:0] imem [0:255];

    // ==============================
    // Data Memory interface
    // ==============================
    wire [16:0] dmemrdaddr;
    wire [16:0] dmemwraddr;
    wire [31:0] dmemdataout;
    wire [31:0] dmemdatain;

    wire dmemrdclk;
    wire dmemwrclk;
    wire dmemrden;
    wire dmemwren;
    wire [2:0] dmemop;

    // ==============================
    // Debug
    // ==============================
    wire [31:0] debug_pc;

    // ==============================
    // Clock
    // ==============================
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // ==============================
    // Instruction Memory
    // Synchronous read, falling edge
    // ==============================
    integer i;

    initial begin
        imemdataout = 32'b0;

        for (i = 0; i < 256; i = i + 1)
            imem[i] = 32'h00000013; // NOP
    	    // =====================
    	    // Initialize registers
            // =====================

            // addi x1, x0, -8
            imem[0]  = 32'hff800093;

            // addi x2, x0, 2
            imem[1]  = 32'h00200113;

    // =====================
    // R-Type
    // =====================

    // add x3, x1, x2
            imem[2]  = 32'h002081b3;

    // sub x4, x1, x2
            imem[3]  = 32'h40208233;

    // sll x5, x2, x2
            imem[4]  = 32'h002112b3;

    // slt x6, x1, x2
            imem[5]  = 32'h0020a333;

    // sltu x7, x1, x2
            imem[6]  = 32'h0020b3b3;

    // xor x8, x1, x2
            imem[7]  = 32'h0020c433;

    // srl x9, x1, x2
            imem[8]  = 32'h0020d4b3;

    // sra x10, x1, x2
            imem[9]  = 32'h4020d533;

    // or x11, x1, x2
            imem[10] = 32'h0020e5b3;

    // and x12, x1, x2
            imem[11] = 32'h0020f633;

    // =====================
    // I-Type
    // =====================

    // addi x13, x0, -8
            imem[12] = 32'hff800693;

    // slti x14, x1, 0
            imem[13] = 32'h0000a713;

    // sltiu x15, x1, 2
            imem[14] = 32'h0020b793;

    // xori x16, x1, 0x55
            imem[15] = 32'h0550c813;

    // ori x17, x1, 0x55
            imem[16] = 32'h0550e893;

    // andi x18, x1, 0x55
            imem[17] = 32'h0550f913;

    // slli x19, x2, 3
            imem[18] = 32'h00311993;

    // srli x20, x1, 2
            imem[19] = 32'h0020da13;

    // srai x21, x1, 2
            imem[20] = 32'h4020da93;
    // lui x22, 0x12345
            imem[21] = 32'h12345b37;
    // auipc x23, 0x12345
            imem[22] = 32'h12345b97;
    // 


    end

    always @(negedge imemclk) begin
        if (imemaddr[31:10] == 0)
            imemdataout <= imem[imemaddr[9:2]];
        else
            imemdataout <= 32'h00000013;
    end

    // ==============================
    // CPU
    // ==============================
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

    // ==============================
    // Data Memory
    // ==============================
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

    // ==============================
    // Test
    // ==============================
    initial begin
        reset = 1'b1;

        // 保持复位两个下降沿
        repeat (2) @(negedge clk);

        // 在上升沿之后释放复位
        @(posedge clk);
        #1 reset = 1'b0;

        // 执行指令
        repeat (23) @(negedge clk);
        #1;

        $display("--------------------------------");
        $display("CPU TEST RESULT");
        $display("--------------------------------");

        $display("PC = %h", debug_pc);

        $display("x1 = %h", dut.u_regfile.regs[1]);
        $display("x2 = %h", dut.u_regfile.regs[2]);
        $display("x3 = %h", dut.u_regfile.regs[3]);
        $display("x4 = %h", dut.u_regfile.regs[4]);
        $display("x5 = %h", dut.u_regfile.regs[5]);

        $display("DMEM[0] = %h", u_dmem.mem[0]);
        $display("DMEM[1] = %h", u_dmem.mem[1]);
        $display("DMEM[2] = %h", u_dmem.mem[2]);
        $display("DMEM[3] = %h", u_dmem.mem[3]);

        // ==============================
        // Assertions
        // ==============================
	
        if (dut.u_regfile.regs[3] !== 32'hfffffffa)
            $fatal(1, "FAIL: ADD");

        if (dut.u_regfile.regs[4] !== 32'hfffffff6)
            $fatal(1, "FAIL: SUB");

        if (dut.u_regfile.regs[5] !== 32'd8)
            $fatal(1, "FAIL: SLL");
    	
	if (dut.u_regfile.regs[6] !== 32'd1)
      	    $fatal(1, "FAIL: SLT");

	if (dut.u_regfile.regs[7] !== 32'd0)
    	    $fatal(1, "FAIL: SLTU");

	if (dut.u_regfile.regs[8] !== 32'hfffffffa)
    	    $fatal(1, "FAIL: XOR");

	if (dut.u_regfile.regs[9] !== 32'h3ffffffe)
            $fatal(1, "FAIL: SRL");

	if (dut.u_regfile.regs[10] !== 32'hfffffffe)
            $fatal(1, "FAIL: SRA");

	if (dut.u_regfile.regs[11] !== 32'hfffffffa)
            $fatal(1, "FAIL: OR");

	if (dut.u_regfile.regs[12] !== 32'd0)
            $fatal(1, "FAIL: AND");

// =============================
// Check I-Type
// =============================

	if (dut.u_regfile.regs[13] !== 32'hfffffff8)
            $fatal(1, "FAIL: ADDI");

	if (dut.u_regfile.regs[14] !== 32'd1)
    	    $fatal(1, "FAIL: SLTI");

	if (dut.u_regfile.regs[15] !== 32'd0)
            $fatal(1, "FAIL: SLTIU");

	if (dut.u_regfile.regs[16] !== 32'hffffffad)
            $fatal(1, "FAIL: XORI");

	if (dut.u_regfile.regs[17] !== 32'hfffffffd)
            $fatal(1, "FAIL: ORI");

	if (dut.u_regfile.regs[18] !== 32'h00000050)
            $fatal(1, "FAIL: ANDI");

	if (dut.u_regfile.regs[19] !== 32'd16)
            $fatal(1, "FAIL: SLLI");

	if (dut.u_regfile.regs[20] !== 32'h3ffffffe)
            $fatal(1, "FAIL: SRLI");

	if (dut.u_regfile.regs[21] !== 32'hfffffffe)
            $fatal(1, "FAIL: SRAI");
	
    	if (dut.u_regfile.regs[22] !== 32'h12345000)
    	    $fatal(1, "FAIL: LUI");
    	if (dut.u_regfile.regs[23] !== 32'h12345058)
    	    $fatal(1, "FAIL: AUIPC");
	
        $finish;
    end

endmodule
