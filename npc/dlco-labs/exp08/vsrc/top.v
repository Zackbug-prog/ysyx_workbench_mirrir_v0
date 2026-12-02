
module top (
    input wire clk,
    input wire [4:0] btn,
    input wire [15:0] sw,

    output wire VGA_HSYNC,
    output wire VGA_VSYNC,
    output wire VGA_BLANK_N,

    output wire [7:0] VGA_R,
    output wire [7:0] VGA_G,
    output wire [7:0] VGA_B
);

    wire rst;

    wire [9:0] h_addr;
    wire [9:0] v_addr;

    wire valid;
    wire frame_tick;

    wire [9:0] pic_x;
    wire [9:0] pic_y;

    wire [9:0] local_x;
    wire [9:0] local_y;

    wire inside_sprite;

    wire [23:0] sprite_rgb;
    wire [23:0] final_rgb;

    assign rst = btn[2];

    // =================================
    // 1. VGA 时序控制器
    // =================================

    vga_ctrl u_vga_ctrl (
        .clk(clk),
        .rst(rst),

        .h_addr(h_addr),
        .v_addr(v_addr),

        .hsync(VGA_HSYNC),
        .vsync(VGA_VSYNC),
        .valid(valid),

        .frame_tick(frame_tick)
    );

    // =================================
    // 2. 图片运动控制器
    // =================================

    vga_move u_vga_move (
        .clk(clk),
        .rst(rst),
        .frame_tick(frame_tick),
	.btn(btn),
        .speed_sel(sw[1:0]),
	.pic_x(pic_x),
        .pic_y(pic_y)
    );

    // =================================
    // 3. 判断当前像素是否属于图片
    // =================================

    assign inside_sprite =
        valid &&
        (h_addr >= pic_x) &&
        (h_addr < pic_x + 10'd100) &&
        (v_addr >= pic_y) &&
        (v_addr < pic_y + 10'd100);

    // 计算图片内部坐标
    assign local_x = h_addr - pic_x;
    assign local_y = v_addr - pic_y;

    // =================================
    // 4. 图片 ROM
    // =================================

    vga_rom u_vga_rom (
    	.enable(inside_sprite),
        .x(local_x[6:0]),
        .y(local_y[6:0]),
        .rgb(sprite_rgb)
    );

    // =================================
    // 5. 图片与背景合成
    // =================================
    wire sprite_border;

    assign sprite_border = 
	    inside_sprite &&
    (
        local_x == 0 ||
        local_x == 99 ||
        local_y == 0 ||
        local_y == 99
    );

    assign final_rgb =
        !inside_sprite ? 24'h000000 :
     	sprite_border  ? 24'hFF0000 :
                     sprite_rgb;

    assign VGA_R = final_rgb[23:16];
    assign VGA_G = final_rgb[15:8];
    assign VGA_B = final_rgb[7:0];

    assign VGA_BLANK_N = valid;

endmodule

