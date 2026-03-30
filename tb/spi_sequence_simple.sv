`ifndef SPI_SEQUENCE_SIMPLE_SV
  `define SPI_SEQUENCE_SIMPLE_SV

  class spi_sequence_simple extends spi_sequence_base;
    
    rand spi_item_drv item_drv;
    
    `uvm_object_utils(spi_sequence_simple)
    
    function new(string name = "");
      super.new(name);
      
      item_drv = spi_item_drv::type_id::create("item_drv");
    endfunction
    
    virtual task body();
      start_item(item_drv);
      finish_item(item_drv);
    endtask
    
  endclass

`endif