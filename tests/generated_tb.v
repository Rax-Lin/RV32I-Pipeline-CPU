`timescale 1ns/1ps

module generated_tb;

reg clk = 0;
reg rst = 1;
wire trap_valid;
wire [3:0] trap_cause;
wire [31:0] trap_pc;
reg [31:0] expected [0:7];
integer cycle, index;

always #5 clk = ~clk;

CPU #(
    .MEM_FILE("build/generated/current.hex")
) dut (
    .clk_i(clk),
    .rst_i(rst),
    .trap_ack_i(1'b0),
    .trap_resume_pc_i(32'b0),
    .trap_valid_o(trap_valid),
    .trap_cause_o(trap_cause),
    .trap_pc_o(trap_pc)
);

initial begin
    $readmemh("build/generated/current.expected", expected);
    repeat (3) @(posedge clk);
    @(negedge clk);
    rst = 0;
    dut.data_cache.main_memory[128] = 32'hbadc0de;

    for (cycle = 0; cycle < 30000; cycle = cycle + 1) begin
        @(negedge clk);
        if (trap_valid)
            $fatal(1, "unexpected trap cause %0d at PC %h", trap_cause, trap_pc);
        if (dut.data_cache.main_memory[128] !== 32'hbadc0de) begin
            if (dut.data_cache.main_memory[128] !== 32'h00000567)
                $fatal(1, "completion marker incorrect");
            for (index = 0; index < 8; index = index + 1) begin
                if (dut.data_cache.main_memory[448 + index] !== expected[index])
                    $fatal(1, "x%0d got %h expected %h at cycle %0d",
                           index + 5, dut.data_cache.main_memory[448 + index],
                           expected[index], cycle);
            end
            $display("PASS: generated program in %0d cycles", cycle);
            $finish;
        end
    end
    $fatal(1, "generated program timed out");
end

endmodule
