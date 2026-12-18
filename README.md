# Xilinx DSP48A1 Arithmetic Slice (Verilog)

Parameterizable RTL implementation of the **Xilinx DSP48A1** arithmetic slice in Verilog HDL, verified with **Siemens QuestaSim** and synthesized in **Xilinx Vivado (2018.2)** on Artix-7 (`7a200tffg1156-3`) with a reference **Basys 3** constraints file.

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
- `constraints/` — `Constraints_basys3_ref.xdc` (reference Basys 3 Vivado constraints)
- `reports/` — [`DSP48A1_utilization_synth.rpt`](reports/DSP48A1_utilization_synth.rpt) (Vivado synthesis utilization report, `7a200tffg1156-3`)
- `docs/` — [`DSP_Project.pdf`](docs/DSP_Project.pdf) (full report, waveforms, and screenshots)

## Verification (QuestaSim)
The testbench (`tb/DSP48A1_tb.v`) exercises reset behavior and core datapaths, including:
- **Path 1:** Pre-add/subtract path
- **Path 2:** Pre-addition path
- **Path 3:** `P`-feedback path
- **Path 4:** Concatenation / `PCIN` path

## Synthesis & Documentation
- **Vivado Synthesis Report (`7a200tffg1156-3`, Vivado 2018.2):** [`reports/DSP48A1_utilization_synth.rpt`](reports/DSP48A1_utilization_synth.rpt) *(synthesized using `7a200tffg1156-3`; a reference Basys 3 `.xdc` file is included under `constraints/`).*
- **Full Project Report (Waveforms & Screenshots):** [`docs/DSP_Project.pdf`](docs/DSP_Project.pdf)
