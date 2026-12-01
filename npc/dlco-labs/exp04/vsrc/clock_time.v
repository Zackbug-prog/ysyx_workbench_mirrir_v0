
module clock_time (
    input wire clk,
    input wire clk_1s,

    input wire run,
    input wire pause,
    input wire clear,

    input wire adjust,
    input wire [1:0] select,

    output reg [3:0] sec_ones,
    output reg [3:0] sec_tens,

    output reg [3:0] min_ones,
    output reg [3:0] min_tens,

    output reg [3:0] hour_ones,
    output reg [3:0] hour_tens
);

    // 边沿检测寄存器
    reg adjust_d;
    reg clk_1s_d;

    // 初始化
    initial begin
        sec_ones  = 0;
        sec_tens  = 0;
        min_ones  = 0;
        min_tens  = 0;
        hour_ones = 0;
        hour_tens = 0;

        adjust_d = 0;
        clk_1s_d = 0;
    end

    // 所有时间寄存器统一使用系统时钟
    always @(posedge clk or posedge clear) begin

        if (clear) begin

            sec_ones  <= 0;
            sec_tens  <= 0;
            min_ones  <= 0;
            min_tens  <= 0;
            hour_ones <= 0;
            hour_tens <= 0;

            adjust_d <= 0;
            clk_1s_d <= 0;

        end
        else begin

            // 保存上一周期的输入状态
            adjust_d <= adjust;
            clk_1s_d <= clk_1s;

            // 手动调整优先于正常计时
            if (adjust && !adjust_d) begin

                case (select)

                    // 调整秒
                    2'b00: begin
                        if (sec_ones == 9) begin
                            sec_ones <= 0;

                            if (sec_tens == 5)
                                sec_tens <= 0;
                            else
                                sec_tens <= sec_tens + 1'b1;
                        end
                        else begin
                            sec_ones <= sec_ones + 1'b1;
                        end
                    end

                    // 调整分
                    2'b01: begin
                        if (min_ones == 9) begin
                            min_ones <= 0;

                            if (min_tens == 5)
                                min_tens <= 0;
                            else
                                min_tens <= min_tens + 1'b1;
                        end
                        else begin
                            min_ones <= min_ones + 1'b1;
                        end
                    end

                    // 调整时
                    2'b10: begin
                        if ({hour_tens, hour_ones} == 8'h23) begin
                            hour_tens <= 0;
                            hour_ones <= 0;
                        end
                        else if (hour_ones == 9) begin
                            hour_ones <= 0;
                            hour_tens <= hour_tens + 1'b1;
                        end
                        else begin
                            hour_ones <= hour_ones + 1'b1;
                        end
                    end

                    default: begin
                    end

                endcase

            end

            // 正常计时：检测1Hz信号上升沿
            else if (clk_1s && !clk_1s_d && run && !pause) begin

                // 秒个位
                if (sec_ones == 9) begin

                    sec_ones <= 0;

                    // 秒十位
                    if (sec_tens == 5) begin

                        sec_tens <= 0;

                        // 分个位
                        if (min_ones == 9) begin

                            min_ones <= 0;

                            // 分十位
                            if (min_tens == 5) begin

                                min_tens <= 0;

                                // 小时
                                if ({hour_tens, hour_ones} == 8'h23) begin
                                    hour_tens <= 0;
                                    hour_ones <= 0;
                                end
                                else if (hour_ones == 9) begin
                                    hour_ones <= 0;
                                    hour_tens <= hour_tens + 1'b1;
                                end
                                else begin
                                    hour_ones <= hour_ones + 1'b1;
                                end

                            end
                            else begin
                                min_tens <= min_tens + 1'b1;
                            end

                        end
                        else begin
                            min_ones <= min_ones + 1'b1;
                        end

                    end
                    else begin
                        sec_tens <= sec_tens + 1'b1;
                    end

                end
                else begin
                    sec_ones <= sec_ones + 1'b1;
                end

            end

        end
    end

endmodule

