module ALU #(
    parameter XLEN = 32
)(
    input [XLEN-1:0] src1_i,
    input [XLEN-1:0] src2_i,
    input [3:0] alu_control_i,
    output reg [XLEN-1:0] alu_result_o,
    output is_zero_o
);

always @(*) begin
    case (alu_control_i)
        4'b0000: alu_result_o = src1_i & src2_i;
        4'b0001: alu_result_o = src1_i | src2_i;
        4'b0010: alu_result_o = src1_i + src2_i;
        4'b0110: alu_result_o = src1_i - src2_i;
        4'b1001: alu_result_o = src1_i ^ src2_i;
        4'b0011: alu_result_o = src1_i << src2_i[4:0];
        4'b0100: alu_result_o = src1_i >> src2_i[4:0];
        4'b1000: alu_result_o = $signed(src1_i) >>> src2_i[4:0];
        4'b0111: alu_result_o = ($signed(src1_i) < $signed(src2_i)) ? 1 : 0;
        4'b0101: alu_result_o = (src1_i < src2_i) ? 1 : 0;
        4'b1111: alu_result_o = 0;
        default: alu_result_o = 0;
    endcase
end

assign is_zero_o = (alu_result_o == 0) ? 1 : 0;

endmodule
