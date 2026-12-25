.PHONY: test test-alu test-regfile clean

test: test-alu test-regfile

test-alu: build/alu_tb.vvp
	vvp $<

test-regfile: build/register_file_tb.vvp
	vvp $<

build/alu_tb.vvp: rtl/core/alu.sv tests/alu_tb.sv
	mkdir -p build
	iverilog -g2012 -s alu_tb -o $@ $^

build/register_file_tb.vvp: rtl/core/register_file.sv tests/register_file_tb.sv
	mkdir -p build
	iverilog -g2012 -s register_file_tb -o $@ $^

clean:
	rm -f build/alu_tb.vvp build/register_file_tb.vvp
