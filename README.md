# RISC8-AXI4LITE-SOC

<img width="1752" height="897" alt="image" src="https://github.com/user-attachments/assets/56587818-81ff-4674-aa9f-b46afdfea745" />


The project covers system integration, RTL simulation, synthesis, timing analysis, and physical implementation from RTL to GDSII.

## System Architecture

The main blocks are:

- **RISC8 5-stage CPU:** instruction fetch, decode, execute, memory access, and write-back.
- **AXI4-Lite interconnect:** routes CPU read and write transactions to the selected AXI slave.
- **RAM:** stores data used by the processor.
- **Timer / PWM:** provides timer events and pulse-width-modulated output.
- **SAR ADC:** converts an analog input into digital data.
- **AXI-to-APB bridge:** converts AXI peripheral accesses into APB transfers.
- **UART:** provides serial transmit and receive.
- **GPIO:** provides general-purpose digital input and output.

Instruction ROM is local to the CPU. Data and peripheral accesses use the system bus.

### High-Level Block Diagram

```text
                    +----------------------+
                    |    RISC8 5-stage CPU |
                    |    IF ID EX MEM WB   |
                    +----------+-----------+
                               |
                               v
                    +----------------------+
                    |  AXI4-Lite Interconnect
                    +----+-----------+-----+
                         |           |
                  +------v---+   +---v----------------+
                  |   RAM    |   | AXI-to-APB Bridge  |
                  +----------+   +---------+----------+
                                           |
                                        APB Bus
                                           |
                              +------------+------------+
                              |            |            |
                           +--v--+      +--v--+      +--v--+
                           |UART |      |GPIO |      | ... |
                           |TX/RX|      |     |      |     |
                           +-----+      +-----+      +-----+

                  AXI-connected peripherals:
                       Timer/PWM and SAR ADC
```

## RISC8 CPU Pipeline

The CPU uses a five-stage pipeline:

| Stage | Name | Main function |
|---|---|---|
| IF | Instruction Fetch | Fetch the next instruction |
| ID | Instruction Decode | Decode the instruction and read operands |
| EX | Execute | Perform ALU operations or calculate an address |
| MEM | Memory Access | Read from or write to memory |
| WB | Write Back | Write the result to a register |

Pipeline hazards and wait states can introduce stalls. The project lab exercises include experiments with forwarding and bus wait states.

## AXI4-Lite Bus

AXI4-Lite is used for memory-mapped control and data transfers. It has independent read and write channels.

### Write channels

- **AW (Write Address):** `AWVALID` and `AWREADY` handshake accepts the write address.
- **W (Write Data):** `WVALID` and `WREADY` handshake accepts write data and `WSTRB`.
- **B (Write Response):** `BVALID` and `BREADY` handshake completes the write response.

### Read channels

- **AR (Read Address):** `ARVALID` and `ARREADY` accept the read address.
- **R (Read Data):** `RVALID` and `RREADY` complete the read response.

A transfer is accepted when `VALID` and `READY` are both HIGH on the same clock edge.

**Scope:** this project uses AXI4-Lite. It does not use AXI4 burst transfers.

## AXI-to-APB Bridge

The bridge converts an AXI peripheral request into a two-phase APB transfer.

1. **AXI request:** the bridge captures the address, direction, and write data.
2. **APB setup:** `PSEL = 1` and `PENABLE = 0`.
3. **APB access:** `PSEL = 1` and `PENABLE = 1`.
4. **Wait state:** the bridge waits while `PREADY = 0`.
5. **Completion:** the transfer completes when `PREADY = 1`.

The address windows documented in the lab manual are:

| Address range | APB peripheral |
|---|---|
| `0xE0–0xEF` | GPIO |
| `0xF0–0xFF` | UART |

If the APB slave asserts `PSLVERR`, the bridge returns an AXI `SLVERR` response.

## Peripherals

### Timer / PWM
The timer provides programmable timing events. Its compare and overflow events can be used to control or trigger other system functions. PWM generates a digital output with a configurable duty cycle.

### SAR ADC
The Successive Approximation Register (SAR) ADC converts an analog input into a digital result. The CPU can access the ADC through memory-mapped registers on the AXI4-Lite bus.

