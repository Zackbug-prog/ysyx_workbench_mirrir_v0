module add_sub_tb;

    reg  [3:0] A;
    reg  [3:0] B;
    reg        Sub;

    wire [3:0] Result;
    wire       Carry;
    wire       Overflow;
    wire       Zero;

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

    add_sub dut (
        .A(A),
        .B(B),
        .Sub(Sub),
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
                    "ERROR A=%b B=%b Sub=%b Result=%b Expected=%b Carry=%b/%b Overflow=%b/%b Zero=%b/%b",
                    A, B, Sub, Result, exp_result,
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
                for (op = 0; op < 2; op = op + 1) begin

                    A = i[3:0];
                    B = j[3:0];
                    Sub = op[0];

                    if (i >= 8)
                        signed_a = i - 16;
                    else
                        signed_a = i;

                    if (j >= 8)
                        signed_b = j - 16;
                    else
                        signed_b = j;

                    if (op == 0)
                        expected_math = signed_a + signed_b;
                    else
                        expected_math = signed_a - signed_b;

                    expected_result = expected_math[3:0];

                    expected_overflow =
                        (expected_math > 7) ||
                        (expected_math < -8);

                    expected_zero = (expected_result == 0);

                    expected_extended =
                        {1'b0, A} +
                        {1'b0, (B ^ {4{Sub}})} +
                        Sub;

                    expected_carry = expected_extended[4];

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
            $display("PASS: All 512 add/sub tests passed!");
        else
            $display("FAIL: %0d tests failed!", errors);

        $finish;

    end

endmodule
