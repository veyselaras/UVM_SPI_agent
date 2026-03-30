`ifndef SPI_TEST_PKG_SV
  `define SPI_TEST_PKG_SV

`include "uvm_macros.svh"
`include "spi_pkg.sv"

package spi_test_pkg;

  import uvm_pkg::*;
  import spi_pkg::*;

  `include "spi_test_base.sv"
  `include "spi_test_basic.sv"

endpackage

`endif