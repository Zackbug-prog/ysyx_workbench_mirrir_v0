module vga_rom (
    input wire enable,
    input wire [6:0] x,
    input wire [6:0] y,

    output reg [23:0] rgb
);

    reg [23:0] rom [0:9999];

    wire [13:0] addr;

    assign addr =
        ({7'd0, y} * 14'd100) +
        {7'd0, x};

    initial begin
        $readmemh("image.hex", rom);
    end

    always @(*) begin
        if (enable && x < 100 && y < 100)
            rgb = rom[addr];
        else
            rgb = 24'h000000;
    end

endmodule

