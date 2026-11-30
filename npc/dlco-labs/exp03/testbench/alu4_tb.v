module alu4_tb;

    reg [3:0] A;
    reg [3:0] B;
    reg [2:0] ALUOp;

    wire [3:0] Result;
    wire Carry;
    wire Overflow;
    wire Zero;

    integer i;
    integer j;
    integer op;

    integer signed signed_a;
    integer signed signed_b;
    integer signed expected_math;

    integer errors;

    reg [3:0] expected_result;
    reg [4:0] expected_extended;

    reg expected_carry;
    reg expected_overflow;
    reg expected_zero;

    alu4 dut (
        .A(A),
        .B(B),
        .ALUOp(ALUOp),
        .Result(Result),
        .Carry(Carry),
        .Overflow(Overflow),
        .Zero(Zero)
    );

    task check;
        input [3:0] exp_result;
        input exp_carry;
        input exp_overflow;
        input exp_zero;

        begin
            if (Result !== exp_result ||
                Carry !== exp_carry ||
                Overflow !== exp_overflow ||
                Zero !== exp_zero) begin

                $display(
                    "ERROR A=%b B=%b OP=%b Result=%b Expected=%b Carry=%b/%b Overflow=%b/%b Zero=%b/%b",
                    A, B, ALUOp,
                    Result, exp_result,
                    Carry, exp_carry,
                    Overflow, exp_overflow,
                    Zero, exp_zero
                );

                errors = errors + 1;
            end
        end
    endtask

    initial begin

        errors = 0;

        for (i = 0; i < 16; i = i + 1) begin
            for (j = 0; j < 16; j = j + 1) begin
                for (op = 0; op < 8; op = op + 1) begin

                    A = i[3:0];
                    B = j[3:0];
                    ALUOp = op[2:0];

                    if (i >= 8)
                        signed_a = i - 16;
                    else
                        signed_a = i;

                    if (j >= 8)
                        signed_b = j - 16;
                    else
                        signed_b = j;

                    expected_result = 4'b0000;
                    expected_carry = 1'b0;
                    expected_overflow = 1'b0;

                    case (op)

                        0: begin
                            expected_math = signed_a + signed_b;
                            expected_result = expected_math[3:0];

                            expected_extended =
                                {1'b0, A} + {1'b0, B};

                            expected_carry = expected_extended[4];

                            expected_overflow =
                                (expected_math > 7) ||
                                (expected_math < -8);
                        end

                        1: begin
                            expected_math = signed_a - signed_b;
                            expected_result = expected_math[3:0];

                            expected_extended =
                                {1'b0, A} +
                                {1'b0, (B ^ 4'b1111)} +
                                5'b00001;

                            expected_carry = expected_extended[4];

                            expected_overflow =
                                (expected_math > 7) ||
                                (expected_math < -8);
                        end

                        2: begin
                            expected_result = ~A;
                        end

                        3: begin
                            expected_result = A & B;
                        end

                        4: begin
                            expected_result = A | B;
                        end

                        5: begin
                            expected_result = A ^ B;
                        end

                        6: begin
                            if (signed_a < signed_b)
                                expected_result = 4'b0001;
                            else
                                expected_result = 4'b0000;
                        end

                        7: begin
                            if (signed_a == signed_b)
                                expected_result = 4'b0001;
                            else
                                expected_result = 4'b0000;
                        end

                    endcase

                    expected_zero = (expected_result == 4'b0000);

                    #1;

                    check(
                        expected_result,
                        expected_carry,
                        expected_overflow,
                        expected_zero
                    );

                end
            end
        end

        if (errors == 0)
            $display("PASS: All 2048 ALU tests passed!");
        else
            $display("FAIL: %0d ALU tests failed!", errors);

        $finish;

    end

endmodule
