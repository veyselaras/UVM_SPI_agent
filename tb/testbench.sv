// Code your testbench here
// or browse Examples

`include "spi_test_pkg.sv"

module testbench();
  
  import uvm_pkg::*;
  import spi_test_pkg::*;
  
  reg clk;
  initial begin
    clk = 0;
    
    forever begin
      clk = #5ns ~clk;
    end
  end
  
  spi_if s_if(.i_Clk(clk));
  
  initial begin
    s_if.i_Rst_L = 1;
    
    #7ns;
    
    s_if.i_Rst_L = 0;
    
    #20ns;
    
    s_if.i_Rst_L = 1;
  end
  
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;
    
    uvm_config_db#(virtual spi_if)::set(null, "uvm_test_top.env.agent", "vif", s_if);
    
    run_test("");
  end
  
  SPI_Master dut(
    .i_Clk(clk),
    .i_Rst_L(s_if.i_Rst_L),
    
    .i_TX_Byte(s_if.i_TX_Byte),
    .i_TX_DV(s_if.i_TX_DV),
    .o_TX_Ready(s_if.o_TX_Ready),
    
    .o_RX_DV(s_if.o_RX_DV),
    .o_RX_Byte(s_if.o_RX_Byte),
    
    .o_SPI_Clk(s_if.o_SPI_Clk),
    .i_SPI_MISO(s_if.i_SPI_MISO),
    .o_SPI_MOSI(s_if.o_SPI_MOSI)
  );
  
endmodule