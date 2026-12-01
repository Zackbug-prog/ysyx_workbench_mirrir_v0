
module stopwatch (
    input wire clk,

    // 秒表控制
    input wire start,
    input wire pause,
    input wire clear,

    // 秒表运行状态
    output reg running,

    // 分钟
    output reg [3:0] min_ones,
    output reg [3:0] min_tens,

    // 秒钟
    output reg [3:0] sec_ones,
    output reg [3:0] sec_tens,

    // 百分之一秒
    output reg [3:0] cs_ones,
    output reg [3:0] cs_tens
);

    // 1000Hz系统时钟，每10个周期计数一次
    reg [3:0] divider_count;

    // 初始化
    initial begin
        divider_count = 4'd0;

        running = 1'b0;

        min_ones = 4'd0;
        min_tens = 4'd0;

        sec_ones = 4'd0;
        sec_tens = 4'd0;

        cs_ones = 4'd0;
        cs_tens = 4'd0;
    end

    always @(posedge clk) begin

        // 清零优先级最高
        if (clear) begin

            divider_count <= 4'd0;

            running <= 1'b0;

            min_ones <= 4'd0;
            min_tens <= 4'd0;

            sec_ones <= 4'd0;
            sec_tens <= 4'd0;

            cs_ones <= 4'd0;
            cs_tens <= 4'd0;

        end

        else begin

            // 暂停优先于启动
            if (pause)
                running <= 1'b0;

            else if (start)
                running <= 1'b1;

            // 只有运行状态才计数
            if (running && !pause) begin

                // 每10个系统时钟周期产生一次计数
                if (divider_count == 4'd9) begin

                    divider_count <= 4'd0;

                    // 百分之一秒个位
                    if (cs_ones == 4'd9) begin

                        cs_ones <= 4'd0;

                        // 百分之一秒十位
                        if (cs_tens == 4'd9) begin

                            cs_tens <= 4'd0;

                            // 秒个位
                            if (sec_ones == 4'd9) begin

                                sec_ones <= 4'd0;

                                // 秒十位
                                if (sec_tens == 4'd5) begin

                                    sec_tens <= 4'd0;

                                    // 分钟个位
                                    if (min_ones == 4'd9) begin

                                        min_ones <= 4'd0;

                                        // 分钟十位
                                        if (min_tens == 4'd9)
                                            min_tens <= 4'd0;
                                        else
                                            min_tens <= min_tens + 1'b1;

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
                        else begin

                            cs_tens <= cs_tens + 1'b1;

                        end

                    end
                    else begin

                        cs_ones <= cs_ones + 1'b1;

                    end

                end
                else begin

                    divider_count <= divider_count + 1'b1;

                end

            end

        end

    end

endmodule

