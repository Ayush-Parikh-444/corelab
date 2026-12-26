`timescale 1ns/1ps

module single_cycle_cpu_tb;
    logic clk = 0;
    logic reset = 1;
    logic [31:0] instruction, pc;
    logic instruction_valid;
    logic [31:0] data_addr, data_write_data;
    logic data_read_enable, data_write_enable;
    logic [31:0] expected_pc = 0;
    logic [31:0] expected_registers [0:31];

    single_cycle_cpu dut (
        .clk(clk), .reset(reset), .instruction(instruction),
        .data_read_data(32'd0), .data_access_ok(1'b0),
        .pc(pc), .instruction_valid(instruction_valid),
        .data_addr(data_addr), .data_write_data(data_write_data),
        .data_read_enable(data_read_enable), .data_write_enable(data_write_enable)
    );

    // Fixed RV32I machine words at byte addresses.
    always_comb begin
        case (pc)
            32'h00: instruction = 32'h0050_0093; // addi  x1, x0, 5
            32'h04: instruction = 32'hff80_8113; // addi  x2, x1, -8
            32'h08: instruction = 32'h0020_81b3; // add   x3, x1, x2
            32'h0c: instruction = 32'h4011_8233; // sub   x4, x3, x1
            32'h10: instruction = 32'h0032_22b3; // slt   x5, x4, x3
            32'h14: instruction = 32'h0041_b333; // sltu  x6, x3, x4
            32'h18: instruction = 32'h0011_93b3; // sll   x7, x3, x1
            32'h1c: instruction = 32'h0032_5433; // srl   x8, x4, x3
            32'h20: instruction = 32'h4032_54b3; // sra   x9, x4, x3
            32'h24: instruction = 32'h0012_4533; // xor   x10, x4, x1
            32'h28: instruction = 32'h0011_e5b3; // or    x11, x3, x1
            32'h2c: instruction = 32'h0012_7633; // and   x12, x4, x1
            32'h30: instruction = 32'hffe2_2693; // slti  x13, x4, -2
            32'h34: instruction = 32'hfff0_b713; // sltiu x14, x1, -1
            32'h38: instruction = 32'hfff0_c793; // xori  x15, x1, -1
            32'h3c: instruction = 32'hff81_e813; // ori   x16, x3, -8
            32'h40: instruction = 32'h0062_7893; // andi  x17, x4, 6
            32'h44: instruction = 32'h01d1_9913; // slli  x18, x3, 29
            32'h48: instruction = 32'h0012_5993; // srli  x19, x4, 1
            32'h4c: instruction = 32'h4012_5a13; // srai  x20, x4, 1
            32'h50: instruction = 32'h00c0_8013; // addi  x0, x1, 12
            32'h54: instruction = 32'h0030_8033; // add   x0, x1, x3
            32'h58: instruction = 32'h0010_0a93; // addi  x21, x0, 1
            32'h5c: instruction = 32'h0220_81b3; // mul   x3, x1, x2 (unsupported)
            default: instruction = 32'h0000_0000;
        endcase
    end

    task automatic tick;
        if ({data_read_enable, data_write_enable} !== 2'b00)
            $fatal(1, "Unexpected data memory request at PC %08h", pc);
        clk = 0;
        #1 clk = 1;
        #1;
    endtask

    task automatic check_state(input string label);
        if (pc !== expected_pc)
            $fatal(1, "%s: PC expected %08h, got %08h", label, expected_pc, pc);
        for (int i = 0; i < 32; i++) begin
            if (dut.reg_file.registers[i] !== expected_registers[i])
                $fatal(1, "%s (PC %08h): x%0d expected %08h, got %08h",
                       label, pc, i, expected_registers[i], dut.reg_file.registers[i]);
        end
    endtask

    task automatic step(
        input string label,
        input logic [4:0] dest,
        input logic [31:0] expected_result
    );
        if (instruction_valid !== 1'b1)
            $fatal(1, "%s: expected valid instruction %08h at PC %08h", label, instruction, pc);
        tick();
        expected_pc += 32'd4;
        expected_registers[dest] = expected_result;
        check_state(label);
    endtask

    initial begin
        for (int i = 0; i < 32; i++)
            expected_registers[i] = 0;
        #1;
        tick();
        check_state("initial reset");
        reset = 0;

        step("ADDI x1",                     1, 32'd5);
        step("dependent ADDI x2",           2, 32'hffff_fffd);
        step("dependent ADD x3",            3, 32'd2);
        step("dependent SUB x4",            4, 32'hffff_fffd);
        step("SLT",                         5, 32'd1);
        step("SLTU",                        6, 32'd1);
        step("SLL",                         7, 32'h0000_0040);
        step("SRL",                         8, 32'h3fff_ffff);
        step("SRA",                         9, 32'hffff_ffff);
        step("XOR",                        10, 32'hffff_fff8);
        step("OR",                         11, 32'd7);
        step("AND",                        12, 32'd5);
        step("SLTI",                       13, 32'd1);
        step("SLTIU",                      14, 32'd1);
        step("XORI",                       15, 32'hffff_fffa);
        step("ORI",                        16, 32'hffff_fffa);
        step("ANDI",                       17, 32'd4);
        step("SLLI",                       18, 32'h4000_0000);
        step("SRLI",                       19, 32'h7fff_fffe);
        step("SRAI",                       20, 32'hffff_fffe);
        step("ADDI attempt to write x0",     0, 32'd0);
        step("ADD attempt to write x0",      0, 32'd0);
        step("ADDI reads x0 after attempts", 21, 32'd1);

        repeat (3) begin
            if (instruction_valid !== 1'b0)
                $fatal(1, "Unsupported MUL marked valid at PC %08h", pc);
            tick();
            check_state("unsupported MUL holds PC and registers");
        end

        reset = 1;
        #1;
        check_state("reset waits for rising edge");
        tick();
        expected_pc = 0;
        for (int i = 0; i < 32; i++)
            expected_registers[i] = 0;
        check_state("reset clears PC and registers after stall");
        reset = 0;
        step("restart at first ADDI", 1, 32'd5);

        $display("PASS: single-cycle CPU program, unsupported instruction, and reset checks");
        $finish;
    end
endmodule
