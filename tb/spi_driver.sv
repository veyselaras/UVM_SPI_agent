`ifndef SPI_DRIVER_SV
  `define SPI_DRIVER_SV

  class spi_driver extends uvm_driver#(.REQ(spi_item_drv));
    
    spi_agent_config agent_config;
    
    `uvm_component_utils(spi_driver)
  
    function new(string name = "", uvm_component parent);
      super.new(name, parent);
    endfunction
    
    virtual task run_phase(uvm_phase phase);
      drive_transactions();
    endtask
    
    protected virtual task drive_transaction(spi_item_drv item);
      spi_vif vif = agent_config.get_vif();
      
      `uvm_info("DEBUG", $sformatf("Driving \"%0s\": %0s", item.get_full_name(), item.convert2string()), UVM_NONE)
      
      vif.i_SPI_MISO <= 1'b0;
      
      @(posedge vif.i_Clk);
      vif.i_TX_Byte <= item.mosi_data;
      vif.i_TX_DV   <= 1;
      
      @(posedge vif.i_Clk);
      vif.i_TX_DV   <= 0;
      
      fork
        begin
          // Wait until master finishes
          @(posedge vif.o_TX_Ready);
        end
        
        begin
          vif.i_SPI_MISO <= item.miso_data[7];
      
          @(posedge vif.o_SPI_Clk);
      
          for (int i = 6; i >= 0; i--) begin
            @(negedge vif.o_SPI_Clk);
      
            if (item.miso_drive_delay > 0) begin
              #(item.miso_drive_delay * 1ns);
            end
      
            vif.i_SPI_MISO <= item.miso_data[i];
          end
        end
      join
      
//       @(negedge vif.o_SPI_Clk);
      vif.i_SPI_MISO <= 0;
      

    endtask
    
    protected virtual task drive_transactions();
      spi_vif vif = agent_config.get_vif();
      
      vif.i_SPI_MISO <= 0;
      vif.i_TX_DV    <= 1'b0;
      vif.i_TX_Byte  <= 8'h00;
      
      @(posedge vif.i_Rst_L);
      forever begin
        spi_item_drv item;
        
        seq_item_port.get_next_item(item);
        
        drive_transaction(item);
        
        seq_item_port.item_done();
      end
    endtask
    
  endclass

`endif