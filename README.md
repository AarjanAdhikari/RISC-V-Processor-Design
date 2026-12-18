# 32-bit RISC-V Processor — RTL Design to Physical Implementation

A hardware design project focused on the development, simulation, synthesis, and physical implementation of a 32-bit single-cycle RISC-V processor using Verilog HDL and an open-source ASIC design flow.

The project takes a processor design from RTL descriptions through technology-mapped synthesis, floorplanning, standard-cell placement, clock-tree synthesis, global routing, detailed routing, and final GDSII layout generation using the SkyWater SKY130 High Density (Sky130HD) standard-cell platform.

---

## Overview

This project explores the complete digital hardware implementation process, connecting computer architecture and RTL development with the practical stages of ASIC physical design.

The processor is organized around a single-cycle architecture, where supported instructions are processed through the processor datapath and control logic within a clock cycle.

The implementation includes essential processor components such as an arithmetic logic unit, register file, instruction memory, data memory, immediate generator, program counter, and instruction control unit.

Beyond functional RTL development, the design was taken through an open-source physical-design flow to produce a technology-mapped and routed standard-cell layout.

**Project objectives:**

- Design a functional 32-bit single-cycle RISC-V-inspired processor.
- Implement processor datapath and control logic using Verilog.
- Simulate and verify individual modules and integrated processor behavior.
- Perform logic synthesis and technology mapping.
- Explore ASIC floorplanning and power distribution network generation.
- Execute standard-cell placement and clock-tree synthesis.
- Perform global and detailed routing.
- Generate the final GDSII layout for physical-design inspection.

## Processor Architecture

The processor follows a single-cycle architecture and implements a defined subset of the RV32I instruction set.

### Major components

| Component | Description |
|---|---|
| Program Counter (PC) | Maintains and updates the current instruction address. |
| Instruction Memory | Stores instructions for processor execution. |
| Control Unit | Decodes instructions and generates processor control signals. |
| Register File | Implements 32 general-purpose 32-bit registers, with x0 hardwired to zero. |
| Arithmetic Logic Unit | Performs arithmetic, logical, comparison, and shift operations. |
| Immediate Generator | Generates sign-extended and appropriately formatted instruction immediates. |
| Data Memory | Provides data storage and access for supported load and store operations. |
| Processor Top Module | Integrates the datapath, control logic, and processor components. |

### Supported instruction operations

The implementation covers a subset of RV32I operations, including:

**R-type operations**
- ADD
- SUB
- AND
- OR
- XOR

**Immediate arithmetic and logical operations**
- ADDI
- ANDI
- ORI
- XORI

**Memory operations**
- LW
- SW

**Branch operations**
- BEQ
- BNE
- BLT
- BGE
- BLTU
- BGEU

**Upper immediate operations**
- LUI
- AUIPC

**Jump operations**
- JAL
- JALR

**Additional ALU operations**
- NOT
- SLL
- SRL
- SRA
- SLT
- SLTU

*Implementation note: This is a defined instructional subset, not a fully verified implementation of the complete RV32I specification. Data memory currently supports word-level LW and SW operations; byte and halfword accesses are not implemented.*

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Verilog HDL | RTL design and processor implementation |
| Icarus Verilog | RTL simulation |
| GTKWave | Simulation waveform inspection |
| Yosys | Logic synthesis and technology mapping |
| OpenROAD | ASIC physical-design implementation |
| OpenSTA | Timing-analysis infrastructure within the physical-design flow |
| Sky130HD | Standard-cell technology platform |
| KLayout | GDSII layout inspection and visualization |
| Google Colab | Cloud-based execution environment |

The physical-design implementation was performed using an open-source toolchain rather than a commercial EDA environment.

## Design Implementation Flow

The processor was taken through the following physical-design stages.

### 1. RTL Development

Individual processor modules were implemented in Verilog and integrated into the top-level `riscv_cpu` module.

The top-level interface includes:
- Clock input (`clk`)
- Reset input (`reset`)
- Current program counter output (`current_pc`)

### 2. Functional Simulation

Icarus Verilog was used to simulate the RTL implementation.

The verification process included individual module testing and an integrated processor testbench.

The integrated testbench exercised representative operations including immediate arithmetic, register-register arithmetic, memory write, memory read, and conditional branching.

GTKWave was used to inspect simulation waveforms.

### 3. Logic Synthesis

Yosys was used to synthesize the processor RTL and map the resulting logic to the Sky130HD standard-cell library.

The synthesis stage generated a technology-mapped netlist and an OpenROAD-compatible database.

### 4. Floorplanning

The initial physical layout was established by defining the die and core boundaries, preparing the design for standard-cell placement and subsequent physical implementation.

### 5. Power Distribution Network

A power distribution network was generated for the design using the Sky130HD platform configuration.

Tap cells and power-grid structures were incorporated into the physical layout.

### 6. Standard-Cell Placement

Global placement, placement optimization, I/O placement, and detailed placement were performed.

Detailed placement completed with legal standard-cell placement and no reported placement violations.

### 7. Clock-Tree Synthesis

Clock-tree synthesis was performed to distribute the clock signal across the processor design.

The reported implementation included:
- 5 clock buffers.
- 5 clock nets.
- A clock-tree depth of 2.

### 8. Global Routing

Global routing was completed for the design's signal nets.

The stage also included routing-related optimization and antenna checking.

