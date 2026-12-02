
module vga_move (
    input wire clk,
    input wire rst,
    input wire frame_tick,
    input wire [4:0] btn,
    input wire [1:0] speed_sel,

    output reg [9:0] pic_x,
    output reg [9:0] pic_y
);

    localparam PIC_W = 100;
    localparam PIC_H = 100;

    localparam MAX_X = 640 - PIC_W;
    localparam MAX_Y = 480 - PIC_H;

    reg dir_x;
    reg dir_y;

    reg [9:0] step;

    // 速度选择
    always @(*) begin
        case (speed_sel)
            2'b00: step = 10'd1;
            2'b01: step = 10'd2;
            2'b10: step = 10'd4;
            2'b11: step = 10'd8;
            default: step = 10'd1;
        endcase
    end

    // 图片位置控制
    always @(posedge clk) begin
        if (rst) begin
            pic_x <= 10'd100;
            pic_y <= 10'd100;
            dir_x <= 1'b1;
            dir_y <= 1'b1;
        end

        else if (frame_tick) begin

            // 水平方向：手动控制优先
            if (btn[4]) begin
                if (pic_x > step)
                    pic_x <= pic_x - step;
                else begin
                    pic_x <= 10'd0;
                    dir_x <= 1'b1;
                end
            end
            else if (btn[0]) begin
                if (pic_x + step < MAX_X)
                    pic_x <= pic_x + step;
                else begin
                    pic_x <= MAX_X;
                    dir_x <= 1'b0;
                end
            end
            else begin
                // 自动弹跳
                if (dir_x) begin
                    if (pic_x + step >= MAX_X) begin
                        pic_x <= MAX_X;
                        dir_x <= 1'b0;
                    end
                    else
                        pic_x <= pic_x + step;
                end
                else begin
                    if (pic_x <= step) begin
                        pic_x <= 10'd0;
                        dir_x <= 1'b1;
                    end
                    else
                        pic_x <= pic_x - step;
                end
            end

            // 垂直方向：手动控制优先
            if (btn[3]) begin
                if (pic_y > step)
                    pic_y <= pic_y - step;
                else begin
                    pic_y <= 10'd0;
                    dir_y <= 1'b1;
                end
            end
            else if (btn[1]) begin
                if (pic_y + step < MAX_Y)
                    pic_y <= pic_y + step;
                else begin
                    pic_y <= MAX_Y;
                    dir_y <= 1'b0;
                end
            end
            else begin
                // 自动弹跳
                if (dir_y) begin
                    if (pic_y + step >= MAX_Y) begin
                        pic_y <= MAX_Y;
                        dir_y <= 1'b0;
                    end
                    else
                        pic_y <= pic_y + step;
                end
                else begin
                    if (pic_y <= step) begin
                        pic_y <= 10'd0;
                        dir_y <= 1'b1;
                    end
                    else
                        pic_y <= pic_y - step;
                end
            end
        end
    end

endmodule

