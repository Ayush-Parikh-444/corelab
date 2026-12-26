`timescale 1ns/1ps

module data_memory_tb;
    logic clk = 0;
    logic read_enable = 0, write_enable = 0;
    logic [31:0] address = 0, write_data = 0, read_data;
    logic access_ok;

    data_memory #(.WORD_COUNT(3)) dut (
        .clk(clk), .read_enable(read_enable), .write_enable(write_enable),
        .address(address), .write_data(write_data),
        .read_data(read_data), .access_ok(access_ok)
    );

    task automatic tick;
        clk = 0;
        #1 clk = 1;
        #1;
    endtask

    task automatic check_read(
        input string label,
        input logic expected_ok,
        input logic [31:0] expected_data
    );
        #1;
        if (access_ok !== expected_ok || read_data !== expected_data)
            $fatal(1, "%s at %08h: expected access_ok/data %b/%08h, got %b/%08h",
                   label, address, expected_ok, expected_data, access_ok, read_data);
    endtask

    task automatic try_invalid(input logic [31:0] bad_address);
        address = bad_address;
        check_read("invalid read", 0, 0);
        tick();
        check_read("invalid write remains rejected", 0, 0);
    endtask

    initial begin
        write_enable = 1;
        write_data = 32'h1111_1111;
        tick();
        check_read("disabled read at first word", 1, 0);
        address = 4;
        write_data = 32'h2222_2222;
        tick();
        address = 8;
        write_data = 32'h3333_3333;
        tick();
        read_enable = 1;
        write_enable = 0;
        check_read("last word", 1, 32'h3333_3333);
        address = 4;
        check_read("middle word without a clock edge", 1, 32'h2222_2222);
        address = 0;
        check_read("first word without a clock edge", 1, 32'h1111_1111);

        write_data = 32'hdead_beef;
        tick();
        check_read("disabled write", 1, 32'h1111_1111);
        clk = 0;
        write_enable = 1;
        check_read("pending write while clock is low", 1, 32'h1111_1111);
        clk = 1;
        check_read("write on rising edge", 1, 32'hdead_beef);
        write_data = 32'hbad0_bad0;
        check_read("write data changes while clock is high", 1, 32'hdead_beef);
        clk = 0;
        check_read("no write on falling edge", 1, 32'hdead_beef);

        try_invalid(32'd1);
        try_invalid(32'd2);
        try_invalid(32'd3);
        try_invalid(32'd12); // First address outside the three-word memory.
        try_invalid(32'd16); // Would alias word zero if the index were truncated.
        try_invalid(32'h8000_0004);
        try_invalid(32'hffff_fffc);

        write_enable = 0;
        address = 0;
        check_read("first word survives invalid writes", 1, 32'hdead_beef);
        address = 4;
        check_read("middle word survives invalid writes", 1, 32'h2222_2222);
        address = 8;
        check_read("last word survives invalid writes", 1, 32'h3333_3333);
        read_enable = 0;
        check_read("both enables low", 1, 0);

        $display("PASS: data memory read, write, timing, and address checks");
        $finish;
    end
endmodule
