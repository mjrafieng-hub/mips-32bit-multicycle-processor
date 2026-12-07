# 32-Bit Multi-Cycle MIPS Processor (Verilog HDL)

A 32-bit Multi-Cycle MIPS processor implemented in **Verilog HDL** using a Finite State Machine (FSM)-based Control Unit.

## Architecture & Modules

The RTL design is located in the `rtl/` directory:

| Module | File | Description |
| :--- | :--- | :--- |
| Top-Level | `MIPS_MultiCycle.v` | Integrates the Datapath and Control Unit |
| Datapath | `Data_Path.v` | Connects PC, Memory, Register File, ALU, and Latches |
| Control Unit | `ControlUnit.v` | FSM-based controller generating cycle-accurate control signals |
| ALU | `ALU.v` | Arithmetic and Logic Unit |
| Register File | `Register_File.v` | 32 × 32-bit general-purpose registers |
| Memory | `Memory.v` | Unified instruction and data memory |
| Program Counter | `Program_Counter.v` | PC register with enable/reset control |
| Latches | `Latch.v` | Intermediate state registers (IR, MDR, A, B, ALUOut) |

## Repository Structure
```text
mips-32bit-multicycle-processor/
├── rtl/        # Verilog RTL modules
├── tb/         # Testbenches
├── doc/        # Waveforms, FSM diagrams, and documentation
├── sim/        # Simulation scripts/configs
├── sw/         # Assembly / machine code test programs
└── README.md
```
## Simulation

Testbench is available at `tb/MIPS_MultiCycle_tb.v`.

*(Simulation waveforms and FSM diagrams will be added to `doc/`.)*

## Related Project

- [32-Bit Single-Cycle MIPS Processor](https://github.com/mjrafieng-hub/mips-32bit-processor)
