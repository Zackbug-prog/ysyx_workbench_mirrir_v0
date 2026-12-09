module tb_immgen;

    reg  [31:0] instr;
    reg  [2:0]  ExtOP;
    wire [31:0] imm;

    immgen dut (
        .instr(instr),
        .ExtOP(ExtOP),
        .imm(imm)
    );

    initial begin
        // I-Type: addi x1, x2, -1
        instr = 32'hfff10093;
        ExtOP = 3'b000;
        #1;
        assert(imm == 32'hffffffff);

        // U-Type
        instr = 32'h123450b7;
        ExtOP = 3'b001;
        #1;
        assert(imm == 32'h12345000);

        // S-Type: sw x5, 12(x10)
        instr = 32'h00552623;
        ExtOP = 3'b010;
        #1;
        assert(imm == 32'h0000000c);

        // B-Type: beq x0, x0, 16
        instr = 32'h00000863;
        ExtOP = 3'b011;
        #1;
        assert(imm == 32'h00000010);

        // J-Type: jal x1, 16
        instr = 32'h010000ef;
        ExtOP = 3'b100;
        #1;
        assert(imm == 32'h00000010);

        $display("ImmGen PASS");
        $finish;
    end

endmodule
