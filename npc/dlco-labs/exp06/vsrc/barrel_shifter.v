module barrel_shifter (
    input wire [7:0] din,
    input wire [2:0] shamt,
    input wire lr,
    input wire arith,
    output wire [7:0] dout
);

    // 右移时的最高位补充值
    wire right_fill;

    assign right_fill = arith ? din[7] : 1'b0;


    // 第一级：移动 1 位
    wire [7:0] stage1;
    wire [7:0] stage1_right;
    wire [7:0] stage1_left;

    assign stage1_right = {right_fill, din[7:1]};
    assign stage1_left  = {din[6:0], 1'b0};


    genvar i;

    generate
        for (i = 0; i < 8; i = i + 1) begin : stage1_mux

            mux4 u_mux (
                .data({
                    stage1_left[i],
                    din[i],
                    stage1_right[i],
                    din[i]
                }),
                .sel({lr, shamt[0]}),
                .y(stage1[i])
            );

        end
    endgenerate


    // 第二级：移动 2 位
    wire [7:0] stage2;
    wire [7:0] stage2_right;
    wire [7:0] stage2_left;

    assign stage2_right = {
        {2{right_fill}},
        stage1[7:2]
    };

    assign stage2_left = {
        stage1[5:0],
        2'b00
    };


    generate
        for (i = 0; i < 8; i = i + 1) begin : stage2_mux

            mux4 u_mux (
                .data({
                    stage2_left[i],
                    stage1[i],
                    stage2_right[i],
                    stage1[i]
                }),
                .sel({lr, shamt[1]}),
                .y(stage2[i])
            );

        end
    endgenerate


    // 第三级：移动 4 位
    wire [7:0] stage3_right;
    wire [7:0] stage3_left;

    assign stage3_right = {
        {4{right_fill}},
        stage2[7:4]
    };

    assign stage3_left = {
        stage2[3:0],
        4'b0000
    };


    generate
        for (i = 0; i < 8; i = i + 1) begin : stage3_mux

            mux4 u_mux (
                .data({
                    stage3_left[i],
                    stage2[i],
                    stage3_right[i],
                    stage2[i]
                }),
                .sel({lr, shamt[2]}),
                .y(dout[i])
            );

        end
    endgenerate

endmodule
