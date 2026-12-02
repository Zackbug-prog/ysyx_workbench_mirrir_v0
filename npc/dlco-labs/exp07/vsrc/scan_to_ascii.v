
module scan_to_ascii (
    input  wire       shift,
    input  wire [7:0] scan,
    output reg  [7:0] ascii
);

    always @(*) begin

        case (scan)

            // 字母 A-Z：默认小写，Shift时大写
            8'h1C: ascii = shift ? 8'h41 : 8'h61; // A
            8'h32: ascii = shift ? 8'h42 : 8'h62; // B
            8'h21: ascii = shift ? 8'h43 : 8'h63; // C
            8'h23: ascii = shift ? 8'h44 : 8'h64; // D
            8'h24: ascii = shift ? 8'h45 : 8'h65; // E
            8'h2B: ascii = shift ? 8'h46 : 8'h66; // F
            8'h34: ascii = shift ? 8'h47 : 8'h67; // G
            8'h33: ascii = shift ? 8'h48 : 8'h68; // H
            8'h43: ascii = shift ? 8'h49 : 8'h69; // I
            8'h3B: ascii = shift ? 8'h4A : 8'h6A; // J
            8'h42: ascii = shift ? 8'h4B : 8'h6B; // K
            8'h4B: ascii = shift ? 8'h4C : 8'h6C; // L
            8'h3A: ascii = shift ? 8'h4D : 8'h6D; // M
            8'h31: ascii = shift ? 8'h4E : 8'h6E; // N
            8'h44: ascii = shift ? 8'h4F : 8'h6F; // O
            8'h4D: ascii = shift ? 8'h50 : 8'h70; // P
            8'h15: ascii = shift ? 8'h51 : 8'h71; // Q
            8'h2D: ascii = shift ? 8'h52 : 8'h72; // R
            8'h1B: ascii = shift ? 8'h53 : 8'h73; // S
            8'h2C: ascii = shift ? 8'h54 : 8'h74; // T
            8'h3C: ascii = shift ? 8'h55 : 8'h75; // U
            8'h2A: ascii = shift ? 8'h56 : 8'h76; // V
            8'h1D: ascii = shift ? 8'h57 : 8'h77; // W
            8'h22: ascii = shift ? 8'h58 : 8'h78; // X
            8'h35: ascii = shift ? 8'h59 : 8'h79; // Y
            8'h1A: ascii = shift ? 8'h5A : 8'h7A; // Z

            // 数字：Shift时输出键盘上档符号
            8'h16: ascii = shift ? 8'h21 : 8'h31; // 1 !
            8'h1E: ascii = shift ? 8'h40 : 8'h32; // 2 @
            8'h26: ascii = shift ? 8'h23 : 8'h33; // 3 #
            8'h25: ascii = shift ? 8'h24 : 8'h34; // 4 $
            8'h2E: ascii = shift ? 8'h25 : 8'h35; // 5 %
            8'h36: ascii = shift ? 8'h5E : 8'h36; // 6 ^
            8'h3D: ascii = shift ? 8'h26 : 8'h37; // 7 &
            8'h3E: ascii = shift ? 8'h2A : 8'h38; // 8 *
            8'h46: ascii = shift ? 8'h28 : 8'h39; // 9 (
            8'h45: ascii = shift ? 8'h29 : 8'h30; // 0 )

            // 不支持的按键
            default: ascii = 8'h00;

        endcase

    end

endmodule

