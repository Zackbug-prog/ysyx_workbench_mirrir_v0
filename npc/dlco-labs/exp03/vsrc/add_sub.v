module add_sub (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire       Sub,

    output wire [3:0] Result,
    output wire       Carry,
    output wire       Overflow,
    output wire       Zero
);

    wire [3:0] t_no_Cin;
    wire [4:0] extended_sum;

    assign t_no_Cin = B ^ {4{Sub}};

    assign extended_sum =
        {1'b0, A} + {1'b0, t_no_Cin} + Sub;

    assign Result = extended_sum[3:0];

    assign Carry = extended_sum[4];

    assign Overflow =
        (A[3] == t_no_Cin[3]) &&
        (Result[3] != A[3]);

    assign Zero = ~(|Result);

endmodule
