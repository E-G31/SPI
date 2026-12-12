module spi_clock_divider #(parameter HALF_DIV = 5)(
  input clk,
  input rst,
  input enable,
  output reg tick);

  reg [31:0] count;

  always @(posedge clk or posedge rst) begin

      if (rst) begin
          count <= 0;
          tick <= 0;
      end

      else if (!enable) begin
          count <= 0;
          tick <= 0;
      end

      else begin

          if (count == HALF_DIV - 1) begin
              count <= 0;
              tick <= 1;
          end

          else begin
              count <= count + 1;
              tick <= 0;
          end 
      end
  end 
endmodule
