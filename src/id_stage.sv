module id_stage import rv32_pkg::*; (
    input  if_id_t      if_id,
    input  logic [31:0] a, b,
    output logic [4:0]  rs1, rs2,
    output id_ex_t      decoded
);
    logic [31:0] instr;
    logic [6:0]  opcode, funct7;
    logic [2:0]  funct3;
    op_t         op;
    logic [31:0] imm;
    logic [4:0]  rd;

    assign instr  = if_id.instr;
    assign opcode = instr[6:0];
    assign funct3 = instr[14:12];
    assign funct7 = instr[31:25];

    always_comb begin
        // Defaults prevent latches and map unused operands/destinations to x0.
        op  = NOP;
        imm = 32'd0;
        rs1 = 5'd0;
        rs2 = 5'd0;
        rd  = 5'd0;

        // TODO: Decode opcode, funct3, and funct7 for all 11 RV32I instructions:
        //   - R-type (7'b0110011): ADD, SUB, AND_OP, OR_OP, XOR_OP (rs1, rs2, rd)
        //   - I-type ALU (7'b0010011): ADDI (rs1, rd, sign-extended 12-bit imm)
        //   - I-type Load (7'b0000011): LW (rs1, rd, sign-extended 12-bit imm)
        //   - S-type Store (7'b0100011): SW (rs1, rs2, sign-extended S-imm; rd = 0)
        //   - B-type Branch (7'b1100011): BEQ, BNE (rs1, rs2, sign-extended B-imm; rd = 0)
        //   - J-type Jump (7'b1101111): JAL (rd, sign-extended J-imm; rs1 = 0, rs2 = 0)
        // Hint: Only drive rs1, rs2, and rd when the instruction actually uses them
        //       so immediate bits never trigger false RAW hazards.
        case (opcode)
            default: op = NOP;
        endcase
    end

    // Pack the decoded fields into the ID/EX struct.
    assign decoded.valid = if_id.valid;
    assign decoded.op    = op;
    assign decoded.pc    = if_id.pc;
    assign decoded.a     = a;
    assign decoded.b     = b;
    assign decoded.imm   = imm;
    assign decoded.rd    = rd;
endmodule
