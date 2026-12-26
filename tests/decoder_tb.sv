`timescale 1ns/1ps

module decoder_tb;
    logic [31:0] instruction;
    logic [4:0] rs1_addr, rs2_addr, rd_addr;
    logic [3:0] alu_op;
    logic use_imm, reg_write, valid, mem_read, mem_write;
    int checks = 0;

    decoder dut (
        .instruction(instruction),
        .rs1_addr(rs1_addr), .rs2_addr(rs2_addr), .rd_addr(rd_addr),
        .alu_op(alu_op), .use_imm(use_imm), .reg_write(reg_write), .valid(valid),
        .mem_read(mem_read), .mem_write(mem_write)
    );

    task automatic check_decode(
        input string label,
        input logic [31:0] word,
        input logic [4:0] want_rs1, want_rs2, want_rd,
        input logic [3:0] want_op,
        input logic [2:0] want_control,
        input logic [1:0] want_memory = 2'b00
    );
        instruction = word;
        #1;
        if ({rs1_addr, rs2_addr, rd_addr} !== {want_rs1, want_rs2, want_rd})
            $fatal(1, "%s (%08h): rs1/rs2/rd expected %0d/%0d/%0d, got %0d/%0d/%0d",
                   label, word, want_rs1, want_rs2, want_rd, rs1_addr, rs2_addr, rd_addr);
        if ({alu_op, use_imm, reg_write, valid} !== {want_op, want_control})
            $fatal(1, "%s (%08h): ALU op and {use_imm, reg_write, valid} expected %0d/%03b, got %0d/%03b",
                   label, word, want_op, want_control, alu_op, {use_imm, reg_write, valid});
        if ({mem_read, mem_write} !== want_memory)
            $fatal(1, "%s (%08h): {mem_read, mem_write} expected %02b, got %02b",
                   label, word, want_memory, {mem_read, mem_write});
        checks++;
    endtask

    initial begin
        // Fixed instruction words and numeric ALU controls, independent of the RTL header.
        check_decode("ADD",   32'h0073_02b3,  6,  7,  5, 0, 3'b011);
        check_decode("SUB",   32'h400f_80b3, 31,  0,  1, 1, 3'b011);
        check_decode("SLL",   32'h01f0_1f33,  0, 31, 30, 5, 3'b011);
        check_decode("SLT",   32'h00b9_a1b3, 19, 11,  3, 8, 3'b011);
        check_decode("SLTU",  32'h0151_3eb3,  2, 21, 29, 9, 3'b011);
        check_decode("XOR",   32'h0014_c933,  9,  1, 18, 4, 3'b011);
        check_decode("SRL",   32'h0028_dfb3, 17,  2, 31, 6, 3'b011);
        check_decode("SRA",   32'h4065_d633, 11,  6, 12, 7, 3'b011);
        check_decode("OR",    32'h018a_ea33, 21, 24, 20, 3, 3'b011);
        check_decode("AND",   32'h0172_7033,  4, 23,  0, 2, 3'b011);

        // rs2_addr exposes bits [24:20] even when use_imm selects the immediate.
        check_decode("ADDI +2047", 32'h7ff3_0293,  6, 31,  5, 0, 3'b111);
        check_decode("ADDI -2048", 32'h800f_8093, 31,  0,  1, 0, 3'b111);
        check_decode("SLTI",       32'hffbb_2713, 22, 27, 14, 8, 3'b111);
        check_decode("SLTIU",      32'hfff1_3793,  2, 31, 15, 9, 3'b111);
        check_decode("XORI",       32'h1554_c913,  9, 21, 18, 4, 3'b111);
        check_decode("ORI",        32'h005a_ea13, 21,  5, 20, 3, 3'b111);
        check_decode("ANDI",       32'haaa2_7b93,  4, 10, 23, 2, 3'b111);
        check_decode("SLLI 31",    32'h01f0_1f13,  0, 31, 30, 5, 3'b111);
        check_decode("SRLI 0",     32'h0008_df93, 17,  0, 31, 6, 3'b111);
        check_decode("SRAI 31",    32'h41f5_d613, 11, 31, 12, 7, 3'b111);
        check_decode("NOP",        32'h0000_0013,  0,  0,  0, 0, 3'b111);

        check_decode("SLLI with bit 25 set", 32'h0203_1293, 6, 0, 5, 0, 3'b000);
        check_decode("SLLI with bit 30 set", 32'h4013_1293, 6, 1, 5, 0, 3'b000);
        check_decode("SRLI with bit 25 set", 32'h0213_5293, 6, 1, 5, 0, 3'b000);
        check_decode("SRAI with bit 25 set", 32'h4213_5293, 6, 1, 5, 0, 3'b000);

        check_decode("Unsupported MUL",   32'h0273_02b3, 6, 7, 5, 0, 3'b000);
        check_decode("Reserved ADD/SUB",  32'h4273_02b3, 6, 7, 5, 0, 3'b000);
        check_decode("Reserved SLL",      32'h4073_12b3, 6, 7, 5, 0, 3'b000);
        check_decode("Reserved SLT",      32'h4073_22b3, 6, 7, 5, 0, 3'b000);
        check_decode("Reserved SLTU",     32'h4073_32b3, 6, 7, 5, 0, 3'b000);
        check_decode("XOR with funct7 32", 32'h4073_42b3, 6, 7, 5, 0, 3'b000);
        check_decode("Reserved SRL/SRA",  32'h4273_52b3, 6, 7, 5, 0, 3'b000);
        check_decode("OR with funct7 32",  32'h4073_62b3, 6, 7, 5, 0, 3'b000);
        check_decode("AND with funct7 32", 32'h4073_72b3, 6, 7, 5, 0, 3'b000);

        check_decode("Unsupported JALR",  32'h0043_02e7, 6, 4, 5, 0, 3'b000);
        check_decode("RV64 ADDIW",        32'h0013_029b, 6, 1, 5, 0, 3'b000);
        check_decode("RV64 ADDW",         32'h0073_02bb, 6, 7, 5, 0, 3'b000);
        check_decode("Wrong opcode bit",  32'h0073_0292, 6, 7, 5, 0, 3'b000);

        // Only funct3=010 is supported for either memory opcode.
        check_decode("LW x5, 4(x6)",       32'h0043_2283, 6, 4, 5, 0, 3'b111, 2'b10);
        check_decode("LW x0, 4(x6)",       32'h0043_2003, 6, 4, 0, 0, 3'b111, 2'b10);
        check_decode("Unsupported LB",    32'h0043_0283, 6, 4, 5, 0, 3'b000);
        check_decode("Unsupported LH",    32'h0043_1283, 6, 4, 5, 0, 3'b000);
        check_decode("Load funct3=011",   32'h0043_3283, 6, 4, 5, 0, 3'b000);
        check_decode("Unsupported LBU",   32'h0043_4283, 6, 4, 5, 0, 3'b000);
        check_decode("Unsupported LHU",   32'h0043_5283, 6, 4, 5, 0, 3'b000);
        check_decode("Load funct3=110",   32'h0043_6283, 6, 4, 5, 0, 3'b000);
        check_decode("Load funct3=111",   32'h0043_7283, 6, 4, 5, 0, 3'b000);

        // For SW, rd_addr exposes the low immediate bits and reg_write is disabled.
        check_decode("SW x21, -28(x6)",    32'hff53_2223, 6, 21, 4, 0, 3'b101, 2'b01);
        check_decode("Unsupported SB",    32'hff53_0223, 6, 21, 4, 0, 3'b000);
        check_decode("Unsupported SH",    32'hff53_1223, 6, 21, 4, 0, 3'b000);
        check_decode("Store funct3=011",  32'hff53_3223, 6, 21, 4, 0, 3'b000);
        check_decode("Store funct3=100",  32'hff53_4223, 6, 21, 4, 0, 3'b000);
        check_decode("Store funct3=101",  32'hff53_5223, 6, 21, 4, 0, 3'b000);
        check_decode("Store funct3=110",  32'hff53_6223, 6, 21, 4, 0, 3'b000);
        check_decode("Store funct3=111",  32'hff53_7223, 6, 21, 4, 0, 3'b000);

        $display("PASS: %0d decoder checks", checks);
        $finish;
    end
endmodule
