`ifndef SPI_ITEM_MON_SV
  `define SPI_ITEM_MON_SV

  class spi_item_mon extends spi_item_base;
    
    logic [`SPI_DATA_WIDTH-1:0] rx_data;
    
    int unsigned frame_length;
    
    int unsigned prev_frame_delay;
        
    `uvm_object_utils(spi_item_mon)

    function new(string name="");
      super.new(name);
    endfunction
    
    virtual function string convert2string();
      string result = super.convert2string();

      result = $sformatf("%s, rx_data: %0x, frame_length: %0d, prev_frame_delay: %0d", result, rx_data, frame_length, prev_frame_delay);

      return result;
    endfunction

    
  endclass

`endif