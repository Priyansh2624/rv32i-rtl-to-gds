# Single-cycle RV32I core on SKY130A

[Explore the 3D layout](https://priyansh2624.github.io/rv32i-rtl-to-gds/) · [Run 50889888509](https://github.com/Priyansh2624/rv32i-rtl-to-gds/actions/runs/50889888509) · [Timing and power by corner](docs/physical-design.md)

This Verilog processor executes integer instructions in a single cycle using separate instruction and data buses. The project follows the core from four assembly programs through RTL simulation, synthesis, placement, routing and GDSII generation.

**243 functional checks passed.** The routed core passed the reported DRC, LVS and antenna checks. Setup and hold slack stayed positive across nine corners at the 10 MHz target. Maximum transition and capacitance violations remain open.

![Top view of the routed core in the interactive layout viewer](images/rv32i/layout.webp)

| Implementation | Result |
| --- | ---: |
| Standard cells excluding fill | 11,145 |
| Standard-cell area | 98,694.7 µm² |
| Core utilisation | 50.15% |
| Die area | 0.21187 mm² |
| Worst setup / hold slack | +29.7473 / +0.1890 ns |
| Estimated power at typical process, 25 °C, 1.8 V | 1.122 mW |

## What is inside the layout?

The physical top is `rv32i_core`. It contains the program counter, instruction decoder, 32-register file, immediate generator, ALU, branch logic and load/store unit. The simulation wrapper connects two 4 KiB memories. Both memories sit outside the hardened core and must return read data within the instruction cycle.

```mermaid
flowchart TD
    IM["External instruction memory"] -->|Instruction| DEC[Decode and immediate generation]
    PC[Program counter] -->|Address| IM
    DEC --> RF[Register file]
    RF --> ALU[Operand muxes and ALU]
    DEC -->|Immediate| ALU
    RF --> BR[Branch comparison]
    BR --> NEXT[Next PC]
    ALU -->|Jump target| NEXT
    PC --> NEXT
    NEXT --> PC
    ALU --> LSU[Load and store unit]
    RF -->|Store value| LSU
    LSU -->|Address and byte writes| DM["External data memory"]
    DM -->|Read data| LSU
    LSU --> WB[Write-back mux]
    ALU --> WB
    WB --> RF
```

The diagram shows the main data paths. The write-back mux also accepts the immediate and PC + 4. The active-high synchronous reset clears the PC and registers. Register x0 always reads zero.

[Read the architecture notes](docs/architecture.md) for instruction groups, interfaces and the load-to-add example.

## Verification

Verilator checks the core. Icarus Verilog runs the complete simulation wrapper and compares register and memory values with expected HEX files. The four programs exercise different parts of the datapath.

| Program | Cycles reported | Checks passed | Failures |
| --- | ---: | ---: | ---: |
| Array sum | 108 | 48 | 0 |
| Greatest common divisor | 58 | 48 | 0 |
| Fibonacci | 112 | 47 | 0 |
| Memory copy | 98 | 100 | 0 |
| **Total** | **376** | **243** | **0** |

### Reading the array-sum waveform

At 1,030 ns, the load at PC `0x2c` supplies the last array element, 10. The next instruction at `0x30` adds it to the accumulated 45. The highlighted interval shows 55 on the write-back bus for x10. At `0x40`, the program branches to itself.

![Clock, register write enable, PC, destination and write data sampled from the P1 VCD](images/rv32i/trace.png)

The waveform uses the simulation clock. The physical design uses a separate 100 ns constraint. [Verification details and log](docs/verification.md)

## From RTL to GDSII

GitHub Actions first runs lint and simulation in parallel. Both must pass before the reusable SKY130 job starts. The workflow for [commit df7e0c7](https://github.com/Priyansh2624/rv32i-rtl-to-gds/commit/df7e0c7) completed in 22 minutes 4 seconds.

![GitHub Actions workflow with both verification jobs and SKY130 physical design passing](images/rv32i/workflow.webp)

LibreLane 3.0.19 runs Yosys synthesis and OpenROAD physical implementation. The [configuration](config.json) targets 35% initial floorplan utilisation and 45% placement density. Buffering, clock distribution and physical cells contribute to the final standard-cell population.

![Nested die, core and cell areas, standard-cell counts and nominal power by group](images/rv32i/profile.png)

The clock network accounts for 31.6% of nominal estimated power. The area bars describe nested regions. The cell chart groups inverters, clock cells and antenna cells under Other.

### Timing and electrical limits

![Setup slack, hold slack and estimated power across nine corners](images/rv32i/corners.png)

The slow, high-temperature corner with maximum interconnect delay has the smallest setup margin. It also reports **3,474 slew violations and 56 capacitance violations**. The worst setup path crosses two external interfaces, so the memory timing assumptions matter. The reported margins do not establish the maximum clock rate of a complete processor system.

[Inspect the corner table, critical path and proposed repairs](docs/physical-design.md)

### Routed interconnect

![Close-up of stacked metal routing in the RV32I layout viewer](images/rv32i/routing.webp)

The viewer uses a saved OASIS snapshot from commit `c94f8d7`. The numerical results above come from the later uploaded run. Rebuilding GDS does not automatically refresh the viewer.

## Reproduce the project

From the repository root, with Icarus Verilog, Verilator and Bash installed, run

```bash
verilator --lint-only -Wall -Wno-fatal --top-module rv32i_core -Irtl rtl/*.v
bash run_tests.sh
```

To run the physical flow locally, use Python 3.11 in a virtual environment and a running Docker engine.

```bash
python -m pip install librelane==3.0.19
python -m librelane --docker-no-tty --dockerized --pdk sky130A --jobs 2 config.json
```

Alternatively, select **Actions → RV32I verification → Run workflow**. Download the simulation, reports and layout artifacts after completion. The separate viewer workflow publishes the saved model through GitHub Pages.

| Location | Contents |
| --- | --- |
| [rtl](rtl/) | Processor modules, definitions and memory models |
| [testbench](testbench/) | Verilog checkers and test selection |
| [programs](programs/) | Assembly, machine code and expected states |
| [Workflows](.github/workflows/) | Verification, physical implementation and viewer deployment |
| [Results](results/) | Physical design checkpoints and layout |
| [Reports](reports/) | Implementation analysis |
| [Viewer](viewer/) | Web page and OASIS snapshot |

## Author and licence

[Priyansh Sarkar](https://github.com/Priyansh2624) · [Repository licence](LICENSE)
