module tb_if_stage;
    import rv32_pkg::*;
    logic [31:0] pc, next_pc;
    if_id_t fetched;
    if_stage dut (.*);

    initial begin
        for (int i = 0; i < 256; i++)
            dut.imem[i] = 32'h12340000 + i;
        for (int i = 0; i < 256; i++) begin
            pc = i * 4;
            #1;
            assert (fetched.valid && fetched.pc == pc && next_pc == pc + 4);
            assert (fetched.instr == 32'h12340000 + i);
        end
        $display("PASS if_stage");
        $finish;
    end
endmodule
