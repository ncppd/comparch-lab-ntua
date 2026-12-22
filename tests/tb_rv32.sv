module tb_rv32;
    import rv32_pkg::*;
    logic clk = 0;
    logic reset = 1;
    rv32 dut (.clk, .reset);
    always #5 clk = ~clk;

    string test;
    int cycles = 0, stalls = 0;
    bit saw_conflict;

    task automatic check(input string name, input logic [31:0] actual, expected);
        if (actual !== expected)
            $fatal(1, "%s: %s = %0d, expected %0d", test, name, actual, expected);
    endtask

    // Compare the pipeline on both sides of one rising edge.
    task automatic step;
        logic [31:0] pc, target;
        if_id_t front;
        id_ex_t executing;
        logic stall, flush;
        pc = dut.pc;
        target = dut.target;
        front = dut.if_id;
        executing = dut.id_ex;
        stall = dut.stall;
        flush = dut.flush;
        if (stall && !flush) stalls++;
        if (stall && flush) saw_conflict = 1;
        if (dut.rs1 == 0) check("x0 read port A", dut.a, 0);
        if (dut.rs2 == 0) check("x0 read port B", dut.b, 0);
        if (dut.ex_wb.rd == 0) assert (!dut.write_enable);
        if (!dut.ex_wb.valid)
            assert (!dut.write_enable && !dut.mem_write && !dut.mem_read);

        @(negedge clk);
        cycles++;
        assert (dut.ex_wb.valid == executing.valid);
        if (executing.valid)
            assert (dut.ex_wb.op == executing.op && dut.ex_wb.rd == executing.rd);

        if (flush) begin
            check("redirect PC", dut.pc, target);
            assert (!dut.if_id.valid && !dut.id_ex.valid);
        end else if (stall) begin
            check("held PC", dut.pc, pc);
            assert (dut.if_id == front && !dut.id_ex.valid);
        end else begin
            check("sequential PC", dut.pc, pc + 4);
            assert (dut.if_id.valid && dut.if_id.pc == pc);
            assert (dut.id_ex.valid == front.valid);
            if (front.valid) assert (dut.id_ex.pc == front.pc);
        end
    endtask

    // Cycle 1 is the initial fetch, before the first active edge.
    task automatic check_timing(input int cycle);
        if (test == "load_use") begin
            assert (dut.stall == (cycle == 3 || cycle == 4));
            if (cycle >= 3 && cycle <= 5) begin
                check("C in IF", dut.pc, 8);
                assert (dut.if_id.valid && dut.if_id.pc == 4);
            end
            if (cycle == 4 || cycle == 5) assert (!dut.id_ex.valid);
            if (cycle == 6) begin
                assert (dut.id_ex.valid && dut.id_ex.pc == 4 && dut.id_ex.a == 6);
                assert (dut.if_id.valid && dut.if_id.pc == 8);
            end
        end
        if (test == "taken") begin
            if (cycle == 3) assert (dut.flush && dut.target == 8);
            if (cycle == 4) begin
                check("refetch target", dut.pc, 8);
                assert (!dut.if_id.valid && !dut.id_ex.valid);
            end
            if (cycle == 5) assert (dut.if_id.pc == 8 && !dut.id_ex.valid);
            if (cycle == 6) assert (dut.id_ex.valid && dut.id_ex.pc == 8);
        end
    endtask

    initial begin
        if (!$value$plusargs("test=%s", test)) test = "assignment";
        if ($test$plusargs("trace")) begin
            $dumpfile("assignment.vcd");
            $dumpvars(0, tb_rv32);
        end
        $readmemh({"tests/", test, ".hex"}, dut.fetch.imem);
        dut.dmem.mem[0] = test == "load_use" ? 6 : 0;
        if (test == "taken") begin
            dut.rf.regs[1] = 6;
            dut.rf.regs[2] = 6;
            dut.rf.regs[3] = 77;
        end
        dut.dmem.mem[1] = 0;

        // Sample halfway between rising edges, after the registers settle.
        repeat (2) @(negedge clk);
        assert (dut.pc == 0 && !dut.if_id.valid && !dut.id_ex.valid && !dut.ex_wb.valid);
        reset = 0;

        // Interrupt a store at WB, then restart the memory program normally.
        if (test == "memory") begin
            dut.dmem.mem[3] = 77;
            repeat (7) @(negedge clk);  // One stall while the store waits for x2.
            assert (dut.mem_write && dut.ex_wb.result == 12);
            reset = 1;
            @(negedge clk);
            assert (dut.pc == 0 && !dut.if_id.valid && !dut.id_ex.valid && !dut.ex_wb.valid);
            check("store cancelled by reset", dut.dmem.mem[3], 77);
            reset = 0;
        end

        // All programs finish with "done: jal x0, done" in EX.
        while (!(dut.id_ex.valid && dut.id_ex.op == JAL &&
                 dut.id_ex.rd == 0 && dut.id_ex.imm == 0)) begin
            if (cycles == 100) $fatal(1, "%s timed out at PC %0d", test, dut.pc);
            check_timing(cycles + 1);
            step();
            // The first ten ALU instructions are independent.
            if (test == "alu" && cycles >= 3 && cycles <= 12)
                assert (dut.ex_wb.valid)
                    else $fatal(1, "Unexpected WB at cycle %0d", cycles);
        end
        step();  // Let the instruction preceding done finish WB.

        case (test)
            "load_use": begin
                check("stall cycles", stalls, 2);
                check("x1", dut.rf.regs[1], 6);
                check("x2", dut.rf.regs[2], 9);
                check("x3", dut.rf.regs[3], 4);
            end
            "taken": begin
                check("stall cycles", stalls, 0);
                check("skipped x3", dut.rf.regs[3], 77);
                check("target x4", dut.rf.regs[4], 2);
            end
            "assignment": begin
                check("x2", dut.rf.regs[2], 12);
                check("x3", dut.rf.regs[3], 12);
                check("x5", dut.rf.regs[5], 24);
                check("x6", dut.rf.regs[6], 24);
                check("mem[0]", dut.dmem.mem[0], 12);
                check("mem[1]", dut.dmem.mem[1], 0);
                assert (saw_conflict && stalls == 6);
            end
            "alu": begin
                check("x3", dut.rf.regs[3], -3);
                check("x5", dut.rf.regs[5], 13);
                check("x6", dut.rf.regs[6], 2);
                check("x7", dut.rf.regs[7], 8);
                check("x8", dut.rf.regs[8], 14);
                check("x9", dut.rf.regs[9], 6);
                check("x10", dut.rf.regs[10], 3);
                check("stall cycles", stalls, 2);
            end
            "memory": begin
                check("stall cycles", stalls, 5);
                check("mem[3]", dut.dmem.mem[3], 31);
                check("mem[4]", dut.dmem.mem[4], 42);
                check("x4", dut.rf.regs[4], 42);
                check("x5", dut.rf.regs[5], 84);
                check("x6", dut.rf.regs[6], 31);
                check("mem[2]", dut.dmem.mem[2], 31);
            end
            "branches": begin
                check("stall cycles", stalls, 6);
                check("x2", dut.rf.regs[2], 2);
                check("x3", dut.rf.regs[3], 7);
                check("x4", dut.rf.regs[4], 8);
                check("mem[0]", dut.dmem.mem[0], 0);
            end
            default: $fatal(1, "Unknown test %s", test);
        endcase
        $display("PASS %s (%0d stall cycles)", test, stalls);
        $finish;
    end
endmodule
