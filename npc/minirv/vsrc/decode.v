module Decode (
    input  wire [31:0] inst,

    output wire [3:0] rs1_addr,
    output wire [3:0] rs2_addr,
    output wire [3:0] rd_addr,

    output reg  [31:0] imm,

    output reg         valid,
    output reg         reg_write,

    output reg         alu_src_imm,
    output reg  [1:0]  alu_op,
    output reg  [1:0]  wb_sel,

    output reg         mem_read,
    output reg         mem_write,
    output reg         mem_byte,

    output reg         pc_sel,
    output reg         ebreak
);

    wire [6:0] opcode = inst[6:0];
    wire [2:0] funct3 = inst[14:12];
    wire [6:0] funct7 = inst[31:25];

    // RV32E register addresses
    assign rd_addr  = inst[10:7];
    assign rs1_addr = inst[18:15];
    assign rs2_addr = inst[23:20];

    // Check register index range: x0-x15
    wire rd_valid  = (inst[11] == 1'b0);
    wire rs1_valid = (inst[19] == 1'b0);
    wire rs2_valid = (inst[24] == 1'b0);

    always @(*) begin

        // Default control signals
        imm         = 32'b0;

        valid       = 1'b0;
        reg_write   = 1'b0;

        alu_src_imm = 1'b0;
        alu_op      = 2'b00;
        wb_sel      = 2'b00;

        mem_read    = 1'b0;
        mem_write   = 1'b0;
        mem_byte    = 1'b0;

        pc_sel      = 1'b0;
        ebreak      = 1'b0;

        case (opcode)

            // =========================
            // ADDI
            // =========================
            7'b0010011: begin
                if (funct3 == 3'b000 && rs1_valid && rd_valid) begin

                    valid       = 1'b1;
                    reg_write   = 1'b1;

                    alu_src_imm = 1'b1;
                    alu_op      = 2'b00;

                    wb_sel      = 2'b00;

                    imm = {{20{inst[31]}}, inst[31:20]};
                end
            end

            // =========================
            // ADD
            // =========================
            7'b0110011: begin
                if (funct3 == 3'b000 &&
                    funct7 == 7'b0000000 &&
                    rs1_valid && rs2_valid && rd_valid) begin

                    valid       = 1'b1;
                    reg_write   = 1'b1;

                    alu_src_imm = 1'b0;
                    alu_op      = 2'b00;

                    wb_sel      = 2'b00;
                end
            end

            // =========================
            // LUI
            // =========================
            7'b0110111: begin
                if (rd_valid) begin

                    valid       = 1'b1;
                    reg_write   = 1'b1;

                    alu_op      = 2'b01;
                    wb_sel      = 2'b00;

                    imm = {inst[31:12], 12'b0};
                end
            end

            // =========================
            // LW / LBU
            // =========================
            7'b0000011: begin

                if (rs1_valid && rd_valid) begin

                    if (funct3 == 3'b010) begin
                        // LW

                        valid       = 1'b1;
                        reg_write   = 1'b1;

                        alu_src_imm = 1'b1;
                        alu_op      = 2'b00;

                        mem_read    = 1'b1;
                        mem_byte    = 1'b0;

                        wb_sel      = 2'b01;

                        imm = {{20{inst[31]}}, inst[31:20]};
                    end

                    else if (funct3 == 3'b100) begin
                        // LBU

                        valid       = 1'b1;
                        reg_write   = 1'b1;

                        alu_src_imm = 1'b1;
                        alu_op      = 2'b00;

                        mem_read    = 1'b1;
                        mem_byte    = 1'b1;

                        wb_sel      = 2'b01;

                        imm = {{20{inst[31]}}, inst[31:20]};
                    end
                end
            end

            // =========================
            // SW / SB
            // =========================
            7'b0100011: begin

                if (rs1_valid && rs2_valid) begin

                    if (funct3 == 3'b010) begin
                        // SW

                        valid       = 1'b1;

                        alu_src_imm = 1'b1;
                        alu_op      = 2'b00;

                        mem_write   = 1'b1;
                        mem_byte    = 1'b0;

                        imm = {
                            {20{inst[31]}},
                            inst[31:25],
                            inst[11:7]
                        };
                    end

                    else if (funct3 == 3'b000) begin
                        // SB

                        valid       = 1'b1;

                        alu_src_imm = 1'b1;
                        alu_op      = 2'b00;

                        mem_write   = 1'b1;
                        mem_byte    = 1'b1;

                        imm = {
                            {20{inst[31]}},
                            inst[31:25],
                            inst[11:7]
                        };
                    end
                end
            end

            // =========================
            // JALR
            // =========================
            7'b1100111: begin

                if (funct3 == 3'b000 &&
                    rs1_valid && rd_valid) begin

                    valid       = 1'b1;
                    reg_write   = 1'b1;

                    alu_src_imm = 1'b1;
                    alu_op      = 2'b00;

                    wb_sel      = 2'b10;

                    pc_sel      = 1'b1;

                    imm = {{20{inst[31]}}, inst[31:20]};
                end
            end

            default: begin
                // Unsupported instruction
            end

        endcase

        // EBREAK: exact instruction encoding
        if (inst == 32'h00100073) begin
            valid  = 1'b1;
            ebreak = 1'b1;
        end

    end

endmodule

