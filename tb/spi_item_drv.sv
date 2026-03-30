`ifndef SPI_ITEM_DRV_SV
  `define SPI_ITEM_DRV_SV

  class spi_item_drv extends spi_item_base;
    
    rand int unsigned miso_drive_delay;
    
    constraint miso_drive_delay_default {
        soft miso_drive_delay <= 2;
    }
    
    `uvm_object_utils(spi_item_drv)

    function new(string name="");
      super.new(name);
    endfunction
    
    virtual function string convert2string();
      string result = super.convert2string();

      result = $sformatf("%s, miso_drive_delay: %0d", result, miso_drive_delay);

      return result;
    endfunction
    
  endclass

`endif