`timescale 1ns/1ps

module recursive_stress_tb;

reg clk = 0;
reg rst = 1;
wire trap_valid;
wire [3:0] trap_cause;
wire [31:0] trap_pc;
reg [31:0] expected [0:16];
reg [31:0] minimum_sp = 32'hffffffff;
integer cycle;
integer index;
integer mismatches;

always #5 clk = ~clk;

CPU #(
    .MEM_FILE("build/recursive_stress.hex")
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
    $readmemh("build/recursive_stress.expected", expected);
    repeat (3) @(posedge clk);
    @(negedge clk);
    rst = 0;
    dut.data_cache.main_memory[128] = 32'hbadc0de;
    mismatches = 0;

    for (cycle = 0; cycle < 1000000; cycle = cycle + 1) begin
        @(negedge clk);
        if (trap_valid)
            $fatal(1, "trap cause %0d at PC %h", trap_cause, trap_pc);
        if (dut.reg_file.reg_file[2] != 0 &&
            dut.reg_file.reg_file[2] < minimum_sp)
            minimum_sp = dut.reg_file.reg_file[2];
        if (dut.data_cache.main_memory[128] !== 32'hbadc0de) begin
            $display("signature got %h, expected %h",
                     dut.data_cache.main_memory[128], expected[0]);
            for (index = 0; index < 16; index = index + 1) begin
                $display("TRACE[%0d] = %08h", index,
                         dut.data_cache.main_memory[384 + index]);
                if (dut.data_cache.main_memory[384 + index] !== expected[index + 1]) begin
                    mismatches = mismatches + 1;
                    $display("MISMATCH trace %0d: expected %h",
                             index, expected[index + 1]);
                end
            end
            if (dut.data_cache.main_memory[128] !== expected[0] ||
                mismatches != 0)
                $fatal(1, "signature or trace mismatch");
            if (minimum_sp < 32'h0000e000)
                $fatal(1, "stack exceeded 4 KiB: minimum SP %h", minimum_sp);
            $display("PASS: recursive stress signature %08h, cycles %0d, min SP %h",
                     expected[0], cycle, minimum_sp);
            $finish;
        end
    end
    $fatal(1, "recursive stress timed out");
end

endmodule
