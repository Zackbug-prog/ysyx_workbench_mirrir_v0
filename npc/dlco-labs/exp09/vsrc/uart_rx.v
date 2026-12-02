module uart_rx (
    input wire clk,
    input wire rst,
    input wire rx,

    output reg [7:0] rx_data,
    output reg rx_valid
);

    localparam IDLE  = 2'd0;
    localparam START = 2'd1;
    localparam DATA  = 2'd2;
    localparam STOP  = 2'd3;

    localparam BAUD_DIV = 16;

    reg [1:0] state;
    reg [3:0] baud_cnt;
    reg [2:0] bit_idx;

    // 输入同步，降低异步输入带来的亚稳态风险
    reg rx_sync0;
    reg rx_sync1;

    always @(posedge clk) begin
        if (rst) begin
            rx_sync0 <= 1'b1;
            rx_sync1 <= 1'b1;
        end
        else begin
            rx_sync0 <= rx;
            rx_sync1 <= rx_sync0;
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            state    <= IDLE;
            baud_cnt <= 4'd0;
            bit_idx  <= 3'd0;
            rx_data  <= 8'd0;
            rx_valid <= 1'b0;
        end
        else begin
            rx_valid <= 1'b0;

            case (state)

                IDLE: begin
                    if (rx_sync1 == 1'b0) begin
                        baud_cnt <= 4'd7;
                        state <= START;
                    end
                end

                START: begin
                    if (baud_cnt == 0) begin
                        if (rx_sync1 == 1'b0) begin
                            baud_cnt <= 4'd15;
                            bit_idx <= 3'd0;
                            state <= DATA;
                        end
                        else begin
                            state <= IDLE;
                        end
                    end
                    else begin
                        baud_cnt <= baud_cnt - 1'b1;
                    end
                end

                DATA: begin
                    if (baud_cnt == 0) begin
                        rx_data[bit_idx] <= rx_sync1;
                        baud_cnt <= 4'd15;

                        if (bit_idx == 3'd7)
                            state <= STOP;
                        else
                            bit_idx <= bit_idx + 1'b1;
                    end
                    else begin
                        baud_cnt <= baud_cnt - 1'b1;
                    end
                end

                STOP: begin
                    if (baud_cnt == 0) begin
                        if (rx_sync1 == 1'b1)
                            rx_valid <= 1'b1;

                        state <= IDLE;
                    end
                    else begin
                        baud_cnt <= baud_cnt - 1'b1;
                    end
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule

