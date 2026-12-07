
module top (
    input clk,
    input rst,

    input [4:0] btn,
    input [7:0] sw,

    output [15:0] ledr,

    output [7:0] seg0,
    output [7:0] seg1,
    output [7:0] seg2,
    output [7:0] seg3,
    output [7:0] seg4,
    output [7:0] seg5,
    output [7:0] seg6,
    output [7:0] seg7
);

    // =====================================
    // CPU Reset
    // BTNU = btn[3]
    // =====================================
    wire cpu_reset = rst | btn[1];

    // =====================================
    // CPU Signals
    // =====================================
    wire [31:0] imemaddr;
    reg [31:0] imemdataout;
    wire imemclk;

    wire [16:0] dmemrdaddr;
    wire [16:0] dmemwraddr;

    wire [31:0] dmemdataout;
    wire [31:0] dmemdatain;

    wire dmemrdclk;
    wire dmemwrclk;

    wire dmemrden;
    wire dmemwren;

    wire [2:0] dmemop;

    wire [31:0] debug_pc;

    // =====================================
    // Instruction Memory
    // 128KB
    // =====================================
    reg [31:0] imem [0:32767];

    integer imem_i;

    initial begin

        for (imem_i = 0; imem_i < 32768; imem_i = imem_i + 1)
            imem[imem_i] = 32'h00000013;

        $readmemh("build/simple.hex", imem);

        $display("NVBoard: Instruction memory loaded");
        $display("First instruction = %08h", imem[0]);

    end

    // Synchronous instruction read
    always @(negedge imemclk) begin

        if (imemaddr[31:17] == 0)
            imemdataout <= imem[imemaddr[16:2]];
        else
            imemdataout <= 32'h00000013;

    end

    // =====================================
    // CPU
    // =====================================
    cpu u_cpu (
        .clock(clk),
        .reset(cpu_reset),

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
    // Data Memory Initialization
    // =====================================
    reg [7:0] dmem_image [0:131071];

    integer dmem_i;

    initial begin

        for (dmem_i = 0; dmem_i < 131072; dmem_i = dmem_i + 1)
            dmem_image[dmem_i] = 8'b0;

        $readmemh("build/simple_data.hex", dmem_image);

        for (dmem_i = 0; dmem_i < 131072; dmem_i = dmem_i + 1)
            u_dmem.mem[dmem_i] = dmem_image[dmem_i];

        $display("NVBoard: Data memory loaded");

    end

    // =====================================
    // LED: Display PC[15:0]
    // =====================================
    assign ledr = debug_pc[15:0];

    // =====================================
    // Register Selection
    // SW[5:1] selects x0-x31
    // =====================================
    wire [4:0] reg_select = sw[5:1];

    wire [31:0] selected_reg;

    assign selected_reg =
        (reg_select == 5'd0)
        ? 32'b0
        : u_cpu.u_regfile.regs[reg_select];

    // =====================================
    // Seven Segment Decoder
    // Active LOW
    // =====================================
    function [7:0] hex7seg;
        input [3:0] value;

        begin
            case (value)

                4'h0: hex7seg = 8'b00000011;
                4'h1: hex7seg = 8'b10011111;
                4'h2: hex7seg = 8'b00100101;
                4'h3: hex7seg = 8'b00001101;

                4'h4: hex7seg = 8'b10011001;
                4'h5: hex7seg = 8'b01001001;
                4'h6: hex7seg = 8'b01000001;
                4'h7: hex7seg = 8'b00011111;

                4'h8: hex7seg = 8'b00000001;
                4'h9: hex7seg = 8'b00001001;
                4'hA: hex7seg = 8'b00010001;
                4'hB: hex7seg = 8'b11000001;

                4'hC: hex7seg = 8'b01100011;
                4'hD: hex7seg = 8'b10000101;
                4'hE: hex7seg = 8'b01100001;
                4'hF: hex7seg = 8'b01110001;

                default: hex7seg = 8'b11111111;

            endcase
        end

    endfunction

    // =====================================
    // Display selected register
    // seg0 = lowest hexadecimal digit
    // seg7 = highest hexadecimal digit
    // =====================================
    assign seg0 = hex7seg(selected_reg[3:0]);
    assign seg1 = hex7seg(selected_reg[7:4]);
    assign seg2 = hex7seg(selected_reg[11:8]);
    assign seg3 = hex7seg(selected_reg[15:12]);

    assign seg4 = hex7seg(selected_reg[19:16]);
    assign seg5 = hex7seg(selected_reg[23:20]);
    assign seg6 = hex7seg(selected_reg[27:24]);
    assign seg7 = hex7seg(selected_reg[31:28]);

endmodule

