module shift_register (
    input wire clk,
    input wire reset,
    input wire step,
    input wire [2:0] mode,
    input wire [7:0] parallel_in,
    input wire serial_in,
    output reg [7:0] q
);

    // 保存上一个时钟周期的 step 状态
    reg step_d;

    always @(posedge clk) begin

        // 高电平复位
        if (reset) begin
            q <= 8'b00000000;
            step_d <= 1'b0;
        end

        else begin

            // 记录当前 step 状态
            step_d <= step;

            // 只检测 step 的上升沿
            if (step && !step_d) begin

                case (mode)

                    // 000：清零
                    3'b000:
                        q <= 8'b00000000;

                    // 001：并行置数
                    3'b001:
                        q <= parallel_in;

                    // 010：逻辑右移
                    3'b010:
                        q <= {1'b0, q[7:1]};

                    // 011：逻辑左移
                    3'b011:
                        q <= {q[6:0], 1'b0};

                    // 100：算术右移
                    3'b100:
                        q <= {q[7], q[7:1]};

                    // 101：串行输入
                    3'b101:
                        q <= {serial_in, q[7:1]};

                    // 110：循环右移
                    3'b110:
                        q <= {q[0], q[7:1]};

                    // 111：循环左移
                    3'b111:
                        q <= {q[6:0], q[7]};

                    default:
                        q <= 8'b00000000;

                endcase

            end

        end

    end

endmodule
