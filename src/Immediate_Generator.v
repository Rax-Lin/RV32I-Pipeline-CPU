// RV32I immediate formats are shared by RV32M instructions.
module Immediate_Generator #(
    parameter XLEN = 32
)(
    input [XLEN-1:0] instr_i,
    output reg [XLEN-1:0] imm_o
);

localparam [6:0] OPCODE_OP_IMM = 7'b0010011;
localparam [6:0] OPCODE_LOAD = 7'b0000011;
localparam [6:0] OPCODE_JALR = 7'b1100111;
localparam [6:0] OPCODE_STORE = 7'b0100011;
localparam [6:0] OPCODE_BRANCH = 7'b1100011;
localparam [6:0] OPCODE_JAL = 7'b1101111;
localparam [6:0] OPCODE_LUI = 7'b0110111;
localparam [6:0] OPCODE_AUIPC = 7'b0010111;

always @(*) begin
    case (instr_i[6:0])
        OPCODE_OP_IMM, OPCODE_LOAD, OPCODE_JALR: begin
            imm_o = {{20{instr_i[31]}}, instr_i[31:20]};
        end

        OPCODE_STORE: begin
            imm_o = {{20{instr_i[31]}}, instr_i[31:25],
                     instr_i[11:7]};
        end

        OPCODE_BRANCH: begin
            imm_o = {{19{instr_i[31]}}, instr_i[31], instr_i[7],
                     instr_i[30:25], instr_i[11:8], 1'b0};
        end

        OPCODE_JAL: begin
            imm_o = {{11{instr_i[31]}}, instr_i[31], instr_i[19:12],
                     instr_i[20], instr_i[30:21], 1'b0};
        end

        OPCODE_LUI, OPCODE_AUIPC: begin
            imm_o = {instr_i[31:12], 12'b0};
        end

        default: begin
            imm_o = {XLEN{1'b0}};
        end
    endcase
end

endmodule
