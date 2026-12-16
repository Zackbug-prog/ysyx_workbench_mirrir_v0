module Fetch #(
    parameter integer MAX_REQ_DELAY = 8
) (
    input wire clk,
    input wire reset,

    input wire        pc_sel,
    input wire [31:0] next_pc,
    input wire        fetch_enable,

    output reg  [31:0] pc,
    output wire [31:0] pc_plus4,

    // IFU SimpleBus
    output wire        ifu_reqValid,
    output wire [31:0] ifu_raddr,
    input  wire        ifu_respValid,
    output wire        inst_valid
);

    localparam [2:0] IFU_IDLE  = 3'd0;
    localparam [2:0] IFU_DELAY = 3'd1;
    localparam [2:0] IFU_REQ   = 3'd2;
    localparam [2:0] IFU_WAIT  = 3'd3;
    localparam [2:0] IFU_EXEC  = 3'd4;

    reg [2:0] state;
    reg [31:0] ifu_lfsr;
    reg [31:0] delay_count;

    wire [31:0] lfsr_feedback =
        {ifu_lfsr[30:0],
         (ifu_lfsr[31] ^ ifu_lfsr[21] ^
          ifu_lfsr[1]  ^ ifu_lfsr[0])};

    // Convert the LFSR state into a request-side delay in [1, MAX_REQ_DELAY].
    function [31:0] request_delay;
        input [31:0] random_value;
        begin
            request_delay = (random_value % MAX_REQ_DELAY) + 1;
        end
    endfunction

    assign pc_plus4 = pc + 32'd4;
    assign ifu_reqValid = (state == IFU_REQ);
    assign ifu_raddr = pc;
    assign inst_valid = (state == IFU_EXEC);

    always @(posedge clk) begin
        if (reset) begin
            state      <= IFU_IDLE;
            pc         <= 32'h80000000;
            ifu_lfsr   <= 32'h13579bdf;
            delay_count <= 32'd0;
        end else begin
            case (state)
                IFU_IDLE: begin
                    // A new fetch transaction starts here. Generate its
                    // request delay once; do not regenerate while waiting.
                    delay_count <= request_delay(ifu_lfsr);
                    ifu_lfsr <= lfsr_feedback;
                    state <= IFU_DELAY;
                end

                IFU_DELAY: begin
                    if (delay_count <= 1) begin
                        delay_count <= 0;
                        state <= IFU_REQ;
                    end else begin
                        delay_count <= delay_count - 1;
                    end
                end

                IFU_REQ: begin
                    // No reqReady in this protocol: the request is accepted
                    // on this rising edge and is asserted for one cycle.
                    state <= IFU_WAIT;
                end

                IFU_WAIT: begin
                    if (ifu_respValid)
                        state <= IFU_EXEC;
                end

                IFU_EXEC: begin
                    if (fetch_enable) begin
                        state <= IFU_IDLE;
                        if (pc_sel)
                            pc <= next_pc;
                        else
                            pc <= pc_plus4;
                    end
                end

                default: begin
                    state <= IFU_IDLE;
                end
            endcase
        end
    end

endmodule

