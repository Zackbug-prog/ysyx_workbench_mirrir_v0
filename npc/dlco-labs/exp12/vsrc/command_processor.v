module command_processor #(
    parameter integer CLK_HZ = 50000000
)(
    input  wire       clk,
    input  wire       rst,

    input  wire       cmd_ready,
    input  wire [6:0] cmd_len,
    output reg  [6:0] cmd_rd_addr,
    input  wire [7:0] cmd_rd_data,
    output reg        cmd_consume,

    output wire       print_valid,
    output wire [7:0] print_data,
    input  wire       print_ready
);

    localparam [2:0] S_IDLE  = 3'd0;
    localparam [2:0] S_FETCH = 3'd1;
    localparam [2:0] S_DECODE= 3'd2;
    localparam [2:0] S_CALC  = 3'd3;
    localparam [2:0] S_SEND  = 3'd4;

    reg [2:0] state;
    reg [7:0] command [0:69];
    reg [7:0] output_buf [0:31];
    reg [7:0] digit_buf [0:9];
    reg [6:0] fetch_index;
    reg [5:0] output_len;
    reg [5:0] output_index;

    reg [31:0] uptime_seconds;
    reg [25:0] tick_count;

    reg [5:0] fib_target;
    reg [5:0] fib_count;
    reg [31:0] fib_a;
    reg [31:0] fib_b;
    reg [31:0] fib_temp;

    integer i;
    integer j;
    integer parse_value;
    integer digit_count;
    integer temp_value;
    integer hours_value;
    integer minutes_value;
    integer seconds_value;

    function [7:0] digit_ascii;
        input integer value;
        begin
            digit_ascii = 8'd48 + {4'd0, value[3:0]};
        end
    endfunction

    assign print_valid = (state == S_SEND) && (output_index < output_len);
    assign print_data  = output_buf[output_index[4:0]];

    // 50 MHz free-running uptime counter. It is reset only by rst.
    always @(posedge clk) begin
        if (rst) begin
            tick_count      <= 26'd0;
            uptime_seconds  <= 32'd0;
        end else if (tick_count == 26'd49_999_999) begin
            tick_count     <= 26'd0;
            uptime_seconds <= uptime_seconds + 1'b1;
        end else begin
            tick_count <= tick_count + 1'b1;
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            state        <= S_IDLE;
            cmd_rd_addr  <= 7'd0;
            cmd_consume  <= 1'b0;
            fetch_index  <= 7'd0;
            output_len   <= 6'd0;
            output_index <= 6'd0;
            fib_target   <= 6'd0;
            fib_count    <= 6'd0;
            fib_a        <= 32'd0;
            fib_b        <= 32'd1;
            fib_temp     <= 32'd0;
            for (i = 0; i < 70; i = i + 1)
                command[i] <= 8'd0;
            for (i = 0; i < 32; i = i + 1)
                output_buf[i] <= 8'd0;
            for (i = 0; i < 10; i = i + 1)
                digit_buf[i] <= 8'd0;
        end else begin
            cmd_consume <= 1'b0;

            case (state)
                S_IDLE: begin
                    if (cmd_ready) begin
                        fetch_index <= 7'd0;
                        cmd_rd_addr <= 7'd0;
                        state <= S_FETCH;
                    end
                end

                // cmd_rd_data is asynchronous; one byte is sampled per cycle.
                S_FETCH: begin
                    if (fetch_index < cmd_len) begin
                        command[fetch_index] <= cmd_rd_data;
                        fetch_index <= fetch_index + 1'b1;
                        cmd_rd_addr <= fetch_index + 1'b1;
                    end else begin
                        state <= S_DECODE;
                    end
                end

                S_DECODE: begin
                    output_index <= 6'd0;

                    // hello
                    if ((cmd_len == 7'd5) &&
                        (command[0] == "h") && (command[1] == "e") &&
                        (command[2] == "l") && (command[3] == "l") &&
                        (command[4] == "o")) begin
                        output_buf[0]  <= "H";
                        output_buf[1]  <= "e";
                        output_buf[2]  <= "l";
                        output_buf[3]  <= "l";
                        output_buf[4]  <= "o";
                        output_buf[5]  <= " ";
                        output_buf[6]  <= "W";
                        output_buf[7]  <= "o";
                        output_buf[8]  <= "r";
                        output_buf[9]  <= "l";
                        output_buf[10] <= "d";
                        output_buf[11] <= "!";
                        output_buf[12] <= 8'h0D;
                        output_len <= 6'd13;
                        state <= S_SEND;
                    end
                    // time: uptime formatted as Uptime: HH:MM:SS
                    else if ((cmd_len == 7'd4) &&
                             (command[0] == "t") && (command[1] == "i") &&
                             (command[2] == "m") && (command[3] == "e")) begin
                        hours_value   = (uptime_seconds / 3600) % 100;
                        minutes_value = (uptime_seconds / 60) % 60;
                        seconds_value = uptime_seconds % 60;
                        output_buf[0]  <= "U";
                        output_buf[1]  <= "p";
                        output_buf[2]  <= "t";
                        output_buf[3]  <= "i";
                        output_buf[4]  <= "m";
                        output_buf[5]  <= "e";
                        output_buf[6]  <= ":";
                        output_buf[7]  <= " ";
                        output_buf[8]  <= digit_ascii(hours_value / 10);
                        output_buf[9]  <= digit_ascii(hours_value % 10);
                        output_buf[10] <= ":";
                        output_buf[11] <= digit_ascii(minutes_value / 10);
                        output_buf[12] <= digit_ascii(minutes_value % 10);
                        output_buf[13] <= ":";
                        output_buf[14] <= digit_ascii(seconds_value / 10);
                        output_buf[15] <= digit_ascii(seconds_value % 10);
                        output_buf[16] <= 8'h0D;
                        output_len <= 6'd17;
                        state <= S_SEND;
                    end
                    // fib N
                    else if ((cmd_len >= 7'd5) &&
                             (command[0] == "f") && (command[1] == "i") &&
                             (command[2] == "b") && (command[3] == " ")) begin
                        parse_value = 0;
                        digit_count = 0;
                        for (j = 4; j < 70; j = j + 1) begin
                            if (j < cmd_len) begin
                                if ((command[j] >= 8'h30) && (command[j] <= 8'h39)) begin
                                    parse_value = parse_value * 32'd10 + ({24'd0, command[j]} - 32'd48);
                                    digit_count = digit_count + 1;
                                end else begin
                                    digit_count = -100;
                                end
                            end
                        end
                        if ((digit_count > 0) && (digit_count < 3) &&
                            (parse_value <= 47)) begin
                            fib_target <= parse_value[5:0];
                            fib_count <= 6'd0;
                            fib_a <= 32'd0;
                            fib_b <= 32'd1;
                            state <= S_CALC;
                        end else begin
                            output_buf[0] <= "E";
                            output_buf[1] <= "r";
                            output_buf[2] <= "r";
                            output_buf[3] <= "o";
                            output_buf[4] <= "r";
                            output_buf[5] <= ":";
                            output_buf[6] <= " ";
                            output_buf[7] <= "f";
                            output_buf[8] <= "i";
                            output_buf[9] <= "b";
                            output_buf[10] <= " ";
                            output_buf[11] <= "0";
                            output_buf[12] <= "-";
                            output_buf[13] <= "4";
                            output_buf[14] <= "7";
                            output_buf[15] <= 8'h0D;
                            output_len <= 6'd16;
                            state <= S_SEND;
                        end
                    end
                    else begin
                        output_buf[0]  <= "U";
                        output_buf[1]  <= "n";
                        output_buf[2]  <= "k";
                        output_buf[3]  <= "n";
                        output_buf[4]  <= "o";
                        output_buf[5]  <= "w";
                        output_buf[6]  <= "n";
                        output_buf[7]  <= " ";
                        output_buf[8]  <= "C";
                        output_buf[9]  <= "o";
                        output_buf[10] <= "m";
                        output_buf[11] <= "m";
                        output_buf[12] <= "a";
                        output_buf[13] <= "n";
                        output_buf[14] <= "d";
                        output_buf[15] <= 8'h0D;
                        output_len <= 6'd16;
                        state <= S_SEND;
                    end
                end

                S_CALC: begin
                    if (fib_count < fib_target) begin
                        fib_temp <= fib_a + fib_b;
                        fib_a <= fib_b;
                        fib_b <= fib_a + fib_b;
                        fib_count <= fib_count + 1'b1;
                    end else begin
                        // Convert fib_a to decimal, least significant digit first.
                        temp_value = fib_a;
                        digit_count = 0;
                        if (temp_value == 0) begin
                            output_buf[0] <= "0";
                            output_buf[1] <= 8'h0D;
                            output_len <= 6'd2;
                        end else begin
                            while (temp_value > 0 && digit_count < 10) begin
                                digit_buf[digit_count] = digit_ascii(temp_value % 10);
                                temp_value = temp_value / 10;
                                digit_count = digit_count + 1;
                            end
                            for (j = 0; j < 10; j = j + 1) begin
                                if (j < digit_count)
                                    output_buf[j] <= digit_buf[digit_count - 1 - j];
                            end
                            output_buf[digit_count] <= 8'h0D;
                            output_len <= digit_count[5:0] + 6'd1;
                        end
                        output_index <= 6'd0;
                        state <= S_SEND;
                    end
                end

                S_SEND: begin
                    if (print_valid && print_ready) begin
                        if (output_index + 1'b1 >= output_len) begin
                            output_index <= 6'd0;
                            cmd_consume <= 1'b1;
                            state <= S_IDLE;
                        end else begin
                            output_index <= output_index + 1'b1;
                        end
                    end
                end

                default: state <= S_IDLE;
            endcase
        end
    end
endmodule

