module hazard_unit (
    input  logic       id_valid,
    input  logic [4:0] rs1, rs2,
    input  logic       ex_valid, wb_valid,
    input  logic [4:0] ex_rd, wb_rd,
    output logic       stall
);
    // TODO: Detect RAW data hazards without forwarding.
    // Hint:
    //   1. Check if a valid instruction in EX writes a non-zero destination (ex_rd != 0)
    //      that matches rs1 or rs2.
    //   2. Check the same condition against a valid instruction in WB (wb_rd != 0).
    //   3. Assert stall only when id_valid is high and either hazard is true.
    assign stall = 1'b0;
endmodule
