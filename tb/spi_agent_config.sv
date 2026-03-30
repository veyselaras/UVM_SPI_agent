`ifndef SPI_AGENT_CONFIG_SV
  `define SPI_AGENT_CONFIG_SV

  class spi_agent_config extends uvm_component;
    
    local spi_vif vif;
    
    local uvm_active_passive_enum active_passive;
    
    local bit has_coverage;
    
    local bit has_checks;
    
    `uvm_component_utils(spi_agent_config)
    
    function new(string name="", uvm_component parent);
      super.new(name, parent);
      
      active_passive = UVM_ACTIVE;
      has_coverage = 1;
      has_checks = 1;
    endfunction
    
    virtual function bit get_has_checks();
      return has_checks;
    endfunction
    
    virtual function void set_has_checks(bit value);
      has_checks = value;
      
      if(vif != null) begin
        vif.has_checks = has_checks;
      end
    endfunction
    
    virtual function bit get_has_coverage();
      return has_coverage;
    endfunction
    
    virtual function void set_has_coverage(bit value);
      has_coverage = value;
    endfunction
    
    virtual function uvm_active_passive_enum get_active_passive();
      return active_passive;
    endfunction
    
    virtual function void set_active_passive(uvm_active_passive_enum value);
      active_passive = value;
    endfunction
    
    virtual function spi_vif get_vif();
      return vif;
    endfunction
    
    virtual function void set_vif(spi_vif vif_referance);
      if(vif == null) begin
        vif = vif_referance;
      end
      else begin
        `uvm_fatal("VIF_IS_NOT_NULL", "VIF referance is not null")
      end
    endfunction
    
    virtual function void start_of_simulation_phase(uvm_phase phase);
      super.start_of_simulation_phase(phase);
      
      if(vif == null) begin
        `uvm_fatal("REFERANCE_NULL", "VIF referance have to be not null in \"START OF SIMULATION PHASE\"")
      end
      else begin
        `uvm_info("VIF_IS_OKEY", "VIF referance has value, simulation is starting", UVM_DEBUG)
      end
    endfunction
    
    virtual task run_phase(uvm_phase phase);
      super.run_phase(phase);
      
      forever begin
        @(vif.has_checks);
        
        if(vif.has_checks != get_has_checks()) begin
          `uvm_error("ALGORITHM_ISSUE", $sformatf("Can not change \"has_checks\" from SPI interface directly - use %0s.set_has_checks()", get_full_name()))
        end
      end
    endtask
  endclass

`endif