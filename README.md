# CoreLab

CoreLab is a personal computer engineering project to build an RV32I processor with a signed INT8 dot-product accelerator and 32-bit accumulation.

**Status — under development.** The ALU, register file, decoder, and I-type immediate generator are implemented as standalone modules. The next milestone is to connect them into a single-cycle core that runs `ADDI` and `ADD` in simulation.

Run `make test` with Icarus Verilog to test all four modules. See the [working design](docs/architecture.md).
