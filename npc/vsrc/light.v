module light(
    input clk,
    input rst,
    output reg [15:0] led
);

    reg [31:0] count;

    always @(posedge clk) begin
        if (rst) begin
            led <= 16'h0001;
            count <= 32'd0;
        end
        else begin
            if (count >= 32'd5000000) begin
                count <= 32'd0;
                led <= {led[14:0], led[15]};
            end
            else begin
                count <= count + 1'b1;
            end
        end
    end

endmodule
