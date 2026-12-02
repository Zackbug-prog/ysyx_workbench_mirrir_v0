
module tb_v_rams_8;

    reg clk;
    reg we;
    reg [2:0] inaddr;
    reg [2:0] outaddr;
    reg [7:0] din;

    wire [7:0] dout0;
    wire [7:0] dout1;
    wire [7:0] dout2;

    v_rams_8 dut (
        .clk(clk),
        .we(we),
        .inaddr(inaddr),
        .outaddr(outaddr),
        .din(din),
        .dout0(dout0),
        .dout1(dout1),
        .dout2(dout2)
    );

    task check;
        input [7:0] actual;
        input [7:0] expected;
        input [255:0] message;
        begin
            if (actual !== expected) begin
                $display("[FAIL] %0s", message);
                $display("       Expected = %02h", expected);
                $display("       Actual   = %02h", actual);
                $fatal(1);
            end
            else begin
                $display("[PASS] %0s : %02h",
                         message, actual);
            end
        end
    endtask

    initial begin

        $display("================================");
        $display("   v_rams_8 Testbench Start");
        $display("================================");

        // 初始化输入
        clk = 0;
        we = 0;
        inaddr = 0;
        outaddr = 0;
        din = 0;

        // 等待组合逻辑稳定
        #1;

        // --------------------------------
        // 测试1：RAM 初始化
        // --------------------------------

        $display("\n[Test 1] RAM Initialization");

        check(dout2, 8'h0D, "Address 0");
        
        outaddr = 1;
        #1;
        check(dout2, 8'h82, "Address 1");

        outaddr = 2;
        #1;
        check(dout2, 8'h21, "Address 2");

        outaddr = 3;
        #1;
        check(dout2, 8'h03, "Address 3");

        outaddr = 4;
        #1;
        check(dout2, 8'h50, "Address 4");

        outaddr = 5;
        #1;
        check(dout2, 8'h20, "Address 5");

        outaddr = 6;
        #1;
        check(dout2, 8'h23, "Address 6");

        outaddr = 7;
        #1;
        check(dout2, 8'hF0, "Address 7");


        // --------------------------------
        // 测试2：上升沿读取 dout0
        // --------------------------------

        $display("\n[Test 2] Positive Edge Read");

        outaddr = 0;
        #1;

        clk = 1;
        #1;

        check(dout0, 8'h0D, "dout0 reads at posedge");


        // --------------------------------
        // 测试3：下降沿读取 dout1
        // --------------------------------

        $display("\n[Test 3] Negative Edge Read");

        clk = 0;
        #1;

        check(dout1, 8'h0D, "dout1 reads at negedge");


        // --------------------------------
        // 测试4：验证同步读取不会随地址立即变化
        // --------------------------------

        $display("\n[Test 4] Synchronous Read Hold");

        outaddr = 1;
        #1;

        // 异步输出立即变化
        check(dout2, 8'h82, "dout2 changes immediately");

        // 同步输出仍然保持旧数据
        check(dout0, 8'h0D, "dout0 keeps old data");
        check(dout1, 8'h0D, "dout1 keeps old data");

        // 上升沿到来，dout0 更新
        clk = 1;
        #1;

        check(dout0, 8'h82, "dout0 updates at posedge");

        // 下降沿到来，dout1 更新
        clk = 0;
        #1;

        check(dout1, 8'h82, "dout1 updates at negedge");


        // --------------------------------
        // 测试5：RAM 写入
        // --------------------------------

        $display("\n[Test 5] RAM Write");

        // 准备写入地址3，数据AB
        we = 1;
        inaddr = 3;
        din = 8'hAB;
        outaddr = 3;
        #1;

        // 写入前，地址3仍然是03
        check(dout2, 8'h03, "Before write");

        // 上升沿执行写入
        clk = 1;
        #1;

        // 写入后，异步输出立即反映新数据
        check(dout2, 8'hAB, "After write");

        // 下降沿时 we=1，dout1 不更新
        clk = 0;
        #1;

        check(dout1, 8'h82, "dout1 holds during write");

        // 关闭写使能
        we = 0;

        // 上升沿读取地址3
        clk = 1;
        #1;

        check(dout0, 8'hAB, "dout0 reads new data");

        // 下降沿读取地址3
        clk = 0;
        #1;

        check(dout1, 8'hAB, "dout1 reads new data");


        // --------------------------------
        // 测试结束
        // --------------------------------

        $display("\n================================");
        $display("   ALL TESTS PASSED!");
        $display("================================");

        $finish;

    end

endmodule

