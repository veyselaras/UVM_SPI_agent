`ifndef SPI_TEST_BASE_SV
  `define SPI_TEST_BASE_SV

  class spi_test_base extends uvm_test;
    
    spi_env env;
    
    `uvm_component_utils(spi_test_base)
    
    function new(string name="", uvm_component parent);
      super.new(name, parent);
    endfunction
    
    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      env = spi_env::type_id::create("env", this);
    endfunction
    
  endclass

`endif