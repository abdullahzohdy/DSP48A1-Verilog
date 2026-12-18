# Xilinx DSP48A1 Arithmetic Slice (Verilog)

Parameterizable RTL implementation of the **Xilinx DSP48A1** arithmetic slice in Verilog HDL, verified with **Siemens QuestaSim** and synthesized in **Xilinx Vivado** targeting the **Basys 3** FPGA board.

## Architecture & Key Features
- **Configurable Pipeline Registers:** Parameterized `A0REG`, `A1REG`, `B0REG`, `B1REG`, `CREG`, `DREG`, `MREG`, `PREG`, `CARRYINREG`, `CARRYOUTREG`, and `OPMODEREG` stages with selectable synchronous/asynchronous reset (`RSTTYPE`, default `"SYNC"`).
- **Dynamic Control & Multiplexing:** Supports `CARRYINSEL` (default `"OPMODE5"`) and `B_INPUT` (default `"DIRECT"`) configuration with modular arithmetic and register blocks.
- **Main Ports:**
  - **Inputs:** `A`, `B`, `D`, `BCIN` (18-bit), `C`, `PCIN` (48-bit), `OPMODE` (8-bit), `CARRYIN`, `CLK`, clock-enable (`CE*`), and reset (`RST*`) signals.
  - **Outputs:** `BCOUT` (18-bit), `P`, `PCOUT` (48-bit), `M` (36-bit), `CARRYOUT`, and `CARRYOUTF`.

## Repository Structure
- `rtl/` — Verilog design modules:
  - `DSP48A1.v` — Top-level DSP48A1 slice
  - `add_sub.v` — Configurable adder/subtractor block
  - `pipeline_sel.v` — Pipeline stage / mux selector
  - `DFF_syncrst.v` & `DFF_asyncrst.v` — Flip-flop stages with synchronous and asynchronous reset
- `tb/` — `DSP48A1_tb.v` (testbench)
- `sim/` — `run.do` (QuestaSim simulation script)
- `constraints/` — `Constraints_basys3_ref.xdc` (Basys 3 Vivado constraints)
- `reports/` — [`DSP48A1_utilization_synth.rpt`](reports/DSP48A1_utilization_synth.rpt) (Vivado synthesis utilization report)
- `docs/` — [`DSP_Project.pdf`](docs/DSP_Project.pdf) (full report, waveforms, and screenshots)

## Verification (QuestaSim)
The testbench (`tb/DSP48A1_tb.v`) exercises reset behavior and core datapaths, including:
- **Path 1:** Pre-add/subtract path
- **Path 2:** Pre-addition path
- **Path 3:** `P`-feedback path
- **Path 4:** Concatenation / `PCIN` path

### Running the Simulation
Open QuestaSim from the repository root and execute:
```tcl
do sim/run.do
