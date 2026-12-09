module cpu (
    input         clock,
    input         reset,

    // Instruction Memory
    output [31:0] imemaddr,
    input  [31:0] imemdataout,
    output        imemclk,

    // Data Memory
    output [31:0] dmemrdaddr,
    output [31:0] dmemwraddr,
    input  [31:0] dmemdataout,
    output [31:0] dmemdatain,
    output        dmemrdclk,
    output        dmemwrclk,
    output        dmemrden,
    output        dmemwren,
    output [2:0]  dmemop,

    // Debug
    output [31:0] debug_pc
);

    reg [31:0] pc;
    wire [31:0] next_pc;

    wire [31:0] instr = imemdataout;

    wire [4:0] rs1 = instr[19:15];
    wire [4:0] rs2 = instr[24:20];
    wire [4:0] rd  = instr[11:7];

    wire [2:0] ExtOP;
    wire RegWr;
    wire reg_write_en = RegWr && !reset;
    wire ALUAsrc;
    wire [1:0] ALUBsrc;
    wire [3:0] ALUctr;
    wire [2:0] Branch;
    wire MemtoReg;
    wire MemWr;
    wire [2:0] MemOP;

    wire [31:0] imm;
    wire [31:0] busA;
    wire [31:0] busB;
    wire [31:0] aluA;
    wire [31:0] aluB;
    wire [31:0] aluout;

    wire [31:0] pc_plus4;
    wire [31:0] branch_target;
    wire [31:0] jalr_target;

    wire zero;
    wire less;
    wire take_branch;

    wire [31:0] writeback;

    // Decoder
    decoder u_decoder (
        .instr(instr),
        .ExtOP(ExtOP),
        .RegWr(RegWr),
        .ALUAsrc(ALUAsrc),
        .ALUBsrc(ALUBsrc),
        .ALUctr(ALUctr),
        .Branch(Branch),
        .MemtoReg(MemtoReg),
        .MemWr(MemWr),
        .MemOP(MemOP)
    );

    // Immediate Generator
    immgen u_immgen (
        .instr(instr),
        .ExtOP(ExtOP),
        .imm(imm)
    );

    // Register File
    regfile u_regfile (
        .WrClk(clock),
        .RegWr(reg_write_en),
        .Ra(rs1),
        .Rb(rs2),
        .Rw(rd),
        .busW(writeback),
        .busA(busA),
        .busB(busB)
    );

    // ALU input selection
    assign aluA = ALUAsrc ? pc : busA;

    assign aluB = (ALUBsrc == 2'b00) ? busB :
                  (ALUBsrc == 2'b01) ? imm  :
                  (ALUBsrc == 2'b10) ? 32'd4 :
                                       32'b0;

    // ALU
    alu u_alu (
        .A(aluA),
        .B(aluB),
        .ALUctr(ALUctr),
        .ALUout(aluout)
    );

    assign zero = (aluout == 32'b0);
    assign less = aluout[0];

    // Branch decision
    assign take_branch =
        (Branch == 3'b001) ||
        (Branch == 3'b010) ||
        ((Branch == 3'b100) && zero) ||
        ((Branch == 3'b101) && !zero) ||
        ((Branch == 3'b110) && less) ||
        ((Branch == 3'b111) && !less);

    // PC calculation
    assign pc_plus4 = pc + 32'd4;
    assign branch_target = pc + imm;
    assign jalr_target = (busA + imm) & 32'hfffffffe;

    assign next_pc =
        reset ? 32'b0 :
        (Branch == 3'b010) ? jalr_target :
        take_branch ? branch_target :
        pc_plus4;

    // Register writeback
    assign writeback = MemtoReg ? dmemdataout : aluout;

    // Data Memory
    assign dmemrdaddr = aluout;
    assign dmemwraddr = aluout;
    assign dmemdatain = busB;

    assign dmemrden = MemtoReg && !reset;
    assign dmemwren = MemWr && !reset;
    assign dmemop = MemOP;

    assign dmemrdclk = clock;
    assign dmemwrclk = clock;
    assign imemclk = clock;

    // Instruction memory reads the next PC
    assign imemaddr = next_pc;

    // PC update
    always @(negedge clock) begin
        if (reset)
            pc <= 32'b0;
        else
            pc <= next_pc;
    end

    assign debug_pc = pc;

    // =====================================
// Temporary CPU Debug
// =====================================

integer debug_count = 0;

always @(negedge clock) begin
    if (debug_count < 20) begin

        $display(
            "[CPU DEBUG] PC=%08h INSTR=%08h RESET=%b NEXT_PC=%08h",
            pc,
            instr,
            reset,
            next_pc
        );

        $display(
            "  IMM=%08h ALUOUT=%08h RD=%0d REGWR=%b WB=%08h",
            imm,
            aluout,
            rd,
            RegWr,
            writeback
        );

        debug_count = debug_count + 1;
    end
end
endmodule

