module alu (
	input [31:0] A,
	input [31:0] B,
	input [3:0] ALUctr,
	
	output reg[31:0] ALUout
);

	wire[31:0] add_res;
	wire[31:0] sub_res;
	wire signed [31:0] signed_A;
	wire signed [31:0] signed_B;
	
	assign signed_A = A;
	assign signed_B = B;
	assign add_res = A + B;
	assign sub_res = A - B;

	always@(*) begin 
		case(ALUctr[2:0]) 
			3'b000: begin
				ALUout = (ALUctr[3] == 1) ? sub_res : add_res;
			end
			3'b001: ALUout = A << B[4:0];
			3'b010: begin 
				if(ALUctr[3]) ALUout = (A < B) ? 32'd1 : 32'd0;
				else ALUout = (signed_A < signed_B) ? 32'd1 : 32'd0;
			end
			3'b011: ALUout = B;
			3'b100: ALUout = A ^ B;
			3'b101: begin
				if(ALUctr[3]) ALUout = signed_A >>> B[4:0];
				else ALUout = A >> B[4:0];
			end
			3'b110: ALUout = A | B;
			3'b111: ALUout = A & B;
			default: ALUout = 32'd0;
		endcase

	end
endmodule
