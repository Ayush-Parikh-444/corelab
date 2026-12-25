# CoreLab

CoreLab is a personal computer engineering project to build an RV32I processor with a signed INT8 dot-product accelerator and 32-bit accumulation.

**Status — under development.** The standalone ALU and register file are implemented. The next milestone is to connect them into a single-cycle core that runs `ADDI` and `ADD` in simulation.

Run `make test` with Icarus Verilog to test both modules. See the [working design](docs/architecture.md).
