module pc (
    input  wire       clk,
    input  wire       reset,
    input  wire       pc_en,
    input  wire       branch_taken,
    input  wire [3:0] branch_addr,
    output reg  [7:0] pc_addr
);

    always @(posedge clk) begin
        if (reset)
            pc_addr <= 8'd0;
        else if (pc_en) begin
            if (branch_taken)
                pc_addr <= {4'b0000, branch_addr};
            else
                pc_addr <= pc_addr + 8'd1;
        end
    end

endmodule

