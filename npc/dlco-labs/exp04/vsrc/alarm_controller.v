
module alarm_controller (
    input wire clk,
    input wire clear,

    // 闹铃控制
    input wire alarm_enable,
    input wire set_pulse,
    input wire [1:0] digit_sel,
    input wire [3:0] digit_value,
    input wire dismiss,

    // 当前电子时钟时间
    input wire [3:0] hour_ones,
    input wire [3:0] hour_tens,
    input wire [3:0] min_ones,
    input wire [3:0] min_tens,
    input wire [3:0] sec_ones,
    input wire [3:0] sec_tens,

    // 闹铃状态
    output reg alarm_active,

    // 保存的闹铃时间
    output reg [3:0] alarm_hour_ones,
    output reg [3:0] alarm_hour_tens,
    output reg [3:0] alarm_min_ones,
    output reg [3:0] alarm_min_tens,

    // 设置成功指示
    output wire hour_configured,
    output wire min_configured,
    output wire sec_configured
);

    // 保存上一次SW8的状态
    reg set_pulse_d;

    // 防止同一分钟重复触发
    reg alarm_fired;

    // 小时、分钟各自的两位设置标志
    reg hour_ones_set;
    reg hour_tens_set;

    reg min_ones_set;
    reg min_tens_set;

    // 两位都设置成功，对应LED点亮
    assign hour_configured =
        hour_ones_set && hour_tens_set;

    assign min_configured =
        min_ones_set && min_tens_set;

    assign sec_configured = 
	   hour_configured && min_configured;

    // 当前时间与闹铃时间比较
    wire time_match =
        (hour_ones == alarm_hour_ones) &&
        (hour_tens == alarm_hour_tens) &&
        (min_ones == alarm_min_ones) &&
        (min_tens == alarm_min_tens);

    // 判断秒数是否为00
    wire second_zero =
        (sec_ones == 4'd0) &&
        (sec_tens == 4'd0);

    // 初始化
    initial begin

        alarm_active = 1'b0;
        alarm_fired = 1'b0;
        set_pulse_d = 1'b0;

        alarm_hour_ones = 4'd0;
        alarm_hour_tens = 4'd0;

        alarm_min_ones = 4'd0;
        alarm_min_tens = 4'd0;

        hour_ones_set = 1'b0;
        hour_tens_set = 1'b0;

        min_ones_set = 1'b0;
        min_tens_set = 1'b0;

    end

    // 系统时钟驱动
    always @(posedge clk or posedge clear) begin

        if (clear) begin

            // 清除闹铃触发状态
            // 不删除已经设置的闹铃时间
            alarm_active <= 1'b0;
            alarm_fired <= 1'b0;

            set_pulse_d <= 1'b0;

        end

        else begin

            // 保存SW8上一周期状态
            set_pulse_d <= set_pulse;

            // SW8上升沿：设置一个数字
            if (set_pulse && !set_pulse_d) begin

                // 修改闹铃设置后，停止原来的响铃
                alarm_active <= 1'b0;
                alarm_fired <= 1'b0;

                case (digit_sel)

                    // 小时个位
                    2'b00: begin

                        if (digit_value <= 4'd9 &&
                            !((alarm_hour_tens == 4'd2) &&
                              (digit_value > 4'd3))) begin

                            alarm_hour_ones <= digit_value;
                            hour_ones_set <= 1'b1;

                        end
                        else begin

                            hour_ones_set <= 1'b0;

                        end

                    end

                    // 小时十位
                    2'b01: begin

                        if (digit_value <= 4'd2 &&
                            !((digit_value == 4'd2) &&
                              (alarm_hour_ones > 4'd3))) begin

                            alarm_hour_tens <= digit_value;
                            hour_tens_set <= 1'b1;

                        end
                        else begin

                            hour_tens_set <= 1'b0;

                        end

                    end

                    // 分钟个位
                    2'b10: begin

                        if (digit_value <= 4'd9) begin

                            alarm_min_ones <= digit_value;
                            min_ones_set <= 1'b1;

                        end
                        else begin

                            min_ones_set <= 1'b0;

                        end

                    end

                    // 分钟十位
                    2'b11: begin

                        if (digit_value <= 4'd5) begin

                            alarm_min_tens <= digit_value;
                            min_tens_set <= 1'b1;

                        end
                        else begin

                            min_tens_set <= 1'b0;

                        end

                    end

                endcase

            end

            // 闹铃关闭
            if (!alarm_enable) begin

                alarm_active <= 1'b0;
                alarm_fired <= 1'b0;

            end

            else begin

                // 时间离开闹铃分钟后，允许再次触发
                if (!time_match)
                    alarm_fired <= 1'b0;

                // 必须完成小时和分钟设置
                // 当前时间匹配，且秒数为00
                if (hour_configured &&
                    min_configured &&
                    time_match &&
                    second_zero &&
                    !alarm_fired) begin

                    alarm_active <= 1'b1;
                    alarm_fired <= 1'b1;

                end

                // 手动关闭闹铃
                if (dismiss)
                    alarm_active <= 1'b0;

            end

        end

    end

endmodule

