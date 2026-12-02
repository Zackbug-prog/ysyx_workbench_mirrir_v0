
module ps2_receiver (
    input  wire       clk,
    input  wire       rst,
    input  wire       ps2_clk,
    input  wire       ps2_data,

    output reg  [7:0] scan_code,
    output reg        valid
);

    // PS/2 时钟同步
    reg [2:0] ps2_clk_sync;
    reg [1:0] ps2_data_sync;

    wire ps2_falling;

    assign ps2_falling =
        (ps2_clk_sync[2:1] == 2'b10);

    // 接收状态
    reg [3:0] bit_count;
    reg [7:0] data_shift;
    reg       parity_bit;

    always @(posedge clk) begin
        if (rst) begin
            ps2_clk_sync  <= 3'b111;
            ps2_data_sync <= 2'b11;
        end
        else begin
            ps2_clk_sync <= {
                ps2_clk_sync[1:0], ps2_clk
            };

            ps2_data_sync <= {
                ps2_data_sync[0], ps2_data
            };
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            bit_count <= 0;
            data_shift <= 0;
            parity_bit <= 0;
            scan_code <= 0;
            valid <= 0;
        end
        else begin
            valid <= 0;

            if (ps2_falling) begin

                case (bit_count)

                    // 起始位
                    4'd0: begin
                        if (ps2_data_sync[1] == 1'b0)
                            bit_count <= 1;
                    end

                    // 8位数据，低位先接收
                    4'd1, 4'd2, 4'd3, 4'd4,
                    4'd5, 4'd6, 4'd7, 4'd8: begin

                        data_shift <= {
				ps2_data_sync[1],
				data_shift[7:1]
				};

                        bit_count <= bit_count + 1'b1;
                    end

                    // 奇校验位
                    4'd9: begin
                        parity_bit <= ps2_data_sync[1];
                        bit_count <= 10;
                    end

                    // 停止位及校验
                    4'd10: begin

                        if ((ps2_data_sync[1] == 1'b1) &&
                            ((^data_shift ^ parity_bit) == 1'b1)) begin

                            scan_code <= data_shift;
                            valid <= 1'b1;
                        end

                        bit_count <= 0;
                    end

                    default: begin
                        bit_count <= 0;
                    end

                endcase
            end
        end
    end

endmodule

