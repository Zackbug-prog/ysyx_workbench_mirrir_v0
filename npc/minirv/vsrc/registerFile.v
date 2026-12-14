module RegisterFile #(
    parameter ADDR_WIDTH = 4,
    parameter DATA_WIDTH = 32
) (
    input wire clk,
    input wire reset,

    input wire [ADDR_WIDTH-1:0] raddr1,
    output wire [DATA_WIDTH-1:0] rdata1,

    input wire [ADDR_WIDTH-1:0] raddr2,
    output wire [DATA_WIDTH-1:0] rdata2,

    input wire [ADDR_WIDTH-1:0] waddr,
    input wire [DATA_WIDTH-1:0] wdata,
    input wire wen,

    // Debug interface
    input wire [ADDR_WIDTH-1:0] debug_addr,
    output wire [DATA_WIDTH-1:0] debug_data
);

    reg [DATA_WIDTH-1:0] rf [0:(2**ADDR_WIDTH)-1];

    always @(posedge clk) begin
        if (reset) begin
            for (integer i = 0; i < (2**ADDR_WIDTH); i = i + 1) begin
                rf[i] <= {DATA_WIDTH{1'b0}};
            end
        end
        else if (wen && (waddr != 0)) begin
            rf[waddr] <= wdata;
        end
    end

    // Read port 1
    assign rdata1 =
        (raddr1 == 0) ? 32'b0 : rf[raddr1];

    // Read port 2
    assign rdata2 =
        (raddr2 == 0) ? 32'b0 : rf[raddr2];

    // Debug read port
    assign debug_data =
        (debug_addr == 0) ? 32'b0 : rf[debug_addr];

endmodule

