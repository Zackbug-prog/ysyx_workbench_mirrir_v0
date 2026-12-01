module vminus3 (
    input  wire       clk,
    input  wire       en,
    output reg  [2:0] out_q
);

    // 仿真初始化，避免出现XXXX
    initial begin
        out_q = 3'b000;
    end

    // 时钟上升沿触发
    always @(posedge clk) begin
        if (en)
            out_q <= out_q - 1'b1;
        else
            out_q <= 3'b000;
    end

endmodule

