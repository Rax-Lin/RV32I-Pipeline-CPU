module Control_Unit (
    input [6:0] opcode_i,
    input [2:0] funct3_i,
    input [6:0] funct7_i,
    output reg_we_o,
    output is_branch_o,
    output mem_read_o,
    output mem_write_o,
    output is_jal_o,
    output is_jalr_o,
    output reg [2:0] branch_type_o,
    output reg [3:0] alu_control_o,
    output reg [1:0] alu_src1_o,
    output reg [1:0] alu_src2_o
);

localparam [3:0] ALU_AND = 4'b0000;
localparam [3:0] ALU_OR = 4'b0001;
localparam [3:0] ALU_ADD = 4'b0010;
localparam [3:0] ALU_SLL = 4'b0011;
localparam [3:0] ALU_SRL = 4'b0100;
localparam [3:0] ALU_SLTU = 4'b0101;
localparam [3:0] ALU_SUB = 4'b0110;
localparam [3:0] ALU_SLT = 4'b0111;
localparam [3:0] ALU_SRA = 4'b1000;
localparam [3:0] ALU_XOR = 4'b1001;
localparam [3:0] ALU_NOP = 4'b1111;

assign reg_we_o = (opcode_i == 7'b0110011) || // R-type
                  (opcode_i == 7'b0110111) || // LUI
                  (opcode_i == 7'b0010111) || // AUIPC
                  (opcode_i == 7'b0010011) || // I-type
                  (opcode_i == 7'b0000011) || // load
                  (opcode_i == 7'b1101111) || // JAL
                  (opcode_i == 7'b1100111);   // JALR
assign is_branch_o = (opcode_i == 7'b1100011);
assign is_jal_o = (opcode_i == 7'b1101111);
assign is_jalr_o = (opcode_i == 7'b1100111);
assign mem_read_o = (opcode_i == 7'b0000011);
assign mem_write_o = (opcode_i == 7'b0100011);

always @(*) begin
    case (opcode_i)
        7'b0110011: begin
            case ({funct7_i, funct3_i})
                10'b0000000000: alu_control_o = ALU_ADD;
                10'b0100000000: alu_control_o = ALU_SUB;
                10'b0000000001: alu_control_o = ALU_SLL;
                10'b0000000010: alu_control_o = ALU_SLT;
                10'b0000000011: alu_control_o = ALU_SLTU;
                10'b0000000100: alu_control_o = ALU_XOR;
                10'b0000000101: alu_control_o = ALU_SRL;
                10'b0100000101: alu_control_o = ALU_SRA;
                10'b0000000111: alu_control_o = ALU_AND;
                10'b0000000110: alu_control_o = ALU_OR;
                default: alu_control_o = ALU_NOP;
            endcase
            alu_src1_o = 2'b00;
            alu_src2_o = 2'b00;
        end

        7'b0010011: begin
            case (funct3_i)
                3'b000: alu_control_o = ALU_ADD;
                3'b010: alu_control_o = ALU_SLT;
                3'b011: alu_control_o = ALU_SLTU;
                3'b100: alu_control_o = ALU_XOR;
                3'b110: alu_control_o = ALU_OR;
                3'b111: alu_control_o = ALU_AND;
                3'b001: begin
                    if (funct7_i == 7'b0000000)
                        alu_control_o = ALU_SLL;
                    else
                        alu_control_o = ALU_NOP;
                end
                3'b101: begin
                    if (funct7_i == 7'b0000000)
                        alu_control_o = ALU_SRL;
                    else if (funct7_i == 7'b0100000)
                        alu_control_o = ALU_SRA;
                    else
                        alu_control_o = ALU_NOP;
                end
                default: alu_control_o = ALU_NOP;
            endcase
            alu_src1_o = 2'b00;
            alu_src2_o = 2'b01;
        end

        7'b0100011, 7'b0000011: begin
            alu_src1_o = 2'b00;
            alu_src2_o = 2'b01;
            alu_control_o = ALU_ADD;
        end

        7'b1100011: begin
            alu_src1_o = 2'b00;
            alu_src2_o = 2'b00;
            alu_control_o = ALU_SUB;
        end

        7'b0110111: begin
            alu_src1_o = 2'b10;
            alu_src2_o = 2'b01;
            alu_control_o = ALU_ADD;
        end

        7'b0010111, 7'b1101111: begin
            alu_src1_o = 2'b01;
            alu_src2_o = 2'b01;
            alu_control_o = ALU_ADD;
        end

        7'b1100111: begin
            alu_src1_o = 2'b00;
            alu_src2_o = 2'b01;
            alu_control_o = ALU_ADD;
        end

        default: begin
            alu_src1_o = 2'b00;
            alu_src2_o = 2'b00;
            alu_control_o = ALU_NOP;
        end
    endcase
end

always @(*) begin
    branch_type_o = funct3_i;
end

endmodule
