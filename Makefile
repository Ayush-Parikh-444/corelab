.PHONY: test-alu clean

test-alu: build/alu_tb.vvp
	vvp $<

build/alu_tb.vvp: rtl/core/alu.sv tests/alu_tb.sv
	mkdir -p build
	iverilog -g2012 -s alu_tb -o $@ $^

clean:
	rm -f build/alu_tb.vvp
