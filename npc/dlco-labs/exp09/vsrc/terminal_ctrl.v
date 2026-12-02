
module terminal_ctrl (
    input wire clk,
    input wire rst,

    // UART 接收
    input wire [7:0] rx_data,
    input wire rx_valid,

    // UART 发送
    input wire tx_busy,
    output reg [7:0] tx_data,
    output reg tx_start,

    // 图灵机纸带加载
    output wire tm_load_en,
    output wire [5:0] tm_load_addr,
    output wire [7:0] tm_load_data,

    // 图灵机控制
    output reg tm_start,
    input wire tm_busy,
    input wire tm_done,

    // 图灵机纸带读取
    output wire [5:0] tm_read_addr,
    input wire [7:0] tm_read_data
);

    // =================================
    // 状态定义
    // =================================

    localparam CAPTURE       = 5'd0;
    localparam TX_HIGH       = 5'd1;
    localparam TX_LOW        = 5'd2;

    localparam ENTER_LF      = 5'd3;
    localparam LOAD_TAPE     = 5'd4;
    localparam START_TM      = 5'd5;
    localparam WAIT_TM_START = 5'd6;
    localparam WAIT_TM_DONE  = 5'd7;

    localparam SEND_PREFIX   = 5'd8;
    localparam PREFIX_NEXT   = 5'd9;

    localparam SEND_RESULT   = 5'd10;
    localparam RESULT_NEXT   = 5'd11;

    localparam SEND_CR       = 5'd12;
    localparam SEND_LF       = 5'd13;

    reg [4:0] state;
    reg [4:0] after_tx;

    // =================================
    // 输入缓冲区
    // =================================

    reg [7:0] input_buf [0:63];

    reg [5:0] input_len;
    reg [5:0] load_idx;
    reg [5:0] output_idx;

    reg [3:0] prefix_idx;

    // =================================
    // 图灵机接口
    // =================================

    assign tm_load_en = (state == LOAD_TAPE);

    assign tm_load_addr = load_idx;

    assign tm_load_data =
        (load_idx < input_len) ?
        input_buf[load_idx] : 8'h20;

    assign tm_read_addr = output_idx;

    // =================================
    // Result 前缀字符
    // =================================

    reg [7:0] prefix_char;

    always @(*) begin
        case (prefix_idx)
            0: prefix_char = "R";
            1: prefix_char = "e";
            2: prefix_char = "s";
            3: prefix_char = "u";
            4: prefix_char = "l";
            5: prefix_char = "t";
            6: prefix_char = ":";
            7: prefix_char = " ";
            default: prefix_char = " ";
        endcase
    end

    // =================================
    // 主状态机
    // =================================

    always @(posedge clk) begin

        if (rst) begin

            state <= CAPTURE;
            after_tx <= CAPTURE;

            input_len <= 0;
            load_idx <= 0;
            output_idx <= 0;
            prefix_idx <= 0;

            tx_data <= 0;
            tx_start <= 0;
            tm_start <= 0;

        end

        else begin

            // 默认单周期脉冲
            tx_start <= 0;
            tm_start <= 0;

            case (state)

                // =========================
                // 1. 接收用户输入
                // =========================

                CAPTURE: begin

                    if (rx_valid) begin

                        // Enter: CR 或 LF
                        if (rx_data == 8'h0D ||
                            rx_data == 8'h0A) begin

                            if (input_len != 0) begin

                                // 先发送回车
                                tx_data <= 8'h0D;
                                after_tx <= ENTER_LF;
                                state <= TX_HIGH;

                            end

                        end

                        // 输入数字 0 或 1
                        else if (
                            (rx_data == 8'h30 ||
                             rx_data == 8'h31) &&
                            input_len < 6'd63
                        ) begin

                            // 保存输入
                            input_buf[input_len] <= rx_data;
                            input_len <= input_len + 1'b1;

                            // 立即回显
                            tx_data <= rx_data;
                            after_tx <= CAPTURE;
                            state <= TX_HIGH;

                        end

                        // Backspace
                        else if (
                            rx_data == 8'h08 ||
                            rx_data == 8'h7F
                        ) begin

                            if (input_len != 0) begin

                                input_len <= input_len - 1'b1;

                                // NVBoard Terminal 删除字符
                                tx_data <= 8'h08;
                                after_tx <= CAPTURE;
                                state <= TX_HIGH;

                            end

                        end

                    end

                end

                // =========================
                // 2. 等待 UART 开始发送
                // =========================

                TX_HIGH: begin

                    tx_start <= 1'b1;
                    state <= TX_LOW;

                end

                // =========================
                // 3. 等待 UART 发送完成
                // =========================

                TX_LOW: begin

                    if (tx_busy) begin
                        // 已经开始发送
                    end
                    else begin

                        // 发送完成，进入下一状态
                        state <= after_tx;

                    end

                end

                // =========================
                // 4. Enter 后发送 LF
                // =========================

                ENTER_LF: begin

                    if (!tx_busy) begin

                        tx_data <= 8'h0A;
                        after_tx <= LOAD_TAPE;
                        state <= TX_HIGH;

                    end

                end

                // =========================
                // 5. 加载纸带
                // =========================

                LOAD_TAPE: begin

                    // 每个时钟周期写入一个纸带单元
                    if (load_idx == input_len) begin
                        state <= START_TM;
                    end
                    else begin
                        load_idx <= load_idx + 1'b1;
                    end

                end

                // =========================
                // 6. 启动图灵机
                // =========================

                START_TM: begin

                    tm_start <= 1'b1;
                    state <= WAIT_TM_START;

                end

                // =========================
                // 7. 等待图灵机开始
                // =========================

                WAIT_TM_START: begin

                    if (tm_busy)
                        state <= WAIT_TM_DONE;

                end

                // =========================
                // 8. 等待图灵机结束
                // =========================

                WAIT_TM_DONE: begin

                    if (tm_done) begin

                        prefix_idx <= 0;
                        state <= SEND_PREFIX;

                    end

                end

                // =========================
                // 9. 输出 Result:
                // =========================

                SEND_PREFIX: begin

                    if (!tx_busy) begin

                        tx_data <= prefix_char;
                        after_tx <= PREFIX_NEXT;
                        state <= TX_HIGH;

                    end

                end

                PREFIX_NEXT: begin

                    if (prefix_idx == 7) begin

                        output_idx <= 0;
                        state <= SEND_RESULT;

                    end
                    else begin

                        prefix_idx <= prefix_idx + 1'b1;
                        state <= SEND_PREFIX;

                    end

                end

                // =========================
                // 10. 输出图灵机结果
                // =========================

                SEND_RESULT: begin

                    if (tm_read_data == 8'h30 ||
                        tm_read_data == 8'h31) begin

                        if (!tx_busy) begin

                            tx_data <= tm_read_data;
                            after_tx <= RESULT_NEXT;
                            state <= TX_HIGH;

                        end

                    end
                    else begin

                        state <= SEND_CR;

                    end

                end

                RESULT_NEXT: begin

                    if (output_idx == 6'd63) begin
                        state <= SEND_CR;
                    end
                    else begin
                        output_idx <= output_idx + 1'b1;
                        state <= SEND_RESULT;
                    end

                end

                // =========================
                // 11. 结果换行 CR
                // =========================

                SEND_CR: begin

                    if (!tx_busy) begin

                        tx_data <= 8'h0D;
                        after_tx <= SEND_LF;
                        state <= TX_HIGH;

                    end

                end

                // =========================
                // 12. 结果换行 LF
                // =========================

                SEND_LF: begin

                    if (!tx_busy) begin

                        tx_data <= 8'h0A;
                        after_tx <= CAPTURE;
                        state <= TX_HIGH;

                        // 准备下一次输入
                        input_len <= 0;
                        load_idx <= 0;
                        output_idx <= 0;
                        prefix_idx <= 0;

                    end

                end

                default: begin
                    state <= CAPTURE;
                end

            endcase

        end

    end

endmodule

