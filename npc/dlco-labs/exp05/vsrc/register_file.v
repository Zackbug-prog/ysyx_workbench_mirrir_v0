
module register_file (
    input         clk,
    input         we,
    input  [3:0]  waddr,
    input  [3:0]  raddr,
    input  [7:0]  din,
    output [7:0]  dout
);

    reg [7:0] rf [0:15];

    initial begin
        $readmemh("mem/mem1.txt", rf);
    end

    // 同步写入
    always @(posedge clk) begin
        if (we) begin
            rf[waddr] <= din;
        end
    end

    // 异步读取
    assign dout = rf[raddr];

endmodule

