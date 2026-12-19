# Sequential 4xN Multiplier Design Using Verilog HDL

## Overview
A parameterized sequential multiplier that multiplies a 4-bit input (`x`) by an N-bit input (`y`).

The project contains two implementations:
- **Stage 1:** Ripple Carry Adder (RCA)-based multiplier.
- **Stage 2:** Carry Look-Ahead Adder (CLA)-based multiplier.

## Files
- `Multiplier_Stage1.v` — shared logic gates, full adder, ripple-carry adder, registers, Stage 1 multiplier, and its fault-injected version.
- `Multiplier_Stage2.v` — CLA adder, Stage 2 multiplier, and its fault-injected version. It reuses shared modules declared in `Multiplier_Stage1.v`.
- `Multiplier_Testbench.v` — testbenches for both stages and both fault-injected designs.

## Design Features
- Structural Verilog modeling.
- Parameterized multiplier architecture.
- Logic gates with assigned propagation delays.
- Ripple Carry Adder (RCA).
- Carry Look-Ahead Adder (CLA).
- D Flip-Flops and parameterized registers.
- Registered inputs and outputs.
- Fault injection for testing error detection.

## Verification
The supplied testbenches use `N = 8` and iterate through all 16 possible values of `x` and all 256 possible values of `y`. They compare the multiplier output against the expected product and report mismatches.

The error versions intentionally contain a partial-product wiring mistake so the testbench can demonstrate detection of a faulty design.

## Simulation with Icarus Verilog
Compile all three Verilog files together, then select one testbench at a time as the top module.

Example for Stage 1:
```bash
iverilog -g2012 -s TB_MULT_STG1 -o stage1_sim Multiplier_Stage1.v Multiplier_Stage2.v Multiplier_Testbench.v
vvp stage1_sim
```

Example for Stage 2:
```bash
iverilog -g2012 -s TB_MULT_STG2 -o stage2_sim Multiplier_Stage1.v Multiplier_Stage2.v Multiplier_Testbench.v
vvp stage2_sim
```

To run the fault-injection tests, use `TB_MULT_STG1_Error` or `TB_MULT_STG2_Error` as the top module.

## Author
**Osaid Zyoud**  
Computer Engineering Student — Birzeit University
