`timescale 1ns/1ps

module random_250_tb;

reg clk = 0;
reg rst = 1;
wire trap_valid;
reg [31:0] expected [0:16];
integer cycle;
integer index;

always #5 clk = ~clk;

CPU #(
    .MEM_FILE("build/random_250.hex")
) dut (
    .clk_i(clk),
    .rst_i(rst),
    .trap_ack_i(1'b0),
    .trap_resume_pc_i(32'b0),
    .trap_valid_o(trap_valid)
);

initial begin
    $readmemh("build/random_250.expected", expected);
    repeat (3) @(posedge clk);
    @(negedge clk);
    rst = 0;
    dut.data_cache.main_memory[128] = 32'hbadc0de;

    for (cycle = 0; cycle < 100000; cycle = cycle + 1) begin
        @(negedge clk);
        if (trap_valid) $fatal(1, "unexpected CPU trap during C workload");
        if (dut.data_cache.main_memory[128] !== 32'hbadc0de) begin
            if (dut.data_cache.main_memory[128] !== expected[0])
                $fatal(1, "signature got %h, expected %h",
                       dut.data_cache.main_memory[128], expected[0]);
            for (index = 0; index < 16; index = index + 1) begin
                $display("TRACE[%0d] = %08h", index,
                         dut.data_cache.main_memory[256 + index]);
                if (dut.data_cache.main_memory[256 + index] !== expected[index + 1])
                    $fatal(1, "trace %0d: got %h, expected %h",
                           index, dut.data_cache.main_memory[256 + index],
                           expected[index + 1]);
            end
            $display("PASS: random C workload signature %08h at cycle %0d",
                     expected[0], cycle);
            $finish;
        end
    end
    $fatal(1, "random C workload timed out");
end

endmodule
