
module top (
    input         clk,
    input  [15:0] sw,

    output [15:0] ledr,

    output [7:0] seg0,
    output [7:0] seg1,
    output [7:0] seg2,
    output [7:0] seg3
);

    // ====================================
    // 1. 输入信号分配
    // ====================================

    wire [3:0] addr;
    wire [7:0] din;

    wire we;
    wire sel;

    assign addr = sw[3:0];
    assign din  = sw[11:4];

    assign we  = sw[12];
    assign sel = sw[13];


    // ====================================
    // 2. 两个存储器的独立写使能
    // ====================================

    wire rf_we;
    wire ram_we;

    assign rf_we  = we && !sel;
    assign ram_we = we && sel;


    // ====================================
    // 3. 存储器输出
    // ====================================

    wire [7:0] rf_dout;
    wire [7:0] ram_dout;


    // ====================================
    // 4. 实例化 16×8 寄存器堆
    // ====================================

    register_file u_register_file (
        .clk   (clk),
        .we    (rf_we),
        .waddr (addr),
        .raddr (addr),
        .din   (din),
        .dout  (rf_dout)
    );


    // ====================================
    // 5. 实例化 16×8 单口 RAM
    // ====================================

    ram u_ram (
        .clk  (clk),
        .we   (ram_we),
        .addr (addr),
        .din  (din),
        .dout (ram_dout)
    );


    // ====================================
    // 6. 七段数码管译码
    // ====================================

    wire [6:0] rf_high_seg;
    wire [6:0] rf_low_seg;

    wire [6:0] ram_high_seg;
    wire [6:0] ram_low_seg;


    // 寄存器堆高4位
    bcd7seg u_seg0 (
        .b (rf_dout[7:4]),
        .h (rf_high_seg)
    );

    // 寄存器堆低4位
    bcd7seg u_seg1 (
        .b (rf_dout[3:0]),
        .h (rf_low_seg)
    );

    // RAM高4位
    bcd7seg u_seg2 (
        .b (ram_dout[7:4]),
        .h (ram_high_seg)
    );

    // RAM低4位
    bcd7seg u_seg3 (
        .b (ram_dout[3:0]),
        .h (ram_low_seg)
    );


    // 共阴极数码管：低电平点亮
    // DP 设置为 1，表示小数点熄灭

    assign seg0 = {
	rf_high_seg[0],
    	rf_high_seg[1],
    	rf_high_seg[2],
    	rf_high_seg[3],
    	rf_high_seg[4],
    	rf_high_seg[5],
    	rf_high_seg[6], 1'b1};
    assign seg1 = {
	rf_low_seg[0],
    	rf_low_seg[1],
    	rf_low_seg[2],
    	rf_low_seg[3],
    	rf_low_seg[4],
    	rf_low_seg[5],
    	rf_low_seg[6], 1'b1};

    assign seg2 = {
	ram_high_seg[0],
    	ram_high_seg[1],
    	ram_high_seg[2],
    	ram_high_seg[3],
    	ram_high_seg[4],
    	ram_high_seg[5],
    	ram_high_seg[6], 1'b1};
    assign seg3 = {
	ram_low_seg[0],
    	ram_low_seg[1],
    	ram_low_seg[2],
    	ram_low_seg[3],
    	ram_low_seg[4],
    	ram_low_seg[5],
    	ram_low_seg[6], 1'b1};

    // ====================================
    // 7. LED 状态显示
    // ====================================

    assign ledr[3:0]   = addr;
    assign ledr[11:4]  = din;
    assign ledr[12]    = we;
    assign ledr[13]    = sel;

    assign ledr[15:14] = 2'b00;

endmodule

