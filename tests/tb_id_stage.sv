module tb_id_stage;
    import rv32_pkg::*;
    if_id_t if_id;
    id_ex_t decoded;
    logic [31:0] a = 17, b = 23;
    logic [4:0] rs1, rs2;
    id_stage dut (.*);

    task automatic check(input logic [31:0] instr, input op_t op,
                         input logic [4:0] src1, src2, dest,
                         input logic [31:0] imm);
        if_id = '{1'b1, 32'd100, instr};
        #1;
        assert (decoded.valid && decoded.pc == 100 && decoded.a == a && decoded.b == b);
        assert (decoded.op == op && rs1 == src1 && rs2 == src2 &&
                decoded.rd == dest && decoded.imm == imm)
            else $fatal(1, "%h: op=%s rs1=%d rs2=%d rd=%d imm=%h",
                        instr, decoded.op.name(), rs1, rs2, decoded.rd, decoded.imm);
    endtask

    initial begin
        check(32'h002082b3, ADD,    1, 2, 5, 0);
        check(32'h40408333, SUB,    1, 4, 6, 0);
        check(32'h0040f3b3, AND_OP, 1, 4, 7, 0);
        check(32'h0040e433, OR_OP,  1, 4, 8, 0);
        check(32'h0040c4b3, XOR_OP, 1, 4, 9, 0);
        // Immediate bits must never create a dependency on rs2.
        check(32'h00508113, ADDI, 1, 0, 2, 5);
        check(32'h80008113, ADDI, 1, 0, 2, -2048);
        check(32'hffc0a303, LW,   1, 0, 6, -4);
        check(32'hfe20ae23, SW,   1, 2, 0, -4);
        check(32'h02418263, BEQ,  3, 4, 0, 36);
        check(32'hfe111ee3, BNE,  2, 1, 0, -4);
        check(32'h00c002ef, JAL,  0, 0, 5, 12);
        check(32'hff9ff06f, JAL,  0, 0, 0, -8);
        check(32'h022082b3, NOP,  0, 0, 0, 0); // unsupported funct7
        check(32'h002092b3, NOP,  0, 0, 0, 0); // unsupported funct3
        check(32'hffffffff, NOP,  0, 0, 0, 0);
        if_id = '{1'b0, 32'd4, 32'h002082b3};
        #1;
        assert (!decoded.valid);
        $display("PASS id_stage");
        $finish;
    end
endmodule
