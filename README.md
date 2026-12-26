# CoreLab

CoreLab is a personal computer engineering project to build an RV32I processor with a signed INT8 dot-product accelerator and 32-bit accumulation.

**Status — under development.** The single-cycle core executes 19 RV32I arithmetic and logic instructions plus `LW` and `SW` using external data memory. Unsupported instructions and invalid data addresses hold the PC. Branches, jumps, and traps are pending.

Run `make test` with Icarus Verilog for the full regression. Use `make test-cpu` for arithmetic integration or `make test-cpu-memory` for load/store integration. See the [working design](docs/architecture.md).
