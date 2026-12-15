module top (
    input wire clk,
    input wire reset,

    // Instruction memory interface
    output wire [31:0] imem_addr,
    input wire [31:0] imem_rdata,

    // Data memory interface
    output wire [31:0] dmem_addr,
    output wire [31:0] dmem_wdata,
    output wire [3:0]  dmem_wmask,
    output wire        dmem_re,
    output wire        dmem_we,
    input wire [31:0] dmem_rdata,

    // Debug interface
    input wire [3:0] debug_addr,
    output wire [31:0] debug_data,

    // Simulation status
    output wire ebreak,
    output wire illegal
);
    `ifdef VERILATOR
    import "DPI-C" function void npc_trap();
    `endif
    // =============================
    // Fetch
    // =============================

    wire [31:0] pc;
    wire [31:0] pc_plus4;
    wire [31:0] next_pc;

    wire pc_sel;

    Fetch u_fetch (
        .clk       (clk),
        .reset     (reset),

        .pc_sel    (pc_sel),
        .next_pc   (next_pc),

        .pc        (pc),
        .pc_plus4  (pc_plus4)
    );

    assign imem_addr = pc;

    // =============================
    // Decode
    // =============================

    wire [3:0] rs1_addr;
    wire [3:0] rs2_addr;
    wire [3:0] rd_addr;

    wire [31:0] imm;

    wire valid;
    wire reg_write;

    wire alu_src_imm;
    wire [1:0] alu_op;
    wire [1:0] wb_sel;

    wire mem_read;
    wire mem_write;
    wire mem_byte;

    Decode u_decode (
        .inst         (imem_rdata),

        .rs1_addr     (rs1_addr),
        .rs2_addr     (rs2_addr),
        .rd_addr      (rd_addr),

        .imm          (imm),

        .valid        (valid),
        .reg_write    (reg_write),

        .alu_src_imm  (alu_src_imm),
        .alu_op       (alu_op),
        .wb_sel       (wb_sel),

        .mem_read     (mem_read),
        .mem_write    (mem_write),
        .mem_byte     (mem_byte),

        .pc_sel       (pc_sel),
        .ebreak       (ebreak)
    );

    assign illegal = !valid && !ebreak;

    // =============================
    // Register File
    // =============================

    wire [31:0] rs1_data;
    wire [31:0] rs2_data;

    wire [31:0] rd_data;
    wire rf_wen;

    RegisterFile #(
        .ADDR_WIDTH(4),
        .DATA_WIDTH(32)
    ) u_regfile (
        .clk        (clk),
	.reset	    (reset),
        .raddr1     (rs1_addr),
        .rdata1     (rs1_data),

        .raddr2     (rs2_addr),
        .rdata2     (rs2_data),

        .waddr      (rd_addr),
        .wdata      (rd_data),
        .wen        (rf_wen),

        .debug_addr (debug_addr),
        .debug_data (debug_data)
    );

    // =============================
    // Execution
    // =============================

    wire [31:0] alu_result;

    Execution u_execution (
        .rs1_data    (rs1_data),
        .rs2_data    (rs2_data),
        .imm         (imm),

        .alu_src_imm (alu_src_imm),
        .alu_op      (alu_op),
        .alu_result  (alu_result),
        .next_pc     (next_pc)
    );

    // =============================
    // Load-Store
    // =============================

    wire [31:0] load_data;

    LoadStore u_load_store (
        .addr         (alu_result),
        .store_data   (rs2_data),
        .dmem_rdata   (dmem_rdata),

        .mem_read     (mem_read),
        .mem_write    (mem_write),
        .mem_byte     (mem_byte),

        .dmem_addr    (dmem_addr),
        .dmem_wdata   (dmem_wdata),
        .dmem_wmask   (dmem_wmask),

        .dmem_re      (dmem_re),
        .dmem_we      (dmem_we),

        .load_data    (load_data)
    );

    // =============================
    // Writeback
    // =============================

    Writeback u_writeback (
        .alu_result  (alu_result),
        .load_data   (load_data),
        .pc_plus4    (pc_plus4),

        .wb_sel      (wb_sel),

        .reg_write   (reg_write),
        .valid       (valid),
        .rd_addr     (rd_addr),

        .rd_data     (rd_data),
        .rf_wen      (rf_wen)
    );

    always @(posedge clk) begin
    	if (!reset && ebreak) begin
        	`ifdef VERILATOR
		npc_trap();
		`endif
    	end
    end
    
endmodule

