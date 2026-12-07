
module tb_alu;

    reg [31:0] A;
    reg [31:0] B;
    reg [3:0] ALUctr;

    wire [31:0] ALUout;

    alu dut (
        .A(A),
        .B(B),
        .ALUctr(ALUctr),
        .ALUout(ALUout)
    );

    task check;
        input [3:0] op;
        input [31:0] a;
        input [31:0] b;
        input [31:0] expected;

        begin
            ALUctr = op;
            A = a;
            B = b;

            #1;

            if (ALUout !== expected) begin
                $display("ALU ERROR:");
                $display("OP       = %b", op);
                $display("A        = %h", a);
                $display("B        = %h", b);
                $display("Expected = %h", expected);
                $display("Actual   = %h", ALUout);
                $fatal(1, "ALU test failed");
            end
        end
    endtask

    initial begin

        // ADD
        check(4'b0000,
              32'd10, 32'd20, 32'd30);

        // SUB
        check(4'b1000,
              32'd30, 32'd20, 32'd10);

        // SLL
        check(4'b0001,
              32'd1, 32'd4, 32'd16);

        // SLT: -1 < 1
        check(4'b0010,
              32'hFFFFFFFF, 32'd1, 32'd1);

        // SLTU: 0xFFFFFFFF > 1
        check(4'b1010,
              32'hFFFFFFFF, 32'd1, 32'd0);

        // 输出B
        check(4'b0011,
              32'h12345678, 32'hABCDEF01,
              32'hABCDEF01);

        // XOR
        check(4'b0100,
              32'hFF00FF00, 32'h0F0F0F0F,
              32'hF00FF00F);

        // SRL
        check(4'b0101,
              32'h80000000, 32'd1,
              32'h40000000);

        // SRA
        check(4'b1101,
              32'h80000000, 32'd1,
              32'hC0000000);

        // OR
        check(4'b0110,
              32'hF0000000, 32'h0000FFFF,
              32'hF000FFFF);

        // AND
        check(4'b0111,
              32'hFFFFFFFF, 32'h0000FFFF,
              32'h0000FFFF);

        // 移位量为0
        check(4'b0001,
              32'h12345678, 32'd0,
              32'h12345678);

        // 移位量为31
        check(4'b0001,
              32'd1, 32'd31,
              32'h80000000);

        // 加法溢出（32位截断）
        check(4'b0000,
              32'hFFFFFFFF, 32'd1,
              32'h00000000);

        $display("================================");
        $display("ALU TEST PASS");
        $display("================================");

        $finish;

    end

endmodule

