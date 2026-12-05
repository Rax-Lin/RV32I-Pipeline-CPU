// Checks legal RV32I encodings plus the RV32M extension.
module RV32I_Decode_Check (
    input [31:0] instruction_i,
    output reg legal_o,
    output ecall_o,
    output ebreak_o
);

wire [6:0] opcode = instruction_i[6:0];
wire [2:0] funct3 = instruction_i[14:12];
wire [6:0] funct7 = instruction_i[31:25];

assign ecall_o = instruction_i == 32'h00000073;
assign ebreak_o = instruction_i == 32'h00100073;

always @(*) begin
    legal_o = 0;
    case (opcode)
        7'h37, 7'h17, 7'h6f: legal_o = 1; // LUI, AUIPC, JAL
        7'h67: legal_o = funct3 == 3'b000; // JALR
        7'h63: legal_o = funct3 == 3'b000 || funct3 == 3'b001 ||
                          funct3 == 3'b100 || funct3 == 3'b101 ||
                          funct3 == 3'b110 || funct3 == 3'b111;
        7'h03: legal_o = funct3 == 3'b000 || funct3 == 3'b001 ||
                          funct3 == 3'b010 || funct3 == 3'b100 ||
                          funct3 == 3'b101;
        7'h23: legal_o = funct3 == 3'b000 || funct3 == 3'b001 ||
                          funct3 == 3'b010;
        7'h13: begin
            case (funct3)
                3'b001: legal_o = funct7 == 7'h00;
                3'b101: legal_o = funct7 == 7'h00 || funct7 == 7'h20;
                default: legal_o = 1;
            endcase
        end
        7'h33: legal_o = funct7 == 7'h00 || funct7 == 7'h01 ||
                          (funct7 == 7'h20 &&
                           (funct3 == 3'b000 || funct3 == 3'b101));
        7'h0f: legal_o = funct3 == 3'b000; // FENCE
        7'h73: legal_o = ecall_o || ebreak_o;
        default: legal_o = 0;
    endcase
end

endmodule
