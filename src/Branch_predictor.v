// 64-entry direct-mapped BTB with two-bit saturating counters.
module Branch_predictor (
    input clk_i,
    input rst_i,
    input [31:0] pc_i,
    output [31:0] predicted_pc_o,
    output predicted_taken_o,
    input update_i,
    input [31:0] update_pc_i,
    input update_taken_i,
    input [31:0] update_target_i
);

reg valid [0:63];
reg [23:0] tag [0:63];
reg [31:0] target [0:63];
reg [1:0] counter [0:63];

wire [5:0] read_idx = pc_i[7:2];
wire [5:0] write_idx = update_pc_i[7:2];
wire hit = valid[read_idx] && tag[read_idx] == pc_i[31:8];

assign predicted_taken_o = hit && counter[read_idx][1];
assign predicted_pc_o = predicted_taken_o ? target[read_idx] : pc_i + 4;

integer i;
always @(posedge clk_i) begin
    if (rst_i) begin
        for (i = 0; i < 64; i = i + 1) begin
            valid[i] <= 0;
            tag[i] <= 0;
            target[i] <= 0;
            counter[i] <= 2'b01;
        end
    end else if (update_i) begin
        valid[write_idx] <= 1;
        tag[write_idx] <= update_pc_i[31:8];
        target[write_idx] <= update_target_i;

        if (!valid[write_idx] || tag[write_idx] != update_pc_i[31:8]) begin
            counter[write_idx] <= update_taken_i ? 2'b10: 2'b01;
        end else if (update_taken_i && counter[write_idx] != 2'b11) begin
            counter[write_idx] <= counter[write_idx] + 1'b1;
        end else if (!update_taken_i && counter[write_idx] != 2'b00) begin
            counter[write_idx] <= counter[write_idx] - 1'b1;
        end
    end
end

endmodule
