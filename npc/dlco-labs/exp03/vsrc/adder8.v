module adder8 (
    input  wire [7:0] A,
    input  wire [7:0] B,

    output wire [7:0] Sum,
    output wire       Carry,
    output wire       Overflow
);

    wire [8:0] extended_sum;

    assign extended_sum = {1'b0, A} + {1'b0, B};

    assign Sum = extended_sum[7:0];

    assign Carry = extended_sum[8];

    assign Overflow = (A[7] == B[7]) &&
                      (Sum[7] != A[7]);

endmodule
