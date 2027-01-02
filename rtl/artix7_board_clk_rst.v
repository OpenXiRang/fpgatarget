// Target-side Artix-7 (ALINX AX7203) differential 200 MHz clock & sync-reset shell.
`timescale 1ns/1ps

module artix7_board_clk_rst #(
    parameter real CLKIN1_PERIOD = 5.000,
    parameter real CLKFBOUT_MULT_F = 5.000,
    parameter real CLKOUT0_DIVIDE_F = 10.000
) (
    input  wire sys_clk_p,
    input  wire sys_clk_n,
    input  wire ext_rst_n,
    output wire clk_out,
    output wire rst_out_n,
    output wire mmcm_locked
);
    wire clk_in_ibuf;
    wire clk_fb;
    wire clk_fb_buf;
    wire clk_out_raw;

    IBUFDS u_ibufds (
        .I  (sys_clk_p),
        .IB (sys_clk_n),
        .O  (clk_in_ibuf)
    );

    MMCME2_ADV #(
        .BANDWIDTH          ("OPTIMIZED"),
        .CLKIN1_PERIOD      (CLKIN1_PERIOD),
        .DIVCLK_DIVIDE      (1),
        .CLKFBOUT_MULT_F    (CLKFBOUT_MULT_F),
        .CLKOUT0_DIVIDE_F   (CLKOUT0_DIVIDE_F)
    ) u_mmcm (
        .CLKIN1   (clk_in_ibuf),
        .CLKIN2   (1'b0),
        .CLKINSEL (1'b1),
        .CLKFBIN  (clk_fb_buf),
        .CLKFBOUT (clk_fb),
        .CLKOUT0  (clk_out_raw),
        .LOCKED   (mmcm_locked),
        .PWRDWN   (1'b0),
        .RST      (~ext_rst_n),
        .DADDR    (7'd0),
        .DCLK     (1'b0),
        .DEN      (1'b0),
        .DI       (16'd0),
        .DWE      (1'b0),
        .PSCLK    (1'b0),
        .PSEN     (1'b0),
        .PSINCDEC (1'b0)
    );

    BUFG u_bufg_fb  (.I(clk_fb),      .O(clk_fb_buf));
    BUFG u_bufg_out (.I(clk_out_raw), .O(clk_out));

    reg [3:0] rst_sync = 4'b0000;
    always @(posedge clk_out or negedge ext_rst_n) begin
        if (!ext_rst_n) begin
            rst_sync <= 4'b0000;
        end else begin
            rst_sync <= {rst_sync[2:0], mmcm_locked};
        end
    end

    assign rst_out_n = rst_sync[3];
endmodule
