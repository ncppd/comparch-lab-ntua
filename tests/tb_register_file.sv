module tb_register_file;
    logic clk = 0, write_enable;
    logic [4:0] rs1, rs2, rd;
    logic [31:0] write_data, a, b;
    register_file dut (.*);
    always #5 clk = ~clk;

    initial begin
        write_enable = 1;
        for (int i = 0; i < 32; i++) begin
            rd = i[4:0];
            write_data = 100 + i;
            @(negedge clk);
        end
        write_enable = 0;
        write_data = 0;
        @(negedge clk);
        for (int i = 0; i < 32; i++) begin
            rs1 = i[4:0];
            rs2 = 31 - rs1;
            #1;
            assert (a == (i == 0 ? 0 : 100 + i));
            assert (b == (i == 31 ? 0 : 131 - i));
        end
        // Both ports must see the old word until the writing edge.
        @(negedge clk);
        rs1 = 31;
        rs2 = 31;
        write_enable = 1;
        write_data = 42;
        #1;
        assert (a == 131 && b == 131);
        @(negedge clk);
        assert (a == 42 && b == 42);
        $display("PASS register_file");
        $finish;
    end
endmodule
