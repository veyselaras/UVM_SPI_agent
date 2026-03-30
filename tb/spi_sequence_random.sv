`ifndef SPI_SEQUENCE_RANDOM_SV
  `define SPI_SEQUENCE_RANDOM_SV

  class spi_sequence_random extends spi_sequence_base;
    
    rand int unsigned item_count;
    
    constraint item_count_default {
      soft item_count inside {[1:10]}; 
    }
    
    `uvm_object_utils(spi_sequence_random)
    
    function new(string name="");
      super.new(name);
    endfunction
    
    virtual task body();
      for(int i = 0; i < item_count; i++) begin
        spi_sequence_simple seq_random = spi_sequence_simple::type_id::create("seq_random");
        
        void'(seq_random.randomize());
        
        seq_random.start(m_sequencer, this);
      end
    endtask
    
  endclass

`endif