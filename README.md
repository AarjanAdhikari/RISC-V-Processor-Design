# RV32I RISC-V Processor — RTL to Physical Design

A 32-bit RISC-V processor implementation using Verilog HDL, developed from RTL design and functional simulation through logic synthesis and ASIC physical design using the Sky130HD PDK and OpenROAD.

This project explores the complete digital hardware implementation workflow, including processor architecture, RTL development, verification, technology mapping, floorplanning, placement, clock tree synthesis, routing, and GDSII layout generation.

The goal is to demonstrate how a processor designed at the RTL level can be transformed into a physical chip layout using open-source EDA tools.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Architecture](#architecture)
- [Features](#features)
- [RTL Design](#rtl-design)
- [Simulation and Verification](#simulation-and-verification)
- [Synthesis](#synthesis)
- [Physical Design](#physical-design)
- [Installation and Prerequisites](#installation-and-prerequisites)
- [Getting Started](#getting-started)
- [Running Simulation](#running-simulation)
- [Running Synthesis](#running-synthesis)
- [Running Physical Design](#running-physical-design)
- [Viewing the Layout](#viewing-the-layout)
- [Project Structure](#project-structure)
- [Results](#results)
- [Limitations](#limitations)
- [Future Improvements](#future-improvements)
- [Fabrication](#fabrication)
- [Tools and Technologies](#tools-and-technologies)
- [Acknowledgements](#acknowledgements)
- [License](#license)

---

## Project Overview

The project implements a simplified 32-bit RISC-V processor based on a subset of the RV32I instruction set.

The processor is developed using Verilog HDL, with individual hardware modules integrated into a complete processor architecture.

After RTL development, the design is verified through simulation and passed through an ASIC physical-design workflow using open-source tools.

The physical-design process targets the SkyWater 130 nm High-Density standard-cell library (Sky130HD).

The project covers:

1. Processor architecture and RTL development
2. Functional simulation and verification
3. Logic synthesis using Yosys
4. Technology mapping using Sky130HD standard cells
5. Floorplanning and power distribution network generation
6. Global and detailed placement
7. Clock Tree Synthesis (CTS)
8. Global routing and detailed routing
9. GDSII layout generation

## Architecture

The processor consists of several interconnected hardware components:

- **ALU:** Performs arithmetic and logical operations.
- **Register File:** Contains 32 general-purpose 32-bit registers, with x0 hardwired to zero.
- **Control Unit:** Generates control signals based on instruction decoding.
- **Immediate Generator:** Extracts and generates immediate values for supported instruction formats.
- **Program Counter:** Maintains the current instruction address.
- **Instruction Memory:** Stores processor instructions.
- **Data Memory:** Provides storage for load and store operations.
- **Processor Integration:** Connects the individual components into a complete CPU.

## Features

- 32-bit RISC-V processor architecture.
- Verilog-based RTL implementation.
- Modular hardware design.
- Arithmetic and logical operations.
- Register-based operations.
- Immediate instruction handling.
- Load and store operations.
- Conditional branching.
- Jump instruction support.
- Functional simulation using testbenches.
- Technology-mapped synthesis.
- ASIC physical-design implementation.
- Final GDSII layout generation.

## RTL Design

The processor is implemented using separate Verilog modules.

| Module | Description |
|---|---|
| `alu.v` | Arithmetic and Logic Unit |
| `register_file.v` | 32 × 32-bit register file |
| `imm_gen.v` | Immediate value generator |
| `control_unit.v` | Instruction decoding and control signals |
| `pc.v` | Program counter |
| `instruction_memory.v` | Instruction storage |
| `data_memory.v` | Data storage |
| `riscv_cpu.v` | Integrated processor top module |

The top-level module is `riscv_cpu`.

## Simulation and Verification

Functional verification is performed using Verilog testbenches.

The testbench checks the interaction between the processor components and verifies supported operations, including:

- Immediate arithmetic
- Register arithmetic
- Memory write operations
- Memory read operations
- Conditional branching

The individual modules and integrated processor are tested before proceeding to synthesis.

## Synthesis

RTL synthesis is performed using Yosys.

The synthesis process converts the Verilog hardware description into a gate-level representation.

The workflow includes:

1. Reading Verilog source files.
2. Checking and elaborating the design hierarchy.
3. Performing logic synthesis.
4. Optimizing the synthesized logic.
5. Mapping the design to the target standard-cell library.
6. Generating the synthesized netlist.

The technology-mapped design uses the Sky130HD standard-cell library.

## Physical Design

Physical design is performed using OpenROAD Flow Scripts with the Sky130HD platform.

The implementation includes:

### 1. Floorplanning

Defines the die and core dimensions and establishes the initial physical design area.

### 2. Power Distribution Network

Generates the power distribution structures for the design.

### 3. Global Placement

Determines the approximate positions of standard cells.

### 4. Detailed Placement

Legalizes cell positions and resolves placement overlaps.

### 5. Clock Tree Synthesis

Builds the clock distribution network using clock buffers.

### 6. Global Routing

Plans routing paths across the available metal layers.

### 7. Detailed Routing

Creates detailed interconnections between standard cells and completes the signal-routing implementation.

### 8. GDSII Generation

Exports the final physical layout into GDSII format for layout inspection and further physical verification.

## Installation and Prerequisites

The project uses open-source hardware design tools.

### Required tools

| Tool | Purpose |
|---|---|
| Git | Repository cloning |
| Icarus Verilog | RTL simulation |
| GTKWave | Waveform visualization |
| Yosys | Logic synthesis |
| OpenROAD | Physical design |
| OpenROAD Flow Scripts | Automated ASIC implementation flow |
| Sky130HD PDK | Standard-cell technology library |
| KLayout | GDSII layout visualization |

A Linux environment is recommended for the physical-design workflow.

Windows users can use WSL or a Linux-based environment. Google Colab can also be used for cloud-based experimentation, subject to available runtime resources.

### Installation references

- Icarus Verilog: https://steveicarus.github.io/iverilog/
- GTKWave: https://gtkwave.sourceforge.net/
- Yosys: https://yosyshq.net/yosys/
- OpenROAD: https://openroad.readthedocs.io/
- OpenROAD Flow Scripts: https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts
- SkyWater PDK: https://github.com/google/skywater-pdk
- KLayout: https://www.klayout.de/

## Getting Started

### 1. Clone the repository

Open a terminal and run:

```bash
git clone https://github.com/AarjanAdhikari/YOUR_REPOSITORY.git
```

Navigate into the project directory:

```bash
cd YOUR_REPOSITORY
```

Replace `YOUR_REPOSITORY` with the actual GitHub repository name.

### 2. Check the tools

Verify that Icarus Verilog is installed:

```bash
iverilog -V
```

Verify Yosys:

```bash
yosys -V
```

Verify OpenROAD:

```bash
openroad -version
```

If these commands return version information, the corresponding tools are accessible from your terminal.

## Running Simulation

From the project directory, compile the RTL and testbench:

```bash
iverilog -g2012 -s riscv_cpu_tb -o riscv_test \
alu.v \
register_file.v \
imm_gen.v \
control_unit.v \
pc.v \
instruction_memory.v \
data_memory.v \
riscv_cpu.v \
riscv_cpu_tb.v
```

Execute the simulation:

```bash
vvp riscv_test
```

If the testbench generates a VCD waveform:

```bash
gtkwave riscv_cpu.vcd
```

This allows you to inspect signals and observe processor behavior over simulation time.

## Running Synthesis

Yosys can be used to synthesize the processor.

Run:

```bash
yosys
```

Inside the Yosys command interface:

```tcl
read_verilog alu.v register_file.v imm_gen.v control_unit.v pc.v instruction_memory.v data_memory.v riscv_cpu.v

hierarchy -check -top riscv_cpu

synth -top riscv_cpu

check

stat

write_verilog riscv_cpu_netlist.v
```

The synthesized netlist is generated as:

`riscv_cpu_netlist.v`

This is the generic synthesis workflow. Technology mapping for Sky130HD is performed separately as part of the ASIC implementation flow.

## Running Physical Design

The physical-design implementation uses OpenROAD Flow Scripts.

Clone the official flow repository:

```bash
git clone https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts.git
```

Navigate into its flow directory:

```bash
cd OpenROAD-flow-scripts/flow
```

The project RTL, design configuration, timing constraints, and Sky130HD platform configuration must be available to the flow.

The design configuration should identify:

- Design name: `riscv_cpu`
- Top module: `riscv_cpu`
- Platform: `sky130hd`
- Clock port: `clk`
- Clock period: 20 ns

The implementation stages are:

```text
RTL
 |
 v
Synthesis
 |
 v
Floorplanning
 |
 v
Power Distribution Network
 |
 v
Global Placement
 |
 v
Detailed Placement
 |
 v
Clock Tree Synthesis
 |
 v
Global Routing
 |
 v
Detailed Routing
 |
 v
GDSII Generation
```

The flow can be executed using the appropriate OpenROAD Flow Scripts targets and the project's design configuration.

**Important:** The original implementation used a configured OpenROAD environment and compatibility adjustments. Reproducing the exact final results may require matching the tool versions and configuration used for the original run.

## Viewing the Layout

The final physical layout is generated in GDSII format.

Open the generated `6_final.gds` file using KLayout.

You can inspect:

- Standard-cell placement
- Metal routing layers
- Via connections
- Power distribution structures
- Overall die layout

KLayout allows individual layer visibility and colors to be adjusted for physical-layout visualization.

## Project Structure

The main RTL source files are:

```text
riscv-cpu/
│
├── alu.v
├── register_file.v
├── imm_gen.v
├── control_unit.v
├── pc.v
├── instruction_memory.v
├── data_memory.v
├── riscv_cpu.v
│
├── riscv_cpu_tb.v
│
├── README.md
└── LICENSE
```

Physical-design configuration and generated results are managed through the OpenROAD Flow Scripts environment.

## Results

The completed implementation produced the following physical-design outputs:

| Parameter | Result |
|---|---:|
| Target technology | Sky130HD |
| Die dimensions | 60.365 × 60.365 µm |
| Technology-mapped synthesis area | Approximately 1,363 µm² |
| Final placed standard-cell area | Approximately 1,745 µm² |
| Standard cells after CTS | 188 |
| Clock buffers inserted | 5 |
| Signal nets globally routed | 188 |
| Detailed routing violations at completion | 0 |
| Antenna violations reported | 0 |
| Final layout format | GDSII |

The implementation completed detailed routing and generated the final GDSII layout.

The 20 ns clock period was used as the design constraint; it should not be interpreted as a verified achieved operating frequency.

## Limitations

- The implementation supports a subset of RV32I instructions, not the complete RV32I specification.
- Data memory currently supports word-based load and store operations.
- Byte and halfword memory accesses are not implemented.
- The implementation is a digital physical-design project; no physical chip has been fabricated.
- Final foundry signoff verification, including complete DRC and LVS signoff, has not been established.

## Future Improvements

Potential improvements include:

- Expanding RV32I instruction coverage.
- Implementing byte and halfword memory operations.
- Improving processor verification and test coverage.
- Adding pipeline stages.
- Optimizing area and timing.
- Exploring memory macros.
- Performing additional physical verification.
- Exploring FPGA implementation.
- Investigating fabrication through an appropriate open-source silicon program.

## Fabrication

This project currently demonstrates the digital implementation and physical-design stages of an ASIC workflow.

The generated GDSII layout represents the final physical-design output. Actual fabrication would require additional verification, foundry-compatible design preparation, and access to a fabrication process.

## Tools and Technologies

- Verilog HDL
- RISC-V / RV32I subset
- Icarus Verilog
- GTKWave
- Yosys
- OpenROAD
- OpenROAD Flow Scripts
- Sky130HD PDK
- KLayout
- Linux
- Git and GitHub

## Acknowledgements

This project uses open-source tools and technology resources from the hardware-design community, particularly the Yosys, OpenROAD, and SkyWater PDK projects.

## License

See the `LICENSE` file for licensing information.
