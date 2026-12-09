module vga_text (
    input wire [9:0] h_addr,
    input wire [9:0] v_addr,
    input wire       valid,

    // Character VRAM interface
    output wire [11:0] char_addr,
    input wire [7:0]  char_code,

    // RGB output
    output wire [23:0] rgb
);

    // Character position
    wire [6:0] char_col;
    wire [5:0] char_row;

    // Pixel position inside character
    wire [2:0] pixel_x;
    wire [3:0] pixel_y;

    assign char_col = h_addr[9:3];
    assign char_row = v_addr[9:4];

    assign pixel_x = h_addr[2:0];
    assign pixel_y = v_addr[3:0];

    // 128 bytes per character row
    assign char_addr =
        char_row * 12'd128 + {5'b0, char_col};

    // Visible text region: 70 columns x 30 rows
    wire in_text_area;

    assign in_text_area =
        valid &&
        (char_col < 70) &&
        (char_row < 30);

    // Character font
    wire pixel_on;

    font_rom u_font_rom (
        .char_code(char_code),
        .row(pixel_y),
        .col(pixel_x),
        .pixel_on(pixel_on)
    );

    // RGB colors
    localparam [23:0] FG_COLOR = 24'hFFFFFF;
    localparam [23:0] BG_COLOR = 24'h000000;

    // Empty VRAM cells (0x00) are treated as blank
    wire visible_pixel;

    assign visible_pixel =
        in_text_area &&
        (char_code != 8'h00) &&
        pixel_on;

    assign rgb =
        visible_pixel ? 24'hFFFFFF : 24'h000000;

endmodule

