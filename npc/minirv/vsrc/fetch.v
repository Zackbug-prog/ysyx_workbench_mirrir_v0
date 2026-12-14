module Fetch (
    input wire clk,
    input wire reset,

    input wire        pc_sel,
    input wire [31:0] next_pc,

    output reg  [31:0] pc,
    output wire [31:0] pc_plus4
);

    assign pc_plus4 = pc + 32'd4;

    always @(posedge clk) begin

        if (reset)
            pc <= 32'h80000000;

        else if (pc_sel)
            pc <= next_pc;

        else
            pc <= pc_plus4;

    end

endmodule

