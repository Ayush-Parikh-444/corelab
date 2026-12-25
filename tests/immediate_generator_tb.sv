`timescale 1ns/1ps

module immediate_generator_tb;
    logic [31:0] instruction, immediate;
    int checks = 0;

    immediate_generator dut (.instruction(instruction), .immediate(immediate));

    task automatic check_immediate(
        input string label,
        input logic [31:0] word, expected
    );
        instruction = word;
        #1;
        if (immediate !== expected)
            $fatal(1, "%s (%08h): immediate expected %08h, got %08h",
                   label, word, expected, immediate);
        checks++;
    endtask

    initial begin
        check_immediate("ADDI 0",      32'h0000_0013, 32'h0000_0000);
        check_immediate("ADDI +2047",  32'h7ff3_0293, 32'h0000_07ff);
        check_immediate("ADDI -2048",  32'h800f_8093, 32'hffff_f800);
        check_immediate("SLTI -5",     32'hffbb_2713, 32'hffff_fffb);
        check_immediate("SLTIU -1",    32'hfff1_3793, 32'hffff_ffff);
        check_immediate("XORI +341",   32'h1554_c913, 32'h0000_0155);
        check_immediate("ORI +5",      32'h005a_ea13, 32'h0000_0005);
        check_immediate("ANDI -1366",  32'haaa2_7b93, 32'hffff_faaa);
        check_immediate("SLLI 31",     32'h01f0_1f13, 32'h0000_001f);
        check_immediate("SRLI 0",      32'h0008_df93, 32'h0000_0000);
        // The generator returns the full I field. The ALU uses only its low five bits.
        check_immediate("SRAI 31",     32'h41f5_d613, 32'h0000_041f);

        $display("PASS: %0d immediate generator checks", checks);
        $finish;
    end
endmodule
