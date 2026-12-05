module Branch_Comparator #(
    parameter XLEN = 32
)(
    input [XLEN-1:0] alu_result_i,
    input alu_is_zero_i,
    input [2:0] branch_type_i,
    output reg branch_taken_o
);

always @(*) begin
    case (branch_type_i)
        3'b000: branch_taken_o = alu_is_zero_i;
        3'b001: branch_taken_o = ~alu_is_zero_i;
        3'b100: branch_taken_o = ($signed(alu_result_i) < 0);
        3'b101: branch_taken_o = ($signed(alu_result_i) >= 0);
        3'b110: branch_taken_o = (alu_result_i < 0);
        3'b111: branch_taken_o = (alu_result_i >= 0);
        default: branch_taken_o = 0;
    endcase
end

endmodule
