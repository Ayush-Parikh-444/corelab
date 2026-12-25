# Architecture

## Implemented single-cycle core

- The CPU exposes a 32-bit byte-addressed PC and accepts an instruction word from external combinational instruction memory. A synchronous active-high reset clears the PC and registers.
- The 32-bit ALU implements `ADD`, `SUB`, `AND`, `OR`, `XOR`, `SLL`, `SRL`, `SRA`, `SLT`, and `SLTU`.
- The 32 × 32-bit register file has two combinational read ports, one rising-edge write port, and a synchronous active-high reset that takes priority over writes. `x0` reads as zero and ignores writes.
- The decoder supports all 10 RV32I register-register and 9 register-immediate arithmetic and logic instructions. Unsupported encodings leave `valid` and `reg_write` low.
- The immediate generator sign-extends the 12-bit I-type field. For shift instructions, the decoder validates the upper bits and the ALU uses only the low five bits.
- A valid instruction advances the PC by four and writes back its ALU result on the same rising edge. An unsupported instruction holds the PC and leaves the registers intact, so a fixed instruction ROM stalls there until reset.
- `make test` runs the module tests and a ROM-based integration test covering all 19 instructions.

The current core covers the arithmetic and logic subset. Data memory, loads and stores, control flow, and trap handling are pending.

## Planned work

- Extend instruction coverage toward RV32I, adding separate data memory for loads and stores. Define misaligned access and exception behavior as coverage grows.
- Split the in-order core into fetch, decode, execute, memory, and write-back stages. Test forwarding, load-use stalls, and flushing younger instructions on a control-flow redirect.
- Add memory-mapped peripherals and bare-metal firmware. Expose a signed INT8 dot product with a 32-bit accumulator through memory-mapped registers. Define the register map, operand delivery, and overflow behavior during integration.
- Extend the regression to cover the integrated design. Compare accelerator results against a Python reference, synthesize with Yosys, and compare cycle counts for equivalent software and accelerator workloads.

The target remains RV32I and bare-metal execution. The M and C extensions, caches, virtual memory, and OS support are outside that scope.
