
module font_rom (
    input  wire [7:0] char_code,
    input  wire [3:0] row,
    input  wire [2:0] col,

    output reg pixel_on
);

    reg [7:0] row_bits;
    reg [2:0] glyph_row;

    // 8x8 font, vertically doubled to 8x16
    // col=0 is the leftmost pixel
    always @(*) begin

        glyph_row = row[3:1];
        row_bits = 8'h00;

        case (char_code)

            // =====================================
            // Uppercase A-Z
            // =====================================

            "A": case (glyph_row)
                0: row_bits = 8'h18;
                1: row_bits = 8'h3C;
                2: row_bits = 8'h66;
                3: row_bits = 8'h66;
                4: row_bits = 8'h7E;
                5: row_bits = 8'h66;
                6: row_bits = 8'h66;
                7: row_bits = 8'h00;
            endcase

            "B": case (glyph_row)
                0: row_bits = 8'h7C;
                1: row_bits = 8'h66;
                2: row_bits = 8'h66;
                3: row_bits = 8'h7C;
                4: row_bits = 8'h66;
                5: row_bits = 8'h66;
                6: row_bits = 8'h7C;
                7: row_bits = 8'h00;
            endcase

            "C": case (glyph_row)
                0: row_bits = 8'h3C;
                1: row_bits = 8'h66;
                2: row_bits = 8'h60;
                3: row_bits = 8'h60;
                4: row_bits = 8'h60;
                5: row_bits = 8'h66;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "D": case (glyph_row)
                0: row_bits = 8'h78;
                1: row_bits = 8'h6C;
                2: row_bits = 8'h66;
                3: row_bits = 8'h66;
                4: row_bits = 8'h66;
                5: row_bits = 8'h6C;
                6: row_bits = 8'h78;
                7: row_bits = 8'h00;
            endcase

            "E": case (glyph_row)
                0: row_bits = 8'h7E;
                1: row_bits = 8'h60;
                2: row_bits = 8'h60;
                3: row_bits = 8'h7C;
                4: row_bits = 8'h60;
                5: row_bits = 8'h60;
                6: row_bits = 8'h7E;
                7: row_bits = 8'h00;
            endcase

            "F": case (glyph_row)
                0: row_bits = 8'h7E;
                1: row_bits = 8'h60;
                2: row_bits = 8'h60;
                3: row_bits = 8'h7C;
                4: row_bits = 8'h60;
                5: row_bits = 8'h60;
                6: row_bits = 8'h60;
                7: row_bits = 8'h00;
            endcase

            "G": case (glyph_row)
                0: row_bits = 8'h3C;
                1: row_bits = 8'h66;
                2: row_bits = 8'h60;
                3: row_bits = 8'h6E;
                4: row_bits = 8'h66;
                5: row_bits = 8'h66;
                6: row_bits = 8'h3E;
                7: row_bits = 8'h00;
            endcase

            "H": case (glyph_row)
                0: row_bits = 8'h66;
                1: row_bits = 8'h66;
                2: row_bits = 8'h66;
                3: row_bits = 8'h7E;
                4: row_bits = 8'h66;
                5: row_bits = 8'h66;
                6: row_bits = 8'h66;
                7: row_bits = 8'h00;
            endcase

            "I": case (glyph_row)
                0: row_bits = 8'h3C;
                1: row_bits = 8'h18;
                2: row_bits = 8'h18;
                3: row_bits = 8'h18;
                4: row_bits = 8'h18;
                5: row_bits = 8'h18;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "J": case (glyph_row)
                0: row_bits = 8'h1E;
                1: row_bits = 8'h0C;
                2: row_bits = 8'h0C;
                3: row_bits = 8'h0C;
                4: row_bits = 8'h0C;
                5: row_bits = 8'h6C;
                6: row_bits = 8'h38;
                7: row_bits = 8'h00;
            endcase

            "K": case (glyph_row)
                0: row_bits = 8'h66;
                1: row_bits = 8'h6C;
                2: row_bits = 8'h78;
                3: row_bits = 8'h70;
                4: row_bits = 8'h78;
                5: row_bits = 8'h6C;
                6: row_bits = 8'h66;
                7: row_bits = 8'h00;
            endcase

            "L": case (glyph_row)
                0: row_bits = 8'h60;
                1: row_bits = 8'h60;
                2: row_bits = 8'h60;
                3: row_bits = 8'h60;
                4: row_bits = 8'h60;
                5: row_bits = 8'h60;
                6: row_bits = 8'h7E;
                7: row_bits = 8'h00;
            endcase

            "M": case (glyph_row)
                0: row_bits = 8'h63;
                1: row_bits = 8'h77;
                2: row_bits = 8'h7F;
                3: row_bits = 8'h6B;
                4: row_bits = 8'h63;
                5: row_bits = 8'h63;
                6: row_bits = 8'h63;
                7: row_bits = 8'h00;
            endcase

            "N": case (glyph_row)
                0: row_bits = 8'h66;
                1: row_bits = 8'h76;
                2: row_bits = 8'h7E;
                3: row_bits = 8'h7E;
                4: row_bits = 8'h6E;
                5: row_bits = 8'h66;
                6: row_bits = 8'h66;
                7: row_bits = 8'h00;
            endcase

            "O": case (glyph_row)
                0: row_bits = 8'h3C;
                1: row_bits = 8'h66;
                2: row_bits = 8'h66;
                3: row_bits = 8'h66;
                4: row_bits = 8'h66;
                5: row_bits = 8'h66;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "P": case (glyph_row)
                0: row_bits = 8'h7C;
                1: row_bits = 8'h66;
                2: row_bits = 8'h66;
                3: row_bits = 8'h7C;
                4: row_bits = 8'h60;
                5: row_bits = 8'h60;
                6: row_bits = 8'h60;
                7: row_bits = 8'h00;
            endcase

            "Q": case (glyph_row)
                0: row_bits = 8'h3C;
                1: row_bits = 8'h66;
                2: row_bits = 8'h66;
                3: row_bits = 8'h66;
                4: row_bits = 8'h6E;
                5: row_bits = 8'h3C;
                6: row_bits = 8'h0E;
                7: row_bits = 8'h00;
            endcase

            "R": case (glyph_row)
                0: row_bits = 8'h7C;
                1: row_bits = 8'h66;
                2: row_bits = 8'h66;
                3: row_bits = 8'h7C;
                4: row_bits = 8'h78;
                5: row_bits = 8'h6C;
                6: row_bits = 8'h66;
                7: row_bits = 8'h00;
            endcase

            "S": case (glyph_row)
                0: row_bits = 8'h3C;
                1: row_bits = 8'h66;
                2: row_bits = 8'h60;
                3: row_bits = 8'h3C;
                4: row_bits = 8'h06;
                5: row_bits = 8'h66;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "T": case (glyph_row)
                0: row_bits = 8'h7E;
                1: row_bits = 8'h18;
                2: row_bits = 8'h18;
                3: row_bits = 8'h18;
                4: row_bits = 8'h18;
                5: row_bits = 8'h18;
                6: row_bits = 8'h18;
                7: row_bits = 8'h00;
            endcase

            "U": case (glyph_row)
                0: row_bits = 8'h66;
                1: row_bits = 8'h66;
                2: row_bits = 8'h66;
                3: row_bits = 8'h66;
                4: row_bits = 8'h66;
                5: row_bits = 8'h66;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "V": case (glyph_row)
                0: row_bits = 8'h66;
                1: row_bits = 8'h66;
                2: row_bits = 8'h66;
                3: row_bits = 8'h66;
                4: row_bits = 8'h66;
                5: row_bits = 8'h3C;
                6: row_bits = 8'h18;
                7: row_bits = 8'h00;
            endcase

            "W": case (glyph_row)
                0: row_bits = 8'h63;
                1: row_bits = 8'h63;
                2: row_bits = 8'h63;
                3: row_bits = 8'h6B;
                4: row_bits = 8'h7F;
                5: row_bits = 8'h77;
                6: row_bits = 8'h63;
                7: row_bits = 8'h00;
            endcase

            "X": case (glyph_row)
                0: row_bits = 8'h66;
                1: row_bits = 8'h66;
                2: row_bits = 8'h3C;
                3: row_bits = 8'h18;
                4: row_bits = 8'h3C;
                5: row_bits = 8'h66;
                6: row_bits = 8'h66;
                7: row_bits = 8'h00;
            endcase

            "Y": case (glyph_row)
                0: row_bits = 8'h66;
                1: row_bits = 8'h66;
                2: row_bits = 8'h66;
                3: row_bits = 8'h3C;
                4: row_bits = 8'h18;
                5: row_bits = 8'h18;
                6: row_bits = 8'h18;
                7: row_bits = 8'h00;
            endcase

            "Z": case (glyph_row)
                0: row_bits = 8'h7E;
                1: row_bits = 8'h06;
                2: row_bits = 8'h0C;
                3: row_bits = 8'h18;
                4: row_bits = 8'h30;
                5: row_bits = 8'h60;
                6: row_bits = 8'h7E;
                7: row_bits = 8'h00;
            endcase

            // =====================================
            // Lowercase a-z
            // =====================================

            "a": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h3C;
                3: row_bits = 8'h06;
                4: row_bits = 8'h3E;
                5: row_bits = 8'h66;
                6: row_bits = 8'h3E;
                7: row_bits = 8'h00;
            endcase

            "b": case (glyph_row)
                0: row_bits = 8'h60;
                1: row_bits = 8'h60;
                2: row_bits = 8'h7C;
                3: row_bits = 8'h66;
                4: row_bits = 8'h66;
                5: row_bits = 8'h66;
                6: row_bits = 8'h7C;
                7: row_bits = 8'h00;
            endcase

            "c": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h3C;
                3: row_bits = 8'h66;
                4: row_bits = 8'h60;
                5: row_bits = 8'h66;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "d": case (glyph_row)
                0: row_bits = 8'h06;
                1: row_bits = 8'h06;
                2: row_bits = 8'h3E;
                3: row_bits = 8'h66;
                4: row_bits = 8'h66;
                5: row_bits = 8'h66;
                6: row_bits = 8'h3E;
                7: row_bits = 8'h00;
            endcase

            "e": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h3C;
                3: row_bits = 8'h66;
                4: row_bits = 8'h7E;
                5: row_bits = 8'h60;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "f": case (glyph_row)
                0: row_bits = 8'h1C;
                1: row_bits = 8'h30;
                2: row_bits = 8'h30;
                3: row_bits = 8'h7C;
                4: row_bits = 8'h30;
                5: row_bits = 8'h30;
                6: row_bits = 8'h30;
                7: row_bits = 8'h00;
            endcase

            "g": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h3E;
                3: row_bits = 8'h66;
                4: row_bits = 8'h66;
                5: row_bits = 8'h3E;
                6: row_bits = 8'h06;
                7: row_bits = 8'h3C;
            endcase

            "h": case (glyph_row)
                0: row_bits = 8'h60;
                1: row_bits = 8'h60;
                2: row_bits = 8'h7C;
                3: row_bits = 8'h66;
                4: row_bits = 8'h66;
                5: row_bits = 8'h66;
                6: row_bits = 8'h66;
                7: row_bits = 8'h00;
            endcase

            "i": case (glyph_row)
                0: row_bits = 8'h18;
                1: row_bits = 8'h00;
                2: row_bits = 8'h38;
                3: row_bits = 8'h18;
                4: row_bits = 8'h18;
                5: row_bits = 8'h18;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "j": case (glyph_row)
                0: row_bits = 8'h0C;
                1: row_bits = 8'h00;
                2: row_bits = 8'h1C;
                3: row_bits = 8'h0C;
                4: row_bits = 8'h0C;
                5: row_bits = 8'h6C;
                6: row_bits = 8'h38;
                7: row_bits = 8'h00;
            endcase

            "k": case (glyph_row)
                0: row_bits = 8'h60;
                1: row_bits = 8'h60;
                2: row_bits = 8'h66;
                3: row_bits = 8'h6C;
                4: row_bits = 8'h78;
                5: row_bits = 8'h6C;
                6: row_bits = 8'h66;
                7: row_bits = 8'h00;
            endcase

            "l": case (glyph_row)
                0: row_bits = 8'h38;
                1: row_bits = 8'h18;
                2: row_bits = 8'h18;
                3: row_bits = 8'h18;
                4: row_bits = 8'h18;
                5: row_bits = 8'h18;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "m": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h76;
                3: row_bits = 8'h7F;
                4: row_bits = 8'h6B;
                5: row_bits = 8'h6B;
                6: row_bits = 8'h63;
                7: row_bits = 8'h00;
            endcase

            "n": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h7C;
                3: row_bits = 8'h66;
                4: row_bits = 8'h66;
                5: row_bits = 8'h66;
                6: row_bits = 8'h66;
                7: row_bits = 8'h00;
            endcase

            "o": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h3C;
                3: row_bits = 8'h66;
                4: row_bits = 8'h66;
                5: row_bits = 8'h66;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "p": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h7C;
                3: row_bits = 8'h66;
                4: row_bits = 8'h66;
                5: row_bits = 8'h7C;
                6: row_bits = 8'h60;
                7: row_bits = 8'h60;
            endcase

            "q": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h3E;
                3: row_bits = 8'h66;
                4: row_bits = 8'h66;
                5: row_bits = 8'h3E;
                6: row_bits = 8'h06;
                7: row_bits = 8'h06;
            endcase

            "r": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h6C;
                3: row_bits = 8'h76;
                4: row_bits = 8'h60;
                5: row_bits = 8'h60;
                6: row_bits = 8'h60;
                7: row_bits = 8'h00;
            endcase

            "s": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h3E;
                3: row_bits = 8'h60;
                4: row_bits = 8'h3C;
                5: row_bits = 8'h06;
                6: row_bits = 8'h7C;
                7: row_bits = 8'h00;
            endcase

            "t": case (glyph_row)
                0: row_bits = 8'h30;
                1: row_bits = 8'h30;
                2: row_bits = 8'h7C;
                3: row_bits = 8'h30;
                4: row_bits = 8'h30;
                5: row_bits = 8'h30;
                6: row_bits = 8'h1C;
                7: row_bits = 8'h00;
            endcase

            "u": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h66;
                3: row_bits = 8'h66;
                4: row_bits = 8'h66;
                5: row_bits = 8'h66;
                6: row_bits = 8'h3E;
                7: row_bits = 8'h00;
            endcase

            "v": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h66;
                3: row_bits = 8'h66;
                4: row_bits = 8'h66;
                5: row_bits = 8'h3C;
                6: row_bits = 8'h18;
                7: row_bits = 8'h00;
            endcase

            "w": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h63;
                3: row_bits = 8'h6B;
                4: row_bits = 8'h6B;
                5: row_bits = 8'h7F;
                6: row_bits = 8'h36;
                7: row_bits = 8'h00;
            endcase

            "x": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h66;
                3: row_bits = 8'h3C;
                4: row_bits = 8'h18;
                5: row_bits = 8'h3C;
                6: row_bits = 8'h66;
                7: row_bits = 8'h00;
            endcase

            "y": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h66;
                3: row_bits = 8'h66;
                4: row_bits = 8'h66;
                5: row_bits = 8'h3E;
                6: row_bits = 8'h06;
                7: row_bits = 8'h3C;
            endcase

            "z": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h7E;
                3: row_bits = 8'h0C;
                4: row_bits = 8'h18;
                5: row_bits = 8'h30;
                6: row_bits = 8'h7E;
                7: row_bits = 8'h00;
            endcase

            // =====================================
            // Numbers 0-9
            // =====================================

            "0": case (glyph_row)
                0: row_bits = 8'h3C;
                1: row_bits = 8'h66;
                2: row_bits = 8'h6E;
                3: row_bits = 8'h76;
                4: row_bits = 8'h66;
                5: row_bits = 8'h66;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "1": case (glyph_row)
                0: row_bits = 8'h18;
                1: row_bits = 8'h38;
                2: row_bits = 8'h18;
                3: row_bits = 8'h18;
                4: row_bits = 8'h18;
                5: row_bits = 8'h18;
                6: row_bits = 8'h7E;
                7: row_bits = 8'h00;
            endcase

            "2": case (glyph_row)
                0: row_bits = 8'h3C;
                1: row_bits = 8'h66;
                2: row_bits = 8'h06;
                3: row_bits = 8'h0C;
                4: row_bits = 8'h18;
                5: row_bits = 8'h30;
                6: row_bits = 8'h7E;
                7: row_bits = 8'h00;
            endcase

            "3": case (glyph_row)
                0: row_bits = 8'h3C;
                1: row_bits = 8'h66;
                2: row_bits = 8'h06;
                3: row_bits = 8'h1C;
                4: row_bits = 8'h06;
                5: row_bits = 8'h66;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "4": case (glyph_row)
                0: row_bits = 8'h0C;
                1: row_bits = 8'h1C;
                2: row_bits = 8'h3C;
                3: row_bits = 8'h6C;
                4: row_bits = 8'h7E;
                5: row_bits = 8'h0C;
                6: row_bits = 8'h0C;
                7: row_bits = 8'h00;
            endcase

            "5": case (glyph_row)
                0: row_bits = 8'h7E;
                1: row_bits = 8'h60;
                2: row_bits = 8'h7C;
                3: row_bits = 8'h06;
                4: row_bits = 8'h06;
                5: row_bits = 8'h66;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "6": case (glyph_row)
                0: row_bits = 8'h1C;
                1: row_bits = 8'h30;
                2: row_bits = 8'h60;
                3: row_bits = 8'h7C;
                4: row_bits = 8'h66;
                5: row_bits = 8'h66;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "7": case (glyph_row)
                0: row_bits = 8'h7E;
                1: row_bits = 8'h06;
                2: row_bits = 8'h0C;
                3: row_bits = 8'h18;
                4: row_bits = 8'h30;
                5: row_bits = 8'h30;
                6: row_bits = 8'h30;
                7: row_bits = 8'h00;
            endcase

            "8": case (glyph_row)
                0: row_bits = 8'h3C;
                1: row_bits = 8'h66;
                2: row_bits = 8'h66;
                3: row_bits = 8'h3C;
                4: row_bits = 8'h66;
                5: row_bits = 8'h66;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "9": case (glyph_row)
                0: row_bits = 8'h3C;
                1: row_bits = 8'h66;
                2: row_bits = 8'h66;
                3: row_bits = 8'h3E;
                4: row_bits = 8'h06;
                5: row_bits = 8'h0C;
                6: row_bits = 8'h38;
                7: row_bits = 8'h00;
            endcase

            // =====================================
            // Punctuation
            // =====================================

            " ": row_bits = 8'h00;

            "!": case (glyph_row)
                0: row_bits = 8'h18;
                1: row_bits = 8'h18;
                2: row_bits = 8'h18;
                3: row_bits = 8'h18;
                4: row_bits = 8'h18;
                5: row_bits = 8'h00;
                6: row_bits = 8'h18;
                7: row_bits = 8'h00;
            endcase

            "\"": case (glyph_row)
                0: row_bits = 8'h66;
                1: row_bits = 8'h66;
                2: row_bits = 8'h24;
                default: row_bits = 8'h00;
            endcase

            "#": case (glyph_row)
                0: row_bits = 8'h24;
                1: row_bits = 8'h7E;
                2: row_bits = 8'h24;
                3: row_bits = 8'h24;
                4: row_bits = 8'h7E;
                5: row_bits = 8'h24;
                6: row_bits = 8'h00;
                7: row_bits = 8'h00;
            endcase

            "$": case (glyph_row)
                0: row_bits = 8'h18;
                1: row_bits = 8'h3E;
                2: row_bits = 8'h60;
                3: row_bits = 8'h3C;
                4: row_bits = 8'h06;
                5: row_bits = 8'h7C;
                6: row_bits = 8'h18;
                7: row_bits = 8'h00;
            endcase

            "%": case (glyph_row)
                0: row_bits = 8'h62;
                1: row_bits = 8'h64;
                2: row_bits = 8'h08;
                3: row_bits = 8'h10;
                4: row_bits = 8'h26;
                5: row_bits = 8'h46;
                6: row_bits = 8'h00;
                7: row_bits = 8'h00;
            endcase

            "&": case (glyph_row)
                0: row_bits = 8'h38;
                1: row_bits = 8'h6C;
                2: row_bits = 8'h38;
                3: row_bits = 8'h76;
                4: row_bits = 8'h6C;
                5: row_bits = 8'h6C;
                6: row_bits = 8'h3A;
                7: row_bits = 8'h00;
            endcase

            "'": case (glyph_row)
                0: row_bits = 8'h18;
                1: row_bits = 8'h18;
                default: row_bits = 8'h00;
            endcase

            "(": case (glyph_row)
                0: row_bits = 8'h0C;
                1: row_bits = 8'h18;
                2: row_bits = 8'h30;
                3: row_bits = 8'h30;
                4: row_bits = 8'h30;
                5: row_bits = 8'h18;
                6: row_bits = 8'h0C;
                7: row_bits = 8'h00;
            endcase

            ")": case (glyph_row)
                0: row_bits = 8'h30;
                1: row_bits = 8'h18;
                2: row_bits = 8'h0C;
                3: row_bits = 8'h0C;
                4: row_bits = 8'h0C;
                5: row_bits = 8'h18;
                6: row_bits = 8'h30;
                7: row_bits = 8'h00;
            endcase

            "*": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h66;
                2: row_bits = 8'h3C;
                3: row_bits = 8'hFF;
                4: row_bits = 8'h3C;
                5: row_bits = 8'h66;
                6: row_bits = 8'h00;
                7: row_bits = 8'h00;
            endcase

            "+": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h18;
                2: row_bits = 8'h18;
                3: row_bits = 8'h7E;
                4: row_bits = 8'h18;
                5: row_bits = 8'h18;
                6: row_bits = 8'h00;
                7: row_bits = 8'h00;
            endcase

            ",": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h00;
                3: row_bits = 8'h00;
                4: row_bits = 8'h18;
                5: row_bits = 8'h18;
                6: row_bits = 8'h30;
                7: row_bits = 8'h00;
            endcase

            "-": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h00;
                3: row_bits = 8'h7E;
                4: row_bits = 8'h00;
                5: row_bits = 8'h00;
                6: row_bits = 8'h00;
                7: row_bits = 8'h00;
            endcase

            ".": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h00;
                3: row_bits = 8'h00;
                4: row_bits = 8'h00;
                5: row_bits = 8'h18;
                6: row_bits = 8'h18;
                7: row_bits = 8'h00;
            endcase

            "/": case (glyph_row)
                0: row_bits = 8'h06;
                1: row_bits = 8'h0C;
                2: row_bits = 8'h0C;
                3: row_bits = 8'h18;
                4: row_bits = 8'h30;
                5: row_bits = 8'h30;
                6: row_bits = 8'h60;
                7: row_bits = 8'h00;
            endcase

            ":": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h18;
                2: row_bits = 8'h18;
                3: row_bits = 8'h00;
                4: row_bits = 8'h18;
                5: row_bits = 8'h18;
                6: row_bits = 8'h00;
                7: row_bits = 8'h00;
            endcase

            ";": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h18;
                2: row_bits = 8'h18;
                3: row_bits = 8'h00;
                4: row_bits = 8'h18;
                5: row_bits = 8'h18;
                6: row_bits = 8'h30;
                7: row_bits = 8'h00;
            endcase

            "<": case (glyph_row)
                0: row_bits = 8'h0C;
                1: row_bits = 8'h18;
                2: row_bits = 8'h30;
                3: row_bits = 8'h60;
                4: row_bits = 8'h30;
                5: row_bits = 8'h18;
                6: row_bits = 8'h0C;
                7: row_bits = 8'h00;
            endcase

            "=": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h7E;
                3: row_bits = 8'h00;
                4: row_bits = 8'h7E;
                5: row_bits = 8'h00;
                6: row_bits = 8'h00;
                7: row_bits = 8'h00;
            endcase

            ">": case (glyph_row)
                0: row_bits = 8'h30;
                1: row_bits = 8'h18;
                2: row_bits = 8'h0C;
                3: row_bits = 8'h06;
                4: row_bits = 8'h0C;
                5: row_bits = 8'h18;
                6: row_bits = 8'h30;
                7: row_bits = 8'h00;
            endcase

            "?": case (glyph_row)
                0: row_bits = 8'h3C;
                1: row_bits = 8'h66;
                2: row_bits = 8'h06;
                3: row_bits = 8'h0C;
                4: row_bits = 8'h18;
                5: row_bits = 8'h00;
                6: row_bits = 8'h18;
                7: row_bits = 8'h00;
            endcase

            "@": case (glyph_row)
                0: row_bits = 8'h3C;
                1: row_bits = 8'h66;
                2: row_bits = 8'h6E;
                3: row_bits = 8'h6A;
                4: row_bits = 8'h6E;
                5: row_bits = 8'h60;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "[": case (glyph_row)
                0: row_bits = 8'h3C;
                1: row_bits = 8'h30;
                2: row_bits = 8'h30;
                3: row_bits = 8'h30;
                4: row_bits = 8'h30;
                5: row_bits = 8'h30;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "\\": case (glyph_row)
                0: row_bits = 8'h60;
                1: row_bits = 8'h30;
                2: row_bits = 8'h30;
                3: row_bits = 8'h18;
                4: row_bits = 8'h0C;
                5: row_bits = 8'h0C;
                6: row_bits = 8'h06;
                7: row_bits = 8'h00;
            endcase

            "]": case (glyph_row)
                0: row_bits = 8'h3C;
                1: row_bits = 8'h0C;
                2: row_bits = 8'h0C;
                3: row_bits = 8'h0C;
                4: row_bits = 8'h0C;
                5: row_bits = 8'h0C;
                6: row_bits = 8'h3C;
                7: row_bits = 8'h00;
            endcase

            "^": case (glyph_row)
                0: row_bits = 8'h18;
                1: row_bits = 8'h3C;
                2: row_bits = 8'h66;
                3: row_bits = 8'h00;
                4: row_bits = 8'h00;
                5: row_bits = 8'h00;
                6: row_bits = 8'h00;
                7: row_bits = 8'h00;
            endcase

            "_": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h00;
                3: row_bits = 8'h00;
                4: row_bits = 8'h00;
                5: row_bits = 8'h00;
                6: row_bits = 8'h7E;
                7: row_bits = 8'h00;
            endcase

            "`": case (glyph_row)
                0: row_bits = 8'h30;
                1: row_bits = 8'h18;
                default: row_bits = 8'h00;
            endcase

            "{": case (glyph_row)
                0: row_bits = 8'h0E;
                1: row_bits = 8'h18;
                2: row_bits = 8'h18;
                3: row_bits = 8'h70;
                4: row_bits = 8'h18;
                5: row_bits = 8'h18;
                6: row_bits = 8'h0E;
                7: row_bits = 8'h00;
            endcase

            "|": case (glyph_row)
                0: row_bits = 8'h18;
                1: row_bits = 8'h18;
                2: row_bits = 8'h18;
                3: row_bits = 8'h18;
                4: row_bits = 8'h18;
                5: row_bits = 8'h18;
                6: row_bits = 8'h18;
                7: row_bits = 8'h00;
            endcase

            "}": case (glyph_row)
                0: row_bits = 8'h70;
                1: row_bits = 8'h18;
                2: row_bits = 8'h18;
                3: row_bits = 8'h0E;
                4: row_bits = 8'h18;
                5: row_bits = 8'h18;
                6: row_bits = 8'h70;
                7: row_bits = 8'h00;
            endcase

            "~": case (glyph_row)
                0: row_bits = 8'h00;
                1: row_bits = 8'h00;
                2: row_bits = 8'h32;
                3: row_bits = 8'h4C;
                4: row_bits = 8'h00;
                5: row_bits = 8'h00;
                6: row_bits = 8'h00;
                7: row_bits = 8'h00;
            endcase

            // =====================================
            // Unsupported character
            // =====================================

            default: begin
                case (glyph_row)
                    0: row_bits = 8'h3C;
                    1: row_bits = 8'h66;
                    2: row_bits = 8'h06;
                    3: row_bits = 8'h0C;
                    4: row_bits = 8'h18;
                    5: row_bits = 8'h00;
                    6: row_bits = 8'h18;
                    7: row_bits = 8'h00;
                endcase
            end

        endcase

        pixel_on = row_bits[7-col];

    end

endmodule

