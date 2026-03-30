# SPI Master UVM Verification Environment

This repository contains a complete **Universal Verification Methodology (UVM)** testbench written in SystemVerilog to verify an SPI (Serial Peripheral Interface) Master RTL module. 

The testbench generates constrained-random stimuli, checks protocol rules using SystemVerilog Assertions (SVA), and collects functional coverage to ensure the reliability of the SPI Master.

## 📌 Project Overview

The Design Under Test (DUT) is an `SPI_Master` module capable of multi-byte transmissions, configurable clock frequencies, and all 4 SPI modes. 

**Note:** While the RTL supports all configurations, this specific UVM environment is developed to rigorously verify **SPI Mode 0 (CPOL = 0, CPHA = 0)**.

To verify this design, the UVM environment is built to act as the SPI Slave operating in Mode 0. It drives the `MISO` line on the trailing edge, monitors the `MOSI` line on the leading edge, and strictly checks the protocol handshaking signals (`i_TX_DV` and `o_TX_Ready`).

### Key Features
* **UVM Architecture:** Fully structured environment including Agent, Driver, Monitor, Sequencer, and Subscriber (Coverage).
* **SystemVerilog Assertions (SVA):** Protocol checks are embedded inside the interface (`spi_if.sv`) to instantly catch timing violations (e.g., `i_TX_DV` pulse width, `o_TX_Ready` behavior).
* **Functional Coverage:** A custom `covergroup` tracks `MISO`/`MOSI` data ranges, frame lengths, and delays between consecutive transfers to ensure all edge cases are tested.
* **Constrained Randomization:** Sequences generate randomized data and delays to stress-test the DUT.

## 🏗️ UVM Testbench Architecture

The testbench follows a standard UVM hierarchy:

* **`spi_test_basic`**: The main test. It starts by sending a specific response (`0xA5`) from the slave side, followed by 10 randomized SPI transactions.
* **`spi_env`**: Instantiates and connects the UVM Agent.
* **`spi_agent`**: Configured as `UVM_ACTIVE`. It contains:
  * **`spi_driver`**: Emulates an SPI Slave. It receives sequence items, drives the `MISO` line bit-by-bit according to the SPI clock, and handles delays.
  * **`spi_monitor`**: Observes the SPI bus and the handshake signals. It reconstructs the `MOSI` and `MISO` bytes and packages them into a `spi_item_mon` transaction.
  * **`spi_sequencer`**: Routes the `spi_item_drv` sequence items to the driver.

### 🧩 Environment Topology (Component Hierarchy)
This tree shows how the UVM components are instantiated and connected within the top-level module:

```
testbench (Top-Level Module)
 ├── SPI_Master (DUT)
 ├── spi_if     (Interface + SVA)
 └── spi_test_basic
      └── spi_env
           └── spi_agent (UVM_ACTIVE)
                ├── spi_agent_config (Configuration DB)
                ├── spi_sequencer
                │    └── Runs: spi_sequence_simple / spi_sequence_random
                ├── spi_driver
                │    └── Receives: spi_item_drv ➔ Drives MISO
                ├── spi_monitor
                │    └── Samples MOSI/MISO ➔ Broadcasts: spi_item_mon
                └── spi_coverage
                     └── Subscribes to Monitor ➔ Computes Functional Coverage
```

## 🧬 Class Inheritance (OOP Hierarchy)

To maximize reusability, transactions and sequences are extended from custom base classes:

```
uvm_sequence_item
 └── spi_item_base (Contains common MISO/MOSI data fields)
      ├── spi_item_drv (Adds miso_drive_delay for stimulus)
      └── spi_item_mon (Adds frame_length & prev_frame_delay for analysis)

uvm_sequence
 └── spi_sequence_base
      ├── spi_sequence_simple (Single transaction)
      └── spi_sequence_random (Multi-transaction with constrained items)
```

## 🛡️ Protocol Checkers (SVA) & Functional Coverage