### UART
The UART supports serial transmit and receive. The P4 UART is reused in the P5 SoC and is accessed through the AXI-to-APB bridge.

### GPIO
GPIO provides general-purpose digital input and output. It is accessed as an APB peripheral through the bridge.

## Functional Verification

Simulation and waveform inspection are used to check the integrated system.

Important verification areas include:
- AXI4-Lite read and write handshakes.
- APB setup and access phases.
- APB wait-state behavior using `PREADY`.
- Timer and PWM operation.
- ADC start, busy, and conversion-result behavior.
- UART TX and RX activity.
- GPIO register access and I/O behavior.
- CPU stalls and forwarding behavior.

GTKWave is used to inspect focused signal groups. Separate waveform views make AXI, APB, ADC, PWM, and UART behavior easier to understand.

## Synthesis and Timing Analysis

The RTL-to-gate-level flow uses Yosys for synthesis and OpenSTA-based timing analysis in the LibreLane flow.

Main steps:
1. Read and elaborate the Verilog RTL.
2. Check the design hierarchy.
3. Optimize the logic.
4. Map the design to SkyWater SKY130 standard cells.
5. Generate the gate-level netlist.
6. Run static timing analysis for setup and hold timing.

The target clock is **100 MHz**, corresponding to a **10 ns** clock period. Timing results must be taken from the actual run reports for the selected process corner and constraints.

## Physical Design: RTL to GDSII

The physical implementation flow includes:

1. **Floorplan** — define the core and die area.
2. **Placement** — place standard cells.
3. **Clock Tree Synthesis (CTS)** — build the clock distribution network.
4. **Routing** — connect cells using metal layers.
5. **Physical verification** — check design-rule and layout-versus-schematic results.
6. **GDSII generation** — create the final layout database.
7. **KLayout inspection** — view and inspect the implemented layout.

## Tools and Technology

| Tool / technology | Purpose |
|---|---|
| Verilog HDL | RTL design |
| Icarus Verilog / simulation tools | Compile and run RTL testbenches |
| GTKWave | Inspect simulation waveforms |
| Yosys | RTL synthesis |
| LibreLane | Automated RTL-to-GDSII flow |
| OpenSTA | Static timing analysis |
| SkyWater SKY130 | Standard-cell process technology |
| KLayout | GDSII layout viewing and inspection |
| WSL2 / Ubuntu / Docker | Development and tool environment |

## Repository Structure

A suggested repository structure is shown below. Adjust filenames to match the actual source files in this repository.

```text
.
├── rtl/
│   ├── cpu/
│   ├── bus/
│   ├── peripherals/
│   └── top/
├── tb/
│   ├── axi/
│   ├── apb/
│   └── system/
├── constraints/
│   └── *.sdc
├── config.json
├── scripts/
├── docs/
│   ├── block_diagram.png
│   └── waveforms/
└── README.md
```

## How to Run

The exact commands depend on the source filenames and configuration used in the repository. A typical workflow in the project environment is:

```bash
# Enter the project directory
cd ~/p5-risc8-axi-soc

# Activate the LibreLane environment
source ~/ll-venv/bin/activate

# Run the physical-design flow
librelane --dockerized config.json
```

Use the testbench and simulation commands supplied with the RTL source to run functional verification before physical design. Check the generated run directory for reports, netlists, and GDSII outputs.

## Results and Evidence

Add screenshots and reports from your own completed run to document:
- RTL simulation and GTKWave waveforms.
- Synthesis summary and gate-level netlist.
- Setup and hold timing reports.
- Floorplan, placement, CTS, and routing views.
- DRC and LVS reports.
- Final GDSII layout opened in KLayout.

**Important:** Do not mark simulation, timing, DRC, or LVS as PASS unless the corresponding run report confirms it. Record the actual WNS, TNS, area, utilization, and physical-check results from your final run.

## Project Objectives

- Integrate a five-stage RISC8 CPU with memory and peripherals.
- Use AXI4-Lite for the main system bus.
- Use an AXI-to-APB bridge for UART and GPIO.
- Verify bus protocols and peripheral functions with simulation.
- Synthesize the design and analyze timing.
- Implement the design in SkyWater SKY130 and generate a GDSII layout.

---

