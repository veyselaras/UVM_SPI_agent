`ifndef SPI_AGENT_SV
  `define SPI_AGENT_SV

  class spi_agent extends uvm_agent;
    
    spi_agent_config agent_config;
    
    spi_driver driver;
    
    spi_sequencer sequencer;
    
    spi_monitor monitor;
    
    spi_coverage coverage;
    
    `uvm_component_utils(spi_agent)
    
    function new(string name="", uvm_component parent);
      super.new(name, parent);
    endfunction
    
    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      
      agent_config = spi_agent_config::type_id::create("agent_config", this);
      
      if(agent_config.get_has_coverage() == 1) begin
        coverage = spi_coverage::type_id::create("coverage", this);
      end
      
      if(agent_config.get_active_passive() == UVM_ACTIVE) begin
        driver = spi_driver::type_id::create("driver", this);
        sequencer = spi_sequencer::type_id::create("sequencer", this);
      end
      
      monitor = spi_monitor::type_id::create("monitor", this);
    endfunction
    
    virtual function void connect_phase(uvm_phase phase);
      spi_vif vif;
      
      super.connect_phase(phase);
      
      void'(uvm_config_db#(spi_vif)::get(this, "", "vif", vif));
      
      if(vif == null) begin
        `uvm_fatal("NO_VIF", "There is no interface in DB")
      end
      else begin
        agent_config.set_vif(vif);
      end
      
      monitor.agent_config = agent_config;
      
      if(agent_config.get_has_coverage() == 1) begin
        monitor.output_port.connect(coverage.port_item);
      end
      
      if(agent_config.get_active_passive() == UVM_ACTIVE) begin
        driver.seq_item_port.connect(sequencer.seq_item_export);
        driver.agent_config = agent_config;
      end
      
    endfunction
    
  endclass

`endif