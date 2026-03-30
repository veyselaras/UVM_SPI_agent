`ifndef SPI_PKG_SV
  `define SPI_PKG_SV

  `include "uvm_macros.svh"

  `include "spi_if.sv"

  package spi_pkg;

    import uvm_pkg::*;

    `include "spi_types.sv"
    `include "spi_item_base.sv"
    `include "spi_item_drv.sv"
    `include "spi_item_mon.sv"
    `include "spi_agent_config.sv"
    `include "spi_driver.sv"
    `include "spi_coverage.sv"
    `include "spi_monitor.sv"
    `include "spi_sequencer.sv"
    `include "spi_agent.sv"
    `include "spi_sequence_base.sv"
    `include "spi_sequence_simple.sv"
    `include "spi_sequence_random.sv"
    `include "spi_env.sv"

  endpackage

`endif