module tb_wb_stage;
    import rv32_pkg::*;
    logic reset, mem_read, mem_write, write_enable;
    logic [31:0] rdata = 42, write_data;
    ex_wb_t ex_wb;
    wb_stage dut (.*);

    task automatic check(input op_t op, input logic [4:0] rd,
                         input logic read_mem, store, write_reg);
        reset = 0;
        ex_wb = '{1'b1, op, 32'd16, 32'd31, rd};
        #1;
        assert ({mem_read, mem_write, write_enable} == {read_mem, store, write_reg})
            else $fatal(1, "incorrect enables for %s rd=%d", op.name(), rd);
        if (write_reg) assert (write_data == (read_mem ? 42 : 16));
        ex_wb.valid = 0;
        #1;
        assert (!mem_read && !mem_write && !write_enable);
        ex_wb.valid = 1;
        reset = 1;
        #1;
        assert (!mem_read && !mem_write && !write_enable);
    endtask

    initial begin
        check(ADD,  5, 0, 0, 1);
        check(JAL,  5, 0, 0, 1);
        check(JAL,  0, 0, 0, 0);
        check(LW,   5, 1, 0, 1);
        check(LW,   0, 1, 0, 0);
        check(SW,   0, 0, 1, 0);
        check(BEQ,  0, 0, 0, 0);
        check(BNE,  0, 0, 0, 0);
        check(NOP,  0, 0, 0, 0);
        $display("PASS wb_stage");
        $finish;
    end
endmodule
