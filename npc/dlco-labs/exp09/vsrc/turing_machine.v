
module turing_machine (
    input wire clk,
    input wire rst,

    input wire load_en,
    input wire [5:0] load_addr,
    input wire [7:0] load_data,

    input wire start,

    output reg busy,
    output reg done,

    input wire [5:0] read_addr,
    output wire [7:0] read_data,

    output reg [5:0] head_pos
);

    localparam TAPE_SIZE = 64;

    localparam BLANK = 8'h20;
    localparam SYM_0 = 8'h30;
    localparam SYM_1 = 8'h31;

    localparam IDLE = 2'd0;
    localparam SCAN = 2'd1;
    localparam HALT = 2'd2;

    reg [1:0] state;

    reg [7:0] tape [0:63];

    integer i;

    // 纸带异步读取
    assign read_data = tape[read_addr];

    always @(posedge clk) begin

        if (rst) begin

            state <= IDLE;
            busy <= 1'b0;
            done <= 1'b0;
            head_pos <= 6'd0;

            for (i = 0; i < TAPE_SIZE; i = i + 1)
                tape[i] <= BLANK;

        end

        else begin

            case (state)

                IDLE: begin

                    busy <= 1'b0;

                    // 允许加载纸带
                    if (load_en)
                        tape[load_addr] <= load_data;

                    if (start) begin
                        head_pos <= 6'd0;
                        busy <= 1'b1;
                        done <= 1'b0;
                        state <= SCAN;
                    end

                end

                SCAN: begin

                    if (tape[head_pos] == BLANK) begin
                        state <= HALT;
                    end

                    else if (tape[head_pos] == SYM_0) begin

                        tape[head_pos] <= SYM_1;

                        if (head_pos == 6'd63) begin
                            state <= HALT;
                        end
                        else begin
                            head_pos <= head_pos + 1'b1;
                        end

                    end

                    else if (tape[head_pos] == SYM_1) begin

                        if (head_pos == 6'd63) begin
                            state <= HALT;
                        end
                        else begin
                            head_pos <= head_pos + 1'b1;
                        end

                    end

                    else begin
                        state <= HALT;
                    end

                end

                HALT: begin
                    busy <= 1'b0;
                    done <= 1'b1;
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                    busy <= 1'b0;
                    done <= 1'b0;
                end

            endcase

        end
    end

endmodule

