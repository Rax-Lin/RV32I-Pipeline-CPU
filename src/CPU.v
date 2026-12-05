// Five-stage, in-order RV32IM core. Byte-addressed, 32-bit instructions.
module CPU #(
    parameter XLEN = 32,
    parameter MEM_FILE = "tests/legacy/program2.txt",
    parameter DATA_FILE = ""
)(
    input clk_i,
    input rst_i,
    input trap_ack_i,
    input [31:0] trap_resume_pc_i,
    output reg trap_valid_o,
    output reg [3:0] trap_cause_o,
    output reg [31:0] trap_pc_o,
    output reg [31:0] trap_value_o
);

localparam NOP = 32'h00000013;

// IF stage
reg [31:0] pc;
wire [31:0] instruction;
wire [31:0] predicted_pc;
wire prediction_taken;
wire bp_update, bp_taken;
wire [31:0] bp_pc, bp_target;

Instr_MEM #(
    .MEM_FILE(MEM_FILE)
) instr_mem (
    .clk_i(clk_i),
    .rst_i(rst_i),
    .PC_i(pc),
    .instr_o(instruction)
);

Branch_predictor predictor (
    .clk_i(clk_i),
    .rst_i(rst_i),
    .pc_i(pc),
    .predicted_pc_o(predicted_pc),
    .predicted_taken_o(prediction_taken),
    .update_i(bp_update),
    .update_pc_i(bp_pc),
    .update_taken_i(bp_taken),
    .update_target_i(bp_target)
);

// IF/ID pipeline register and ID-stage decode
reg if_valid;
reg [31:0] if_pc, if_insn, if_pred_pc;

wire [6:0] op = if_insn[6:0];
wire [4:0] rs1 = if_insn[19:15];
wire [4:0] rs2 = if_insn[24:20];
wire [4:0] rd = if_insn[11:7];
wire uses1 = op == 7'h33 || op == 7'h13 || op == 7'h03 ||
             op == 7'h23 || op == 7'h63 || op == 7'h67;
wire uses2 = op == 7'h33 || op == 7'h23 || op == 7'h63;
wire writes = op == 7'h33 || op == 7'h13 || op == 7'h03 ||
              op == 7'h37 || op == 7'h17 || op == 7'h6f || op == 7'h67;

