module ex_stage import rv32_pkg::*; (
    input  id_ex_t      id_ex,
    output ex_wb_t      executed,
    output logic        flush,
    output logic [31:0] target
);
    logic [31:0] result;

    // TODO: Compute the branch/jump target address (id_ex.pc + id_ex.imm).
    assign target = 32'd0;

    // TODO: Assert flush when id_ex.valid is high and the instruction is:
    //   - JAL, or
    //   - BEQ with id_ex.a == id_ex.b, or
    //   - BNE with id_ex.a != id_ex.b.
    assign flush = 1'b0;

    // TODO: Compute the 32-bit EX result using always_comb + case (id_ex.op):
    //   - ADD, SUB, AND_OP, OR_OP, XOR_OP on id_ex.a and id_ex.b
    //   - ADDI, LW, SW: id_ex.a + id_ex.imm
    //   - JAL: return address id_ex.pc + 32'd4
    //   - default: 32'd0 (prevents latches)
    always_comb begin
        result = 32'd0;
    end

    // Pack outputs into the EX/WB struct (store_data carries id_ex.b for SW).
    assign executed.valid      = id_ex.valid;
    assign executed.op         = id_ex.op;
    assign executed.result     = result;
    assign executed.store_data = id_ex.b;
    assign executed.rd         = id_ex.rd;
endmodule
