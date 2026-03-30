`ifndef SPI_MONITOR_SV
  `define SPI_MONITOR_SV

  class spi_monitor extends uvm_monitor;
    
    spi_agent_config agent_config;
    
    uvm_analysis_port#(spi_item_mon) output_port;
    
    `uvm_component_utils(spi_monitor)
    
    function new(string name = "", uvm_component parent);
      super.new(name, parent);
      
      output_port = new("output_port", this);
    endfunction
    
    virtual task run_phase(uvm_phase phase);
      collect_transactions();
    endtask
    
    virtual task collect_transaction();
      spi_vif vif = agent_config.get_vif();
      
      spi_item_mon item_mon = spi_item_mon::type_id::create("item_mon");
      
      
      while(vif.i_TX_DV !== 1) begin
        @(posedge vif.i_Clk);
        
        item_mon.prev_frame_delay++;
      end
      
      @(posedge vif.i_Clk);
      
      fork
        
        begin
          while(vif.o_TX_Ready !== 1) begin
            @(posedge vif.i_Clk);
        
            item_mon.frame_length++;
          end
        end
        
        
        begin
          for(int i = 7; i >= 0; i--) begin
            @(posedge vif.o_SPI_Clk);
            item_mon.mosi_data[i] = vif.o_SPI_MOSI;
            item_mon.miso_data[i] = vif.i_SPI_MISO;
          end
        end
        
        begin
          @(posedge vif.i_Clk iff vif.o_RX_DV === 1'b1);
          item_mon.rx_data = vif.o_RX_Byte;
        end
      join
      
      output_port.write(item_mon);
      
      `uvm_info("DEBUG", $sformatf("Monitored item:: %0s", item_mon.convert2string()), UVM_NONE)
      
    endtask
    
    protected virtual task collect_transactions();
      forever begin
        collect_transaction();
      end
    endtask
    
  endclass

`endif