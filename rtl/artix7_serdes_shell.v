// Xilinx Artix-7 hard transceiver (GTPE2_CHANNEL) + source-synchronous DDR (OSERDESE2/ISERDESE2) shell.
// Uses official Xilinx 7-Series cell port names matching Yosys xilinx/cells_xtra.v.
module artix7_serdes_shell (
  input  wire        refclk,
  input  wire        clk,
  input  wire        clkdiv,
  input  wire        rst,
  input  wire [63:0] tx_data,
  output wire [63:0] rx_data,
  output wire        tx_ready,
  output wire        rx_ready,
  input  wire        ddr_tx_rise,
  input  wire        ddr_tx_fall,
  output wire        ddr_tx_pin,
  input  wire        ddr_rx_pin,
  output wire        ddr_rx_rise,
  output wire        ddr_rx_fall
);
  GTPE2_CHANNEL u_gtp (
    .PLL0REFCLK  (refclk),
    .TXUSRCLK    (clkdiv),
    .TXUSRCLK2   (clkdiv),
    .RXUSRCLK    (clkdiv),
    .RXUSRCLK2   (clkdiv),
    .GTTXRESET   (rst),
    .GTRXRESET   (rst),
    .TXDATA      (tx_data),
    .RXDATA      (rx_data),
    .TXRESETDONE (tx_ready),
    .RXRESETDONE (rx_ready)
  );

  OSERDESE2 #(
    .DATA_RATE_OQ("DDR"),
    .DATA_WIDTH(4)
  ) u_oserdes (
    .CLK    (clk),
    .CLKDIV (clkdiv),
    .RST    (rst),
    .OCE    (1'b1),
    .D1     (ddr_tx_rise),
    .D2     (ddr_tx_fall),
    .D3     (ddr_tx_rise),
    .D4     (ddr_tx_fall),
    .OQ     (ddr_tx_pin)
  );

  ISERDESE2 #(
    .DATA_RATE("DDR"),
    .DATA_WIDTH(4)
  ) u_iserdes (
    .CLK    (clk),
    .CLKB   (~clk),
    .CLKDIV (clkdiv),
    .RST    (rst),
    .CE1    (1'b1),
    .D      (ddr_rx_pin),
    .Q1     (ddr_rx_rise),
    .Q2     (ddr_rx_fall)
  );
endmodule
