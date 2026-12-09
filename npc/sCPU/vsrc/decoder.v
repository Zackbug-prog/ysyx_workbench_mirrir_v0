module decoder (
    input  wire [7:0] inst,

    output reg  [1:0] rs1_addr,
    output reg  [1:0] rs2_addr,
    output reg  [1:0] rd_addr,

    output reg        reg_write,
    output reg        wb_sel_imm,

    output reg  [7:0] imm_ext,

    output reg        branch_en,
    output reg  [3:0] branch_addr,

    output reg        valid
);

    always @(*) begin
        rs1_addr   = 2'b00;
        rs2_addr   = 2'b00;
        rd_addr    = 2'b00;

        reg_write  = 1'b0;
        wb_sel_imm = 1'b0;

        imm_ext    = 8'b0;

        branch_en   = 1'b0;
        branch_addr = 4'b0;

        valid = 1'b0;

        case (inst[7:6])

            // ADD: 00 rd rs1 rs2
            2'b00: begin
                rs1_addr  = inst[3:2];
                rs2_addr  = inst[1:0];
                rd_addr   = inst[5:4];

                reg_write = 1'b1;
                valid     = 1'b1;
            end

            // LI: 10 rd imm
            2'b10: begin
                rd_addr    = inst[5:4];
                imm_ext    = {4'b0000, inst[3:0]};

                reg_write  = 1'b1;
                wb_sel_imm = 1'b1;
                valid      = 1'b1;
            end

            // BNE: 11 addr rs2
            2'b11: begin
                rs1_addr   = 2'b00;
                rs2_addr   = inst[1:0];

                branch_en   = 1'b1;
                branch_addr = inst[5:2];

                valid = 1'b1;
            end

            // 01: Invalid
            default: begin
                valid = 1'b0;
            end

        endcase
    end

endmodule

