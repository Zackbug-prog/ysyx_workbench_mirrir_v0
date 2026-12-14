module Execution (
    input wire [31:0] rs1_data,
    input wire [31:0] rs2_data,
    input wire [31:0] imm,

    input wire        alu_src_imm,
    input wire [1:0]  alu_op,

    output reg  [31:0] alu_result,
    output wire [31:0] next_pc
);

    wire [31:0] alu_src2;

    assign alu_src2 =
        alu_src_imm ? imm : rs2_data;

    always @(*) begin

        case (alu_op)

            // ADD
            2'b00:
                alu_result = rs1_data + alu_src2;

            // LUI
            2'b01:
                alu_result = imm;

            default:
                alu_result = 32'b0;

        endcase

    end

    // JALR target:
    // (rs1 + imm) & ~1
    wire [31:0] jalr_target =
        (rs1_data + imm) & 32'hfffffffe;

    assign next_pc = jalr_target;

endmodule

