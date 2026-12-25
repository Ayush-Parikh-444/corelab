# CoreLab

CoreLab is a personal computer engineering project to build an RV32I processor with a signed INT8 dot-product accelerator and 32-bit accumulation.

**Status — under development.** The single-cycle core executes 19 RV32I register and immediate arithmetic and logic instructions in simulation. It accepts instructions from external memory and holds the PC on unsupported instructions. Loads, stores, branches, jumps, and traps are outside the current implementation.

Run `make test` with Icarus Verilog for the full regression or `make test-cpu` for the CPU integration test. See the [working design](docs/architecture.md).
