module LoadStore #(
    parameter integer MAX_REQ_DELAY = 8
) (
    input  wire        clk,
    input  wire        reset,

    input  wire [31:0] addr,
    input  wire [31:0] store_data,
    input  wire [31:0] lsu_rdata,

    input  wire        start,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire        mem_byte,
    input  wire        lsu_respValid,

    // LSU SimpleBus
    output wire        reqValid,
    output wire [31:0] lsu_addr,
    output wire        lsu_wen,
    output wire [31:0] lsu_wdata,
    output wire [3:0]  lsu_wmask,

    output wire [31:0] load_data,
    output wire        done
);

    localparam [2:0] LSU_IDLE  = 3'd0;
    localparam [2:0] LSU_DELAY = 3'd1;
    localparam [2:0] LSU_REQ   = 3'd2;
    localparam [2:0] LSU_WAIT  = 3'd3;

    reg [2:0] state;
    reg [31:0] lsu_lfsr;
    reg [31:0] delay_count;

    reg [31:0] addr_reg;
    reg [31:0] store_data_reg;
    reg        mem_read_reg;
    reg        mem_write_reg;
    reg        mem_byte_reg;

    reg [31:0] wdata_reg;
    reg [3:0]  wmask_reg;

    wire [31:0] lfsr_feedback =
        {lsu_lfsr[30:0],
         (lsu_lfsr[31] ^ lsu_lfsr[21] ^
          lsu_lfsr[1]  ^ lsu_lfsr[0])};

    function [31:0] request_delay;
        input [31:0] random_value;
        begin
            request_delay = (random_value % MAX_REQ_DELAY) + 1;
        end
    endfunction

    assign reqValid = (state == LSU_REQ);
    assign lsu_addr = {addr_reg[31:2], 2'b00};
    assign lsu_wen = mem_write_reg;
    assign lsu_wdata = wdata_reg;
    assign lsu_wmask = wmask_reg;

    // The response is consumed in the cycle in which respValid is high.
    assign done = (state == LSU_WAIT) && lsu_respValid;

    // Byte/word load extraction. lsu_rdata is held by the memory model
    // through the response sampling edge.
    assign load_data = mem_read_reg
        ? (mem_byte_reg
            ? ((lsu_rdata >> (addr_reg[1:0] * 8)) & 32'h000000ff)
            : lsu_rdata)
        : 32'b0;

    always @(posedge clk) begin
        if (reset) begin
            state          <= LSU_IDLE;
            lsu_lfsr       <= 32'h2468ace1;
            delay_count    <= 0;
            addr_reg       <= 0;
            store_data_reg <= 0;
            mem_read_reg   <= 0;
            mem_write_reg  <= 0;
            mem_byte_reg   <= 0;
            wdata_reg      <= 0;
            wmask_reg      <= 0;
        end else begin
            case (state)
                LSU_IDLE: begin
                    if (start) begin
                        // Latch all request fields before the random delay.
                        addr_reg       <= addr;
                        store_data_reg <= store_data;
                        mem_read_reg   <= mem_read;
                        mem_write_reg  <= mem_write;
                        mem_byte_reg   <= mem_byte;
                        delay_count    <= request_delay(lsu_lfsr);
                        lsu_lfsr       <= lfsr_feedback;

                        if (mem_write) begin
                            if (mem_byte) begin
                                wdata_reg <= store_data << (addr[1:0] * 8);
                                wmask_reg <= 4'b0001 << addr[1:0];
                            end else begin
                                wdata_reg <= store_data;
                                wmask_reg <= 4'b1111;
                            end
                        end else begin
                            wdata_reg <= 0;
                            wmask_reg <= 0;
                        end

                        state <= LSU_DELAY;
                    end
                end

                LSU_DELAY: begin
                    if (delay_count <= 1) begin
                        delay_count <= 0;
                        state <= LSU_REQ;
                    end else begin
                        delay_count <= delay_count - 1;
                    end
                end

                LSU_REQ: begin
                    // Request is accepted on this edge; pulse valid once.
                    state <= LSU_WAIT;
                end

                LSU_WAIT: begin
                    if (lsu_respValid)
                        state <= LSU_IDLE;
                end

                default: begin
                    state <= LSU_IDLE;
                end
            endcase
        end
    end

endmodule

