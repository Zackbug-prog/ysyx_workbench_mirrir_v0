module vga_ctrl (
    input wire clk,
    input wire rst,

    output reg [9:0] h_addr,
    output reg [9:0] v_addr,

    output wire hsync,
    output wire vsync,
    output wire valid,
    output wire frame_tick
);

    // 640x480 VGA 时序参数
    localparam H_SYNC   = 96;
    localparam H_BACK   = 48;
    localparam H_ACTIVE = 640;
    localparam H_FRONT  = 16;
    localparam H_TOTAL  = 800;

    localparam V_SYNC   = 2;
    localparam V_BACK   = 33;
    localparam V_ACTIVE = 480;
    localparam V_FRONT  = 10;
    localparam V_TOTAL  = 525;

    reg [9:0] h_cnt;
    reg [9:0] v_cnt;

    // 水平扫描计数器
    always @(posedge clk) begin
        if (rst)
            h_cnt <= 10'd0;
        else if (h_cnt == H_TOTAL - 1)
            h_cnt <= 10'd0;
        else
            h_cnt <= h_cnt + 10'd1;
    end

    // 垂直扫描计数器
    always @(posedge clk) begin
        if (rst)
            v_cnt <= 10'd0;
        else if (h_cnt == H_TOTAL - 1) begin
            if (v_cnt == V_TOTAL - 1)
                v_cnt <= 10'd0;
            else
                v_cnt <= v_cnt + 10'd1;
        end
    end

    // 行、场同步信号，低电平有效
    assign hsync = (h_cnt >= H_SYNC);
    assign vsync = (v_cnt >= V_SYNC);

    // 有效显示区域
    assign valid =
        (h_cnt >= H_SYNC + H_BACK) &&
        (h_cnt < H_SYNC + H_BACK + H_ACTIVE) &&
        (v_cnt >= V_SYNC + V_BACK) &&
        (v_cnt < V_SYNC + V_BACK + V_ACTIVE);

    // 像素坐标
    always @(*) begin
        if (valid) begin
            h_addr = h_cnt - H_SYNC - H_BACK;
            v_addr = v_cnt - V_SYNC - V_BACK;
        end
        else begin
            h_addr = 10'd0;
            v_addr = 10'd0;
        end
    end

    assign frame_tick = (h_cnt == H_TOTAL - 1) && (v_cnt == V_TOTAL - 1);

endmodule

