// Lattice ECP5 hard SERDES (DCUA) + source-synchronous DDR (ODDRX2F/IDDRX2F) shell.
// Uses official Lattice ECP5 cell port names matching Yosys ecp5/cells_bb.v.
module ecp5_serdes_shell (
  input  wire       sclk,
  input  wire       eclk,
  input  wire       rst,
  input  wire       tx_en,
  input  wire       rx_en,
  input  wire       tx_d0,
  output wire       rx_d0,
  output wire       pll_lock,
  output wire       cdr_lock,
  input  wire       ddr_tx_rise,
  input  wire       ddr_tx_fall,
  output wire       ddr_tx_pin,
  input  wire       ddr_rx_pin,
  output wire       ddr_rx_rise,
  output wire       ddr_rx_fall
);
  wire tx_lol;
  wire rx_lol;

  DCUA u_dcua (
    .D_REFCLKI      (sclk),
    .CH0_RX_REFCLK  (sclk),
    .CH0_FF_TXI_CLK (sclk),
    .CH0_FF_RXI_CLK (sclk),
    .CH0_FFC_TXPWDNB(tx_en),
    .CH0_FFC_RXPWDNB(rx_en),
    .CH0_FF_TX_D_0  (tx_d0),
    .CH0_FF_RX_D_0  (rx_d0),
    .D_FFS_PLOL     (tx_lol),
    .CH0_FFS_RLOL   (rx_lol)
  );

  ODDRX2F u_oddr (
    .SCLK (sclk),
    .ECLK (eclk),
    .RST  (rst),
    .D0   (ddr_tx_rise),
    .D1   (ddr_tx_fall),
    .D2   (ddr_tx_rise),
    .D3   (ddr_tx_fall),
    .Q    (ddr_tx_pin)
  );

  IDDRX2F u_iddr (
    .SCLK    (sclk),
    .ECLK    (eclk),
    .RST     (rst),
    .ALIGNWD (1'b0),
    .D       (ddr_rx_pin),
    .Q0      (ddr_rx_rise),
    .Q1      (ddr_rx_fall)
  );

  assign pll_lock = ~tx_lol;
  assign cdr_lock = ~rx_lol;
endmodule
