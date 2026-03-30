`ifndef SPI_ENV_SV
  `define SPI_ENV_SV

  class spi_env extends uvm_env;
    
    spi_agent agent;
    
    `uvm_component_utils(spi_env)
    
    function new(string name="", uvm_component parent);
      super.new(name, parent);
    endfunction
    
    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      
      agent = spi_agent::type_id::create("agent", this);
    endfunction
    
  endclass

`endif