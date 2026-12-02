
module top (
    input  wire        clk,
    input  wire [15:0] sw,

    input  wire        ps2_clk,
    input  wire        ps2_data,

    output wire [15:0] ledr,

    output wire [7:0] seg0,
    output wire [7:0] seg1,
    output wire [7:0] seg2,
    output wire [7:0] seg3,
    output wire [7:0] seg4,
    output wire [7:0] seg5
);

    // =====================================================
    // 1. 复位信号
    // =====================================================

    // SW0作为高电平复位
    wire rst;
    assign rst = sw[0];


    // =====================================================
    // 2. PS/2接收模块信号
    // =====================================================

    wire [7:0] scan_code;
    wire valid;


    // =====================================================
    // 3. 键盘控制器信号
    // =====================================================

    wire [7:0] current_scan;
    wire [7:0] current_ascii;
    wire [7:0] key_count;

    wire display_enable;

    // Shift和Ctrl状态
    wire left_shift;
    wire right_shift;
    wire left_ctrl;
    wire right_ctrl;


    // =====================================================
    // 4. 数码管译码信号
    // =====================================================

    wire [7:0] hex_seg0;
    wire [7:0] hex_seg1;
    wire [7:0] hex_seg2;
    wire [7:0] hex_seg3;
    wire [7:0] hex_seg4;
    wire [7:0] hex_seg5;


    // =====================================================
    // 5. PS/2接收模块
    // =====================================================

    ps2_receiver u_receiver (
        .clk(clk),
        .rst(rst),

        .ps2_clk(ps2_clk),
        .ps2_data(ps2_data),

        .scan_code(scan_code),
        .valid(valid)
    );


    // =====================================================
    // 6. 键盘控制器
    // =====================================================

    keyboard_controller u_controller (
        .clk(clk),
        .rst(rst),

        .scan_code(scan_code),
        .valid(valid),

        .current_scan(current_scan),
        .current_ascii(current_ascii),
        .key_count(key_count),
        .display_enable(display_enable),

        .left_shift(left_shift),
        .right_shift(right_shift),
        .left_ctrl(left_ctrl),
        .right_ctrl(right_ctrl)
    );


    // =====================================================
    // 7. 六位数码管译码
    // =====================================================

    // HEX0：扫描码低四位
    hex7seg u_hex0 (
        .hex(current_scan[3:0]),
        .seg(hex_seg0)
    );

    // HEX1：扫描码高四位
    hex7seg u_hex1 (
        .hex(current_scan[7:4]),
        .seg(hex_seg1)
    );

    // HEX2：ASCII低四位
    hex7seg u_hex2 (
        .hex(current_ascii[3:0]),
        .seg(hex_seg2)
    );

    // HEX3：ASCII高四位
    hex7seg u_hex3 (
        .hex(current_ascii[7:4]),
        .seg(hex_seg3)
    );

    // HEX4：按键次数低四位
    hex7seg u_hex4 (
        .hex(key_count[3:0]),
        .seg(hex_seg4)
    );

    // HEX5：按键次数高四位
    hex7seg u_hex5 (
        .hex(key_count[7:4]),
        .seg(hex_seg5)
    );


    // =====================================================
    // 8. 数码管输出
    // =====================================================

    // 按键次数始终显示
    assign seg5 = hex_seg5;
    assign seg4 = hex_seg4;

    // 当前按键松开时，低四位熄灭
    assign seg3 = display_enable ? hex_seg3 : 8'hFF;
    assign seg2 = display_enable ? hex_seg2 : 8'hFF;
    assign seg1 = display_enable ? hex_seg1 : 8'hFF;
    assign seg0 = display_enable ? hex_seg0 : 8'hFF;


    // =====================================================
    // 9. LED状态指示
    // =====================================================

    // LED0：左Shift
    // LED1：右Shift
    // LED2：左Ctrl
    // LED3：右Ctrl
    // LED[11:4]：按键次数
    // LED[15:12]：保留

    assign ledr = {
        4'b0000,
        key_count,
        right_ctrl,
        left_ctrl,
        right_shift,
        left_shift
    };

endmodule

