# Architecture

## Implemented modules

- The 32-bit ALU implements `ADD`, `SUB`, `AND`, `OR`, `XOR`, `SLL`, `SRL`, `SRA`, `SLT`, and `SLTU`.
- The 32 × 32-bit register file has two combinational read ports, one rising-edge write port, and a synchronous active-high reset that takes priority over writes. `x0` reads as zero and ignores writes.
- The decoder supports all 10 RV32I register-register and 9 register-immediate arithmetic and logic instructions. Unsupported encodings leave `valid` and `reg_write` low.
- The immediate generator sign-extends the 12-bit I-type field. For shift instructions, the decoder validates the upper bits and the ALU uses only the low five bits.
- `make test` runs directed, self-checking simulations for all four modules.

## Planned integration

Connect the four modules to a 32-bit PC and instruction memory. Run a hand-encoded `ADDI` and `ADD` program in a self-checking testbench that verifies reset, PC increments, and register write-back.

- Extend instruction coverage toward RV32I, adding separate data memory for loads and stores. Define misaligned access and exception behavior as coverage grows.
- Split the in-order core into fetch, decode, execute, memory, and write-back stages. Test forwarding, load-use stalls, and flushing younger instructions on a control-flow redirect.
- Add memory-mapped peripherals and bare-metal firmware. Expose a signed INT8 dot product with a 32-bit accumulator through memory-mapped registers. Define the register map, operand delivery, and overflow behavior during integration.
- Extend the regression to cover the integrated design. Compare accelerator results against a Python reference, synthesize with Yosys, and compare cycle counts for equivalent software and accelerator workloads.

The current scope is RV32I and bare-metal execution. The M and C extensions, caches, virtual memory, and OS support are outside that scope.
