`timescale 1ns/1ps

module spi_tb;

  reg clk;
  reg rst;
  reg start;
  reg [7:0] master_tx;
  reg [7:0] slave_tx; 
  wire [7:0] master_rx;
  wire [7:0] slave_rx; 
  wire mosi;
  wire miso;
  wire sclk;
  wire cs_n; 
  wire busy;
  wire done;

  spi_master #(.HALF_DIV(5)) master (
      .clk(clk),
      .rst(rst),
      .start(start),
      .tx_data(master_tx),
      .rx_data(master_rx),
      .mosi(mosi),
      .miso(miso),
      .sclk(sclk),
      .cs_n(cs_n), 
      .busy(busy),
      .done(done));

  spi_slave slave (
      .clk(clk),
      .rst(rst), 
      .cs_n(cs_n),
      .sclk(sclk), 
      .mosi(mosi),
      .miso(miso), 
      .tx_data(slave_tx),
      .rx_data(slave_rx));

  // 50 MHz system clock
  always #10 clk = ~clk;

  initial begin

      $dumpfile("dump.vcd");
      $dumpvars(0, spi_tb);

      clk = 0;
      rst = 1;
      start = 0;

      master_tx = 8'hB2;
      slave_tx = 8'h69;

      #100;
      rst = 0;

      #40;
      start = 1;

      #20;
      start = 0;

      wait(done == 1);

      #1;

      $display("SPI COMMUNICATION RESULTS");
      $display("Master TX = %h", master_tx);
      $display("Slave RX  = %h", slave_rx);

      $display("Slave TX  = %h", slave_tx);
      $display("Master RX = %h", master_rx);

      if ((master_rx == slave_tx) && (slave_rx == master_tx)) begin
          $display("RESULT: PASS"); 
      end

      else begin
          $display("RESULT: FAIL"); 
      end

      #50;
      $finish; 
  end 
endmodule
