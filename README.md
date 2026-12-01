# AMBA APB Master RTL & SystemVerilog Verification Environment

A synthesizable Verilog RTL implementation of an **AMBA APB Master** paired with a layered, self-checking **SystemVerilog verification testbench** built and simulated in AMD Vivado (`xvlog` / `xelab` / `xsim`).

<img width="1625" height="423" alt="Screenshot 2026-12-01 104658" src="https://github.com/user-attachments/assets/2750f10b-c7db-446a-9a01-94f85ff54506" />


## Overview

This project implements a 3-state APB Master FSM (`IDLE` $\rightarrow$ `SETUP` $\rightarrow$ `ACCESS`) and verifies protocol handshakes and read-after-write data integrity using a class-based SystemVerilog verification architecture.

### Key Features
- **APB Master RTL (`apb_master.v`):**
  - Supports single and back-to-back transfers with `pready` wait-state handling during the `ACCESS` phase.
  - Clean separation of address/control setup (`pselx = 1`, `penable = 0`) and access phases (`pselx = 1`, `penable = 1`).
- **Layered SystemVerilog Testbench:**
  - **Interface (`interface.sv`):** Encapsulates APB master/slave signals and clock/reset connectivity.
  - **Verification Package (`apb_pkg.sv`):** Bundles verification classes (`Transaction`, `Generator`, `Driver`, `Monitor`, `Scoreboard`) cleanly separated from RTL modules and interfaces.
  - **Constrained-Random & Directed Stimulus (`generator.sv`):** Mixes write transactions with read-after-write checks on previously written addresses, paced cycle-by-cycle using a `drv_done` handshake event.
  - **BFM / Slave-Response Driver (`driver.sv`):** Drives master request inputs (`transfer`, `addr`, `wrdata`, `write`) and emulates slave responses (`pready`, `prdata`) using an associative backing memory.
  - **Self-Checking Scoreboard (`scoreboard.sv`):** Tracks write transactions in a reference associative array (`ref_mem`) and verifies read data (`prdata`) against expected stored values.

---

## Repository Structure

```text
├── apb_master.v        # Synthesizable APB Master RTL
├── interface.sv        # SystemVerilog interface for APB signals
├── transaction.sv      # Transaction class with constraints & display methods
├── generator.sv        # Constrained-random + read-after-write stimulus generator
├── driver.sv           # APB request driver & slave-response BFM
├── monitor.sv          # Bus monitor forwarding observed transactions to scoreboard
├── scoreboard.sv       # Reference memory model & automated read/write checker
├── apb_pkg.sv          # Verification package importing class definitions
└── top_module.sv       # Top-level testbench instantiating DUT, interface, and TB components
