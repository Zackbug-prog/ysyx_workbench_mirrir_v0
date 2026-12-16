module top (
    input  wire        clk,
    input  wire        reset,

    // IFU SimpleBus
    output wire        ifu_reqValid,
    output wire [31:0] imem_addr,
    input  wire        ifu_respValid,
    input  wire [31:0] imem_rdata,

    // LSU SimpleBus
    output wire        lsu_reqValid,
    output wire [31:0] lsu_addr,
    output wire        lsu_wen,
    output wire [31:0] lsu_wdata,
    output wire [3:0]  lsu_wmask,
    input  wire        lsu_respValid,
    input  wire [31:0] lsu_rdata,

    // Debug interface
    input  wire [3:0]  debug_addr,
    output wire [31:0] debug_data,
    output wire [31:0] debug_pc,

    // Simulation status
    output wire        inst_valid,
    output wire        ebreak,
    output wire        illegal
);

`ifdef VERILATOR
    import "DPI-C" function void npc_commit();
    import "DPI-C" function void npc_trap();
`endif

    wire [31:0] pc;
    wire [31:0] pc_plus4;
    wire [31:0] next_pc;
    wire        pc_sel;
    wire        ifu_valid;
    wire        fetch_enable;

    Fetch u_fetch (
        .clk           (clk),
        .reset         (reset),
        .pc_sel        (pc_sel),
        .next_pc       (next_pc),
        .fetch_enable  (fetch_enable),
        .pc            (pc),
        .pc_plus4      (pc_plus4),
        .ifu_reqValid  (ifu_reqValid),
        .ifu_raddr     (imem_addr),
        .ifu_respValid (ifu_respValid),
        .inst_valid    (ifu_valid)
    );

    assign debug_pc = pc;
    assign inst_valid = ifu_valid;

    // Decode
    wire [3:0] rs1_addr;
    wire [3:0] rs2_addr;
    wire [3:0] rd_addr;
    wire [31:0] imm;

    wire decode_valid;
    wire decode_ebreak;
    wire decode_pc_sel;
    wire reg_write;
    wire alu_src_imm;
    wire [1:0] alu_op;
    wire [1:0] wb_sel;
    wire mem_read;
    wire mem_write;
    wire mem_byte;

    Decode u_decode (
        .inst        (imem_rdata),
        .rs1_addr    (rs1_addr),
        .rs2_addr    (rs2_addr),
        .rd_addr     (rd_addr),
        .imm         (imm),
        .valid       (decode_valid),
        .reg_write   (reg_write),
        .alu_src_imm (alu_src_imm),
        .alu_op      (alu_op),
        .wb_sel      (wb_sel),
        .mem_read    (mem_read),
        .mem_write   (mem_write),
        .mem_byte    (mem_byte),
        .pc_sel      (decode_pc_sel),
        .ebreak      (decode_ebreak)
    );

    assign pc_sel = decode_pc_sel;

    // Register file
    wire [31:0] rs1_data;
    wire [31:0] rs2_data;
    wire [31:0] rd_data;
    wire rf_wen;

    RegisterFile #(
        .ADDR_WIDTH (4),
        .DATA_WIDTH (32)
    ) u_regfile (
        .clk        (clk),
        .reset      (reset),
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

    // Execute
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

    // LSU controller is inside LoadStore: its LFSR delays reqValid.
    wire is_memory_inst = mem_read | mem_write;
    wire lsu_done;
    wire [31:0] load_data;

    LoadStore u_load_store (
        .clk          (clk),
        .reset        (reset),
        .addr          (alu_result),
        .store_data    (rs2_data),
        .lsu_rdata     (lsu_rdata),
        .start         (ifu_valid && decode_valid && is_memory_inst),
        .mem_read      (mem_read),
        .mem_write     (mem_write),
        .mem_byte      (mem_byte),
        .lsu_respValid (lsu_respValid),
        .reqValid      (lsu_reqValid),
        .lsu_addr      (lsu_addr),
        .lsu_wen       (lsu_wen),
        .lsu_wdata     (lsu_wdata),
        .lsu_wmask     (lsu_wmask),
        .load_data     (load_data),
        .done          (lsu_done)
    );

    wire normal_complete = ifu_valid && decode_valid &&
                           !is_memory_inst;
    wire lsu_complete = ifu_valid && decode_valid &&
                        is_memory_inst && lsu_done;

    assign ebreak = ifu_valid && decode_ebreak;
    assign illegal = ifu_valid && !decode_valid && !decode_ebreak;

    wire inst_commit = normal_complete || lsu_complete || ebreak;
    assign fetch_enable = inst_commit;

    Writeback u_writeback (
        .alu_result (alu_result),
        .load_data  (load_data),
        .pc_plus4   (pc_plus4),
        .wb_sel     (wb_sel),
        .reg_write  (reg_write),
        .valid      (normal_complete || lsu_complete),
        .rd_addr    (rd_addr),
        .rd_data    (rd_data),
        .rf_wen     (rf_wen)
    );

    always @(posedge clk) begin
        if (!reset && inst_commit) begin
`ifdef VERILATOR
            npc_commit();
            if (ebreak)
                npc_trap();
`endif
        end
    end

endmodule