Some global-routing congestion overflow was reported, so the routing result should not be interpreted as a completely congestion-free implementation.

### 9. Detailed Routing

Detailed routing was performed to generate the physical interconnections between standard cells.

The detailed-routing process completed successfully.

The final detailed-routing iteration reported zero remaining detailed-routing violations, and the antenna check reported zero violations.

### 10. Final Layout Generation

The completed routed design was processed to generate the final GDSII layout.

The resulting GDSII file was opened and inspected using KLayout.

The final layout files provide the basis for inspecting the processor's physical implementation, including standard-cell structures and metal interconnections.

---

## Physical Design Results

The following measurements were collected from the completed implementation stages and generated physical-design outputs.

### Floorplan and implementation metrics

| Metric | Result |
|---|---:|
| Technology platform | Sky130HD |
| Die dimensions | 60.365 × 60.365 µm |
| Core area | 3,153.024 µm² |
| Synthesis area | Approximately 1,363 µm² |
| Placement-stage area | Approximately 1,685 µm² |
| Post-CTS design area | Approximately 1,745 µm² |
| Post-CTS utilization | Approximately 55% |
| Clock buffers | 5 |
| Clock-tree depth | 2 |

### Routing results

| Metric | Result |
|---|---:|
| Signal nets declared in final DEF | 188 |
| Extracted signal-route segments | 1,158 |
| Extracted power-route shapes | 113 |
| Signal routing layers used | met1, met2, met3, met4 |
| Power distribution | Present |
| Final detailed-routing violations | 0 |
| Final antenna violations | 0 |

The extracted route-segment and power-shape counts are derived from the final DEF representation. They are not counts of individual transistors or physical vias.

### Timing constraints

The implementation was configured with a target clock period of 20 ns, corresponding to a nominal 50 MHz constraint.

This is a design constraint, not a verified operating frequency. A completed final timing-signoff report was not obtained, so the design's maximum achievable clock frequency and final timing closure are not claimed.

---

## Repository Structure

The project RTL and generated physical-design outputs can be organized as follows:

```text
riscv-processor-physical-design/
│
├── rtl/
│   ├── alu.v
│   ├── control_unit.v
│   ├── data_memory.v
│   ├── imm_gen.v
│   ├── instruction_memory.v
│   ├── pc.v
│   ├── register_file.v
│   └── riscv_cpu.v
│
├── testbench/
│   └── riscv_cpu_tb.v
│
├── constraints/
│   └── constraint.sdc
│
├── physical-design/
│   ├── config.mk
│   ├── 6_final.gds
│   ├── 6_final.def
│   ├── 6_final.odb
│   └── 6_final.sdc
│
├── visualizations/
│   ├── full_chip_routing.png
│   ├── power_network.png
│   └── metal_layers/
│
└── README.md
```

*The structure above is a suggested repository organization. Include only files that you actually upload.*

---

## Generated Design Artifacts

The physical-design flow produced several important implementation files:

| File | Description |
|---|---|
| `6_final.gds` | Final merged GDSII layout |
| `6_final.def` | Final physical-design layout and routing description |
| `6_final.odb` | Final OpenROAD database |
| `6_final.sdc` | Design timing constraints |
| `1_2_yosys.v` | Technology-mapped Verilog netlist |

These artifacts allow the implementation to be inspected at different levels, from the synthesized netlist to the routed physical layout.

---

## Limitations and Future Improvements

This project represents a working processor implementation and an open-source physical-design exercise. Several areas remain suitable for further development.

Potential improvements include:

- Expanding instruction coverage toward complete RV32I compatibility.
- Implementing byte and halfword memory access operations.
- Improving processor verification with more comprehensive instruction tests.
- Adding automated regression testing.
- Investigating global-routing congestion and optimization opportunities.
- Obtaining complete timing reports and performing timing closure.
- Performing additional physical verification, including DRC and LVS signoff.
- Exploring SRAM macros instead of implementing the data memory entirely using standard cells.
- Improving power, performance, and area (PPA) through architectural and physical optimization.

The current implementation has not undergone complete foundry signoff or physical fabrication. The generated GDSII is a design artifact, not evidence of a manufactured chip.

---

## Learning Outcomes

This project provided practical experience across several areas of digital hardware engineering:

- Processor architecture and datapath design.
- RTL development using Verilog HDL.
- Functional simulation and waveform analysis.
- Logic synthesis and standard-cell technology mapping.
- ASIC floorplanning and power distribution.
- Standard-cell placement and clock-tree synthesis.
- Global and detailed routing.
- GDSII generation and physical-layout inspection.
- Working with open-source EDA tools and cloud-based hardware design workflows.

## Acknowledgements

This project uses open-source hardware design tools and the SkyWater SKY130 process-design ecosystem.

Key tools and resources:
- [Yosys](https://github.com/YosysHQ/yosys)
- [OpenROAD](https://github.com/The-OpenROAD-Project/OpenROAD)
- [OpenROAD-flow-scripts](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts)
- [SkyWater PDK](https://github.com/google/skywater-pdk)
- [KLayout](https://www.klayout.de/)

---

**Project:** 32-bit Single-Cycle RISC-V Processor  
**Implementation:** Verilog RTL to routed physical layout  
**Technology:** Sky130HD  
**Tools:** Yosys, OpenROAD, Icarus Verilog, GTKWave, KLayout

*An exploration of processor design, digital logic synthesis, and ASIC physical implementation using open-source tools.*
