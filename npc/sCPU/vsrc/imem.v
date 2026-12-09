module imem (
    input  wire [7:0] addr,
    output reg  [7:0] inst
);

    always @(*) begin
        case (addr)
            8'd0: inst = 8'h81; // LI R0, 1
            8'd1: inst = 8'h90; // LI R1, 0
            8'd2: inst = 8'hA1; // LI R2, 1
            8'd3: inst = 8'hBB; // LI R3, 11

            8'd4: inst = 8'h14; // ADD R1,R1,R0
            8'd5: inst = 8'h02; // ADD R0,R0,R2
            8'd6: inst = 8'hD3; // BNE 4,R3

            default: inst = 8'h40; // Invalid
        endcase
    end

endmodule

