
`timescale 1ns/1ps

module fsm_bin_tb;

    reg clk;
    reg in;
    reg reset;

    wire out;
    wire [3:0] state;

    // 实例化待测试的状态机
    fsm_bin dut (
        .clk(clk),
        .in(in),
        .reset(reset),
        .out(out),
        .state(state)
    );

    // 输入一个数据，检查输出和状态
    task check_step;
        input test_in;
        input expected_out;
        input [3:0] expected_state;

        begin
            in = test_in;

            #5;
            clk = 1'b1;
            #1;

            if (out !== expected_out || state !== expected_state) begin
                $display("TEST FAILED!");
                $display("in=%b state=%h out=%b",
                         in, state, out);
                $display("Expected state=%h out=%b",
                         expected_state, expected_out);
                $fatal(1);
            end

            $display("PASS: in=%b state=%h out=%b",
                     in, state, out);

            #4;
            clk = 1'b0;
            #1;
        end
    endtask

    initial begin

        clk = 1'b0;
        in = 1'b0;
        reset = 1'b0;

        // 测试同步复位
        #5;
        clk = 1'b1;
        #1;

        if (state !== 4'd0 || out !== 1'b0)
            $fatal(1, "Reset test FAILED");

        $display("PASS: Reset");

        #4;
        clk = 1'b0;
        reset = 1'b1;
        #1;

        // 测试连续五个1
        $display("Test 1: five consecutive ones");

        check_step(1'b1, 1'b0, 4'd5);
        check_step(1'b1, 1'b0, 4'd6);
        check_step(1'b1, 1'b0, 4'd7);
        check_step(1'b1, 1'b1, 4'd8);
        check_step(1'b1, 1'b1, 4'd8);

        // 重新复位
        reset = 1'b0;
        #5;
        clk = 1'b1;
        #1;
        clk = 1'b0;
        reset = 1'b1;
        #1;

        // 测试连续五个0
        $display("Test 2: five consecutive zeros");

        check_step(1'b0, 1'b0, 4'd1);
        check_step(1'b0, 1'b0, 4'd2);
        check_step(1'b0, 1'b0, 4'd3);
        check_step(1'b0, 1'b1, 4'd4);
        check_step(1'b0, 1'b1, 4'd4);

        // 重新复位
        reset = 1'b0;
        #5;
        clk = 1'b1;
        #1;
        clk = 1'b0;
        reset = 1'b1;
        #1;

        // 测试输入中断
        $display("Test 3: interrupted sequence");

        check_step(1'b0, 1'b0, 4'd1);
        check_step(1'b0, 1'b0, 4'd2);
        check_step(1'b1, 1'b0, 4'd5);

        // 检查状态切换
        check_step(1'b0, 1'b0, 4'd1);

        $display("--------------------------------");
        $display("ALL TESTS PASSED!");
        $display("--------------------------------");

        $finish;
    end

endmodule

