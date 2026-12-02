
module tb_register_file;

    reg clk;
    reg we;
    reg [3:0] waddr;
    reg [3:0] raddr;
    reg [7:0] din;

    wire [7:0] dout;

    register_file dut (
        .clk(clk),
        .we(we),
        .waddr(waddr),
        .raddr(raddr),
        .din(din),
        .dout(dout)
    );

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
        $display(" Register File Testbench Start");
        $display("================================");

        clk = 0;
        we = 0;
        waddr = 0;
        raddr = 0;
        din = 0;

        #1;

        // 测试1：检查16个存储单元初始化
        $display("\n[Test 1] Initialization");

        raddr = 0;  #1; check(dout, 8'h00, "Address 0");
        raddr = 1;  #1; check(dout, 8'h01, "Address 1");
        raddr = 2;  #1; check(dout, 8'h02, "Address 2");
        raddr = 3;  #1; check(dout, 8'h03, "Address 3");
        raddr = 4;  #1; check(dout, 8'h04, "Address 4");
        raddr = 5;  #1; check(dout, 8'h05, "Address 5");
        raddr = 6;  #1; check(dout, 8'h06, "Address 6");
        raddr = 7;  #1; check(dout, 8'h07, "Address 7");
        raddr = 8;  #1; check(dout, 8'h08, "Address 8");
        raddr = 9;  #1; check(dout, 8'h09, "Address 9");
        raddr = 10; #1; check(dout, 8'h0A, "Address A");
        raddr = 11; #1; check(dout, 8'h0B, "Address B");
        raddr = 12; #1; check(dout, 8'h0C, "Address C");
        raddr = 13; #1; check(dout, 8'h0D, "Address D");
        raddr = 14; #1; check(dout, 8'h0E, "Address E");
        raddr = 15; #1; check(dout, 8'h0F, "Address F");


        // 测试2：没有上升沿时不写入
        $display("\n[Test 2] No Clock Edge, No Write");

        we = 1;
        waddr = 3;
	raddr = 3;
        din = 8'hAB;
        #1;

        check(dout, 8'h03, "Before write");

        // 测试3：上升沿写入
        $display("\n[Test 3] Synchronous Write");

        clk = 1;
        #1;

        check(dout, 8'hAB, "Write address 3");


        // 测试4：异步读取
        $display("\n[Test 4] Asynchronous Read");

        we = 0;
        raddr = 5;
        #1;

        check(dout, 8'h05, "Read address 5 without clock");

        raddr = 3;
        #1;

        check(dout, 8'hAB, "Read modified address 3");


        // 测试5：关闭写使能后不能覆盖数据
        $display("\n[Test 5] Write Enable");

        we = 0;
        waddr = 3;
        din = 8'h55;

        clk = 0;
        #1;

        clk = 1;
        #1;

        check(dout, 8'hAB, "Data remains AB when we=0");


        // 测试结束
        $display("\n================================");
        $display(" ALL TESTS PASSED!");
        $display("================================");

        $finish;

    end

endmodule

