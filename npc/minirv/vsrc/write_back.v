module Writeback (
    input wire [31:0] alu_result,
    input wire [31:0] load_data,
    input wire [31:0] pc_plus4,

    input wire [1:0] wb_sel,

    input wire reg_write,
    input wire valid,
    input wire [3:0] rd_addr,

    output reg  [31:0] rd_data,
    output wire rf_wen
);

    always @(*) begin

        case (wb_sel)

            // ALU result
            2'b00:
                rd_data = alu_result;

            // Load result
            2'b01:
                rd_data = load_data;

            // PC + 4
            2'b10:
                rd_data = pc_plus4;

            default:
                rd_data = 32'b0;

        endcase

    end

    // Do not write x0 or invalid instructions
    assign rf_wen =
        reg_write && valid && (rd_addr != 0);

endmodule

