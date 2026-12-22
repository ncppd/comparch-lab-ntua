module wb_stage import rv32_pkg::*; (
    input  logic        reset,
    input  ex_wb_t      ex_wb,
    input  logic [31:0] rdata,
    output logic        mem_read, mem_write, write_enable,
    output logic [31:0] write_data
);
    // TODO: Gate all memory and register writes with (!reset && ex_wb.valid).
    // Hint:
    //   - mem_read: active LW
    //   - mem_write: active SW
    //   - write_enable: active instruction with rd != 0 that writes a register
    //                   (all ops except NOP, SW, BEQ, BNE)
    //   - write_data: select rdata for LW, otherwise ex_wb.result
    assign mem_read     = 1'b0;
    assign mem_write    = 1'b0;
    assign write_enable = 1'b0;
    assign write_data   = 32'd0;
endmodule
