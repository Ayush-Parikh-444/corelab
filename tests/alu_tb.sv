`timescale 1ns/1ps

module alu_tb;
    localparam logic [3:0] ALU_ADD  = 4'd0;
    localparam logic [3:0] ALU_SUB  = 4'd1;
    localparam logic [3:0] ALU_AND  = 4'd2;
    localparam logic [3:0] ALU_OR   = 4'd3;
    localparam logic [3:0] ALU_XOR  = 4'd4;
    localparam logic [3:0] ALU_SLL  = 4'd5;
    localparam logic [3:0] ALU_SRL  = 4'd6;
    localparam logic [3:0] ALU_SRA  = 4'd7;
    localparam logic [3:0] ALU_SLT  = 4'd8;
    localparam logic [3:0] ALU_SLTU = 4'd9;

    logic [31:0] a, b, result;
    logic [3:0] op;
    int checks = 0;

    alu dut (.a(a), .b(b), .op(op), .result(result));

    task automatic check_result(
        input string label,
        input logic [3:0] operation,
        input logic [31:0] lhs, rhs, expected
    );
        op = operation;
        a = lhs;
        b = rhs;
        #1;
        if (result !== expected)
            $fatal(1, "%s failed (op=%0d, a=%08h, b=%08h): expected %08h, got %08h",
                   label, op, a, b, expected, result);
        checks++;
    endtask

    initial begin
        check_result("ADD zero",             ALU_ADD, 32'd0,          32'd0,         32'd0);
        check_result("ADD signed overflow",  ALU_ADD, 32'h7fff_ffff,   32'd1,         32'h8000_0000);
        check_result("ADD carry discarded",  ALU_ADD, 32'hffff_ffff,   32'd1,         32'd0);
        check_result("SUB operand order",    ALU_SUB, 32'd9,          32'd4,         32'd5);
        check_result("SUB equal operands",   ALU_SUB, 32'd9,          32'd9,         32'd0);
        check_result("SUB borrow",           ALU_SUB, 32'd0,          32'd1,         32'hffff_ffff);
        check_result("SUB signed overflow",  ALU_SUB, 32'h8000_0000,   32'd1,         32'h7fff_ffff);

        check_result("AND bit pattern",      ALU_AND, 32'ha5a5_a5a5,   32'h0ff0_0ff0, 32'h05a0_05a0);
        check_result("OR bit pattern",       ALU_OR,  32'ha5a5_a5a5,   32'h0ff0_0ff0, 32'haff5_aff5);
        check_result("XOR bit pattern",      ALU_XOR, 32'ha5a5_a5a5,   32'h0ff0_0ff0, 32'haa55_aa55);
        check_result("AND with zero",        ALU_AND, 32'hffff_ffff,   32'd0,         32'd0);

        check_result("SLL discards top bit", ALU_SLL, 32'h8000_0001,   32'd1,         32'd2);
        check_result("SLL by 31",            ALU_SLL, 32'd1,          32'd31,        32'h8000_0000);
        check_result("SLL by 32 uses zero",  ALU_SLL, 32'h8000_0001,   32'd32,        32'h8000_0001);
        check_result("SLL by 33 uses one",   ALU_SLL, 32'd1,          32'd33,        32'd2);
        check_result("SRL zero fill",        ALU_SRL, 32'h8000_0000,   32'd1,         32'h4000_0000);
        check_result("SRL by 63 uses 31",    ALU_SRL, 32'h8000_0000,   32'd63,        32'd1);
        check_result("SRA sign fill",        ALU_SRA, 32'h8000_0000,   32'd1,         32'hc000_0000);
        check_result("SRA positive input",   ALU_SRA, 32'h4000_0000,   32'd1,         32'h2000_0000);
        check_result("SRA by zero",          ALU_SRA, 32'h8000_0000,   32'd0,         32'h8000_0000);
        check_result("SRA by 33 uses one",   ALU_SRA, 32'h8000_0000,   32'd33,        32'hc000_0000);

        check_result("SLT negative < zero",  ALU_SLT,  32'hffff_ffff,  32'd0,         32'd1);
        check_result("SLT zero < negative",  ALU_SLT,  32'd0,         32'hffff_ffff, 32'd0);
        check_result("SLT equal operands",   ALU_SLT,  32'd0,         32'd0,         32'd0);
        check_result("SLTU max < zero",      ALU_SLTU, 32'hffff_ffff,  32'd0,         32'd0);
        check_result("SLTU zero < max",      ALU_SLTU, 32'd0,         32'hffff_ffff, 32'd1);
        check_result("SLTU equal operands",  ALU_SLTU, 32'd0,         32'd0,         32'd0);

        // Start each invalid op with a nonzero result to catch a stale output.
        for (int code = 10; code <= 15; code++) begin
            check_result("OR before invalid op", ALU_OR,    32'd1, 32'd2, 32'd3);
            check_result("Invalid op",           code[3:0], 32'd1, 32'd2, 32'd0);
        end

        $display("PASS: %0d ALU checks", checks);
        $finish;
    end
endmodule
