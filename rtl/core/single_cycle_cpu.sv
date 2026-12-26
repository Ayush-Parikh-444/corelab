module single_cycle_cpu (
    input  logic        clk,
    input  logic        reset,
    input  logic [31:0] instruction,
    input  logic [31:0] data_read_data,
    input  logic        data_access_ok,

    output logic [31:0] pc,
    output logic        instruction_valid,
    output logic [31:0] data_addr,
    output logic [31:0] data_write_data,
    output logic        data_read_enable,
    output logic        data_write_enable
);

    logic [4:0] rs1_addr;
    logic [4:0] rs2_addr;
    logic [4:0] rd_addr;

    logic [31:0] rs1_data;
    logic [31:0] rs2_data;
    logic [31:0] immediate;

    logic [3:0]  alu_op;
    logic [31:0] alu_operand_b;
    logic [31:0] alu_result;

    logic use_imm;
    logic reg_write;

    logic mem_read;
    logic mem_write;
    logic decoder_valid;
    logic [31:0] writeback_data;

    assign data_addr       = alu_result;
    assign data_write_data = rs2_data;

    // Instruction validity: arithmetic always checks decoder_valid; load/store also require data_access_ok
    assign instruction_valid = decoder_valid && (!(mem_read || mem_write) || data_access_ok);

    // Gate memory enables and register writeback by reset and instruction_valid
    assign data_read_enable  = !reset && instruction_valid && mem_read;
    assign data_write_enable = !reset && instruction_valid && mem_write;

    // Writeback: LW selects memory read data, arithmetic uses ALU result
    assign writeback_data = mem_read ? data_read_data : alu_result;

    // Implement program counter.
    always_ff @(posedge clk) begin
        if (reset) begin
            pc <= 32'b0;
        end
        else begin
            if (instruction_valid) begin
                pc <= pc + 4; // Increment PC by 4 for the next instruction.
            end
        end
    end

    // Instantiate instruction decoder.
    decoder decoder (
        .instruction(instruction),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rd_addr(rd_addr),
        .alu_op(alu_op),
        .use_imm(use_imm),
        .reg_write(reg_write),
        .valid(decoder_valid),
        .mem_read(mem_read),
        .mem_write(mem_write)
    );

    // Instantiate register file.
    register_file reg_file (
        .clk(clk),
        .reset(reset),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rd_addr(rd_addr),
        .write_data(writeback_data),
        .write_enable(reg_write && instruction_valid && !reset),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    // Instantiate immediate generator.
    immediate_generator imm_gen (
        .instruction(instruction),
        .immediate(immediate)
    );

    // Implement ALU operand selection.
    always_comb begin
        if (use_imm) begin
            alu_operand_b = immediate;
        end
        else begin
            alu_operand_b = rs2_data;
        end
    end

    // Instantiate ALU.
    alu alu_unit (
        .a(rs1_data),
        .b(alu_operand_b),
        .op(alu_op),
        .result(alu_result)
    );

endmodule
