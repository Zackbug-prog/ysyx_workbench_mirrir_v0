
module tb_dmem;

    reg clk;

    reg rd_en;
    reg wr_en;

    reg [16:0] rd_addr;
    reg [16:0] wr_addr;

    reg [31:0] wdata;
    reg [2:0] MemOP;

    wire [31:0] rdata;

    dmem dut (
        .rd_clk(clk),
        .wr_clk(clk),
        .rd_en(rd_en),
        .wr_en(wr_en),
        .rd_addr(rd_addr),
        .wr_addr(wr_addr),
        .wdata(wdata),
        .MemOP(MemOP),
        .rdata(rdata)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    // 写存储器
    task write_mem;
        input [16:0] addr;
        input [31:0] data;
        input [2:0] op;

        begin
            @(posedge clk);
            #1;

            wr_addr = addr;
            wdata = data;
            MemOP = op;
            wr_en = 1;

            @(negedge clk);
            #1;

            wr_en = 0;
        end
    endtask

    // 读取并检查
    task read_check;
        input [16:0] addr;
        input [2:0] op;
        input [31:0] expected;

        begin
            @(negedge clk);
            #1;

            rd_addr = addr;
            MemOP = op;
            rd_en = 1;

            @(posedge clk);
            #1;

            if (rdata !== expected) begin
                $display("DMEM ERROR:");
                $display("ADDR     = %h", addr);
                $display("MemOP    = %b", op);
                $display("Expected = %h", expected);
                $display("Actual   = %h", rdata);

                $fatal(1, "DMEM test failed");
            end

            rd_en = 0;
        end
    endtask

    initial begin

        rd_en = 0;
        wr_en = 0;

        rd_addr = 0;
        wr_addr = 0;

        wdata = 0;
        MemOP = 0;

        // =================================
        // 1. SW + LW
        // =================================

        write_mem(
            17'h00100,
            32'h44332211,
            3'b010
        );

        read_check(
            17'h00100,
            3'b010,
            32'h44332211
        );

        // =================================
        // 2. SB
        // =================================

        write_mem(
            17'h00101,
            32'h000000AA,
            3'b000
        );

        // 检查整个字，确保其他字节没有改变
        read_check(
            17'h00100,
            3'b010,
            32'h4433AA11
        );

        // LB：符号扩展
        read_check(
            17'h00101,
            3'b000,
            32'hFFFFFFAA
        );

        // LBU：零扩展
        read_check(
            17'h00101,
            3'b100,
            32'h000000AA
        );

        // =================================
        // 3. SH
        // =================================

        write_mem(
            17'h00102,
            32'h000080FF,
            3'b001
        );

        // 检查整个字
        read_check(
            17'h00100,
            3'b010,
            32'h80FFAA11
        );

        // LH：符号扩展
        read_check(
            17'h00102,
            3'b001,
            32'hFFFF80FF
        );

        // LHU：零扩展
        read_check(
            17'h00102,
            3'b101,
            32'h000080FF
        );

        // =================================
        // 4. 再次测试LW
        // =================================

        read_check(
            17'h00100,
            3'b010,
            32'h80FFAA11
        );

        $display("================================");
        $display("DMEM TEST PASS");
        $display("================================");

        $finish;

    end

endmodule

