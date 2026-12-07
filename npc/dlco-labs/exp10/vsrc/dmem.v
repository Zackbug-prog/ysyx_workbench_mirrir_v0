module dmem (
	input rd_clk,
	input wr_clk,
	input rd_en,
	input wr_en,
	input [16:0] rd_addr, // 128kB
	input [16:0] wr_addr,
	input [31:0] wdata,
	input [2:0] MemOP,

	output reg[31:0] rdata
);

	reg [7:0] mem [0:131071];
	reg [31:0] read_word;

	integer i;

	always @(posedge rd_clk) begin
		if(rd_en) begin
			read_word = {
				mem[{rd_addr[16:2], 2'b11}],
				mem[{rd_addr[16:2], 2'b10}],
				mem[{rd_addr[16:2], 2'b01}],
				mem[{rd_addr[16:2], 2'b00}]
			};
			case (MemOP)
				3'b000: begin 
					case (rd_addr[1:0])
                        			2'b00: rdata <= {{24{read_word[7]}}, read_word[7:0]};
			                        2'b01: rdata <= {{24{read_word[15]}}, read_word[15:8]};
                        			2'b10: rdata <= {{24{read_word[23]}}, read_word[23:16]};
                        			2'b11: rdata <= {{24{read_word[31]}}, read_word[31:24]};
                    			endcase
				end
				3'b001: begin
					if(rd_addr[1] == 1'b0) rdata <= {{16{read_word[15]}}, read_word[15:0]};
					else rdata <= {{16{read_word[31]}}, read_word[31:16]};	
				end
				3'b010: rdata <= read_word;
				3'b100: begin
                    			case (rd_addr[1:0])
                        			2'b00: rdata <= {24'b0, read_word[7:0]};
                        			2'b01: rdata <= {24'b0, read_word[15:8]};
                        			2'b10: rdata <= {24'b0, read_word[23:16]};
                        			2'b11: rdata <= {24'b0, read_word[31:24]};
                    			endcase
                		end
				3'b101: begin
					if(rd_addr[1] == 1'b0) rdata <= {16'b0, read_word[15:0]};
					else rdata <= {16'b0, read_word[31:16]};
				end
				default: rdata <= 32'b0;
			endcase
		end	
	end
	
	always@(negedge wr_clk) begin
		if (wr_en) begin
            		case (MemOP)
                		3'b000: mem[wr_addr] <= wdata[7:0];
                		3'b001: begin
                    			mem[wr_addr]     <= wdata[7:0];
                    			mem[wr_addr + 1] <= wdata[15:8];
                		end
                		3'b010: begin
                    			mem[wr_addr]     <= wdata[7:0];
                    			mem[wr_addr + 1] <= wdata[15:8];
                    			mem[wr_addr + 2] <= wdata[23:16];
                    			mem[wr_addr + 3] <= wdata[31:24];
                		end
                		default: begin
                		end
            		endcase
        	end
	end
endmodule
