# CoreLab

CoreLab is a personal computer engineering project to build an RV32I processor with a signed INT8 dot-product accelerator and 32-bit accumulation.

**Status — under development.** The repository contains design notes. The first RTL milestone is a single-cycle core that runs `ADDI` and `ADD` in simulation.

Development uses SystemVerilog on Ubuntu under WSL 2, with Verilator and Icarus Verilog for simulation and Yosys for synthesis. See the [working design](docs/architecture.md).
