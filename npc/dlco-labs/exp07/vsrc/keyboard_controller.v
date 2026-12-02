
module keyboard_controller (
    input  wire       clk,
    input  wire       rst,

    input  wire [7:0] scan_code,
    input  wire       valid,

    output reg  [7:0] current_scan,
    output reg  [7:0] current_ascii,
    output reg  [7:0] key_count,
    output reg        display_enable,

    output reg        left_shift,
    output reg        right_shift,
    output reg        left_ctrl,
    output reg        right_ctrl
);

    reg break_pending;
    reg extended_pending;
    reg key_down;

    wire shift_active;

    wire [7:0] ascii;

    assign shift_active = left_shift | right_shift;

    // ASCII转换
    scan_to_ascii u_ascii (
        .scan(scan_code),
        .shift(shift_active),
        .ascii(ascii)
    );

    always @(posedge clk) begin

        if (rst) begin

            break_pending <= 0;
            extended_pending <= 0;
            key_down <= 0;

            left_shift <= 0;
            right_shift <= 0;
            left_ctrl <= 0;
            right_ctrl <= 0;

            current_scan <= 0;
            current_ascii <= 0;
            key_count <= 0;
            display_enable <= 0;

        end

        else if (valid) begin

            // E0：扩展扫描码前缀
            if (scan_code == 8'hE0) begin

                extended_pending <= 1'b1;

            end

            // F0：断码前缀
            else if (scan_code == 8'hF0) begin

                break_pending <= 1'b1;

            end

            else begin

                // -------------------------
                // 处理组合键
                // -------------------------

                if (!extended_pending) begin

                    case (scan_code)

                        // 左Shift
                        8'h12: begin
                            left_shift <= !break_pending;
                        end

                        // 右Shift
                        8'h59: begin
                            right_shift <= !break_pending;
                        end

                        // 左Ctrl
                        8'h14: begin
                            left_ctrl <= !break_pending;
                        end

                        default: begin

                            // 普通字符按键
                            if (ascii != 8'h00) begin

                                if (!break_pending) begin

                                    if (!key_down) begin

                                        key_down <= 1'b1;

                                        current_scan <= scan_code;
                                        current_ascii <= ascii;

                                        display_enable <= 1'b1;

                                        key_count <= key_count + 1'b1;

                                    end

                                end

                                else begin

                                    // 只释放当前显示的按键
                                    if (key_down &&
                                        scan_code == current_scan) begin

                                        key_down <= 1'b0;

                                        current_scan <= 0;
                                        current_ascii <= 0;

                                        display_enable <= 0;

                                    end

                                end

                            end

                        end

                    endcase

                end

                else begin

                    // E0 14：右Ctrl
                    if (scan_code == 8'h14) begin
                        right_ctrl <= !break_pending;
                    end

                end

                // 普通数据字节处理完毕
                break_pending <= 1'b0;
                extended_pending <= 1'b0;

            end

        end

    end

endmodule

