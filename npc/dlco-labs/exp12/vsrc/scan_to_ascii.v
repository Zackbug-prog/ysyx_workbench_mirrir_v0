
module scan_to_ascii (
    input  wire       shift,
    input  wire       caps,
    input  wire [7:0] scan,
    output reg  [7:0] ascii
);

    wire upper = shift ^ caps;

    always @(*) begin
        ascii = 8'h00;

        case (scan)

            // Letters
            8'h1C: ascii = upper ? "A" : "a";
            8'h32: ascii = upper ? "B" : "b";
            8'h21: ascii = upper ? "C" : "c";
            8'h23: ascii = upper ? "D" : "d";
            8'h24: ascii = upper ? "E" : "e";
            8'h2B: ascii = upper ? "F" : "f";
            8'h34: ascii = upper ? "G" : "g";
            8'h33: ascii = upper ? "H" : "h";
            8'h43: ascii = upper ? "I" : "i";
            8'h3B: ascii = upper ? "J" : "j";
            8'h42: ascii = upper ? "K" : "k";
            8'h4B: ascii = upper ? "L" : "l";
            8'h3A: ascii = upper ? "M" : "m";
            8'h31: ascii = upper ? "N" : "n";
            8'h44: ascii = upper ? "O" : "o";
            8'h4D: ascii = upper ? "P" : "p";
            8'h15: ascii = upper ? "Q" : "q";
            8'h2D: ascii = upper ? "R" : "r";
            8'h1B: ascii = upper ? "S" : "s";
            8'h2C: ascii = upper ? "T" : "t";
            8'h3C: ascii = upper ? "U" : "u";
            8'h2A: ascii = upper ? "V" : "v";
            8'h1D: ascii = upper ? "W" : "w";
            8'h22: ascii = upper ? "X" : "x";
            8'h35: ascii = upper ? "Y" : "y";
            8'h1A: ascii = upper ? "Z" : "z";

            // Numbers
            8'h16: ascii = shift ? "!" : "1";
            8'h1E: ascii = shift ? "@" : "2";
            8'h26: ascii = shift ? "#" : "3";
            8'h25: ascii = shift ? "$" : "4";
            8'h2E: ascii = shift ? "%" : "5";
            8'h36: ascii = shift ? "^" : "6";
            8'h3D: ascii = shift ? "&" : "7";
            8'h3E: ascii = shift ? "*" : "8";
            8'h46: ascii = shift ? "(" : "9";
            8'h45: ascii = shift ? ")" : "0";

            // Punctuation
	    8'h4E: ascii = shift ? 8'h5F : 8'h2D; // _ -
	    8'h55: ascii = shift ? 8'h2B : 8'h3D; // + =
	    8'h54: ascii = shift ? 8'h7B : 8'h5B; // { [
	    8'h5B: ascii = shift ? 8'h7D : 8'h5D; // } ]
	    8'h5D: ascii = shift ? 8'h7C : 8'h5C; // | \\
	    8'h4C: ascii = shift ? 8'h3A : 8'h3B; // : ;
	    8'h52: ascii = shift ? 8'h22 : 8'h27; // " '
	    8'h41: ascii = shift ? 8'h3C : 8'h2C; // < ,
	    8'h49: ascii = shift ? 8'h3E : 8'h2E; // > .
	    8'h4A: ascii = shift ? 8'h3F : 8'h2F; // ? /

            // Special keys
            8'h29: ascii = 8'h20; // Space
            8'h5A: ascii = 8'h0D; // Enter
            8'h66: ascii = 8'h08; // Backspace
            8'h0D: ascii = 8'h09; // Tab

            default: ascii = 8'h00;

        endcase
    end

endmodule

