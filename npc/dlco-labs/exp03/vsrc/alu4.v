module alu4 (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire [2:0] ALUOp,

    output reg  [3:0] Result,
    output reg        Carry,
    output reg        Overflow,
    output reg        Zero
);

    wire sub_control;

    wire [3:0] sub_result;
    wire sub_carry;
    wire sub_overflow;
    wire sub_zero;

    wire less_signed;

    assign sub_control =
        (ALUOp == 3'b001) ||
        (ALUOp == 3'b110) ||
        (ALUOp == 3'b111);

    add_sub u_add_sub (
        .A        (A),
        .B        (B),
        .Sub      (sub_control),
        .Result   (sub_result),
        .Carry    (sub_carry),
        .Overflow (sub_overflow),
        .Zero     (sub_zero)
    );

    assign less_signed = sub_result[3] ^ sub_overflow;

    always @(*) begin

        Result   = 4'b0000;
        Carry    = 1'b0;
        Overflow = 1'b0;
        Zero     = 1'b0;

        case (ALUOp)

            3'b000: begin
                Result   = sub_result;
                Carry    = sub_carry;
                Overflow = sub_overflow;
            end

            3'b001: begin
                Result   = sub_result;
                Carry    = sub_carry;
                Overflow = sub_overflow;
            end

            3'b010: begin
                Result = ~A;
            end

            3'b011: begin
                Result = A & B;
            end

            3'b100: begin
                Result = A | B;
            end

            3'b101: begin
                Result = A ^ B;
            end

            3'b110: begin
                Result = {3'b000, less_signed};
            end

            3'b111: begin
                Result = {3'b000, sub_zero};
            end

            default: begin
                Result = 4'b0000;
            end

        endcase

        Zero = ~(|Result);

    end

endmodule
