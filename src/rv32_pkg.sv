package rv32_pkg;
    typedef enum logic [3:0] {
        NOP, ADD, SUB, AND_OP, OR_OP, XOR_OP, ADDI, LW, SW, BEQ, BNE, JAL
    } op_t;

    // Each register holds the instruction leaving the stage on the left.
    typedef struct packed {
        logic valid;
        logic [31:0] pc, instr;
    } if_id_t;

    typedef struct packed {
        logic valid;
        op_t op;
        logic [31:0] pc, a, b, imm;
        logic [4:0] rd;
    } id_ex_t;

    typedef struct packed {
        logic valid;
        op_t op;
        logic [31:0] result, store_data;
        logic [4:0] rd;
    } ex_wb_t;
endpackage
