module clock_divider #(
    parameter integer HALF_PERIOD = 25000000
)(
    input  wire clk,
    output reg  clk_1s
);

    // 25位分频计数器
    reg [24:0] count_clk;

    // 初始化
    initial begin
        count_clk = 25'd0;
        clk_1s = 1'b0;
    end

    // 输入时钟上升沿触发
    always @(posedge clk) begin

        if (count_clk == HALF_PERIOD[24:0] - 1) begin

            // 计数器清零
            count_clk <= 25'd0;

            // 输出时钟翻转
            clk_1s <= ~clk_1s;

        end
        else begin

            // 继续计数
            count_clk <= count_clk + 1'b1;

        end
    end

endmodule

