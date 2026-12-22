module rv32 import rv32_pkg::*; (
    input logic clk,
    input logic reset
);
    // Keep these signal and instance names so tests/tb_rv32.sv can check pipeline state.
    logic [31:0] pc, next_pc, target;
    logic        stall, flush;

    if_id_t fetched, if_id;
    id_ex_t decoded, id_ex;
    ex_wb_t executed, ex_wb;

    logic [4:0]  rs1, rs2;
    logic [31:0] a, b, write_data, rdata;
    logic        write_enable, mem_read, mem_write;

    // 1. Instruction Fetch (IF)
    if_stage fetch (
        .pc      (pc),
        .fetched (fetched),
        .next_pc (next_pc)
    );

    // 2. Instruction Decode (ID), Register File, and Hazard Detection
    id_stage decode (
        .if_id   (if_id),
        .a       (a),
        .b       (b),
        .rs1     (rs1),
        .rs2     (rs2),
        .decoded (decoded)
    );

    register_file rf (
        .clk          (clk),
        .write_enable (write_enable),
        .rs1          (rs1),
        .rs2          (rs2),
        .rd           (ex_wb.rd),
        .write_data   (write_data),
        .a            (a),
        .b            (b)
    );

    hazard_unit hazards (
        .id_valid (if_id.valid),
        .rs1      (rs1),
        .rs2      (rs2),
        .ex_valid (id_ex.valid),
        .ex_rd    (id_ex.rd),
        .wb_valid (ex_wb.valid),
        .wb_rd    (ex_wb.rd),
        .stall    (stall)
    );

    // 3. Execute (EX)
    ex_stage execute (
        .id_ex    (id_ex),
        .executed (executed),
        .flush    (flush),
        .target   (target)
    );

    // 4. Writeback / Store (WB) and Data Memory
    wb_stage wb (
        .reset        (reset),
        .ex_wb        (ex_wb),
        .rdata        (rdata),
        .mem_read     (mem_read),
        .mem_write    (mem_write),
        .write_enable (write_enable),
        .write_data   (write_data)
    );

    data_mem dmem (
        .clk       (clk),
        .mem_read  (mem_read),
        .mem_write (mem_write),
        .addr      (ex_wb.result),
        .wdata     (ex_wb.store_data),
        .rdata     (rdata)
    );

    // TODO: Update PC and the three pipeline registers on posedge clk.
    // Priority order: reset > flush > stall > normal advance.
    //   1. reset:  pc <= 0; clear if_id, id_ex, ex_wb to '0.
    //   2. flush:  ex_wb <= executed; pc <= target; clear if_id.valid and id_ex.valid to 0.
    //   3. stall:  ex_wb <= executed; hold pc and if_id; clear id_ex.valid to 0.
    //   4. normal: ex_wb <= executed; pc <= next_pc; if_id <= fetched; id_ex <= decoded.
    always_ff @(posedge clk) begin
        if (reset) begin
            pc    <= 32'd0;
            if_id <= '0;
            id_ex <= '0;
            ex_wb <= '0;
        end
    end
endmodule
