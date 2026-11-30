module ripple_adder4 (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire       Cin,
    output wire [3:0] Sum,
    output wire       Cout
);

    wire [4:0] carry;

    assign carry[0] = Cin;

    genvar i;

    generate
        for (i = 0; i < 4; i = i + 1) begin : ADDER_STAGE

            full_adder u_full_adder (
                .A    (A[i]),
                .B    (B[i]),
                .Cin  (carry[i]),
                .Sum  (Sum[i]),
                .Cout (carry[i+1])
            );

        end
    endgenerate

    assign Cout = carry[4];

endmodule