reg [31:0] imm;
always @(*) begin
    case (op)
        7'h13, 7'h03, 7'h67:
            imm = {{20{if_insn[31]}}, if_insn[31:20]};
        7'h23:
            imm = {{20{if_insn[31]}}, if_insn[31:25], if_insn[11:7]};
        7'h63:
            imm = {{19{if_insn[31]}}, if_insn[31], if_insn[7],
                   if_insn[30:25], if_insn[11:8], 1'b0};
        7'h6f:
            imm = {{11{if_insn[31]}}, if_insn[31], if_insn[19:12],
                   if_insn[20], if_insn[30:21], 1'b0};
        7'h37, 7'h17:
            imm = {if_insn[31:12], 12'b0};
        default:
            imm = 0;
    endcase
end

wire [31:0] rf_a, rf_b;
wire wb_we;
wire [4:0] wb_rd;
wire [31:0] wb_data;

Register_file reg_file (
    .clk_i(clk_i),
    .rst_i(rst_i),
    .rs1_addr_i(rs1),
    .rs1_data_o(rf_a),
    .rs2_addr_i(rs2),
    .rs2_data_o(rf_b),
    .we_i(wb_we),
    .rd_addr_i(wb_rd),
    .rd_data_i(wb_data)
);

// ID/EX pipeline register and EX-stage forwarding
reg ex_valid, ex_writes;
reg [31:0] ex_pc, ex_insn, ex_pred_pc, ex_imm, ex_a, ex_b;
reg [4:0] ex_rs1, ex_rs2, ex_rd;

wire [6:0] ex_op = ex_insn[6:0];
wire [6:0] ex_f7 = ex_insn[31:25];
wire [2:0] ex_f3 = ex_insn[14:12];
wire ex_load = ex_valid && ex_op == 7'h03;
wire ex_m = ex_valid && ex_op == 7'h33 && ex_f7 == 7'h01;

wire ex_legal, ex_ecall, ex_ebreak;
RV32I_Decode_Check decode_check (
    .instruction_i(ex_insn),
    .legal_o(ex_legal),
    .ecall_o(ex_ecall),
    .ebreak_o(ex_ebreak)
);

reg mem_valid, mem_writes, mem_load, mem_store;
reg [31:0] mem_result, mem_store_data;
reg [4:0] mem_rd;
reg [2:0] mem_f3;

reg wb_valid, wb_writes;
reg [4:0] wb_dest;
reg [31:0] wb_value;

assign wb_we = wb_valid && wb_writes;
assign wb_rd = wb_dest;
assign wb_data = wb_value;

wire [31:0] a = (ex_rs1 == 0) ? 0 :
    (mem_valid && mem_writes && !mem_load && mem_rd == ex_rs1) ?
        mem_result :
    (wb_we && wb_rd == ex_rs1) ? wb_data : ex_a;
wire [31:0] b = (ex_rs2 == 0) ? 0 :
    (mem_valid && mem_writes && !mem_load && mem_rd == ex_rs2) ?
        mem_result :
    (wb_we && wb_rd == ex_rs2) ? wb_data : ex_b;

// EX-stage ALU and branch decision
reg [31:0] alu;
reg branch_taken;
wire [31:0] operand = (ex_op == 7'h13) ? ex_imm : b;

always @(*) begin
    alu = 0;
    branch_taken = 0;

    case (ex_op)
        7'h37: alu = ex_imm;
        7'h17: alu = ex_pc + ex_imm;
        7'h6f, 7'h67: alu = ex_pc + 4;
        7'h03, 7'h23: alu = a + ex_imm;

        7'h13, 7'h33: begin
            case (ex_f3)
                0: alu = (ex_op == 7'h33 && ex_f7 == 7'h20) ?
                         a - b : a + operand;
                1: alu = a << operand[4:0];
                2: alu = {31'b0, ($signed(a) < $signed(operand))};
                3: alu = {31'b0, (a < operand)};
                4: alu = a ^ operand;
                5: begin
                    if (ex_op == 7'h13 ? ex_insn[30] : ex_f7 == 7'h20)
                        alu = $signed(a) >>> operand[4:0];
                    else
                        alu = a >> operand[4:0];
                end
                6: alu = a | operand;
                7: alu = a & operand;
            endcase
        end

        default: alu = 0;
    endcase

    case (ex_f3)
        0: branch_taken = a == b;
        1: branch_taken = a != b;
        4: branch_taken = $signed(a) < $signed(b);
        5: branch_taken = $signed(a) >= $signed(b);
        6: branch_taken = a < b;
        7: branch_taken = a >= b;
        default: branch_taken = 0;
    endcase
end

wire [31:0] ex_target = (ex_op == 7'h67) ?
    ((a + ex_imm) & 32'hfffffffe) : ex_pc + ex_imm;
wire control = ex_valid &&
    (ex_op == 7'h63 || ex_op == 7'h6f || ex_op == 7'h67);
wire actual_taken = (ex_op == 7'h63) ? branch_taken : 1'b1;
wire [31:0] actual_pc = actual_taken ? ex_target : ex_pc + 4;

// Trap codes are passed to the execution environment; no privileged CSRs
// are implemented in this unprivileged core.
localparam [3:0] TRAP_INSTR_MISALIGN = 0;
localparam [3:0] TRAP_INSTR_ACCESS = 1;
localparam [3:0] TRAP_ILLEGAL = 2;
localparam [3:0] TRAP_BREAKPOINT = 3;
localparam [3:0] TRAP_LOAD_MISALIGN = 4;
localparam [3:0] TRAP_LOAD_ACCESS = 5;
localparam [3:0] TRAP_STORE_MISALIGN = 6;
localparam [3:0] TRAP_STORE_ACCESS = 7;
localparam [3:0] TRAP_ECALL = 8;

wire ex_is_load = ex_op == 7'h03;
wire ex_is_store = ex_op == 7'h23;
wire data_misaligned = ((ex_f3 == 3'b001 || ex_f3 == 3'b101) && alu[0]) ||
                       (ex_f3 == 3'b010 && |alu[1:0]);
wire control_misaligned = control && actual_taken && |ex_target[1:0];
reg ex_trap;
reg [3:0] ex_trap_cause;
reg [31:0] ex_trap_value;

always @(*) begin
    ex_trap = 0;
    ex_trap_cause = 0;
    ex_trap_value = 0;

    if (ex_pc >= 32'd4096) begin
        ex_trap = 1;
        ex_trap_cause = TRAP_INSTR_ACCESS;
        ex_trap_value = ex_pc;
    end else if (!ex_legal) begin
        ex_trap = 1;
        ex_trap_cause = TRAP_ILLEGAL;
        ex_trap_value = ex_insn;
    end else if (ex_ecall) begin
        ex_trap = 1;
        ex_trap_cause = TRAP_ECALL;
    end else if (ex_ebreak) begin
        ex_trap = 1;
        ex_trap_cause = TRAP_BREAKPOINT;
    end else if (control_misaligned) begin
        ex_trap = 1;
        ex_trap_cause = TRAP_INSTR_MISALIGN;
        ex_trap_value = ex_target;
    end else if (ex_is_load && data_misaligned) begin
        ex_trap = 1;
        ex_trap_cause = TRAP_LOAD_MISALIGN;
        ex_trap_value = alu;
    end else if (ex_is_store && data_misaligned) begin
        ex_trap = 1;
        ex_trap_cause = TRAP_STORE_MISALIGN;
        ex_trap_value = alu;
    end else if (ex_is_load && alu >= 32'd65536) begin
        ex_trap = 1;
        ex_trap_cause = TRAP_LOAD_ACCESS;
        ex_trap_value = alu;
    end else if (ex_is_store && alu >= 32'd65536) begin
        ex_trap = 1;
        ex_trap_cause = TRAP_STORE_ACCESS;
        ex_trap_value = alu;
    end
end

wire trap_now = ex_valid && ex_trap && !m_stall && !cache_stall;

// Multi-cycle M unit and MEM-stage data cache
wire m_start, m_done, cache_stall;
wire [31:0] m_result, cache_data;

M_Unit m_unit (
    .clk_i(clk_i),
    .rst_i(rst_i),
    .start_i(m_start),
    .consume_i(ex_m && m_done && !cache_stall),
    .operation_i(ex_f3),
    .a_i(a),
    .b_i(b),
    .done_o(m_done),
    .result_o(m_result)
);

Data_Cache #(
    .DATA_FILE(DATA_FILE)
) data_cache (
    .clk_i(clk_i),
    .rst_i(rst_i),
    .read_i(mem_valid && mem_load),
    .write_i(mem_valid && mem_store),
    .address_i(mem_result),
    .size_i(mem_f3),
    .write_data_i(mem_store_data),
    .read_data_o(cache_data),
    .stall_o(cache_stall)
);

wire m_stall = ex_m && !m_done;
assign m_start = ex_m && !m_done && !cache_stall;

wire redirect = control && !ex_trap && !m_stall && !cache_stall &&
                actual_pc != ex_pred_pc;
assign bp_update = control && !ex_trap && !m_stall && !cache_stall;
assign bp_pc = ex_pc;
assign bp_taken = actual_taken;
assign bp_target = ex_target;

wire load_use = if_valid && ex_load && ex_rd != 0 &&
    ((uses1 && rs1 == ex_rd) || (uses2 && rs2 == ex_rd));

// Pipeline register updates
always @(posedge clk_i) begin
    if (rst_i) begin
        pc <= 0;
        trap_valid_o <= 0;
        trap_cause_o <= 0;
        trap_pc_o <= 0;
        trap_value_o <= 0;
        if_valid <= 0;
        if_pc <= 0;
        if_insn <= NOP;
        if_pred_pc <= 0;
        ex_valid <= 0;
        ex_pc <= 0;
        ex_insn <= NOP;
        ex_pred_pc <= 0;
        ex_imm <= 0;
        ex_a <= 0;
        ex_b <= 0;
        ex_rs1 <= 0;
        ex_rs2 <= 0;
        ex_rd <= 0;
        ex_writes <= 0;
        mem_valid <= 0;
        mem_writes <= 0;
        mem_load <= 0;
        mem_store <= 0;
        mem_result <= 0;
        mem_store_data <= 0;
        mem_rd <= 0;
        mem_f3 <= 0;
        wb_valid <= 0;
        wb_writes <= 0;
        wb_dest <= 0;
        wb_value <= 0;
    end else if (trap_valid_o) begin
        wb_valid <= 0;
        if (trap_ack_i) begin
            trap_valid_o <= 0;
            pc <= trap_resume_pc_i;
        end
    end else if (cache_stall) begin
        // Preserve forwarded operands while WB advances past a cache miss.
        ex_a <= a;
        ex_b <= b;
        wb_valid <= 0;
    end else begin
        wb_valid <= mem_valid;
        wb_writes <= mem_writes;
        wb_dest <= mem_rd;
        wb_value <= mem_load ? cache_data : mem_result;

        mem_valid <= ex_valid && !m_stall && !ex_trap;
        mem_writes <= ex_writes;
        mem_load <= ex_op == 7'h03;
        mem_store <= ex_op == 7'h23;
        mem_result <= ex_m ? m_result : alu;
        mem_store_data <= b;
        mem_rd <= ex_rd;
        mem_f3 <= ex_f3;

        if (!m_stall) begin
            if (trap_now) begin
                trap_valid_o <= 1;
                trap_cause_o <= ex_trap_cause;
                trap_pc_o <= ex_pc;
                trap_value_o <= ex_trap_value;
                if_valid <= 0;
                ex_valid <= 0;
            end else if (redirect) begin
                pc <= actual_pc;
                if_valid <= 0;
                ex_valid <= 0;
            end else if (load_use) begin
                ex_valid <= 0;
            end else begin
                pc <= predicted_pc;
                if_valid <= 1;
                if_pc <= pc;
                if_insn <= instruction;
                if_pred_pc <= predicted_pc;
                ex_valid <= if_valid;
                ex_pc <= if_pc;
                ex_insn <= if_insn;
                ex_pred_pc <= if_pred_pc;
                ex_imm <= imm;
                ex_a <= (rs1 != 0 && wb_we && wb_rd == rs1) ?
                        wb_data : rf_a;
                ex_b <= (rs2 != 0 && wb_we && wb_rd == rs2) ?
                        wb_data : rf_b;
                ex_rs1 <= rs1;
                ex_rs2 <= rs2;
                ex_rd <= rd;
                ex_writes <= writes;
            end
        end
    end
end

endmodule
