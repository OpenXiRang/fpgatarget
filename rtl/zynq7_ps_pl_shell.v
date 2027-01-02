// Target-side Zynq-7000 (ALINX PI-ZN020-F1-1) PL clock/reset & PS7 fabric bridge shell.
`timescale 1ns/1ps

module zynq7_ps_pl_shell (
    input  wire       pl_clk_in,
    input  wire       ext_rst_n,
    input  wire       ps_fclk0,
    input  wire       ps_fclk_rst0_n,
    input  wire       use_ps_clk,
    output wire       sys_clk,
    output wire       sys_rst_n,
    output wire [3:0] status_leds
);
    wire pl_clk_buf;
    wire ps_clk_buf;

    BUFG u_bufg_pl (.I(pl_clk_in), .O(pl_clk_buf));
    BUFG u_bufg_ps (.I(ps_fclk0),  .O(ps_clk_buf));

    BUFGMUX #(
        .CLK_SEL_TYPE ("SYNC")
    ) u_clk_mux (
        .I0 (pl_clk_buf),
        .I1 (ps_clk_buf),
        .S  (use_ps_clk),
        .O  (sys_clk)
    );

    wire comb_rst_n = ext_rst_n & (use_ps_clk ? ps_fclk_rst0_n : 1'b1);
    reg [3:0] rst_pipe = 4'b0000;
    reg [23:0] hb_cnt  = 24'd0;

    always @(posedge sys_clk or negedge comb_rst_n) begin
        if (!comb_rst_n) begin
            rst_pipe <= 4'b0000;
            hb_cnt   <= 24'd0;
        end else begin
            rst_pipe <= {rst_pipe[2:0], 1'b1};
            hb_cnt   <= hb_cnt + 24'd1;
        end
    end

    assign sys_rst_n   = rst_pipe[3];
    assign status_leds = {hb_cnt[23], rst_pipe[3], use_ps_clk, ext_rst_n};
endmodule