To ensure the SPI Master adheres strictly to the defined protocol and to measure the quality of the stimulus, this testbench heavily utilizes SystemVerilog Assertions (SVA) and a dedicated Coverage component.

### SystemVerilog Assertions (SVA)
Protocol checkers are embedded directly inside the `spi_if` interface to monitor signals synchronously and catch timing violations immediately. The following key assertions are implemented:

* **`assert_tx_dv_pulse`**: Ensures that the `i_TX_DV` (Data Valid) signal remains asserted for exactly one clock cycle. If it stays high for more than one cycle, a violation is triggered.
* **`assert_ready_drops`**: Verifies that the `o_TX_Ready` signal drops to `0` exactly one clock cycle after a valid `i_TX_DV` is received, indicating the master has successfully started processing the byte.
* **`assert_no_dv_while_busy`**: A critical protocol check that prevents the slave/testbench from asserting `i_TX_DV` while `o_TX_Ready` is `0` (meaning the Master is currently busy shifting data).

### Functional Coverage (`spi_coverage`)
A dedicated UVM subscriber (`spi_coverage`) is connected to the monitor's analysis port to sample every completed transaction. The `covergroup` tracks the following metrics:

* **Data Value Coverage (`miso_data` & `mosi_data`)**: Divides the 8-bit data spectrum into four distinct bins (`low`, `mid_low`, `mid_high`, `high`) to guarantee that the DUT is tested with a wide variety of data payloads.
* **Frame Length (`frame_length`)**: Tracks the transfer duration in `i_Clk` cycles. It categorizes the transaction length into `too_short`, `expected` (33 cycles), and `too_long` bins to verify internal clock dividers.
* **Transaction Gap (`prev_frame_delay`)**: Measures the delay between consecutive SPI transfers. It ensures the DUT is verified under different traffic conditions, including `back2back` (0-2 cycles gap), `short` gaps, and `long` idle periods.

## 📂 File Structure

| File Name | Description |
| :--- | :--- |
| `SPI_Master.v` | The RTL design of the SPI Master (DUT). |
| `testbench.sv` | Top-level module. Generates clock/reset, instantiates DUT & Interface, and runs the UVM test. |
| `spi_if.sv` | Interface containing structural signals and SystemVerilog Assertions (SVA). |
| `spi_types.sv` | Common typedefs used across the testbench. |
| `spi_item_drv.sv` / `mon.sv` | Sequence items (transactions) for driving and monitoring data. |
| `spi_sequence_*.sv` | Simple and randomized sequences for stimulus generation. |
| `spi_driver.sv` | Drives MISO data and emulates slave behavior. |
| `spi_monitor.sv` | Captures bus activity and broadcasts to the environment. |
| `spi_coverage.sv` | Collects functional coverage of the SPI transfers. |

## 🚀 How to Run (EDA Playground)

The most accessible way to simulate this project and view the results is through EDA Playground. The environment is already pre-configured with the UVM 1.2 framework, and the required `-coverage all` compilation flags are set. No extra configuration is needed!

🔗 **[Click here to run the SPI Master UVM Testbench directly on EDA Playground](https://www.edaplayground.com/x/e8FK)**

**Steps to simulate:**
1. Open the link above.
2. Click the **Run** button at the top left.
3. Observe the UVM info messages, transaction logs, and coverage reports in the bottom console.
4. *(Optional)* Check the **"Open EPWave after run"** box on the left panel before running if you want to inspect the signals (`dump.vcd`) visually.

## 📜 Acknowledgments
The RTL code for the SPI Master (`SPI_Master.v`) used as the Design Under Test (DUT) in this project was originally developed by **nandland**. This project focuses solely on building the UVM verification environment around this existing RTL. 
* Original Source: [nandland/spi-master](https://github.com/nandland/spi-master/blob/master/Verilog/source/SPI_Master.v)

## 👨‍💻 Author
**Veysel Aras** Computer Engineering Student