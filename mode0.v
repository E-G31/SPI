module spi_master #(
  parameter HALF_DIV = 5)(
  input clk,
  input rst,
  input start,
  input [7:0] tx_data,
  output reg [7:0] rx_data,
  input miso,
  output reg mosi,
  output reg sclk,
  output reg cs_n, 
  output reg busy,
  output reg done);

  localparam IDLE = 2'b00;
  localparam TRANSFER = 2'b01; 
  reg [1:0] state; 
  reg [7:0] tx_shift;
  reg [7:0] rx_shift; 
  reg [2:0] bit_count; 
  wire tick;
 
  spi_clock_divider #(.HALF_DIV(HALF_DIV)) divider (
      .clk(clk),
      .rst(rst),
      .enable(busy),
      .tick(tick));

  always @(posedge clk or posedge rst) begin

      if (rst) begin
          state <= IDLE; 
          tx_shift <= 0;
          rx_shift <= 0; 
          bit_count <= 0; 
          rx_data <= 0; 
          mosi <= 0;
          sclk <= 0;
          cs_n <= 1; 
          busy <= 0;
          done <= 0;
       end

      else begin
          done <= 0;

          case(state)

              IDLE: begin

                  sclk <= 0;
                  cs_n <= 1;
                  busy <= 0;

                  if (start) begin
                      tx_shift <= tx_data;
                      rx_shift <= 0;
                      bit_count <= 0;
                      mosi <= tx_data[7];
                      cs_n <= 0;
                      busy <= 1;
                      state <= TRANSFER;
                  end

              end

              TRANSFER: begin

                  if (tick) begin

                      if (sclk == 0) begin

                          // Rising edge: sample incoming MISO
                          sclk <= 1;

                          rx_shift <= {
                              rx_shift[6:0], miso
                          };

                          if (bit_count == 7) begin

                              rx_data <= {
                                  rx_shift[6:0], miso
                              };

                          end

                      end

                      else begin

                          // Falling edge: shift next MOSI bit
                          sclk <= 0;

                          if (bit_count == 7) begin

                              cs_n <= 1;
                              busy <= 0;
                              done <= 1;
                              state <= IDLE;

                          end

                          else begin

                              bit_count <= bit_count + 1;
                              tx_shift <= {
                                  tx_shift[6:0], 1'b0
                              };
                              mosi <= tx_shift[6];

                          end
                      end 
                  end 
              end

              default: begin
                  state <= IDLE;
              end

          endcase 
      end 
  end 
endmodule

//SLave
module spi_slave(
  input clk,
  input rst, 
  input cs_n,
  input sclk,
  input mosi, 
  input [7:0] tx_data, 
  output reg [7:0] rx_data,
  output miso);

  reg [7:0] rx_shift;
  reg [2:0] rx_bit_count;
  reg [3:0] tx_bit_count;

  // Transmit the MSB-first bit
assign miso = (tx_bit_count < 8) ? tx_data[7 - tx_bit_count] : 1'b0;

  // transmitted bits on falling edges
  always @(negedge sclk or posedge cs_n or posedge rst) begin

      if (rst) begin
          tx_bit_count <= 0;
      end

      else if (cs_n) begin
          tx_bit_count <= 0;
      end

      else begin
          if (tx_bit_count < 8)
              tx_bit_count <= tx_bit_count + 1;
      end 
  end

  // Receive MOSI data on rising SCLK edges
  always @(posedge sclk or posedge cs_n or posedge rst) begin

      if (rst) begin

          rx_shift <= 0;
          rx_bit_count <= 0;
          rx_data <= 0;

      end

      else if (cs_n) begin

          rx_shift <= 0;
          rx_bit_count <= 0;

      end

      else begin

          rx_shift <= {
            rx_shift[6:0], mosi};

          if (rx_bit_count == 7) begin

              rx_data <= {
                  rx_shift[6:0], mosi};

          end

          rx_bit_count <= rx_bit_count + 1;

      end 
  end 
endmodule
