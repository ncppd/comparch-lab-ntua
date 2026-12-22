module tb_hazard_unit;
    logic id_valid, ex_valid, wb_valid, stall;
    logic [4:0] rs1, rs2, ex_rd, wb_rd;
    hazard_unit dut (.*);

    // Check both source ports, both producers and all valid-bit combinations.
    initial begin
        for (int regno = 0; regno < 32; regno++) begin
            for (int mask = 0; mask < 128; mask++) begin
                {id_valid, ex_valid, wb_valid} = mask[6:4];
                rs1 = mask[3] ? regno[4:0] : 0;
                rs2 = mask[2] ? regno[4:0] : 0;
                ex_rd = mask[1] ? regno[4:0] : 0;
                wb_rd = mask[0] ? regno[4:0] : 0;
                #1;
                assert (stall == (regno != 0 && id_valid && |mask[3:2] &&
                                  ((ex_valid && mask[1]) || (wb_valid && mask[0]))))
                    else $fatal(1, "rd=%0d mask=%07b", regno, mask[6:0]);
            end
        end
        rs1 = 1;
        rs2 = 2;
        ex_rd = 17;
        wb_rd = 18;
        #1;
        assert (!stall);
        wb_rd = 2;
        #1;
        assert (stall);
        $display("PASS hazard_unit");
        $finish;
    end
endmodule
