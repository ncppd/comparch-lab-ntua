module data_mem (
    input  logic        clk, mem_read, mem_write,
    input  logic [31:0] addr, wdata,
    output logic [31:0] rdata
);
    // Keep this array name so the testbench can initialize and inspect memory.
    logic [31:0] mem [0:255];

    // TODO: Combinational word read when mem_read is high (otherwise 32'd0).
    // Hint: addr is a byte address (4-byte aligned), so the word index is addr[9:2].
    assign rdata = 32'd0;

    // TODO: Synchronous word write on posedge clk when mem_write is high.
    always_ff @(posedge clk) begin
        // your code here
    end
endmodule
