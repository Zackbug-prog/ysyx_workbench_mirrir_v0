module top(
    input  [8:0] SW,
    output [4:0] LEDR,
    output [7:0] seg0
);
    wire [2:0] code;
    wire valid;
    wire [6:0] h;

    /*decode24 u_decode24 (
        .x  (SW[1:0]),
        .en (SW[2]),
        .y  (LEDR)
    );*/

    /*decode38 u_decode38 (
    	.x (SW[2:0]),
	.en (SW[3]),
	.y (LEDR)
    );*/

    /*encode42 u_encode42(
    	.x (SW[3:0]),
	.en (SW[4]),
	.y (LEDR)
    );*/

    /*encode42_priority u_encode42_priority (
    	.x (SW[3:0]),
	.en (SW[4]),
	.y (LEDR)
    );*/

    encode83 u_encode83 (
    	.x (SW[7:0]),
	.en (SW[8]),
	.y (code),
	.valid (valid)
    );
    
    assign LEDR = {valid, 1'b0, code};

    bcd7seg u_bcd7seg (
    	.b ({1'b0, code}),
	.h (h)
    );

    assign seg0 = {
        h[0],
        h[1],
        h[2],
        h[3],
        h[4],
        h[5],
        h[6],
        1'b1
    };

endmodule
