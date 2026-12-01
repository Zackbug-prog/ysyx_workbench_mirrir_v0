
module v_rams_8 (
    input        clk,
    input        we,
    input  [2:0] inaddr,
    input  [2:0] outaddr,
    input  [7:0] din,

    output reg  [7:0] dout0,
    output reg  [7:0] dout1,
    output wire [7:0] dout2
);

    // 8 个存储单元，每个存储单元 8 bit
    reg [7:0] ram [7:0];

    // 初始化 RAM
    initial begin
        ram[7] = 8'hF0;
        ram[6] = 8'h23;
        ram[5] = 8'h20;
        ram[4] = 8'h50;
        ram[3] = 8'h03;
        ram[2] = 8'h21;
        ram[1] = 8'h82;
        ram[0] = 8'h0D;
    end

    // 上升沿：写入 RAM，或者更新 dout0
    always @(posedge clk) begin
        if (we)
            ram[inaddr] <= din;
        else
            dout0 <= ram[outaddr];
    end

    // 下降沿：更新 dout1
    always @(negedge clk) begin
        if (!we)
            dout1 <= ram[outaddr];
    end

    // 异步读取：地址变化后直接输出
    assign dout2 = ram[outaddr];

endmodule

