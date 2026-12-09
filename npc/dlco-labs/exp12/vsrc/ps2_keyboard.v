
module ps2_keyboard (
    input  wire       clk,
    input  wire       resetn,
    input  wire       ps2_clk,
    input  wire       ps2_data,

    output reg  [7:0] keycode,
    output reg        key_valid
);

    reg [9:0] buffer;
    reg [3:0] count;
    reg [2:0] ps2_clk_sync;

    always @(posedge clk) begin
        ps2_clk_sync <= {ps2_clk_sync[1:0], ps2_clk};
    end

    wire sampling = ps2_clk_sync[2] & ~ps2_clk_sync[1];

    always @(posedge clk) begin
        if (!resetn) begin
            count     <= 0;
            keycode   <= 0;
            key_valid <= 0;
        end else begin
            key_valid <= 0;

            if (sampling) begin
                if (count == 4'd10) begin
                    if ((buffer[0] == 0) &&
                        (ps2_data == 1) &&
                        (^buffer[9:1])) begin

                        keycode   <= buffer[8:1];
                        key_valid <= 1'b1;

                        $display("[PS2] keycode = %02x",
                                 buffer[8:1]);
                    end

                    count <= 0;
                end else begin
                    buffer[count] <= ps2_data;
                    count <= count + 1'b1;
                end
            end
        end
    end

endmodule

