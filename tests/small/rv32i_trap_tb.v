`timescale 1ns/1ps

module rv32i_trap_tb;

reg clk = 0;
reg rst = 1;
reg trap_ack = 0;
reg [31:0] resume_pc = 0;
wire trap_valid;
wire [3:0] trap_cause;
wire [31:0] trap_pc, trap_value;
reg [3:0] expected [0:10];
integer index, cycles;

always #5 clk = ~clk;

CPU #(
    .MEM_FILE("build/rv32i_traps.hex")
) dut (
    .clk_i(clk),
    .rst_i(rst),
    .trap_ack_i(trap_ack),
    .trap_resume_pc_i(resume_pc),
    .trap_valid_o(trap_valid),
    .trap_cause_o(trap_cause),
    .trap_pc_o(trap_pc),
    .trap_value_o(trap_value)
);

initial begin
    expected[0] = 8; // ECALL
    expected[1] = 3; // EBREAK
    expected[2] = 2; // illegal instruction
    expected[3] = 0; // JAL misalignment
    expected[4] = 0; // taken branch misalignment
    expected[5] = 4; // load misalignment
    expected[6] = 6; // store misalignment
    expected[7] = 5; // load access fault
    expected[8] = 7; // store access fault
    expected[9] = 0; // JALR misalignment
    expected[10] = 1; // instruction access fault

    repeat (3) @(negedge clk);
    rst = 0;

    for (index = 0; index < 11; index = index + 1) begin
        cycles = 0;
        while (!trap_valid && cycles < 100) begin
            @(negedge clk);
            cycles = cycles + 1;
        end
        if (!trap_valid || trap_cause !== expected[index]) begin
            $fatal(1, "trap %0d: cause %0d, expected %0d",
                   index, trap_cause, expected[index]);
        end
        if (trap_pc[1:0] != 0) $fatal(1, "incorrect trap PC");
        case (index)
            0: begin
                if (dut.data_cache.main_memory[0] !== 5)
                    $fatal(1, "older store did not retire");
                if (dut.reg_file.reg_file[2] !== 0)
                    $fatal(1, "instruction after ECALL retired");
            end
            2: if (trap_value !== 32'hffffffff)
                   $fatal(1, "illegal instruction value");
            3, 4, 9: if (trap_value[1:0] !== 2'b10)
                   $fatal(1, "misaligned control target");
            5, 6: if (trap_value !== 1)
                   $fatal(1, "misaligned data address");
            7, 8: if (trap_value !== 32'h00010000)
                   $fatal(1, "out-of-range data address");
            10: if (trap_pc !== 32'h00001000)
                    $fatal(1, "instruction access fault address");
        endcase

        if (index != 10) begin
            resume_pc = trap_pc + 4;
            trap_ack = 1;
            @(negedge clk);
            trap_ack = 0;
        end
    end

    if (dut.reg_file.reg_file[1] !== 5 ||
        dut.reg_file.reg_file[2] !== 7 ||
        dut.reg_file.reg_file[3] !== 9 ||
        dut.reg_file.reg_file[4] !== 11 ||
        dut.reg_file.reg_file[5] !== 13 ||
        dut.reg_file.reg_file[6] !== 15 ||
        dut.reg_file.reg_file[7] !== 0 ||
        dut.reg_file.reg_file[8] !== 17 ||
        dut.reg_file.reg_file[9] !== 19 ||
        dut.reg_file.reg_file[11] !== 0 ||
        dut.reg_file.reg_file[12] !== 21 ||
        dut.reg_file.reg_file[13] !== 23 ||
        dut.reg_file.reg_file[14] !== 25)
        $fatal(1, "imprecise trap or failed resume");
    if (dut.data_cache.main_memory[0] !== 5)
        $fatal(1, "faulting store modified memory");

    $display("PASS: 11 RV32I traps and resume");
    $finish;
end

endmodule
