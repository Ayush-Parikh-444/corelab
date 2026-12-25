`timescale 1ns/1ps

module register_file_tb;
    logic clk = 0;
    logic reset = 0;
    logic write_enable = 0;
    logic [4:0] rs1_addr = 0, rs2_addr = 0, rd_addr = 0;
    logic [31:0] write_data = 0;
    logic [31:0] rs1_data, rs2_data;
    int checks = 0;

    register_file dut (
        .clk(clk), .reset(reset),
        .rs1_addr(rs1_addr), .rs2_addr(rs2_addr), .rd_addr(rd_addr),
        .write_data(write_data), .write_enable(write_enable),
        .rs1_data(rs1_data), .rs2_data(rs2_data)
    );

    task automatic clock_cycle;
        #1 clk = 1;
        #1 clk = 0;
    endtask

    task automatic check_reads(
        input string label,
        input logic [4:0] addr1, addr2,
        input logic [31:0] expected1, expected2
    );
        rs1_addr = addr1;
        rs2_addr = addr2;
        #1;
        if (rs1_data !== expected1 || rs2_data !== expected2)
            $fatal(1, "%s: port 1 x%0d expected %08h, got %08h; port 2 x%0d expected %08h, got %08h",
                   label, addr1, expected1, rs1_data, addr2, expected2, rs2_data);
        checks++;
    endtask

    initial begin
        check_reads("x0 before reset", 0, 0, 0, 0);
        reset = 1;
        clock_cycle();
        reset = 0;
        for (int i = 0; i < 16; i++)
            check_reads("initial reset", i[4:0], ~i[4:0], 0, 0);

        // Give every writable register a distinct value, then keep the clock
        // low while reading different addresses on the two ports.
        write_enable = 1;
        for (int i = 1; i < 32; i++) begin
            rd_addr = i[4:0];
            write_data = 32'h1234_0000 + i;
            clock_cycle();
        end
        rd_addr = 0;
        write_data = 32'hffff_ffff;
        clock_cycle();
        for (int i = 0; i < 32; i++) begin
            int other;
            other = 31 - i;
            check_reads("independent reads after x0 write attempt", i[4:0], other[4:0],
                        i == 0 ? 32'd0 : 32'h1234_0000 + i,
                        other == 0 ? 32'd0 : 32'h1234_0000 + other);
        end

        rd_addr = 7;
        write_data = 32'hdead_beef;
        write_enable = 0;
        clock_cycle();
        check_reads("disabled write", 7, 19, 32'h1234_0007, 32'h1234_0013);

        write_enable = 1;
        check_reads("write pending while clock is low", 7, 19, 32'h1234_0007, 32'h1234_0013);
        clk = 1;
        check_reads("rising edge write", 7, 19, 32'hdead_beef, 32'h1234_0013);
        write_data = 32'hfeed_face;
        check_reads("write data changes while clock is high", 7, 19, 32'hdead_beef, 32'h1234_0013);
        clk = 0;
        check_reads("no write on falling edge", 7, 19, 32'hdead_beef, 32'h1234_0013);

        // Assert reset between edges with a write pending for x7.
        write_enable = 0;
        clk = 1;
        #1;
        write_enable = 1;
        reset = 1;
        check_reads("reset waits for rising edge", 7, 19, 32'hdead_beef, 32'h1234_0013);
        clk = 0;
        check_reads("no reset on falling edge", 7, 19, 32'hdead_beef, 32'h1234_0013);
        clk = 1;
        check_reads("reset takes priority over write", 7, 19, 0, 0);
        for (int i = 0; i < 16; i++)
            check_reads("all registers cleared", i[4:0], ~i[4:0], 0, 0);

        $display("PASS: %0d register file checks", checks);
        $finish;
    end
endmodule
