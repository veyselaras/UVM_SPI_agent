`ifndef SPI_SEQUENCE_BASE_SV
  `define SPI_SEQUENCE_BASE_SV

  class spi_sequence_base extends uvm_sequence#(.REQ(spi_item_drv));
    
    `uvm_declare_p_sequencer(spi_sequencer)
    
    `uvm_object_utils(spi_sequence_base)
    
    function new(string name = "");
      super.new(name);
    endfunction
  endclass
`endif