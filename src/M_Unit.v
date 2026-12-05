// Iterative RV32M unit: one multiply or divide step per cycle.
module M_Unit (
    input clk_i,
    input rst_i,
    input start_i,
    input consume_i,
    input [2:0] operation_i,
    input [31:0] a_i,
    input [31:0] b_i,
    output done_o,
    output reg [31:0] result_o
);

localparam [1:0] IDLE = 2'd0, RUN = 2'd1, DONE = 2'd2;

reg [1:0] state;
reg [5:0] count;
reg [2:0] op;
reg [31:0] original_a, original_b;
reg [31:0] divisor, dividend, quotient;
reg [32:0] remainder;
reg [63:0] product, multiplicand;
reg [31:0] multiplier;
reg negate_quotient, negate_remainder;

wire [63:0] product_next = product +
    (multiplier[0] ? multiplicand : 64'b0);
wire [32:0] trial = {remainder[31:0], dividend[31]};
wire ge = trial >= {1'b0, divisor};
wire [32:0] rem_next = ge ? trial - {1'b0, divisor} : trial;
wire [31:0] quot_next = {quotient[30:0], ge};
wire signed_a = (operation_i == 3'b100 || operation_i == 3'b110);
wire signed_b = (operation_i == 3'b100 || operation_i == 3'b110);

assign done_o = (state == DONE);

always @(posedge clk_i) begin
    if (rst_i) begin
        state <= IDLE;
        count <= 0;
        op <= 0;
        result_o <= 0;
        original_a <= 0;
        original_b <= 0;
        divisor <= 0;
        dividend <= 0;
        quotient <= 0;
        remainder <= 0;
        product <= 0;
        multiplicand <= 0;
        multiplier <= 0;
        negate_quotient <= 0;
        negate_remainder <= 0;
    end else begin
        case (state)
            IDLE: begin
                if (start_i) begin
                    op <= operation_i;
                    original_a <= a_i;
                    original_b <= b_i;
                    count <= 0;

                    if (operation_i < 4) begin
                        product <= 0;
                        multiplicand <= {32'b0, a_i};
                        multiplier <= b_i;
                        state <= RUN;
                    end else if (b_i == 0) begin
                        result_o <= (operation_i == 3'b100 ||
                                     operation_i == 3'b101) ?
                                    32'hffffffff: a_i;
                        state <= DONE;
                    end else if (a_i == 32'h80000000 &&
                                 b_i == 32'hffffffff &&
                                 (operation_i == 3'b100 ||
                                  operation_i == 3'b110)) begin
                        result_o <= (operation_i == 3'b100) ?
                                    32'h80000000: 0;
                        state <= DONE;
                    end else begin
                        divisor <= (signed_b && b_i[31]) ? -b_i : b_i;
                        dividend <= (signed_a && a_i[31]) ? -a_i : a_i;
                        quotient <= 0;
                        remainder <= 0;
                        negate_quotient <= (signed_a && a_i[31]) ^
                                           (signed_b && b_i[31]);
                        negate_remainder <= signed_a && a_i[31];
                        state <= RUN;
                    end
                end
            end

            RUN: begin
                count <= count + 1'b1;
                if (op < 4) begin
                    product <= product_next;
                    multiplicand <= multiplicand << 1;
                    multiplier <= multiplier >> 1;

                    if (count == 31) begin
                        case (op)
                            0: result_o <= product_next[31:0];
                            1: result_o <= product_next[63:32] -
                                           (original_a[31] ? original_b : 0) -
                                           (original_b[31] ? original_a : 0);
                            2: result_o <= product_next[63:32] -
                                           (original_a[31] ? original_b : 0);
                            3: result_o <= product_next[63:32];
                        endcase
                        state <= DONE;
                    end
                end else begin
                    dividend <= dividend << 1;
                    remainder <= rem_next;
                    quotient <= quot_next;

                    if (count == 31) begin
                        result_o <= (op == 3'b100 || op == 3'b101) ?
                                    (negate_quotient ? -quot_next : quot_next) :
                                    (negate_remainder ? -rem_next[31:0] :
                                                        rem_next[31:0]);
                        state <= DONE;
                    end
                end
            end

            DONE: begin
                if (consume_i) begin
                    state <= IDLE;
                end
            end

            default: begin
            end
        endcase
    end
end

endmodule
