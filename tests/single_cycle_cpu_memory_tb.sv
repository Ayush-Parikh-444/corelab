`timescale 1ns/1ps

module single_cycle_cpu_memory_tb;
    logic clk = 0, reset = 1;
    logic [31:0] instruction, pc, data_addr, data_write_data, data_read_data;
    logic instruction_valid, data_access_ok, data_read_enable, data_write_enable;
    logic [31:0] last_instruction = 0;
    logic [31:0] expected_pc = 0;
    logic [31:0] expected_registers [0:31];
    logic [31:0] expected_memory [0:3];

    single_cycle_cpu dut (
        .clk(clk), .reset(reset), .instruction(instruction),
        .data_read_data(data_read_data), .data_access_ok(data_access_ok),
        .pc(pc), .instruction_valid(instruction_valid),
        .data_addr(data_addr), .data_write_data(data_write_data),
        .data_read_enable(data_read_enable), .data_write_enable(data_write_enable)
    );

    data_memory #(.WORD_COUNT(4)) ram (
        .clk(clk), .read_enable(data_read_enable), .write_enable(data_write_enable),
        .address(data_addr), .write_data(data_write_data),
        .read_data(data_read_data), .access_ok(data_access_ok)
    );

    always_comb begin
        case (pc)
            32'h00: instruction = 32'h0080_0093; // addi x1, x0, 8
            32'h04: instruction = 32'h04d0_0113; // addi x2, x0, 77
            32'h08: instruction = 32'h0020_a223; // sw   x2, 4(x1)
            32'h0c: instruction = 32'h0040_a183; // lw   x3, 4(x1)
            32'h10: instruction = 32'hfb01_8213; // addi x4, x3, -80
            32'h14: instruction = 32'hfe40_ae23; // sw   x4, -4(x1)
            32'h18: instruction = 32'hffc0_a283; // lw   x5, -4(x1)
            32'h1c: instruction = 32'h0022_8333; // add  x6, x5, x2
            32'h20: instruction = 32'h0040_a003; // lw   x0, 4(x1)
            32'h24: instruction = 32'h0010_0393; // addi x7, x0, 1
            32'h28: instruction = last_instruction;
            default: instruction = 0;
        endcase
    end

    task automatic tick;
        clk = 0;
        #1 clk = 1;
        #1;
    endtask

    task automatic check_state(input string label);
        if (pc !== expected_pc)
            $fatal(1, "%s: PC expected %08h, got %08h", label, expected_pc, pc);
        for (int i = 0; i < 32; i++) begin
            if (dut.reg_file.registers[i] !== expected_registers[i])
                $fatal(1, "%s: x%0d expected %08h, got %08h",
                       label, i, expected_registers[i], dut.reg_file.registers[i]);
        end
        for (int i = 0; i < 4; i++) begin
            if (ram.memory[i] !== expected_memory[i])
                $fatal(1, "%s: memory at byte address %0d expected %08h, got %08h",
                       label, 4*i, expected_memory[i], ram.memory[i]);
        end
    endtask

    task automatic check_request(
        input string label,
        input logic [31:0] expected_address,
        input logic [1:0] expected_enables,
        input logic [31:0] expected_write_data = 0
    );
        if (data_addr !== expected_address ||
            {data_read_enable, data_write_enable} !== expected_enables)
            $fatal(1, "%s: expected address and read/write enables %08h/%02b, got %08h/%02b",
                   label, expected_address, expected_enables,
                   data_addr, {data_read_enable, data_write_enable});
        if (expected_enables[0] && data_write_data !== expected_write_data)
            $fatal(1, "%s: expected store data %08h, got %08h",
                   label, expected_write_data, data_write_data);
    endtask

    task automatic step(
        input string label,
        input logic [4:0] dest = 0,
        input logic [31:0] expected_result = 0
    );
        if (instruction_valid !== 1'b1)
            $fatal(1, "%s: invalid instruction %08h at PC %08h", label, instruction, pc);
        tick();
        expected_pc += 4;
        expected_registers[dest] = expected_result;
        check_state(label);
    endtask

    task automatic check_fault(
        input string label,
        input logic [31:0] word, bad_address
    );
        last_instruction = word;
        #1;
        repeat (2) begin
            check_request(label, bad_address, 2'b00);
            if ({data_access_ok, instruction_valid} !== 2'b00)
                $fatal(1, "%s: CPU or memory accepted an invalid address", label);
            tick();
            check_state(label);
        end
    endtask

    initial begin
        for (int i = 0; i < 32; i++)
            expected_registers[i] = 0;
        // Seed distinct words so unintended writes and address aliases are visible.
        for (int i = 0; i < 4; i++) begin
            expected_memory[i] = 32'h1234_0000 + i;
            ram.memory[i] = expected_memory[i];
        end
        tick();
        check_state("initial reset");
        reset = 0;

        step("base address", 1, 8);
        step("store value", 2, 77);
        check_request("positive SW", 12, 2'b01, 77);
        expected_memory[3] = 77;
        step("positive SW preserves registers");
        check_request("positive LW", 12, 2'b10);
        step("positive LW", 3, 77);
        step("ADDI depends on first LW", 4, 32'hffff_fffd);
        check_request("negative SW", 4, 2'b01, 32'hffff_fffd);
        expected_memory[1] = 32'hffff_fffd;
        step("negative SW preserves registers");
        check_request("negative LW", 4, 2'b10);
        step("negative LW", 5, 32'hffff_fffd);
        step("ADD depends on second LW", 6, 74);
        check_request("LW to x0 still reads memory", 12, 2'b10);
        step("LW to x0 leaves x0 unchanged");
        step("ADDI reads x0", 7, 1);

        check_fault("misaligned LW",   32'h0050_a183, 13); // lw x3, 5(x1)
        check_fault("misaligned SW",   32'h0040_a2a3, 13); // sw x4, 5(x1)
        check_fault("out-of-range LW", 32'h0080_a183, 16); // lw x3, 8(x1)
        check_fault("out-of-range SW", 32'h0040_a423, 16); // sw x4, 8(x1)

        last_instruction = 32'h0040_a223; // sw x4, 4(x1), would overwrite 77
        #1;
        check_request("valid store before reset", 12, 2'b01, 32'hffff_fffd);
        reset = 1;
        #1;
        check_request("reset suppresses pending store", 12, 2'b00);
        check_state("state before reset edge");
        tick();
        expected_pc = 0;
        for (int i = 0; i < 32; i++)
            expected_registers[i] = 0;
        check_state("reset clears PC and registers and preserves memory");

        $display("PASS: CPU LW/SW, dependency, invalid address, and reset checks");
        $finish;
    end
endmodule
