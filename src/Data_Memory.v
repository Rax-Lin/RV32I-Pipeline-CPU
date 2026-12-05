module Data_Memory #(
    parameter XLEN = 32,
    parameter MEM_SIZE = 1024
)(
    input clk_i,
    input rst_i,
    input mem_read_i,
    input mem_write_i,
    input [2:0] funct3_i,
    input [XLEN-1:0] addr_i,
    input [XLEN-1:0] write_data_i,
    output reg [XLEN-1:0] read_data_o
);

reg [7:0] mem [0:MEM_SIZE-1];

always @(posedge clk_i) begin
    if (mem_write_i) begin
        case (funct3_i)
            3'b010: begin
                mem[addr_i] <= write_data_i[7:0];
                mem[addr_i+1] <= write_data_i[15:8];
                mem[addr_i+2] <= write_data_i[23:16];
                mem[addr_i+3] <= write_data_i[31:24];
            end
            3'b001: begin
                mem[addr_i] <= write_data_i[7:0];
                mem[addr_i+1] <= write_data_i[15:8];
            end
            3'b000: begin
                mem[addr_i] <= write_data_i[7:0];
            end
        endcase
    end
end

always @(*) begin
    if (mem_read_i) begin
        case (funct3_i)
            3'b010:
                read_data_o = {mem[addr_i+3], mem[addr_i+2],
                               mem[addr_i+1], mem[addr_i]};
            3'b001:
                read_data_o = {{16{mem[addr_i+1][7]}},
                               mem[addr_i+1], mem[addr_i]};
            3'b000:
                read_data_o = {{24{mem[addr_i][7]}}, mem[addr_i]};
            3'b101:
                read_data_o = {16'b0, mem[addr_i+1], mem[addr_i]};
            3'b100:
                read_data_o = {24'b0, mem[addr_i]};
            default:
                read_data_o = {XLEN{1'bx}};
        endcase
    end else begin
        read_data_o = {XLEN{1'bx}};
    end
end

integer i;
initial begin
    for (i = 0; i < MEM_SIZE; i = i + 1) begin
        mem[i] = 8'h00;
    end
end

endmodule
