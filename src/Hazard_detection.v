module Hazard_Detection (
    input [4:0] id_rs1_i,
    input [4:0] id_rs2_i,
    input [4:0] exe_rd_i,
    input exe_reg_we_i,
    input exe_mem_read_i,
    output reg stall_o
);

always @(*) begin
    // A load-use dependency cannot be resolved by EX-stage forwarding.
    if (exe_mem_read_i && exe_rd_i != 5'b0 &&
        (exe_rd_i == id_rs1_i || exe_rd_i == id_rs2_i)) begin
        stall_o = 1'b1;
    end else begin
        stall_o = 1'b0;
    end
end

endmodule
