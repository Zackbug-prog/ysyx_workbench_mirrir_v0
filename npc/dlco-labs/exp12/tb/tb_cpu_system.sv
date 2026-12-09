
`timescale 1ns/1ps

module tb_cpu_system;

    // =====================================
    // Clock and Reset
    // =====================================
    reg clk;
    reg reset;

    // =====================================
    // Instruction Memory Interface
    // =====================================
    wire [31:0] imemaddr;
    wire imemclk;

    reg [31:0] imemdataout;

    // 128KB Instruction Memory
    reg [31:0] imem [0:32767];

    // =====================================
    // Data Memory Interface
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

    reg[7:0] dmem_init[0:131071];

    integer imem_i;
    integer dmem_i;

    // =====================================
    // Debug
    // =====================================
    wire [31:0] debug_pc;

    // =====================================
    // Parameters
    // =====================================
    localparam integer IMEM_WORDS = 32768;
    localparam integer DMEM_BYTES = 131072;

    localparam integer MAX_CYCLES = 1000000;

    localparam [31:0] PASS_MAGIC = 32'h00c0ffee;
    localparam [31:0] FAIL_MAGIC = 32'hdeaddead;

    // =====================================
    // Variables
    // =====================================
    integer i;
    integer cycles;

    // =====================================
    // Clock Generation
    // =====================================
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // =====================================
    // Instruction Memory Initialization
    // =====================================
    initial begin

        imemdataout = 32'b0;

        for (imem_i = 0; imem_i < 32768; imem_i = imem_i + 1)
            imem[imem_i] = 32'h00000013;

        $readmemh("build/simple.hex", imem);
	for (dmem_i = 0; dmem_i < 131072; dmem_i = dmem_i + 1)
	    dmem_init[dmem_i] = 8'b0;
    	$readmemh("build/simple_data.hex", dmem_init);

	for (dmem_i = 0; dmem_i < 131072; dmem_i = dmem_i + 1) 
		u_dmem.mem[dmem_i] = dmem_init[dmem_i];
        $display("");
        $display("================================");
        $display("   INSTRUCTION MEMORY LOADED");
        $display("================================");

        $display("First instruction = %08h", imem[0]);
	$display("DMEM[0x3a0] = %02h", u_dmem.mem[17'h003a0]);
        $display("DMEM[0x3a1] = %02h", u_dmem.mem[17'h003a1]);
        $display("DMEM[0x3a2] = %02h", u_dmem.mem[17'h003a2]);
        $display("DMEM[0x3a3] = %02h", u_dmem.mem[17'h003a3]);

    end

    // =====================================
    // Instruction Memory Read
    // Synchronous Read, Falling Edge
    // =====================================
    always @(negedge imemclk) begin

        if (imemaddr[31:17] == 0) begin

            imemdataout <= imem[imemaddr[16:2]];

        end
        else begin

            imemdataout <= 32'h00000013;

        end

    end

    // =====================================
    // CPU Instance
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
    // Data Memory Instance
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
    // Reset Sequence
    // =====================================
    initial begin

        reset = 1'b1;
        cycles = 0;

        repeat (2)
            @(negedge clk);

        @(posedge clk);
        #1;

        reset = 1'b0;

        $display("");
        $display("================================");
        $display("      CPU SYSTEM SIMULATION");
        $display("================================");

        $display("RESET RELEASED");
        $display("PC = %08h", debug_pc);

    end

    // =====================================
    // Cycle Counter
    // =====================================
    always @(posedge clk) begin

        if (!reset) begin

            cycles = cycles + 1;

            if (cycles >= MAX_CYCLES) begin

                $display("");
                $display("================================");
                $display("       SYSTEM TEST TIMEOUT");
                $display("================================");

                $display("PC      = %08h", debug_pc);

                $display(
                    "INSTR   = %08h",
                    imemdataout
                );

                $display(
                    "a0      = %08h",
                    dut.u_regfile.regs[10]
                );

                $display(
                    "sp      = %08h",
                    dut.u_regfile.regs[2]
                );

                $display("Cycles  = %0d", cycles);

                $fatal(1, "CPU SYSTEM TEST TIMEOUT");

            end

        end

    end

    // =====================================
    // PASS / FAIL Monitor
    // =====================================
    always @(negedge clk) begin

        #1;

        if (!reset) begin

            // =================================
            // PASS
            // =================================
            if (dut.u_regfile.regs[10] === PASS_MAGIC) begin

                $display("");
                $display("================================");
                $display("       SYSTEM TEST PASS");
                $display("================================");

                $display(
                    "a0      = %08h",
                    dut.u_regfile.regs[10]
                );

                $display(
                    "PC      = %08h",
                    debug_pc
                );

                $display(
                    "Cycles  = %0d",
                    cycles
                );

                $finish;

            end

            // =================================
            // FAIL
            // =================================
            if (dut.u_regfile.regs[10] === FAIL_MAGIC) begin

                $display("");
                $display("================================");
                $display("       SYSTEM TEST FAIL");
                $display("================================");

                $display(
                    "a0      = %08h",
                    dut.u_regfile.regs[10]
                );

                $display(
                    "PC      = %08h",
                    debug_pc
                );

                $fatal(1, "RISCV TEST FAILED");

            end

        end

    end

endmodule

