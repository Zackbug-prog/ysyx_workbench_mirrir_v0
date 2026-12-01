
module lfsr (
    input wire clk,
    input wire reset,
    input wire step,
    output reg [7:0] q
);

    // 保存上一次 step 的状态
    reg step_d;

    // 反馈位
    wire feedback;

    assign feedback = q[4] ^ q[3] ^ q[2] ^ q[0];

    always @(posedge clk) begin

        if (reset) begin
            q <= 8'b00000001;
            step_d <= 1'b0;
        end

        else begin

            // 记录当前 step 状态
            step_d <= step;

            // 检测 step 上升沿
            if (step && !step_d) begin

                // 防止全零状态锁死
                if (q == 8'b00000000) begin
                    q <= 8'b00000001;
                end

                else begin
                    // 右移一位，反馈位从左侧输入
                    q <= {feedback, q[7:1]};
                end

            end

        end

    end

endmodule

