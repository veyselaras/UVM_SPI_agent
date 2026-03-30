`ifndef SPI_ITEM_BASE_SV
  `define SPI_ITEM_BASE_SV

  class spi_item_base extends uvm_sequence_item;
    
    rand spi_data miso_data;
    
    rand spi_data mosi_data;
    
    `uvm_object_utils(spi_item_base)
    
    function new(string name="");
      super.new(name);
    endfunction
    
    virtual function string convert2string();
        return $sformatf("miso_data: %0x, mosi_data: %0x", 
                         miso_data, mosi_data);
    endfunction
    
  endclass

`endif