module register_file (
    input  logic        clk, write_enable,
    input  logic [4:0]  rs1, rs2, rd,
    input  logic [31:0] write_data,
    output logic [31:0] a, b
);
    // Keep this array name so the testbench can inspect x1..x31.
    logic [31:0] regs [1:31];

    // TODO: Combinational reads for ports a (rs1) and b (rs2).
    // Hint: Reading x0 (rs1 == 0 or rs2 == 0) must always return 32'd0.
    assign a = 32'd0;
    assign b = 32'd0;

    // TODO: Synchronous write on posedge clk.
    // Hint: Write write_data into regs[rd] only when write_enable is high and rd != 0.
    always_ff @(posedge clk) begin
        // your code here
    end
endmodule
