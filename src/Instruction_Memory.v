module Instr_MEM #(
    parameter XLEN = 32,
    parameter DEPTH = 1024,
    parameter BASE_ADDR = 32'h0000_0000,
    parameter MEM_FILE = "tests/legacy/program2.txt"
)(
    input clk_i,
    input rst_i,
    input [XLEN-1:0] PC_i,
    output [XLEN-1:0] instr_o
);

reg [XLEN-1:0] instr_rom [0:DEPTH-1];
wire [XLEN-1:0] byte_off = PC_i - BASE_ADDR;
wire [XLEN-3:0] word_idx = byte_off[XLEN-1:2];
wire valid_range = byte_off[1:0] == 2'b00 && word_idx < DEPTH;

integer i;
initial begin
    for (i = 0; i < DEPTH; i = i + 1) begin
        instr_rom[i] = 32'h00000013;
    end
    $readmemh(MEM_FILE, instr_rom);
    $display("Instruction Memory initialized from %s", MEM_FILE);
end

assign instr_o = valid_range ?
    instr_rom[word_idx[$clog2(DEPTH)-1:0]] : 32'h00000013;

endmodule
