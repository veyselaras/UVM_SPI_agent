`ifndef SPI_COVERAGE_SV
  `define SPI_COVERAGE_SV

  class spi_coverage extends uvm_component;
    spi_agent_config agent_config;
    
    uvm_analysis_imp#(spi_item_mon, spi_coverage) port_item;

    `uvm_component_utils(spi_coverage)
    
    covergroup cover_item with function sample(spi_item_mon item);
      option.per_instance = 1;

      miso_data : coverpoint item.miso_data {
        option.comment = "MISO data range";
        bins low      = {[8'h00:8'h3F]};
        bins mid_low  = {[8'h40:8'h7F]};
        bins mid_high = {[8'h80:8'hBF]};
        bins high     = {[8'hC0:8'hFF]};
      }

      mosi_data : coverpoint item.mosi_data {
        option.comment = "MOSI data range";
        bins low      = {[8'h00:8'h3F]};
        bins mid_low  = {[8'h40:8'h7F]};
        bins mid_high = {[8'h80:8'hBF]};
        bins high     = {[8'hC0:8'hFF]};
      }

      frame_length : coverpoint item.frame_length {
        option.comment = "Transfer duration in i_Clk cycles";
        bins too_short    = {[0:32]};
        bins expected     = {33};
        bins too_long     = {[34:$]};
      }

      prev_frame_delay : coverpoint item.prev_frame_delay {
        option.comment = "Gap between consecutive transfers";
        bins back2back   = {[0:2]};
        bins short[4]    = {[3:20]};
        bins long        = {[21:$]};
      }

    endgroup
    
    function new(string name="", uvm_component parent);
      super.new(name, parent);
      
      port_item = new("port_item", this);
      
      cover_item = new();
      cover_item.set_inst_name($sformatf("%s_%s", get_full_name(), "cover_item"));
    endfunction
    
    virtual function string coverage2string();
      return {
        $sformatf("\n   cover_item:          %03.2f%%", cover_item.get_inst_coverage()),
        $sformatf("\n      miso_data:        %03.2f%%", cover_item.miso_data.get_inst_coverage()),
        $sformatf("\n      mosi_data:        %03.2f%%", cover_item.mosi_data.get_inst_coverage()),
        $sformatf("\n      frame_length:     %03.2f%%", cover_item.frame_length.get_inst_coverage()),
        $sformatf("\n      prev_frame_delay: %03.2f%%", cover_item.prev_frame_delay.get_inst_coverage())
      };
    endfunction
    
    virtual function void write(spi_item_mon item);
      cover_item.sample(item);

      `uvm_info("SPI_COV", $sformatf("Sampled: %0s", coverage2string()), UVM_NONE)
    endfunction

    
  endclass

`endif