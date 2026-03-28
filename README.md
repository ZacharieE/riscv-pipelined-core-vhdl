# Pipelined RISC-V Core (VHDL) — FPGA Implementation & Digital ASIC Design Flow

## Overview
This project implements a 32-bit RISC-V processor in VHDL using a classic 5-stage pipeline architecture (**IF/ID/EX/MEM/WB**).  

Beyond RTL design and simulation, the project explores a **complete digital ASIC design flow**, including synthesis, place-and-route, timing analysis, and physical verification using industry-standard EDA tools.

The objective was to bridge the gap between high-level digital design and physical implementation, from RTL to layout-level results.

---

## Supported ISA (RV32I subset)
The processor supports a practical subset of RV32I instructions:

- **Control flow:** `JAL`, `JALR`, `BEQ`  
- **Memory:** `LW`, `SW`  
- **Arithmetic / logic:** `ADD`, `SUB`, `AND`, `OR`, `ADDI`, `ANDI`, `ORI`  
- **Upper immediate:** `LUI`  

---

## Microarchitecture Overview

The processor is structured as a modular 5-stage pipeline:

- **IF (Fetch):** instruction fetch and PC update  
- **ID (Decode):** instruction decoding, immediate generation, register file access  
- **EX (Execute):** ALU operations and branch/jump resolution  
- **MEM (Memory):** load/store operations  
- **WB (Write-back):** register file updates  

Control hazards are handled using:
- branch resolution in EX stage  
- pipeline flush mechanism (`pc_transfert`)  
- PC redirection logic  

---

## Verification

The design was validated through:

- **Behavioral simulation** using ModelSim / Questa  
- Block-level and system-level testbenches  
- Assembly-level program execution  

Simulation ensured correct instruction execution, data flow, and control behavior.

---

## Digital ASIC Design Flow

The project includes a complete ASIC-oriented implementation flow:

- RTL design in VHDL  
- Functional simulation and verification  
- Synthesis to gate-level netlist using standard cell libraries  
- Place-and-route (PnR): floorplanning, placement, clock tree synthesis, routing  
- Static timing analysis (setup and hold)  
- Physical verification (DRC, connectivity)  
- Report generation (timing, area, power)  
- Flow automation using TCL scripts  

---

## Results

### Post-route timing (final implementation)
- Worst Negative Slack (WNS): **7.999 ns**  
- Total Negative Slack (TNS): **0.000 ns**  
- Violating paths: **0**  

→ The design meets timing constraints after place-and-route.

### Post-CTS hold analysis
- WNS: **0.003 ns**  
- Violating paths: **0**

### Physical design
- Design density: **~46.7%**  
- Routing overflow: **0%**

---

## Repository Structure

- `src/` → synthesizable VHDL modules (pipeline stages, ALU, register file, memory)  
- `tb/` → simulation testbenches  
- `scripts/` → TCL scripts for simulation, synthesis, and place-and-route  
- `reports/` → summarized timing and physical verification results  

---

## Tools & Technologies

- **VHDL** (RTL design)  
- **ModelSim / Questa** (simulation)  
- **Cadence Innovus** (place-and-route, timing, physical verification)  
- **Standard cell libraries (45nm technology)**  
- **TCL scripting** (flow automation)  

---

## Notes

This project was developed as part of the ELE8304 VLSI course at Polytechnique Montréal.  
The goal was to provide hands-on exposure to the full digital design stack, from transistor-level concepts to system-level implementation.

---