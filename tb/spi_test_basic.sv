`ifndef SPI_TEST_BASIC_SV
  `define SPI_TEST_BASIC_SV

  class spi_test_basic extends spi_test_base;

    `uvm_component_utils(spi_test_basic)

    function new(string name="", uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
      spi_vif vif = env.agent.agent_config.get_vif();

      phase.raise_objection(this, "basic_test");

      `uvm_info("DEBUG", "Test is started", UVM_LOW)

      #50ns;

        // SPI side: slave responds with 0xA5
      begin
        spi_sequence_simple simple_seq = spi_sequence_simple::type_id::create("simple_seq");

        void'(simple_seq.randomize() with {
          item_drv.miso_data        == 8'hA5;
          item_drv.miso_drive_delay == 0;
        });

        simple_seq.start(env.agent.sequencer);
      end
      

      #100ns;

        // SPI side: slave responds 10 times
      begin
        spi_sequence_random random_seq = spi_sequence_random::type_id::create("random_seq");

        void'(random_seq.randomize() with {
          item_count == 10;
        });

        random_seq.start(env.agent.sequencer);
      end

      #100ns;

      `uvm_info("DEBUG", "Test is finished", UVM_LOW)

      phase.drop_objection(this, "basic_test");
    endtask

  endclass

`endif