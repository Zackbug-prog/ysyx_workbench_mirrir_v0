
module tb_ram;

    reg clk;
    reg we;
    reg [3:0] addr;
    reg [7:0] din;

    wire [7:0] dout;

    // 实例化 RAM
    ram dut (
        .clk(clk),
        .we(we),
        .addr(addr),
        .din(din),
        .dout(dout)
    );

    // 自动检查结果
    task check;
        input [7:0] actual;
        input [7:0] expected;
        input [255:0] message;
        begin
            if (actual !== expected) begin
                $display("[FAIL] %0s", message);
                $display("Expected = %02h", expected);
                $display("Actual   = %02h", actual);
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
        $display("       RAM Testbench Start");
        $display("================================");

        // 初始化输入
        clk = 0;
        we = 0;
        addr = 0;
        din = 0;

        #1;

        // 测试1：初始化
        $display("\n[Test 1] RAM Initialization");

        addr = 0;  #1; clk = 1; #1; check(dout, 8'hF0, "Address 0");
        clk = 0; #1;

        addr = 1;  #1; clk = 1; #1; check(dout, 8'hF1, "Address 1");
        clk = 0; #1;

        addr = 2;  #1; clk = 1; #1; check(dout, 8'hF2, "Address 2");
        clk = 0; #1;

        addr = 3;  #1; clk = 1; #1; check(dout, 8'hF3, "Address 3");
        clk = 0; #1;

        addr = 4;  #1; clk = 1; #1; check(dout, 8'hF4, "Address 4");
        clk = 0; #1;

        addr = 5;  #1; clk = 1; #1; check(dout, 8'hF5, "Address 5");
        clk = 0; #1;

        addr = 6;  #1; clk = 1; #1; check(dout, 8'hF6, "Address 6");
        clk = 0; #1;

        addr = 7;  #1; clk = 1; #1; check(dout, 8'hF7, "Address 7");
        clk = 0; #1;

        addr = 8;  #1; clk = 1; #1; check(dout, 8'hF8, "Address 8");
        clk = 0; #1;

        addr = 9;  #1; clk = 1; #1; check(dout, 8'hF9, "Address 9");
        clk = 0; #1;

        addr = 10; #1; clk = 1; #1; check(dout, 8'hFA, "Address A");
        clk = 0; #1;

        addr = 11; #1; clk = 1; #1; check(dout, 8'hFB, "Address B");
        clk = 0; #1;

        addr = 12; #1; clk = 1; #1; check(dout, 8'hFC, "Address C");
        clk = 0; #1;

        addr = 13; #1; clk = 1; #1; check(dout, 8'hFD, "Address D");
        clk = 0; #1;

        addr = 14; #1; clk = 1; #1; check(dout, 8'hFE, "Address E");
        clk = 0; #1;

        addr = 15; #1; clk = 1; #1; check(dout, 8'hFF, "Address F");
        clk = 0; #1;


        // 测试2：验证同步读取
        $display("\n[Test 2] Synchronous Read");

        we = 0;
        addr = 3;
        #1;

        // 地址变化后，尚未出现上升沿
        check(dout, 8'hFF, "Output holds before clock");

        // 上升沿到来
        clk = 1;
        #1;

        check(dout, 8'hF3, "Output updates after posedge");


        // 测试3：验证同步写入
        $display("\n[Test 3] Synchronous Write");

        clk = 0;
        #1;

        we = 1;
        addr = 3;
        din = 8'hAB;
        #1;

        // 写入之前，异步观察存储体的接口仍保持旧输出
        check(dout, 8'hF3, "Output holds before write edge");

        // 上升沿执行写入
        clk = 1;
        #1;

        // 写操作不会自动更新 dout
        check(dout, 8'hF3, "Output holds during write");

        // 测试4：重新读取写入的数据
        $display("\n[Test 4] Read Back Written Data");

        we = 0;
        clk = 0;
        #1;

        clk = 1;
        #1;

        check(dout, 8'hAB, "Read back AB");


        // 测试5：关闭写使能
        $display("\n[Test 5] Write Enable");

        clk = 0;
        #1;

        we = 0;
        addr = 3;
        din = 8'h55;

        clk = 1;
        #1;

        check(dout, 8'hAB, "Data remains AB when we=0");


        // 测试结束
        $display("\n================================");
        $display("       ALL TESTS PASSED!");
        $display("================================");

        $finish;

    end

endmodule

