
module top (
    input wire clk,
    input wire uart_rx,
    output wire uart_tx
);

    // 这里使用启动复位计数器，保证所有模块
    // 在正常工作之前至少经历一次复位。
    reg [4:0] reset_cnt = 5'd0;

    always @(posedge clk) begin
        if (reset_cnt != 5'd31)
            reset_cnt <= reset_cnt + 1'b1;
    end

    wire rst = (reset_cnt != 5'd31);

    wire [7:0] rx_data;
    wire rx_valid;

    wire [7:0] tx_data;
    wire tx_start;
    wire tx_busy;

    wire tm_load_en;
    wire [5:0] tm_load_addr;
    wire [7:0] tm_load_data;

    wire tm_start;
    wire tm_busy;
    wire tm_done;

    wire [5:0] tm_read_addr;
    wire [7:0] tm_read_data;
    wire [5:0] tm_head_pos;

    uart_rx u_rx (
        .clk(clk),
        .rst(rst),
        .rx(uart_rx),
        .rx_data(rx_data),
        .rx_valid(rx_valid)
    );

    uart_tx u_tx (
        .clk(clk),
        .rst(rst),
        .tx_data(tx_data),
        .tx_start(tx_start),
        .tx(uart_tx),
        .tx_busy(tx_busy)
    );

    terminal_ctrl u_terminal_ctrl (
        .clk(clk),
        .rst(rst),

        .rx_data(rx_data),
        .rx_valid(rx_valid),

        .tx_busy(tx_busy),
        .tx_data(tx_data),
        .tx_start(tx_start),

        .tm_load_en(tm_load_en),
        .tm_load_addr(tm_load_addr),
        .tm_load_data(tm_load_data),

        .tm_start(tm_start),
        .tm_busy(tm_busy),
        .tm_done(tm_done),

        .tm_read_addr(tm_read_addr),
        .tm_read_data(tm_read_data)
    );

    turing_machine u_tm (
        .clk(clk),
        .rst(rst),

        .load_en(tm_load_en),
        .load_addr(tm_load_addr),
        .load_data(tm_load_data),

        .start(tm_start),

        .busy(tm_busy),
        .done(tm_done),

        .read_addr(tm_read_addr),
        .read_data(tm_read_data),

        .head_pos(tm_head_pos)
    );

endmodule

