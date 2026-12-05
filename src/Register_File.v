module Register_file #(
    parameter XLEN = 32,
    parameter REG_NUM = 32
)(
    input clk_i,
    input rst_i,
    input [4:0] rs1_addr_i,
    output [XLEN-1:0] rs1_data_o,
    input [4:0] rs2_addr_i,
    output [XLEN-1:0] rs2_data_o,
    input we_i,
    input [4:0] rd_addr_i,
    input [XLEN-1:0] rd_data_i
);

reg [XLEN-1:0] reg_file [0:REG_NUM-1];
integer i;

assign rs1_data_o = (rs1_addr_i != 0) ? reg_file[rs1_addr_i] : 0;
assign rs2_data_o = (rs2_addr_i != 0) ? reg_file[rs2_addr_i] : 0;

always @(posedge clk_i) begin
    if (rst_i) begin
        for (i = 0; i < REG_NUM; i = i + 1) begin
            reg_file[i] <= 0;
        end
    end else if (we_i && rd_addr_i != 0) begin
        reg_file[rd_addr_i] <= rd_data_i;
    end
end

task print_regs;
    integer reg_index;
    begin
        $display("\n========================================");
        $display("Final Register State Verification");
        $display("========================================");
        for (reg_index = 1; reg_index < REG_NUM; reg_index = reg_index + 1) begin
            if (reg_file[reg_index] != 0) begin
                $display("x%0d (reg[%0d]): %d (0x%h)",
                         reg_index, reg_index, reg_file[reg_index],
                         reg_file[reg_index]);
            end
        end
    end
endtask

endmodule
