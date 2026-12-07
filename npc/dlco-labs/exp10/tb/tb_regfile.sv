
module tb_regfile;

    reg clk;
    reg RegWr;

    reg [4:0] Ra;
    reg [4:0] Rb;
    reg [4:0] Rw;

    reg [31:0] busW;

    wire [31:0] busA;
    wire [31:0] busB;

    regfile dut (
        .WrClk(clk),
        .RegWr(RegWr),
        .Ra(Ra),
        .Rb(Rb),
        .Rw(Rw),
        .busW(busW),
        .busA(busA),
        .busB(busB)
    );

    // 时钟周期10ns
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin

        RegWr = 0;
        Ra = 0;
        Rb = 0;
        Rw = 0;
        busW = 0;

        // 测试x0
        #1;
        assert(busA == 0)
            else $fatal("x0 read failed");

        // 写入x1
        @(negedge clk);
        RegWr = 1;
        Rw = 1;
        busW = 32'h12345678;

        // 等待写入完成
        #1;
        RegWr = 0;

        // 读取x1
        Ra = 1;
        #1;

        assert(busA == 32'h12345678)
            else $fatal("x1 read failed");

        // 写入x2
        @(negedge clk);
        RegWr = 1;
        Rw = 2;
        busW = 32'hABCDEF01;

        #1;
        RegWr = 0;

        // 双端口同时读取
        Ra = 1;
        Rb = 2;

        #1;

        assert(busA == 32'h12345678)
            else $fatal("port A failed");

        assert(busB == 32'hABCDEF01)
            else $fatal("port B failed");

        // 禁止写入
        @(negedge clk);
        RegWr = 0;
        Rw = 1;
        busW = 32'hFFFFFFFF;

        #1;

        Ra = 1;
        #1;

        assert(busA == 32'h12345678)
            else $fatal("RegWr disable failed");

        // 尝试写入x0
        @(negedge clk);
        RegWr = 1;
        Rw = 0;
        busW = 32'hFFFFFFFF;

        #1;

        RegWr = 0;
        Ra = 0;
        #1;

        assert(busA == 0)
            else $fatal("x0 protection failed");

        $display("================================");
        $display("REGFILE TEST PASS");
        $display("================================");

        $finish;

    end

endmodule

