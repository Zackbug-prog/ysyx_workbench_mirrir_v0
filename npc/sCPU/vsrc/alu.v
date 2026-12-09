module alu (
    input  wire [7:0] src1,
    input  wire [7:0] src2,
    output wire [7:0] result
);

    assign result = src1 + src2;

endmodule

