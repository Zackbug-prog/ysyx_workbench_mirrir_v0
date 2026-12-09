module top (
    input clk,
    input rst,
    input [4:0] btn,
    input [7:0] sw,
    input ps2_clk,
    input ps2_data,
    output [15:0] ledr,
    output [7:0] seg0,
    output [7:0] seg1,
    output [7:0] seg2,
    output [7:0] seg3,
    output [7:0] seg4,
    output [7:0] seg5,
    output [7:0] seg6,
    output [7:0] seg7,
    output VGA_HSYNC,
    output VGA_VSYNC,
    output VGA_BLANK_N,
    output [7:0] VGA_R,
    output [7:0] VGA_G,
    output [7:0] VGA_B
);
    wire cpu_reset = rst | btn[1];

    // CPU buses
    wire [31:0] imemaddr;
    reg  [31:0] imemdataout;
    wire imemclk;
    wire [31:0] dmemrdaddr, dmemwraddr;
    wire [31:0] dmemdataout, dmemdatain;
    wire dmemrdclk, dmemwrclk;
    wire dmemrden, dmemwren;
    wire [2:0] dmemop;
    wire [31:0] debug_pc;

    // PS/2 receiver and keyboard controller
    wire [7:0] scan_code;
    wire scan_valid;
    wire [7:0] ascii_data;
    wire ascii_valid;
    wire [7:0] current_scan, key_count;
    wire left_shift, right_shift, left_ctrl, right_ctrl, caps_lock;

    ps2_receiver u_ps2_receiver (
        .clk(clk), .rst(cpu_reset), .ps2_clk(ps2_clk), .ps2_data(ps2_data),
        .scan_code(scan_code), .valid(scan_valid)
    );

    keyboard_controller u_keyboard_controller (
        .clk(clk), .rst(cpu_reset), .scan_code(scan_code), .valid(scan_valid),
        .ascii_data(ascii_data), .ascii_valid(ascii_valid),
        .current_scan(current_scan), .key_count(key_count),
        .left_shift(left_shift), .right_shift(right_shift),
        .left_ctrl(left_ctrl), .right_ctrl(right_ctrl), .caps_lock(caps_lock)
    );

    // Keyboard buffer / terminal interface
    wire kb_vram_wr_en;
    wire [11:0] kb_vram_wr_addr;
    wire [31:0] kb_vram_wr_data;
    wire [2:0] kb_vram_wr_op;
    wire [11:0] kb_vram_rd_addr;
    wire [7:0] kb_vram_rd_data;
    wire cmd_ready;
    wire [6:0] cmd_len;
    wire [6:0] cmd_rd_addr;
    wire [7:0] cmd_rd_data;
    wire cmd_consume;
    wire kb_busy;
    wire print_valid;
    wire [7:0] print_data;
    wire print_ready;

    keyboard_buffer u_keyboard_buffer (
        .clk(clk), .rst(cpu_reset),
        .ascii_data(ascii_data), .ascii_valid(ascii_valid),
        .vram_wr_en(kb_vram_wr_en), .vram_wr_addr(kb_vram_wr_addr),
        .vram_wr_data(kb_vram_wr_data), .vram_wr_op(kb_vram_wr_op),
        .vram_rd_addr(kb_vram_rd_addr), .vram_rd_data(kb_vram_rd_data),
        .cmd_ready(cmd_ready), .cmd_len(cmd_len),
        .cmd_rd_addr(cmd_rd_addr), .cmd_rd_data(cmd_rd_data),
        .cmd_consume(cmd_consume),
        .print_valid(print_valid), .print_data(print_data), .print_ready(print_ready),
        .busy(kb_busy)
    );

    command_processor #(.CLK_HZ(50000000)) u_command_processor (
        .clk(clk), .rst(cpu_reset),
        .cmd_ready(cmd_ready), .cmd_len(cmd_len),
        .cmd_rd_addr(cmd_rd_addr), .cmd_rd_data(cmd_rd_data),
        .cmd_consume(cmd_consume),
        .print_valid(print_valid), .print_data(print_data), .print_ready(print_ready)
    );

    // Instruction memory: NOP-filled, so the keyboard/VGA terminal can run
    // without depending on build/simple.hex.
    reg [31:0] imem [0:32767];
    integer imem_i;
    initial begin
        for (imem_i = 0; imem_i < 32768; imem_i = imem_i + 1)
            imem[imem_i] = 32'h00000013;
        imemdataout = 32'h00000013;
        $display("Instruction memory initialized with NOP");
    end
    always @(negedge imemclk) begin
        if (imemaddr[31:17] == 0)
            imemdataout <= imem[imemaddr[16:2]];
        else
            imemdataout <= 32'h00000013;
    end

    cpu u_cpu (
        .clock(clk), .reset(cpu_reset),
        .imemaddr(imemaddr), .imemdataout(imemdataout), .imemclk(imemclk),
        .dmemrdaddr(dmemrdaddr), .dmemwraddr(dmemwraddr),
        .dmemdataout(dmemdataout), .dmemdatain(dmemdatain),
        .dmemrdclk(dmemrdclk), .dmemwrclk(dmemwrclk),
        .dmemrden(dmemrden), .dmemwren(dmemwren), .dmemop(dmemop),
        .debug_pc(debug_pc)
    );

    // MMIO: data RAM at 0x001xxxxx, VGA character RAM at 0x002xxxxx
    wire ram_read_sel  = (dmemrdaddr[31:20] == 12'h001);
    wire ram_write_sel = (dmemwraddr[31:20] == 12'h001);
    wire vga_write_sel = (dmemwraddr[31:12] == 20'h00200);
    wire ram_rden = dmemrden && ram_read_sel;
    wire ram_wren = dmemwren && ram_write_sel;
    wire vga_wren = dmemwren && vga_write_sel;
    wire [31:0] ram_rdata;

    dmem u_dmem (
        .rd_clk(dmemrdclk), .wr_clk(dmemwrclk),
        .rd_en(ram_rden), .wr_en(ram_wren),
        .rd_addr(dmemrdaddr[16:0]), .wr_addr(dmemwraddr[16:0]),
        .wdata(dmemdatain), .MemOP(dmemop), .rdata(ram_rdata)
    );
    assign dmemdataout = ram_read_sel ? ram_rdata : 32'b0;

    integer dmem_i;
    initial begin
        for (dmem_i = 0; dmem_i < 131072; dmem_i = dmem_i + 1)
            u_dmem.mem[dmem_i] = 8'h00;
        $display("Data memory initialized to zero");
    end

    assign ledr = debug_pc[15:0];

    wire [4:0] reg_select = sw[5:1];
    wire [31:0] selected_reg = (reg_select == 0) ? 32'b0 : u_cpu.u_regfile.regs[reg_select];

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

    assign seg0 = hex7seg(selected_reg[3:0]);
    assign seg1 = hex7seg(selected_reg[7:4]);
    assign seg2 = hex7seg(selected_reg[11:8]);
    assign seg3 = hex7seg(selected_reg[15:12]);
    assign seg4 = hex7seg(selected_reg[19:16]);
    assign seg5 = hex7seg(selected_reg[23:20]);
    assign seg6 = hex7seg(selected_reg[27:24]);
    assign seg7 = hex7seg(selected_reg[31:28]);

    // VGA timing and text rendering
    wire [9:0] vga_h_addr, vga_v_addr;
    wire vga_valid;
    wire vga_frame_tick;
    vga_ctrl u_vga_ctrl (
        .clk(clk), .rst(cpu_reset),
        .h_addr(vga_h_addr), .v_addr(vga_v_addr),
        .hsync(VGA_HSYNC), .vsync(VGA_VSYNC),
        .valid(vga_valid), .frame_tick(vga_frame_tick)
    );

    wire [11:0] vga_char_addr;
    wire [7:0] vga_char_code;
    wire [23:0] vga_text_rgb;

    // Keyboard/command writes take priority over CPU MMIO writes.
    wire vram_wr_en_mux = kb_vram_wr_en | vga_wren;
    wire [11:0] vram_wr_addr_mux = kb_vram_wr_en ? kb_vram_wr_addr : dmemwraddr[11:0];
    wire [31:0] vram_wr_data_mux = kb_vram_wr_en ? kb_vram_wr_data : dmemdatain;
    wire [2:0] vram_wr_op_mux = kb_vram_wr_en ? kb_vram_wr_op : dmemop;

    vga_vram u_vga_vram (
        .wr_clk(dmemwrclk), .wr_en(vram_wr_en_mux),
        .wr_addr(vram_wr_addr_mux), .wr_data(vram_wr_data_mux), .wr_op(vram_wr_op_mux),
        .rd_addr(vga_char_addr), .rd_data(vga_char_code),
        .rd2_addr(kb_vram_rd_addr), .rd2_data(kb_vram_rd_data)
    );

    vga_text u_vga_text (
        .h_addr(vga_h_addr), .v_addr(vga_v_addr), .valid(vga_valid),
        .char_addr(vga_char_addr), .char_code(vga_char_code), .rgb(vga_text_rgb)
    );

    assign VGA_R = vga_text_rgb[23:16];
    assign VGA_G = vga_text_rgb[15:8];
    assign VGA_B = vga_text_rgb[7:0];
    assign VGA_BLANK_N = vga_valid;
endmodule

