
module top (
    input wire clk,
    input wire [15:0] sw,

    output wire [15:0] ledr,

    output wire [7:0] seg0,
    output wire [7:0] seg1,
    output wire [7:0] seg2,
    output wire [7:0] seg3,
    output wire [7:0] seg4,
    output wire [7:0] seg5,
    output wire [7:0] seg6,
    output wire [7:0] seg7
);

    // ========================================
    // 一、电子时钟分频
    // ========================================

    wire clk_1s;

    clock_divider #(
        .HALF_PERIOD(500)
    ) u_divider (
        .clk(clk),
        .clk_1s(clk_1s)
    );

    // ========================================
    // 二、电子时钟当前时间
    // ========================================

    wire [3:0] sec_ones;
    wire [3:0] sec_tens;

    wire [3:0] min_ones;
    wire [3:0] min_tens;

    wire [3:0] hour_ones;
    wire [3:0] hour_tens;

    clock_time u_clock_time (
        .clk(clk),
        .clk_1s(clk_1s),

        .run(sw[0]),
        .pause(sw[1]),
        .clear(sw[2]),

        .adjust(sw[5]),
        .select(sw[4:3]),

        .sec_ones(sec_ones),
        .sec_tens(sec_tens),

        .min_ones(min_ones),
        .min_tens(min_tens),

        .hour_ones(hour_ones),
        .hour_tens(hour_tens)
    );

    // ========================================
    // 三、闹铃模块
    // ========================================

    wire alarm_active;

    wire hour_configured;
    wire min_configured;
    wire sec_configured;

    wire [3:0] alarm_hour_ones;
    wire [3:0] alarm_hour_tens;
    wire [3:0] alarm_min_ones;
    wire [3:0] alarm_min_tens;

    alarm_controller u_alarm (
        .clk(clk),
        .clear(sw[2]),

        .alarm_enable(sw[6]),
        .dismiss(sw[7]),

        .set_pulse(sw[8]),
        .digit_sel(sw[10:9]),
        .digit_value(sw[14:11]),

        .hour_ones(hour_ones),
        .hour_tens(hour_tens),

        .min_ones(min_ones),
        .min_tens(min_tens),

        .sec_ones(sec_ones),
        .sec_tens(sec_tens),

        .alarm_active(alarm_active),

        .alarm_hour_ones(alarm_hour_ones),
        .alarm_hour_tens(alarm_hour_tens),
        .alarm_min_ones(alarm_min_ones),
        .alarm_min_tens(alarm_min_tens),

        .hour_configured(hour_configured),
        .min_configured(min_configured),
        .sec_configured(sec_configured)
    );

    // ========================================
    // 四、秒表模块
    // ========================================

    wire stopwatch_running;

    wire [3:0] sw_min_ones;
    wire [3:0] sw_min_tens;

    wire [3:0] sw_sec_ones;
    wire [3:0] sw_sec_tens;

    wire [3:0] sw_cs_ones;
    wire [3:0] sw_cs_tens;

    stopwatch u_stopwatch (
        .clk(clk),

        .start(sw[12]),
        .pause(sw[13]),
        .clear(sw[14]),

        .running(stopwatch_running),

        .min_ones(sw_min_ones),
        .min_tens(sw_min_tens),

        .sec_ones(sw_sec_ones),
        .sec_tens(sw_sec_tens),

        .cs_ones(sw_cs_ones),
        .cs_tens(sw_cs_tens)
    );

    // ========================================
    // 五、显示数据选择
    // ========================================

    // SW15=0：电子时钟
    // SW15=1：秒表

    wire [3:0] d0;
    wire [3:0] d1;
    wire [3:0] d2;
    wire [3:0] d3;
    wire [3:0] d4;
    wire [3:0] d5;

    // 最右侧：秒个位 / 百分之一秒个位
    assign d0 = sw[15] ? sw_cs_ones : sec_ones;

    // 秒十位 / 百分之一秒十位
    assign d1 = sw[15] ? sw_cs_tens : sec_tens;

    // 分个位 / 秒个位
    assign d2 = sw[15] ? sw_sec_ones : min_ones;

    // 分十位 / 秒十位
    assign d3 = sw[15] ? sw_sec_tens : min_tens;

    // 时个位 / 分钟个位
    assign d4 = sw[15] ? sw_min_ones : hour_ones;

    // 时十位 / 分钟十位
    assign d5 = sw[15] ? sw_min_tens : hour_tens;

    // ========================================
    // 六、BCD七段数码管译码
    // ========================================

    wire [6:0] h0;
    wire [6:0] h1;
    wire [6:0] h2;
    wire [6:0] h3;
    wire [6:0] h4;
    wire [6:0] h5;

    bcd7seg u_seg0 (
        .b(d0),
        .h(h0)
    );

    bcd7seg u_seg1 (
        .b(d1),
        .h(h1)
    );

    bcd7seg u_seg2 (
        .b(d2),
        .h(h2)
    );

    bcd7seg u_seg3 (
        .b(d3),
        .h(h3)
    );

    bcd7seg u_seg4 (
        .b(d4),
        .h(h4)
    );

    bcd7seg u_seg5 (
        .b(d5),
        .h(h5)
    );

    // ========================================
    // 七、数码管输出
    // ========================================

    // 保留原来的段码排列方式
    // h[0]~h[6]分别连接A~G
    // 最后一位为小数点DP

    assign seg0 = {
        h0[0], h0[1], h0[2],
        h0[3], h0[4], h0[5], h0[6], 1'b1
    };

    assign seg1 = {
        h1[0], h1[1], h1[2],
        h1[3], h1[4], h1[5], h1[6], 1'b1
    };

    assign seg2 = {
        h2[0], h2[1], h2[2],
        h2[3], h2[4], h2[5], h2[6], ~clk_1s
    };

    assign seg3 = {
        h3[0], h3[1], h3[2],
        h3[3], h3[4], h3[5], h3[6], 1'b1
    };

    assign seg4 = {
        h4[0], h4[1], h4[2],
        h4[3], h4[4], h4[5], h4[6], ~clk_1s
    };

    assign seg5 = {
        h5[0], h5[1], h5[2],
        h5[3], h5[4], h5[5], h5[6], 1'b1
    };

    // 最左边两位暂时熄灭
    assign seg6 = 8'hff;
    assign seg7 = 8'hff;

    // ========================================
    // 八、LED状态指示
    // ========================================

    wire alarm_led;

    assign alarm_led = alarm_active & clk_1s;

    assign ledr = {
        3'b000,             // LED15~LED13
        stopwatch_running, // LED12：秒表运行
        alarm_led,         // LED11：闹铃触发
        sec_configured,    // LED10：秒状态有效
        min_configured,    // LED9：分钟设置成功
        hour_configured,   // LED8：小时设置成功
        4'b0000,           // LED7~LED4
        clk_1s,            // LED3：1Hz时钟
        sw[2],             // LED2：清零
        sw[1],             // LED1：暂停
        sw[0]              // LED0：运行
    };

endmodule

