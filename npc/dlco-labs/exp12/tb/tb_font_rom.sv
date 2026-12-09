module tb_font_rom;

    reg [7:0] char_code;
    reg [3:0] row;
    reg [2:0] col;

    wire pixel_on;

    font_rom dut (
        .char_code(char_code),
        .row(row),
        .col(col),
        .pixel_on(pixel_on)
    );

    initial begin

        // Test H: row 2, col 1 should be ON
        char_code = 8'h48;
        row = 4'd2;
        col = 3'd1;
        #1;

        if (pixel_on !== 1'b1)
            $fatal(1, "H font test failed");

        // Test H: row 2, col 0 should be OFF
        col = 3'd0;
        #1;

        if (pixel_on !== 1'b0)
            $fatal(1, "H font test failed");

        // Test space: all pixels OFF
        char_code = 8'h20;
        row = 4'd5;
        col = 3'd3;
        #1;

        if (pixel_on !== 1'b0)
            $fatal(1, "Space font test failed");

        $display("font_rom test PASSED");

        $finish;
    end

endmodule

