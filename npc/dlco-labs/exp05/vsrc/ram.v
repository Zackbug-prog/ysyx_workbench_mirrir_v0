module ram (
    input         clk,
    input         we,
    input  [3:0]  addr,
    input  [7:0]  din,
    output reg [7:0] dout
);

    // 16 个存储单元，每个单元 8 bit
    reg [7:0] mem [0:15];

    // 从文件加载初始数据
    initial begin
        $readmemh("mem/ram_init.hex", mem);
    end

    // 同步读写
    always @(posedge clk) begin
        if (we) begin
            // 写操作
            mem[addr] <= din;
        end
        else begin
            // 读操作
            dout <= mem[addr];
        end
    end

endmodule

