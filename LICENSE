# HUNT-TCU v2.0 — Deterministic Trigonometric & Hyperbolic IP Core

[![Architecture](https://img.shields.io/badge/Architecture-v2.0_Baseline-blue.svg)]()
[![Latency](https://img.shields.io/badge/Latency-1_CLK_Deterministic-brightgreen.svg)]()
[![Precision](https://img.shields.io/badge/Precision-Q2.30_Fixed--Point-orange.svg)]()
[![Interface](https://img.shields.io/badge/Interface-AMBA_AXI4--Stream%2FLite-lightgrey.svg)]()

## Overview
**HUNT-TCU v2.0** is a synthesizable hardware Intellectual Property (IP) core engineered for single-cycle, deterministic execution of trigonometric and hyperbolic functions. Unlike iterative CORDIC architectures, HUNT-TCU eliminates variable latency cycles, delivering constant 1-clock-cycle execution in native mode and 2-clock-cycle pipelined throughput over standard AMBA AXI4 interfaces.

## Key Specifications
* **Arithmetic Format:** 32-bit Signed Fixed-Point (**Q2.30**), ensuring resolution $> 10^{-9}$ (9+ decimal digits).
* **Deterministic Latency:** Fixed **1 CLK** (Native Bypass) / **2 CLK** (AXI4-Stream).
* **Throughput:** 1 complete result per clock cycle (100% pipelined, zero wait states).
* **Supported Operations (`MODE_SEL[1:0]`):**
  * `00`: Parallel $\sin(\theta)$ and $\cos(\theta)$
  * `01`: Cartesian Phase `atan2(y, x)`
  * `10`: Direct Tangent $\tan(\theta)$ with hardware asymptote saturation
  * `11`: Parallel Hyperbolic $\sinh(x)$ and $\cosh(x)$
* **Industry Interfaces:** AMBA `AXI4-Stream` (Data), `AXI4-Lite` (Control/Status), and Raw Native Bypass.

## Repository Structure
```text
HUNT-TCU-v2.0/
├── docs/                           # Frozen architectural & verification documentation
│   ├── HUNT-TCU_Datasheet_v2.0.md
│   ├── HUNT-TCU_VPlan_v2.0.md
│   └── Microarchitecture_v2.0.md
├── rtl/                            # Synthesizable RTL source code
│   ├── core/                       # Hunt arithmetic engine & range conditioner
│   ├── interfaces/                 # AXI4-Stream, AXI4-Lite & Raw Bypass wrappers
│   └── top/                        # Top-level integration module
├── verif/                          # Self-checking verification environment
│   ├── golden_model/               # 64-bit IEEE-754 reference model
│   ├── testbench/                  # Stimulus generators, monitors & scoreboard
│   └── vectors/                    # Directed & constrained-random test vectors
└── synth/                          # Physical implementation & timing constraints
    ├── constraints/                # Clock & I/O timing constraints (XDC/SDC)
    └── reports/                    # Area, power & Static Timing Analysis (STA)
```

## Documentation Index
* [Technical Datasheet v2.0](docs/HUNT-TCU_Datasheet_v2.0.md)
* [Verification Plan & Test Matrix v2.0](docs/HUNT-TCU_VPlan_v2.0.md)
* [RTL Microarchitecture Specification](docs/Microarchitecture_v2.0.md)
* [Executive Summary Report](docs/Executive_Report_v2.0.md)

## Intellectual Property Notice
All architectural specifications, mathematical formulations, and RTL designs associated with **HUNT-TCU v2.0** are proprietary. Evaluation and licensing inquiries require a formal Non-Disclosure Agreement (NDA).
