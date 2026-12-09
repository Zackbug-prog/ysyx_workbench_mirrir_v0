
module vga_vram (
    input wire        wr_clk,
    input wire        wr_en,
    input wire [11:0] wr_addr,
    input wire [31:0] wr_data,
    input wire [2:0]  wr_op,

    input wire [11:0] rd_addr,
    output wire [7:0] rd_data,

    input wire [11:0] rd2_addr,
    output wire [7:0] rd2_data
);

    // 4096-byte character VRAM
    reg [7:0] mem [0:4095];

    integer i;

    // Initialize screen with spaces
    initial begin
        for (i = 0; i < 4096; i = i + 1)
            mem[i] = 8'h20;

        $display("VGA VRAM initialized with spaces");
    end

    // CPU / Keyboard write interface
    always @(negedge wr_clk) begin
        if (wr_en) begin

            case (wr_op)

                // SB
                3'b000: begin
                    mem[wr_addr] <= wr_data[7:0];
                end

                // SH
                3'b001: begin
                    mem[wr_addr] <= wr_data[7:0];

                    if (wr_addr != 12'd4095)
                        mem[wr_addr + 12'd1] <= wr_data[15:8];
                end

                // SW
                3'b010: begin
                    mem[wr_addr] <= wr_data[7:0];

                    if (wr_addr <= 12'd4092) begin
                        mem[wr_addr + 12'd1] <= wr_data[15:8];
                        mem[wr_addr + 12'd2] <= wr_data[23:16];
                        mem[wr_addr + 12'd3] <= wr_data[31:24];
                    end
                    else if (wr_addr == 12'd4093) begin
                        mem[4094] <= wr_data[15:8];
                        mem[4095] <= wr_data[23:16];
                    end
                    else if (wr_addr == 12'd4094) begin
                        mem[4095] <= wr_data[15:8];
                    end
                end

                default: begin
                end

            endcase

            $display(
                "[VRAM WRITE] addr=%03x data=%08x op=%b",
                wr_addr, wr_data, wr_op
            );
        end
    end

    // VGA asynchronous read
    assign rd_data = mem[rd_addr];

    // Keyboard scrolling asynchronous read
    assign rd2_data = mem[rd2_addr];

endmodule

