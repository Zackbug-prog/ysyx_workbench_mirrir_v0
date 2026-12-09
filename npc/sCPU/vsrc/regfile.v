module regfile (
    input  wire       clk,
    input  wire       reset,

    input  wire [1:0] raddr1,
    input  wire [1:0] raddr2,
    output wire [7:0] rdata1,
    output wire [7:0] rdata2,

    input  wire       we,
    input  wire [1:0] waddr,
    input  wire [7:0] wdata,

    output wire [7:0] debug_r0,
    output wire [7:0] debug_r1,
    output wire [7:0] debug_r2,
    output wire [7:0] debug_r3
);

    reg [7:0] regs [0:3];

    // Asynchronous read
    assign rdata1 = regs[raddr1];
    assign rdata2 = regs[raddr2];

    // Debug outputs
    assign debug_r0 = regs[0];
    assign debug_r1 = regs[1];
    assign debug_r2 = regs[2];
    assign debug_r3 = regs[3];

    // Synchronous write
    integer i;

    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 4; i = i + 1)
                regs[i] <= 8'd0;
        end
        else if (we) begin
            regs[waddr] <= wdata;
        end
    end

endmodule

