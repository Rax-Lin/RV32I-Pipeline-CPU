`timescale 1ns/1ps

module rv32i_base_tb;

reg clk = 0;
reg rst = 1;
wire trap_valid;
integer cycle;

always #5 clk = ~clk;

CPU #(
    .MEM_FILE("build/rv32i_base.hex")
) dut (
    .clk_i(clk),
    .rst_i(rst),
    .trap_ack_i(1'b0),
    .trap_resume_pc_i(32'b0),
    .trap_valid_o(trap_valid)
);

initial begin
    repeat (3) @(posedge clk);
    @(negedge clk);
    rst = 0;
    dut.data_cache.main_memory[128] = 32'hbadc0de;

    for (cycle = 0; cycle < 2000; cycle = cycle + 1) begin
        @(negedge clk);
        if (trap_valid) $fatal(1, "unexpected trap");
        if (dut.data_cache.main_memory[128] !== 32'hbadc0de) begin
            if (dut.data_cache.main_memory[128] !== 0)
                $fatal(1, "RV32I instruction check failed");
            $display("PASS: RV32I base instruction paths");
            $finish;
        end
    end
    $fatal(1, "RV32I instruction check timed out");
end

endmodule
