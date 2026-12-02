module uart_tx (
    input wire clk,
    input wire rst,

    input wire [7:0] tx_data,
    input wire tx_start,

    output reg tx,
    output reg tx_busy
);

    localparam IDLE  = 2'd0;
    localparam START = 2'd1;
    localparam DATA  = 2'd2;
    localparam STOP  = 2'd3;

    reg [1:0] state;

    reg [3:0] baud_cnt;
    reg [2:0] bit_idx;

    reg [7:0] data_buf;

    always @(posedge clk) begin
        if (rst) begin
            state    <= IDLE;
            tx       <= 1'b1;
            tx_busy  <= 1'b0;
            baud_cnt <= 4'd0;
            bit_idx  <= 3'd0;
            data_buf <= 8'd0;
        end
        else begin
            case (state)

                IDLE: begin
                    tx <= 1'b1;
                    tx_busy <= 1'b0;

                    if (tx_start) begin
                        data_buf <= tx_data;
                        baud_cnt <= 4'd15;
                        tx <= 1'b0;
                        tx_busy <= 1'b1;
                        state <= START;
                    end
                end

                START: begin
                    if (baud_cnt == 0) begin
                        tx <= data_buf[0];
                        data_buf <= data_buf >> 1;
                        bit_idx <= 3'd0;
                        baud_cnt <= 4'd15;
                        state <= DATA;
                    end
                    else begin
                        baud_cnt <= baud_cnt - 1'b1;
                    end
                end

                DATA: begin
                    if (baud_cnt == 0) begin
                        baud_cnt <= 4'd15;

                        if (bit_idx == 3'd7) begin
                            tx <= 1'b1;
                            state <= STOP;
                        end
                        else begin
                            tx <= data_buf[0];
                            data_buf <= data_buf >> 1;
                            bit_idx <= bit_idx + 1'b1;
                        end
                    end
                    else begin
                        baud_cnt <= baud_cnt - 1'b1;
                    end
                end

                STOP: begin
                    if (baud_cnt == 0) begin
                        tx <= 1'b1;
                        tx_busy <= 1'b0;
                        state <= IDLE;
                    end
                    else begin
                        baud_cnt <= baud_cnt - 1'b1;
                    end
                end

                default: begin
                    state <= IDLE;
                    tx <= 1'b1;
                end

            endcase
        end
    end

endmodule

