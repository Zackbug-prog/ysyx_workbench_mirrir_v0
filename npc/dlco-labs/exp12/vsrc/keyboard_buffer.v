module keyboard_buffer (
    input wire clk,
    input wire rst,
    input wire [7:0] ascii_data,
    input wire ascii_valid,

    output reg vram_wr_en,
    output reg [11:0] vram_wr_addr,
    output reg [31:0] vram_wr_data,
    output wire [2:0] vram_wr_op,

    output wire [11:0] vram_rd_addr,
    input wire [7:0] vram_rd_data,

    output reg cmd_ready,
    output reg [6:0] cmd_len,
    input wire [6:0] cmd_rd_addr,
    output reg [7:0] cmd_rd_data,
    input wire cmd_consume,

    // Command processor character stream. 0x0D means newline.
    input wire print_valid,
    input wire [7:0] print_data,
    output wire print_ready,

    output wire busy
);
    localparam [6:0] COLS = 7'd70;
    localparam [4:0] LAST_ROW = 5'd29;
    localparam [4:0] SECOND_LAST_ROW = 5'd28;
    localparam [1:0] IDLE = 2'd0, COPY = 2'd1, BLANK = 2'd2;

    reg [1:0] state;
    reg [7:0] line_buf [0:69];
    reg [7:0] cmd_buf [0:69];
    reg [6:0] line_len;
    reg [6:0] cursor_x;
    reg [4:0] cursor_y;
    reg [4:0] scroll_row;
    reg [6:0] scroll_col;
    wire [6:0] prev_cursor_x = cursor_x - 7'd1;
    wire [4:0] copy_src_row = scroll_row + 5'd1;
    integer i;

    assign vram_wr_op = 3'b000; // SB
    assign busy = (state != IDLE);
    assign print_ready = (state == IDLE) && cmd_ready;

    always @(*) begin
        if (cmd_rd_addr < cmd_len)
            cmd_rd_data = cmd_buf[cmd_rd_addr];
        else
            cmd_rd_data = 8'h00;
    end

    assign vram_rd_addr = (state == COPY) ? {copy_src_row, scroll_col} : 12'd0;

    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            line_len <= 0;
            cmd_len <= 0;
            cmd_ready <= 0;
            cursor_x <= 0;
            cursor_y <= 0;
            scroll_row <= 0;
            scroll_col <= 0;
            vram_wr_en <= 0;
            vram_wr_addr <= 0;
            vram_wr_data <= 0;
            for (i = 0; i < 70; i = i + 1) begin
                line_buf[i] <= 0;
                cmd_buf[i] <= 0;
            end
        end else begin
            vram_wr_en <= 1'b0;

            if (cmd_consume)
                cmd_ready <= 1'b0;

            case (state)
                IDLE: begin
                    // Command output has priority over physical keyboard input.
                    if (print_valid && print_ready) begin
                        if (print_data == 8'h0D) begin
                            cursor_x <= 0;
                            if (cursor_y < LAST_ROW)
                                cursor_y <= cursor_y + 1'b1;
                            else begin
                                scroll_row <= 0;
                                scroll_col <= 0;
                                state <= COPY;
                            end
                        end else if ((print_data >= 8'h20) &&
                                     (print_data <= 8'h7E) &&
                                     (cursor_x < COLS)) begin
                            vram_wr_en <= 1'b1;
                            vram_wr_addr <= {cursor_y, cursor_x};
                            vram_wr_data <= {24'b0, print_data};
                            cursor_x <= cursor_x + 1'b1;
                        end
                    end else if (ascii_valid && !cmd_ready) begin
                        if (ascii_data == 8'h08) begin
                            if ((line_len > 0) && (cursor_x > 0)) begin
                                line_len <= line_len - 1'b1;
                                cursor_x <= prev_cursor_x;
                                line_buf[line_len - 1'b1] <= 0;
                                vram_wr_en <= 1'b1;
                                vram_wr_addr <= {cursor_y, prev_cursor_x};
                                vram_wr_data <= {24'b0, 8'h20};
                            end
                        end else if (ascii_data == 8'h0D) begin
                            for (i = 0; i < 70; i = i + 1)
                                cmd_buf[i] <= line_buf[i];
                            cmd_len <= line_len;
                            cmd_ready <= 1'b1;
                            line_len <= 0;
                            for (i = 0; i < 70; i = i + 1)
                                line_buf[i] <= 0;
                            cursor_x <= 0;
                            // The command processor emits the newline after its result.
                        end else if ((ascii_data >= 8'h20) &&
                                     (ascii_data <= 8'h7E) &&
                                     (line_len < COLS) && (cursor_x < COLS)) begin
                            line_buf[line_len] <= ascii_data;
                            line_len <= line_len + 1'b1;
                            vram_wr_en <= 1'b1;
                            vram_wr_addr <= {cursor_y, cursor_x};
                            vram_wr_data <= {24'b0, ascii_data};
                            cursor_x <= cursor_x + 1'b1;
                        end
                    end
                end

                COPY: begin
                    // Copy screen rows 1..29 upward into rows 0..28.
                    vram_wr_en <= 1'b1;
                    vram_wr_addr <= {scroll_row, scroll_col};
                    vram_wr_data <= {24'b0, vram_rd_data};
                    if (scroll_col == COLS - 1'b1) begin
                        scroll_col <= 0;
                        if (scroll_row == SECOND_LAST_ROW) begin
                            scroll_row <= 0;
                            state <= BLANK;
                        end else
                            scroll_row <= scroll_row + 1'b1;
                    end else
                        scroll_col <= scroll_col + 1'b1;
                end

                BLANK: begin
                    vram_wr_en <= 1'b1;
                    vram_wr_addr <= {LAST_ROW, scroll_col};
                    vram_wr_data <= {24'b0, 8'h20};
                    if (scroll_col == COLS - 1'b1) begin
                        scroll_col <= 0;
                        cursor_y <= LAST_ROW;
                        cursor_x <= 0;
                        state <= IDLE;
                    end else
                        scroll_col <= scroll_col + 1'b1;
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule

