module top (
    input  wire        clk,
    input  wire [7:0]  SW,
    input  wire [4:0]  BTN,

    output wire [15:0] LEDR,

    // DiffTest debug interface
    output wire [7:0]  debug_pc,
    output wire [7:0]  debug_inst,

    output wire [7:0]  debug_r0,
    output wire [7:0]  debug_r1,
    output wire [7:0]  debug_r2,
    output wire [7:0]  debug_r3
);

    wire reset;
    wire [7:0] led;

    // BTNC: active-high reset
    assign reset = BTN[2];

    // sCPU
    scpu u_scpu (
        .clk        (clk),
        .reset      (reset),

        .led        (led),

        .debug_pc   (debug_pc),
        .debug_inst (debug_inst),

        .debug_r0   (debug_r0),
        .debug_r1   (debug_r1),
        .debug_r2   (debug_r2),
        .debug_r3   (debug_r3)
    );

    // Accumulator R1 -> LEDR[7:0]
    assign LEDR = {8'b0, led};

endmodule

