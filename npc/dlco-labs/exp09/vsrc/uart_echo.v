
module uart_echo (
    input wire clk,
    input wire rst,

    input wire [7:0] rx_data,
    input wire rx_valid,

    input wire tx_busy,
    output reg [7:0] tx_data,
    output reg tx_start
);

    localparam IDLE      = 2'd0;
    localparam WAIT_BUSY = 2'd1;
    localparam WAIT_IDLE = 2'd2;

    reg [1:0] state;

    reg pending;
    reg [7:0] pending_data;

    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            pending <= 1'b0;
            pending_data <= 8'd0;
            tx_data <= 8'd0;
            tx_start <= 1'b0;
        end
        else begin
            tx_start <= 1'b0;

            // 接收字符，暂存等待发送
            if (rx_valid && !pending) begin
                pending_data <= rx_data;
                pending <= 1'b1;
            end

            case (state)

                IDLE: begin
                    if (pending && !tx_busy) begin
                        tx_data <= pending_data;
                        tx_start <= 1'b1;
                        pending <= 1'b0;
                        state <= WAIT_BUSY;
                    end
                end

                // 等待发送器真正开始发送
                WAIT_BUSY: begin
                    if (tx_busy)
                        state <= WAIT_IDLE;
                end

                // 等待发送器完成
                WAIT_IDLE: begin
                    if (!tx_busy)
                        state <= IDLE;
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule

