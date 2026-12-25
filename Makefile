.PHONY: test test-alu test-regfile test-decoder test-immgen clean

test: test-alu test-regfile test-decoder test-immgen

test-alu: build/alu_tb.vvp
	vvp $<

test-regfile: build/register_file_tb.vvp
	vvp $<

test-decoder: build/decoder_tb.vvp
	vvp $<

test-immgen: build/immediate_generator_tb.vvp
	vvp $<

build/alu_tb.vvp: rtl/core/alu.sv tests/alu_tb.sv rtl/core/alu_ops.svh
	mkdir -p build
	iverilog -g2012 -Irtl/core -s alu_tb -o $@ $(filter %.sv,$^)

build/register_file_tb.vvp: rtl/core/register_file.sv tests/register_file_tb.sv
	mkdir -p build
	iverilog -g2012 -s register_file_tb -o $@ $^

build/decoder_tb.vvp: rtl/core/decoder.sv tests/decoder_tb.sv rtl/core/alu_ops.svh
	mkdir -p build
	iverilog -g2012 -Irtl/core -s decoder_tb -o $@ $(filter %.sv,$^)

build/immediate_generator_tb.vvp: rtl/core/immediate_generator.sv tests/immediate_generator_tb.sv
	mkdir -p build
	iverilog -g2012 -s immediate_generator_tb -o $@ $^

clean:
	rm -f build/alu_tb.vvp build/register_file_tb.vvp \
	      build/decoder_tb.vvp build/immediate_generator_tb.vvp
