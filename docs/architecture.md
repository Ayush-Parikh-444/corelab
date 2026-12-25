# Architecture

**Implemented so far** — repository setup and design notes. All hardware, firmware, and verification below are planned.

## First milestone

Build a single-cycle core with a 32-bit PC, instruction memory, decoder, immediate generator, register file, and ALU. Use a self-checking testbench with a hand-encoded `ADDI` and `ADD` program to check reset, PC increments by four, register write-back, and writes to `x0` being ignored.

## Later milestones

- Extend instruction coverage toward RV32I, adding separate data memory for loads and stores. Define misaligned access and exception behavior as coverage grows.
- Split the in-order core into fetch, decode, execute, memory, and write-back stages. Test forwarding, load-use stalls, and flushing younger instructions on a control-flow redirect.
- Add memory-mapped peripherals and bare-metal firmware. Expose a signed INT8 dot product with a 32-bit accumulator through memory-mapped registers. Define the register map, operand delivery, and overflow behavior during integration.
- Build an automated simulation regression. Compare accelerator results against a Python reference, synthesize with Yosys, and compare cycle counts for equivalent software and accelerator workloads.

The current scope is RV32I and bare-metal execution. The M and C extensions, caches, virtual memory, and OS support are outside that scope.
