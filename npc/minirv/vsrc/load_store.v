module LoadStore (
    input wire [31:0] addr,
    input wire [31:0] store_data,
    input wire [31:0] dmem_rdata,

    input wire mem_read,
    input wire mem_write,
    input wire mem_byte,

    output wire [31:0] dmem_addr,
    output reg  [31:0] dmem_wdata,
    output reg  [3:0]  dmem_wmask,

    output wire dmem_re,
    output wire dmem_we,

    output reg  [31:0] load_data
);

    // Align memory address to 4-byte boundary
    assign dmem_addr = {addr[31:2], 2'b00};

    assign dmem_re = mem_read;
    assign dmem_we = mem_write;

    // Store data and byte mask
    always @(*) begin

        dmem_wdata = 32'b0;
        dmem_wmask = 4'b0000;

        if (mem_write) begin

            if (mem_byte) begin

                dmem_wdata =
                    store_data << (addr[1:0] * 8);

                dmem_wmask =
                    4'b0001 << addr[1:0];

            end

            else begin

                dmem_wdata = store_data;
                dmem_wmask = 4'b1111;

            end

        end

    end

    // Load data selection
    always @(*) begin

        load_data = 32'b0;

        if (mem_read) begin

            if (mem_byte) begin

                load_data =
                    (dmem_rdata >> (addr[1:0] * 8))
                    & 32'h000000ff;

            end

            else begin

                load_data = dmem_rdata;

            end

        end

    end

endmodule

