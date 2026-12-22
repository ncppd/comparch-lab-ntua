module tb_data_mem;
    logic clk = 0, mem_read, mem_write;
    logic [31:0] addr, wdata, rdata;
    data_mem dut (.*);
    always #5 clk = ~clk;

    initial begin
        mem_read = 0;
        mem_write = 1;
        for (int i = 0; i < 256; i++) begin
            addr = 4 * i;
            wdata = 32'habcd0000 + i;
            @(negedge clk);
            assert (rdata == 0 && dut.mem[i] == wdata);
        end
        mem_read = 1;
        mem_write = 0;
        wdata = 0;
        for (int i = 255; i >= 0; i--) begin
            addr = 4 * i;
            #1;
            assert (rdata == 32'habcd0000 + i);
        end
        @(negedge clk);
        mem_write = 1;
        mem_read = 0;
        wdata = 42;
        #1;
        assert (dut.mem[0] == 32'habcd0000);
        @(negedge clk);
        mem_write = 0;
        mem_read = 1;
        #1;
        assert (rdata == 42);
        $display("PASS data_mem");
        $finish;
    end
endmodule
