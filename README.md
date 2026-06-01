# APB4 UVM Lab

![SystemVerilog](https://img.shields.io/badge/SystemVerilog-RTL%20%2B%20TB-0F766E?style=for-the-badge)
![UVM](https://img.shields.io/badge/UVM-Constrained%20Random-0369A1?style=for-the-badge)
![QuestaSim](https://img.shields.io/badge/QuestaSim-run.do-7C3AED?style=for-the-badge)

A small, public and runnable APB4 verification lab. It demonstrates the verification structure used for an APB peripheral without exposing proprietary RTL or internship material.

## What Is Included

```text
rtl/apb4_slave.sv  Toy APB4 register-bank DUT
tb/apb4_if.sv      APB4 interface
tb/apb4_pkg.sv     Sequence item, sequence, driver, monitor, scoreboard, env and test
tb/tb_top.sv       Clock, reset, DUT and UVM startup
sim/run.do         QuestaSim compile and regression script
```

## Verification Architecture

```mermaid
flowchart LR
  S[Random sequence] --> D[APB4 driver]
  D --> DUT[Toy APB4 slave]
  DUT --> M[APB4 monitor]
  M --> C[Functional coverage]
  M --> SB[Reference-model scoreboard]
```

The default test sends `100` constrained-random aligned read/write transactions across a 16-register address space. The scoreboard mirrors successful writes and checks every read response. The monitor samples address, direction and response coverage.

## Run With QuestaSim

From the repository root:

```tcl
cd sim
vsim -do run.do
```

The script defaults to `C:/questasim64_10.2c`. If QuestaSim is installed elsewhere, set `QUESTA_HOME` before starting the simulator.

Expected result:

```text
APB4_UVM_LAB_PASS
```

## Why This Repo Exists

This lab is intentionally compact. A reviewer can inspect the transaction flow, run the regression, and discuss extensions such as error injection, wait states, protocol assertions, coverage closure and reusable agents.

## Related Portfolio

- [APB4 & AXI4 verification methodology](https://github.com/Nam24-dot/apb4-axi4-uvm-verification-portfolio)
- [Reusable SystemVerilog SVA protocol checkers](https://github.com/Nam24-dot/systemverilog-sva-protocol-checkers)
- [RISC-V pipeline with AES accelerator](https://github.com/Nam24-dot/RISC-V_5-state_pipelined_with_AES_implemented_on_FPGA_DE10_Standard)
