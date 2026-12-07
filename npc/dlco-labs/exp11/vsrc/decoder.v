module decoder (
    input  [31:0] instr,

    output reg [2:0] ExtOP,
    output reg       RegWr,
    output reg       ALUAsrc,
    output reg [1:0] ALUBsrc,
    output reg [3:0] ALUctr,
    output reg [2:0] Branch,
    output reg       MemtoReg,
    output reg       MemWr,
    output reg [2:0] MemOP
);

    wire [6:0] opcode = instr[6:0];
    wire [2:0] funct3 = instr[14:12];
    wire [6:0] funct7 = instr[31:25];

    always @(*) begin
        ExtOP    = 3'b000;
        RegWr    = 1'b0;
        ALUAsrc  = 1'b0;
        ALUBsrc  = 2'b00;
        ALUctr   = 4'b0000;
        Branch   = 3'b000;
        MemtoReg = 1'b0;
        MemWr    = 1'b0;
        MemOP    = 3'b010;

        case (opcode)

            // R-Type
            7'b0110011: begin
                RegWr = 1'b1;

                case (funct3)
                    3'b000: ALUctr = funct7[5] ? 4'b1000 : 4'b0000;
                    3'b001: ALUctr = 4'b0001;
                    3'b010: ALUctr = 4'b0010;
                    3'b011: ALUctr = 4'b1010;
                    3'b100: ALUctr = 4'b0100;
                    3'b101: ALUctr = funct7[5] ? 4'b1101 : 4'b0101;
                    3'b110: ALUctr = 4'b0110;
                    3'b111: ALUctr = 4'b0111;
                    default: ALUctr = 4'b0000;
                endcase
            end

            // I-Type arithmetic
            7'b0010011: begin
                RegWr   = 1'b1;
                ExtOP   = 3'b000;
                ALUBsrc = 2'b01;

                case (funct3)
                    3'b000: ALUctr = 4'b0000; // ADDI
                    3'b010: ALUctr = 4'b0010; // SLTI
                    3'b011: ALUctr = 4'b1010; // SLTIU
                    3'b100: ALUctr = 4'b0100; // XORI
                    3'b110: ALUctr = 4'b0110; // ORI
                    3'b111: ALUctr = 4'b0111; // ANDI
                    3'b001: ALUctr = 4'b0001; // SLLI
                    3'b101: ALUctr = funct7[5] ? 4'b1101 : 4'b0101;
                    default: ALUctr = 4'b0000;
                endcase
            end

            // Load
            7'b0000011: begin
                RegWr    = 1'b1;
                ExtOP    = 3'b000;
                ALUBsrc  = 2'b01;
                ALUctr   = 4'b0000;
                MemtoReg = 1'b1;

                case (funct3)
                    3'b000: MemOP = 3'b000; // LB
                    3'b001: MemOP = 3'b001; // LH
                    3'b010: MemOP = 3'b010; // LW
                    3'b100: MemOP = 3'b100; // LBU
                    3'b101: MemOP = 3'b101; // LHU
                    default: MemOP = 3'b010;
                endcase
            end

            // Store
            7'b0100011: begin
                ExtOP   = 3'b010;
                ALUBsrc = 2'b01;
                ALUctr  = 4'b0000;
                MemWr   = 1'b1;

                case (funct3)
                    3'b000: MemOP = 3'b000; // SB
                    3'b001: MemOP = 3'b001; // SH
                    3'b010: MemOP = 3'b010; // SW
                    default: MemOP = 3'b010;
                endcase
            end

            // Branch
            7'b1100011: begin
                ExtOP   = 3'b011;
                ALUctr  = 4'b1000;

                case (funct3)
                    3'b000: begin
                        Branch = 3'b100; // BEQ
                    end
                    3'b001: begin
                        Branch = 3'b101; // BNE
                    end
                    3'b100: begin
                        Branch = 3'b110; // BLT
                        ALUctr = 4'b0010;
                    end
                    3'b101: begin
                        Branch = 3'b111; // BGE
                        ALUctr = 4'b0010;
                    end
                    3'b110: begin
                        Branch = 3'b110; // BLTU
                        ALUctr = 4'b1010;
                    end
                    3'b111: begin
                        Branch = 3'b111; // BGEU
                        ALUctr = 4'b1010;
                    end
                    default: Branch = 3'b000;
                endcase
            end

            // LUI
            7'b0110111: begin
                RegWr   = 1'b1;
                ExtOP   = 3'b001;
                ALUBsrc = 2'b01;
                ALUctr  = 4'b0011;
            end

            // AUIPC
            7'b0010111: begin
                RegWr   = 1'b1;
                ExtOP   = 3'b001;
                ALUAsrc = 1'b1;
                ALUBsrc = 2'b01;
                ALUctr  = 4'b0000;
            end

            // JAL
            7'b1101111: begin
                RegWr   = 1'b1;
                ExtOP   = 3'b100;
                ALUAsrc = 1'b1;
                ALUBsrc = 2'b10;
                ALUctr  = 4'b0000;
                Branch  = 3'b001;
            end

            // JALR
            7'b1100111: begin
                RegWr   = 1'b1;
                ExtOP   = 3'b000;
                ALUAsrc = 1'b1;
                ALUBsrc = 2'b10;
                ALUctr  = 4'b0000;
                Branch  = 3'b010;
            end

            default: begin
            end

        endcase
    end

endmodule

