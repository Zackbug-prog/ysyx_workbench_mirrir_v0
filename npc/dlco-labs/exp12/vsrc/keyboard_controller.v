
module keyboard_controller (
    input  wire       clk,
    input  wire       rst,

    input  wire [7:0] scan_code,
    input  wire       valid,

    // ASCII event interface
    output reg  [7:0] ascii_data,
    output reg        ascii_valid,

    // Debug
    output reg  [7:0] current_scan,
    output reg  [7:0] key_count,

    // Modifier states
    output reg        left_shift,
    output reg        right_shift,
    output reg        left_ctrl,
    output reg        right_ctrl,
    output reg        caps_lock
);

    reg break_pending;
    reg extended_pending;

    wire shift_active;
    wire [7:0] ascii;

    assign shift_active = left_shift | right_shift;

    scan_to_ascii u_ascii (
        .scan(scan_code),
        .shift(shift_active),
        .caps(caps_lock),
        .ascii(ascii)
    );

    always @(posedge clk) begin

        if (rst) begin

            break_pending  <= 1'b0;
            extended_pending <= 1'b0;

            left_shift  <= 1'b0;
            right_shift <= 1'b0;
            left_ctrl   <= 1'b0;
            right_ctrl  <= 1'b0;
            caps_lock   <= 1'b0;

            ascii_data  <= 8'h00;
            ascii_valid <= 1'b0;

            current_scan <= 8'h00;
            key_count <= 8'h00;

        end

        else begin

            // Default: no character event
            ascii_valid <= 1'b0;

            if (valid) begin

                // E0: extended key prefix
                if (scan_code == 8'hE0) begin
                    extended_pending <= 1'b1;
                end

                // F0: key release prefix
                else if (scan_code == 8'hF0) begin
                    break_pending <= 1'b1;
                end

                else begin

                    // Modifier keys
                    if (!extended_pending) begin

                        case (scan_code)

                            // Left Shift
                            8'h12:
                                left_shift <= !break_pending;

                            // Right Shift
                            8'h59:
                                right_shift <= !break_pending;

                            // Left Ctrl
                            8'h14:
                                left_ctrl <= !break_pending;

                            // Caps Lock: toggle only on key press
                            8'h58: begin
                                if (!break_pending)
                                    caps_lock <= !caps_lock;
                            end

                            default: begin

                                // Normal character key
                                if (!break_pending &&
                                    ascii != 8'h00 &&
                                    !left_ctrl &&
                                    !right_ctrl) begin

                                    ascii_data <= ascii;
                                    ascii_valid <= 1'b1;

                                    current_scan <= scan_code;
                                    key_count <= key_count + 1'b1;

                                end

                            end

                        endcase

                    end

                    else begin

                        // Extended right Ctrl
                        if (scan_code == 8'h14)
                            right_ctrl <= !break_pending;

                    end

                    // Clear prefixes after processing one scan code
                    break_pending <= 1'b0;
                    extended_pending <= 1'b0;

                end

            end

        end

    end

endmodule

