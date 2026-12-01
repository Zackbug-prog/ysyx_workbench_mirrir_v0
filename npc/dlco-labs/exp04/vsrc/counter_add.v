module counter_add (
    input wire clk,
    input wire clear,
    input wire load,
    input wire[2:0] data,
    output wire [2:0] q
);

    // 三个独立的触发器， 防Verilator warning
    reg q0;
    reg q1;
    reg q2;

    // 仿真初始化
    initial begin
        q0 = 1'b0;
        q1 = 1'b0;
        q2 = 1'b0;
    end

    // 最低位：外部时钟上升沿触发
    always @(posedge clk or posedge clear or posedge load) begin
        if (clear)
		q0 <= 1'b0;
	else if (load)
		q0 <= data[0];
	else
	    	q0 <= ~q0;
    end

    // 中间位：最低位下降沿触发
     always @(negedge q0 or posedge clear or posedge load) begin
        if (clear)
            q1 <= 1'b0;
        else if (load)
            q1 <= data[1];
        else
            q1 <= ~q1;
    end

    // 最高位：中间位下降沿触发
    always @(negedge q1 or posedge clear or posedge load) begin
        if (clear)
            q2 <= 1'b0;
        else if (load)
            q2 <= data[2];
        else
            q2 <= ~q2;
    end

    // 将三个独立触发器的输出组合起来
    assign q = {q2, q1, q0};

endmodule

