
module bcd_timer (
    input  wire       clk_1s,
    input  wire       start,
    input  wire       pause,
    input  wire       clear,

    output reg  [3:0] ones,
    output reg  [3:0] tens
);

    initial begin
        ones = 4'd0;
        tens = 4'd0;
    end

    always @(posedge clk_1s or posedge clear) begin

        if (clear) begin

            // 清零优先级最高
            ones <= 4'd0;
            tens <= 4'd0;

        end
        else if (start && !pause) begin

            // 个位到9
            if (ones == 4'd9) begin

                // 个位回到0
                ones <= 4'd0;

                // 十位增加
                if (tens == 4'd9)
                    tens <= 4'd0;
                else
                    tens <= tens + 1'b1;

            end
            else begin

                // 个位正常增加
                ones <= ones + 1'b1;

            end

        end

    end

endmodule

