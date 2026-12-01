module top (
    input wire clk,
    input wire [15:0] sw,

    output wire [15:0] ledr,

    output wire [7:0] seg0,
    output wire [7:0] seg1
);

    wire [7:0] q;

    // LFSR 随机数发生器
    lfsr u_lfsr (
        .clk(clk),
        .reset(sw[13]),
        .step(sw[12]),
        .q(q)
    );

    // barrel_shifter u_barrel_shifter();

    // 低四位显示在 SEG0
    hex7seg u_hex0 (
        .hex(q[3:0]),
        .seg(seg0)
    );

    // 高四位显示在 SEG1
    hex7seg u_hex1 (
        .hex(q[7:4]),
        .seg(seg1)
    );

    // LED0～LED7 显示随机数二进制值
    assign ledr[7:0] = q;

    // LED12：显示单步触发状态
    assign ledr[12] = sw[12];

    // LED13：显示复位状态
    assign ledr[13] = sw[13];

    assign ledr[15:14] = 2'b00;

    assign ledr[11:8] = 4'b0000;

endmodule

