# Architecture

## Implemented single-cycle core

- The CPU exposes a 32-bit byte-addressed PC and accepts an instruction word from external combinational instruction memory. A synchronous active-high reset clears the PC and registers.
- The 32-bit ALU implements `ADD`, `SUB`, `AND`, `OR`, `XOR`, `SLL`, `SRL`, `SRA`, `SLT`, and `SLTU`.
- The 32 × 32-bit register file has two combinational read ports, one rising-edge write port, and a synchronous active-high reset that takes priority over writes. `x0` reads as zero and ignores writes.
- The decoder supports 10 register-register and 9 register-immediate arithmetic and logic instructions, plus `LW` and `SW`. The immediate generator sign-extends the 12-bit I-type or S-type field. The ALU uses only the low five bits for shifts.
- `LW` and `SW` use a byte address computed as `rs1 + immediate`. The external data memory checks alignment and bounds independently of the enables. It reads combinationally and writes on rising edges. `LW` writes the loaded word to `rd`, while `SW` stores `rs2`.
- Valid instructions advance the PC by four. Unsupported instructions and misaligned or out-of-range data accesses hold the PC without changing registers or memory. Reset clears the PC and registers, suppresses memory requests, and preserves data memory.
- `make test` runs the module tests and separate ROM-based tests for arithmetic and `LW`/`SW` integration.

Data memory accepts aligned 32-bit word accesses only. Byte and halfword accesses, control flow, and trap handling are pending.

## Planned work

- Extend instruction coverage toward RV32I and define exception handling.
- Split the in-order core into fetch, decode, execute, memory, and write-back stages. Test forwarding, load-use stalls, and flushing younger instructions on a control-flow redirect.
- Add memory-mapped peripherals and bare-metal firmware. Expose a signed INT8 dot product with a 32-bit accumulator through memory-mapped registers. Define the register map, operand delivery, and overflow behavior during integration.
- Extend the regression to cover the integrated design. Compare accelerator results against a Python reference, synthesize with Yosys, and compare cycle counts for equivalent software and accelerator workloads.

The target remains RV32I and bare-metal execution. The M and C extensions, caches, virtual memory, and OS support are outside that scope.
