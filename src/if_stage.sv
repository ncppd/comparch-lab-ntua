module if_stage import rv32_pkg::*; (
    input  logic [31:0] pc,
    output if_id_t      fetched,
    output logic [31:0] next_pc
);
    // 256 words (1 KiB) of instruction memory.
    logic [31:0] imem [0:255];

    // Word index is pc[9:2] because each instruction is 4 bytes.
    assign fetched.valid = 1'b1;
    assign fetched.pc    = pc;
    assign fetched.instr = imem[pc[9:2]];
    assign next_pc       = pc + 32'd4;
endmodule
