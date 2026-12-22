module tb_ex_stage;
    import rv32_pkg::*;
    id_ex_t id_ex;
    ex_wb_t executed;
    logic flush;
    logic [31:0] target;
    ex_stage dut (.*);

    task automatic check(input op_t op, input logic [31:0] a, b, expected,
                         input logic redirect = 0);
        id_ex = '{1'b1, op, 32'd100, a, b, 32'hfffffffc, 5'd5};
        #1;
        assert (executed.valid && executed.op == op && executed.rd == 5);
        assert (executed.result == expected && executed.store_data == b)
            else $fatal(1, "%s result %h, expected %h", op.name(), executed.result, expected);
        assert (flush == redirect && target == 96);
        id_ex.valid = 0;
        #1;
        assert (!executed.valid && !flush);
    endtask

    initial begin
        check(ADD,    32'hffffffff, 1, 0);
        check(SUB,    3, 5, -2);
        check(AND_OP, 6, 3, 2);
        check(OR_OP,  6, 3, 7);
        check(XOR_OP, 6, 3, 5);
        check(ADDI,   1, 2, -3);
        check(LW,    20, 0, 16);
        check(SW,    16, 42, 12);
        check(BEQ,    1, 1, 0, 1);
        check(BEQ,    1, 2, 0, 0);
        check(BNE,    1, 1, 0, 0);
        check(BNE,    1, 2, 0, 1);
        check(JAL,    0, 0, 104, 1);
        $display("PASS ex_stage");
        $finish;
    end
endmodule
