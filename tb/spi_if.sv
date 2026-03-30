`ifndef SPI_IF_SV
  `define SPI_IF_SV

  `ifndef SPI_DATA_WIDTH
    `define SPI_DATA_WIDTH 8
  `endif

  interface spi_if(input i_Clk);
    
    logic i_Rst_L;
    
    logic [`SPI_DATA_WIDTH-1:0] i_TX_Byte;
    
    logic i_TX_DV;
    
    logic o_TX_Ready;
    
    logic o_RX_DV;
    
    logic [`SPI_DATA_WIDTH-1:0] o_RX_Byte;
    
    logic o_SPI_Clk;
    
    logic i_SPI_MISO;
    
    logic o_SPI_MOSI;
    
    bit has_checks;
    
    initial begin
      has_checks = 1;
    end
    
    property p_tx_dv_pulse;
      @(posedge i_Clk)
      disable iff(!i_Rst_L || !has_checks)
      i_TX_DV |=> !i_TX_DV;
    endproperty
    
    assert_tx_dv_pulse: assert property(p_tx_dv_pulse)
      else $error("SVA_VIOLATION: i_TX_DV was 1 more than 1 cycle");
      
    property p_ready_drops_after_dv;
      @(posedge i_Clk)
      disable iff(!i_Rst_L || !has_checks)
      (i_TX_DV && o_TX_Ready) |=> !o_TX_Ready;
    endproperty
      
    assert_ready_drops: assert property(p_ready_drops_after_dv)
       else $error("SVA_VIOLATION: o_TX_Ready has to be 0 after 1 clock when i_TX_DV asserted to 1");
        
    property p_no_dv_while_busy;
      @(posedge i_Clk)
      disable iff(!i_Rst_L || !has_checks)
      !o_TX_Ready |-> !i_TX_DV;
    endproperty
      
    assert_no_dv_while_busy: assert property(p_no_dv_while_busy)
      else $error("SVA_VIOLATION: i_TX_DV couldn't assert to 1 when o_TX_Ready already equals to 1");
    
  endinterface

`endif