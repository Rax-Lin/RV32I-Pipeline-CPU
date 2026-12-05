// 64-line, one-word-per-line, direct-mapped write-through data cache.
// The array is a simulation backing store and can be replaced by FPGA RAM.
module Data_Cache #(
    parameter DATA_FILE = "",
    parameter WORDS = 16384
)(
    input clk_i,
    input rst_i,
    input read_i,
    input write_i,
    input [31:0] address_i,
    input [2:0] size_i,
    input [31:0] write_data_i,
    output reg [31:0] read_data_o,
    output stall_o
);

reg [31:0] main_memory [0:WORDS-1];
reg [31:0] line [0:63];
reg [23:0] tag [0:63];
reg valid [0:63];

wire [5:0] index = address_i[7:2];
wire [31:0] word_address = address_i >> 2;
wire hit = valid[index] && tag[index] == address_i[31:8];
wire in_range = word_address < WORDS;
wire [31:0] current_word = hit ? line[index] :
                                 main_memory[word_address];
wire [4:0] shift = {address_i[1:0], 3'b000};
wire [31:0] shifted = current_word >> shift;

assign stall_o = read_i && !hit && in_range;

always @(*) begin
    case (size_i)
        3'b000: read_data_o = {{24{shifted[7]}}, shifted[7:0]};
        3'b001: read_data_o = {{16{shifted[15]}}, shifted[15:0]};
        3'b010: read_data_o = shifted;
        3'b100: read_data_o = {24'b0, shifted[7:0]};
        3'b101: read_data_o = {16'b0, shifted[15:0]};
        default: read_data_o = 0;
    endcase
end

reg [31:0] mask, merged;
always @(*) begin
    case (size_i)
        3'b000: mask = 32'h000000ff << shift;
        3'b001: mask = 32'h0000ffff << shift;
        3'b010: mask = 32'hffffffff;
        default: mask = 0;
    endcase
    merged = (current_word & ~mask) | ((write_data_i << shift) & mask);
end

integer i;
initial begin
    for (i = 0; i < WORDS; i = i + 1) begin
        main_memory[i] = 0;
    end
    if (DATA_FILE != "") begin
        $readmemh(DATA_FILE, main_memory);
    end
end

always @(posedge clk_i) begin
    if (rst_i) begin
        for (i = 0; i < 64; i = i + 1) begin
            valid[i] <= 0;
            tag[i] <= 0;
            line[i] <= 0;
        end
    end else if (write_i && in_range) begin
        main_memory[word_address] <= merged;
        valid[index] <= 1;
        tag[index] <= address_i[31:8];
        line[index] <= merged;
    end else if (read_i && !hit && in_range) begin
        valid[index] <= 1;
        tag[index] <= address_i[31:8];
        line[index] <= main_memory[word_address];
    end
end

endmodule
