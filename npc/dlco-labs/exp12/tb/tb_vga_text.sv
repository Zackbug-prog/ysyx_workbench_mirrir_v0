module tb_vga_text;

    reg [9:0] h_addr;
    reg [9:0] v_addr;
    reg valid;

    wire [11:0] char_addr;
    reg [7:0] char_code;

    wire [23:0] rgb;

    vga_text dut (
        .h_addr(h_addr),
        .v_addr(v_addr),
        .valid(valid),
        .char_addr(char_addr),
        .char_code(char_code),
        .rgb(rgb)
    );

    initial begin

        valid = 1'b1;

        // Test 1: character address
        // col=2, row=2
        h_addr = 10'd16;
        v_addr = 10'd32;
        char_code = 8'h48;

        #1;

        if (char_addr !== 12'd258)
            $fatal(1, "Character address test failed");

        // Test 2: H pixel should be ON
        // H: glyph row 1, column 1
        h_addr = 10'd9;
        v_addr = 10'd2;

        #1;

        if (rgb !== 24'hFFFFFF)
            $fatal(1, "H foreground pixel test failed");

        // Test 3: H pixel should be OFF
        h_addr = 10'd8;
        v_addr = 10'd2;

        #1;

        if (rgb !== 24'h000000)
            $fatal(1, "H background pixel test failed");

        // Test 4: Empty character
        char_code = 8'h00;
        #1;

        if (rgb !== 24'h000000)
            $fatal(1, "Empty character test failed");

        // Test 5: Outside text area
        char_code = 8'h48;
        h_addr = 10'd600;

        #1;

        if (rgb !== 24'h000000)
            $fatal(1, "Outside text area test failed");

        $display("vga_text test PASSED");

        $finish;
    end

endmodule

