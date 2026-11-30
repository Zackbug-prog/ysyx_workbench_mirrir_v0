module top (
    input  wire [10:0] SW,
    output wire [15:0] LEDR
);

    wire [3:0] result;
    wire carry;
    wire overflow;
    wire zero;

    alu4 u_alu4 (
        .A   (SW[3:0]),
        .B   (SW[7:4]),
	.ALUOp (SW[10:8]),
        .Result (result),
	.Carry (carry),
        .Overflow (overflow),
	.Zero (zero)
    );

    assign LEDR[3:0] = result;
    assign LEDR[4] = carry;
    assign LEDR[5] = overflow;
    assign LEDR[6] = zero;
    assign LEDR[15:7] = 9'b0;

endmodule

