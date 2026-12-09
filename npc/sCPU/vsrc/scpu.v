module scpu (
    input  wire       clk,
    input  wire       reset,

    output wire [7:0] led,

    output wire [7:0] debug_pc,
    output wire [7:0] debug_inst,

    output wire [7:0] debug_r0,
    output wire [7:0] debug_r1,
    output wire [7:0] debug_r2,
    output wire [7:0] debug_r3
);

    // Internal signals
    wire [7:0] pc_addr;
    wire [7:0] inst;

    wire [1:0] rs1_addr;
    wire [1:0] rs2_addr;
    wire [1:0] rd_addr;

    wire reg_write;
    wire wb_sel_imm;
    wire [7:0] imm_ext;

    wire branch_en;
    wire [3:0] branch_addr;
    wire valid;

    wire [7:0] rdata1;
    wire [7:0] rdata2;
    wire [7:0] wdata;

    wire [7:0] alu_result;

    wire branch_taken;
    wire pc_en;
    wire reg_we;

    // PC
    pc u_pc (
        .clk          (clk),
        .reset        (reset),
        .pc_en        (pc_en),
        .branch_taken (branch_taken),
        .branch_addr  (branch_addr),
        .pc_addr      (pc_addr)
    );

    // Instruction ROM
    imem u_imem (
        .addr (pc_addr),
        .inst (inst)
    );

    // Decoder
    decoder u_decoder (
        .inst         (inst),
        .rs1_addr     (rs1_addr),
        .rs2_addr     (rs2_addr),
        .rd_addr      (rd_addr),
        .reg_write    (reg_write),
        .wb_sel_imm   (wb_sel_imm),
        .imm_ext      (imm_ext),
        .branch_en    (branch_en),
        .branch_addr  (branch_addr),
        .valid        (valid)
    );

    // Register File
    assign reg_we = reg_write && valid && !reset;

    regfile u_regfile (
        .clk       (clk),
        .reset     (reset),

        .raddr1    (rs1_addr),
        .raddr2    (rs2_addr),
        .rdata1    (rdata1),
        .rdata2    (rdata2),

        .we        (reg_we),
        .waddr     (rd_addr),
        .wdata     (wdata),

        .debug_r0  (debug_r0),
        .debug_r1  (debug_r1),
        .debug_r2  (debug_r2),
        .debug_r3  (debug_r3)
    );

    // ALU
    alu u_alu (
        .src1   (rdata1),
        .src2   (rdata2),
        .result (alu_result)
    );

    // Write Back
    assign wdata = wb_sel_imm ? imm_ext : alu_result;

    // BNE condition
    assign branch_taken =
        branch_en && (rdata1 != rdata2);

    // Stop PC when invalid instruction is encountered
    assign pc_en = valid;

    // Debug
    assign debug_pc   = pc_addr;
    assign debug_inst = inst;

    // LED displays accumulator
    assign led = debug_r1;

endmodule

