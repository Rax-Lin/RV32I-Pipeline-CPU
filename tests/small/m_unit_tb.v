`timescale 1ns/1ps

module m_unit_tb;

reg clk = 0;
reg rst = 1;
reg start = 0;
reg consume = 0;
reg [2:0] operation = 0;
reg [31:0] a = 0, b = 0;
wire done;
wire [31:0] result;
integer tests = 0;

always #5 clk = ~clk;

M_Unit dut (
    .clk_i(clk),
    .rst_i(rst),
    .start_i(start),
    .consume_i(consume),
    .operation_i(operation),
    .a_i(a),
    .b_i(b),
    .done_o(done),
    .result_o(result)
);

task check;
    input [2:0] test_operation;
    input [31:0] test_a, test_b, expected;
    integer cycles;
    begin
        @(negedge clk);
        operation = test_operation;
        a = test_a;
        b = test_b;
        start = 1;
        @(negedge clk);
        start = 0;

        cycles = 0;
        while (!done && cycles < 40) begin
            @(negedge clk);
            cycles = cycles + 1;
        end
        if (!done || result !== expected) begin
            $fatal(1, "M op %0d: %h, %h -> %h; expected %h",
                   test_operation, test_a, test_b, result, expected);
        end
        tests = tests + 1;

        consume = 1;
        @(negedge clk);
        consume = 0;
    end
endtask

initial begin
    repeat (2) @(negedge clk);
    rst = 0;

    check(3'b000, 32'hfffffff9, 32'h80000003, 32'h7fffffeb); // MUL
    check(3'b001, 32'hfffffff9, 32'h80000003, 32'h00000003); // MULH
    check(3'b010, 32'hfffffff9, 32'h80000003, 32'hfffffffc); // MULHSU
    check(3'b011, 32'hfffffff9, 32'h80000003, 32'h7fffffff); // MULHU
    check(3'b100, -32'd1000003, 32'd97, -32'd10309);        // DIV
    check(3'b101, 32'hf1234567, 32'h80000001, 32'h00000001); // DIVU
    check(3'b110, -32'd1000003, 32'd97, -32'd30);           // REM
    check(3'b111, 32'hf1234567, 32'h80000001, 32'h71234566); // REMU
    check(3'b100, 32'h80000000, 32'hffffffff, 32'h80000000); // overflow
    check(3'b110, 32'h80000000, 32'hffffffff, 32'h00000000);
    check(3'b100, 32'h12345678, 32'h00000000, 32'hffffffff); // divide by zero
    check(3'b111, 32'h12345678, 32'h00000000, 32'h12345678);

    $display("PASS: %0d RV32M directed cases", tests);
    $finish;
end

endmodule
