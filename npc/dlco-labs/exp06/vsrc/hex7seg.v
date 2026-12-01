
module hex7seg (
    input wire [3:0] hex,
    output reg [7:0] seg
);

    // 共阴极数码管，低电平点亮
    // seg[7:0] = {A,B,C,D,E,F,G,DP}

    always @(*) begin

        case (hex)

            4'h0: seg = 8'b00000011;
            4'h1: seg = 8'b10011111;
            4'h2: seg = 8'b00100101;
            4'h3: seg = 8'b00001101;

            4'h4: seg = 8'b10011001;
            4'h5: seg = 8'b01001001;
            4'h6: seg = 8'b01000001;
            4'h7: seg = 8'b00011111;

            4'h8: seg = 8'b00000001;
            4'h9: seg = 8'b00001001;
            4'hA: seg = 8'b00010001;
            4'hB: seg = 8'b11000001;

            4'hC: seg = 8'b01100011;
            4'hD: seg = 8'b10000101;
            4'hE: seg = 8'b01100001;
            4'hF: seg = 8'b01110001;

            default: seg = 8'b11111111;

        endcase

    end

endmodule

