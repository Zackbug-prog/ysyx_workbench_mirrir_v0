
`timescale 1ns/1ps

module ps2_keyboard_tb;

    reg clk;
    reg clrn;
    reg ps2_clk;
    reg ps2_data;
    reg nextdata_n;

    wire [7:0] data;
    wire ready;
    wire overflow;

    integer i;

    reg [7:0] expected_fifo [0:7];

    // ====================================================
    // 1. 实例化PS/2键盘接收控制器
    // ====================================================

    ps2_keyboard dut (
        .clk        (clk),
        .clrn       (clrn),
        .ps2_clk    (ps2_clk),
        .ps2_data   (ps2_data),
        .data       (data),
        .ready      (ready),
        .nextdata_n (nextdata_n),
        .overflow   (overflow)
    );

    // ====================================================
    // 2. 系统时钟：20ns周期
    // ====================================================

    initial clk = 0;
    always #10 clk = ~clk;

    // ====================================================
    // 3. 复位任务
    // ====================================================

    task reset_dut;
        begin
            clrn = 0;
            nextdata_n = 1;
            ps2_clk = 1;
            ps2_data = 1;

            repeat (3) @(posedge clk);
            #1;

            clrn = 1;

            repeat (5) @(posedge clk);
            #1;

            if (ready !== 0)
                $fatal(1, "FAIL: FIFO reset");

            if (overflow !== 0)
                $fatal(1, "FAIL: Overflow reset");

            $display("PASS: DUT reset");
        end
    endtask

    // ====================================================
    // 4. 模拟键盘发送一个数据位
    // ====================================================

    task send_bit;
        input bit_value;

        begin
            ps2_data = bit_value;

            // 数据准备时间
            #100;

            // PS/2时钟下降沿
            ps2_clk = 0;
            #100;

            // PS/2时钟上升沿
            ps2_clk = 1;
            #100;
        end
    endtask

    // ====================================================
    // 5. 模拟键盘发送完整11位数据帧
    //
    // bad_start = 1：错误起始位
    // bad_parity = 1：错误奇校验
    // bad_stop = 1：错误停止位
    // ====================================================

    task send_frame;
        input [7:0] code;
        input bad_start;
        input bad_parity;
        input bad_stop;

        reg parity;
        integer j;

        begin

            // 计算正确的奇校验位
            parity = ~(^code);

            // 故意破坏校验位
            if (bad_parity)
                parity = ~parity;

            // 起始位
            send_bit(bad_start ? 1'b1 : 1'b0);

            // 8位数据，低位先发送
            for (j = 0; j < 8; j = j + 1)
                send_bit(code[j]);

            // 奇校验位
            send_bit(parity);

            // 停止位
            send_bit(bad_stop ? 1'b0 : 1'b1);

            // 等待接收逻辑稳定
            #200;

        end
    endtask

    // ====================================================
    // 6. FIFO读取一个字节
    //
    // 低电平只保持一个系统时钟周期
    // ====================================================

    task read_fifo;
        begin

            if (ready !== 1'b1)
                $fatal(1, "FAIL: Read attempted while FIFO empty");

            @(negedge clk);

            nextdata_n = 0;

            @(negedge clk);

            nextdata_n = 1;

            #1;

        end
    endtask

    // ====================================================
    // 7. 检查FIFO队首数据
    // ====================================================

    task check_data;
        input [7:0] expected;

        begin

            if (ready !== 1'b1)
                $fatal(1, "FAIL: FIFO unexpectedly empty");

            if (data !== expected)
                $fatal(1,
                    "FAIL: Expected %h, got %h",
                    expected, data);

            $display("PASS: FIFO data = %h", data);

        end
    endtask

    // ====================================================
    // 8. 特殊任务：在接收完成时同时读取FIFO
    //
    // 用于验证push和pop同时发生
    // ====================================================

    task send_frame_with_pop;
        input [7:0] code;

        reg parity;
        integer j;

        begin

            parity = ~(^code);

            // 起始位
            send_bit(1'b0);

            // 8位数据
            for (j = 0; j < 8; j = j + 1)
                send_bit(code[j]);

            // 奇校验位
            send_bit(parity);

            // 准备停止位
            ps2_data = 1'b1;
            #100;

            // 产生PS/2下降沿
            ps2_clk = 0;

            // 等待接收器识别完整数据帧
            wait (dut.frame_valid === 1'b1);

            // 在下一系统时钟上升沿同时执行push和pop
            nextdata_n = 0;

            @(posedge clk);
            #1;

            // 释放读取信号
            nextdata_n = 1;

            // 完成PS/2时钟周期
            ps2_clk = 1;

            #300;

        end
    endtask

    // ====================================================
    // 9. 主测试流程
    // ====================================================

    initial begin

        $display("");
        $display("================================");
        $display("PS/2 KEYBOARD COMPLETE TEST");
        $display("================================");

        // 初始复位
        clk = 0;
        clrn = 0;
        ps2_clk = 1;
        ps2_data = 1;
        nextdata_n = 1;

        reset_dut;

        // ------------------------------------------------
        // TEST 1：正常接收A键
        // ------------------------------------------------

        $display("");
        $display("TEST 1: Normal A key reception");

        send_frame(8'h1C, 0, 0, 0);

        check_data(8'h1C);

        read_fifo;

        if (ready !== 0)
            $fatal(1, "FAIL: FIFO should be empty");

        $display("PASS: A key reception and read");

        // ------------------------------------------------
        // TEST 2：正常接收S键
        // ------------------------------------------------

        $display("");
        $display("TEST 2: Normal S key reception");

        send_frame(8'h1B, 0, 0, 0);

        check_data(8'h1B);

        read_fifo;

        $display("PASS: S key reception and read");

        // ------------------------------------------------
        // TEST 3：连续接收两个扫描码
        // ------------------------------------------------

        $display("");
        $display("TEST 3: Consecutive reception");

        send_frame(8'h1C, 0, 0, 0);
        send_frame(8'h1B, 0, 0, 0);

        check_data(8'h1C);

        read_fifo;

        check_data(8'h1B);

        read_fifo;

        if (ready !== 0)
            $fatal(1, "FAIL: FIFO should be empty");

        $display("PASS: Consecutive reception");

        // ------------------------------------------------
        // TEST 4：错误奇校验
        // ------------------------------------------------

        $display("");
        $display("TEST 4: Bad parity rejection");

        send_frame(8'h1C, 0, 1, 0);

        if (ready !== 0)
            $fatal(1, "FAIL: Bad parity frame accepted");

        $display("PASS: Bad parity rejected");

        // ------------------------------------------------
        // TEST 5：错误起始位
        // ------------------------------------------------

        $display("");
        $display("TEST 5: Bad start bit rejection");

        send_frame(8'h1C, 1, 0, 0);

        if (ready !== 0)
            $fatal(1, "FAIL: Bad start bit accepted");

        $display("PASS: Bad start bit rejected");

        // ------------------------------------------------
        // TEST 6：错误停止位
        // ------------------------------------------------

        $display("");
        $display("TEST 6: Bad stop bit rejection");

        send_frame(8'h1C, 0, 0, 1);

        if (ready !== 0)
            $fatal(1, "FAIL: Bad stop bit accepted");

        $display("PASS: Bad stop bit rejected");

        // ------------------------------------------------
        // TEST 7：非法帧之后重新接收
        // ------------------------------------------------

        $display("");
        $display("TEST 7: Recovery after invalid frame");

        send_frame(8'h1C, 0, 1, 0);

        send_frame(8'h1B, 0, 0, 0);

        check_data(8'h1B);

        read_fifo;

        $display("PASS: Receiver recovered");

        // ------------------------------------------------
        // TEST 8：FIFO写满8个字节
        // ------------------------------------------------

        $display("");
        $display("TEST 8: FIFO capacity");

        for (i = 0; i < 8; i = i + 1) begin

            expected_fifo[i] = 8'h20 + i[7:0];

            send_frame(8'h20 + i[7:0], 0, 0, 0);

        end

        if (dut.fifo_count !== 4'd8)
            $fatal(1, "FAIL: FIFO count is not 8");

        if (overflow !== 0)
            $fatal(1, "FAIL: Unexpected overflow");

        check_data(8'h20);

        $display("PASS: FIFO stores 8 bytes");

        // ------------------------------------------------
        // TEST 9：FIFO满载后写入第9个字节
        // ------------------------------------------------

        $display("");
        $display("TEST 9: FIFO overflow");

        send_frame(8'h55, 0, 0, 0);

        if (overflow !== 1)
            $fatal(1, "FAIL: Overflow not detected");

        if (dut.fifo_count !== 4'd8)
            $fatal(1, "FAIL: FIFO count changed");

        check_data(8'h20);

        $display("PASS: Overflow detected");
        $display("PASS: FIFO original data preserved");

        // ------------------------------------------------
        // TEST 10：FIFO按顺序读取8个数据
        // ------------------------------------------------

        $display("");
        $display("TEST 10: FIFO read order");

        for (i = 0; i < 8; i = i + 1) begin

            check_data(expected_fifo[i]);

            read_fifo;

        end

        if (ready !== 0)
            $fatal(1, "FAIL: FIFO should be empty");

        if (dut.fifo_count !== 4'd0)
            $fatal(1, "FAIL: FIFO count should be zero");

        $display("PASS: FIFO read order");

        // 溢出标志应该保持
        if (overflow !== 1)
            $fatal(1, "FAIL: Overflow flag should remain set");

        $display("PASS: Overflow flag is sticky");

        // ------------------------------------------------
        // TEST 11：FIFO指针回绕
        // ------------------------------------------------

        $display("");
        $display("TEST 11: FIFO pointer wraparound");

        // 先写入6个数据
        for (i = 0; i < 6; i = i + 1)
            send_frame(8'h30 + i[7:0], 0, 0, 0);

        // 读取前4个
        for (i = 0; i < 4; i = i + 1) begin
            check_data(8'h30 + i[7:0]);
            read_fifo;
        end

        // 再写入6个数据
        // 写指针将从位置6回绕到位置0
        for (i = 0; i < 6; i = i + 1)
            send_frame(8'h40 + i[7:0], 0, 0, 0);

        // 此时队列应为：
        // 34 35 40 41 42 43 44 45

        check_data(8'h34);

        for (i = 0; i < 2; i = i + 1) begin
            read_fifo;
        end

        for (i = 0; i < 6; i = i + 1) begin
            check_data(8'h40 + i[7:0]);
            read_fifo;
        end

        if (ready !== 0)
            $fatal(1, "FAIL: FIFO not empty after wraparound");

        $display("PASS: FIFO pointer wraparound");

        // ------------------------------------------------
        // TEST 12：同时读写
        // ------------------------------------------------

        $display("");
        $display("TEST 12: Simultaneous FIFO read and write");

        send_frame(8'h1C, 0, 0, 0);

        check_data(8'h1C);

        // 新数据1B到达时，同时读取旧数据1C
        send_frame_with_pop(8'h1B);

        if (dut.fifo_count !== 4'd1)
            $fatal(1, "FAIL: FIFO count after simultaneous operation");

        check_data(8'h1B);

        read_fifo;

        if (ready !== 0)
            $fatal(1, "FAIL: FIFO should be empty");

        $display("PASS: Simultaneous read and write");

        // ------------------------------------------------
        // TEST 13：复位清除FIFO和溢出标志
        // ------------------------------------------------

        $display("");
        $display("TEST 13: Reset");

        // 先制造一次溢出
        for (i = 0; i < 8; i = i + 1)
            send_frame(8'h60 + i[7:0], 0, 0, 0);

        send_frame(8'h55, 0, 0, 0);

        if (overflow !== 1)
            $fatal(1, "FAIL: Overflow setup");

        // 执行复位
        reset_dut;

        if (ready !== 0)
            $fatal(1, "FAIL: FIFO reset");

        if (overflow !== 0)
            $fatal(1, "FAIL: Overflow reset");

        if (dut.fifo_count !== 4'd0)
            $fatal(1, "FAIL: FIFO count reset");

        $display("PASS: Reset clears FIFO and overflow");

        // ------------------------------------------------
        // 全部测试完成
        // ------------------------------------------------

        $display("");
        $display("================================");
        $display("ALL PS/2 TESTS PASSED!");
        $display("================================");

        $finish;

    end

endmodule

