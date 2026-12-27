package FpgaTechTb;

import RegIf::*;
import Pad::*;
import SerdesAbi::*;
import TechAbi::*;
import FpgaTech::*;
import FpgaSerdesShell::*;

(* synthesize *)
module mkFpgaTechTb(Empty);
  TechSramIfc#(8, 32)       sram <- mkFpgaSram(16);
  TechPadIfc#(4)            pad  <- mkFpgaPad;
  TechClkIfc                clk  <- mkFpgaClk(2);
  TechPwrIfc                pwr  <- mkFpgaPwr;
  TechPhyIfc                phy  <- mkFpgaPhy;
  TechPhyGroupIfc#(2, 10)   grp  <- mkFpgaHardSerdesShell;
  TechPiIfc#(2, 6)          spi  <- mkFpgaSerdesPi;
  TechFrontEndIfc#(2, 4, 4) sfe  <- mkFpgaSerdesFrontEnd;
  TechDiffIoIfc#(2)         sio  <- mkFpgaSerdesDiffIo;
  SourceSyncDdrIfc#(4, 16)  ssd  <- mkFpgaSourceSyncDdrShell;

  Reg#(Bit#(4)) st <- mkReg(0);

  rule drive;
    PadCtl#(4) pctl = (interface PadCtl;
      method Bit#(4) ie      = 4'hF;
      method Bit#(4) oe      = 4'h3;
      method Bit#(4) od      = 0;
      method Bit#(4) pu      = 4'h4;
      method Bit#(4) pd      = 0;
      method Bit#(4) schmitt = 0;
      method Bit#(8) ds      = 0;
      method Bit#(4) analog  = 0;
    endinterface);
    pad.drive(pctl, 4'h5);
    clk.setDiv(4, False);
    pwr.ctrl(True, False, False);
    phy.laneCtrl(True, True, 0);
    grp.laneCtrl(True, True, 3'd2, 2'b00);
    grp.txSym({10'h0FA, 10'h305});
    spi.setPhaseCode(12'h2A5, True);
    sfe.driveTxSst(8'hAA, False);
    sfe.setVrefOffset(12'h004);
    sio.ioCtrl(True, True, True);
    ssd.tx_flit(16'hA55A);
    ssd.tx_valid(True);
    ssd.credit_ret(True);
    ssd.lane_mask(4'h0);

    if (st == 0)
      sram.req(True, TechSramReq { addr: 8'h03, write: True, wdata: 32'hCAFE_5A5A, wstrb: 4'hF });
    else if (st == 1)
      sram.req(True, TechSramReq { addr: 8'h03, write: False, wdata: 0, wstrb: 0 });
    else
      sram.req(False, unpack(0));
  endrule

  rule step;
    if (st == 2) begin
      if (!sram.rvalid || sram.rdata != 32'hCAFE_5A5A) begin
        $display("FAIL Fpga Sram mismatch rdata=%h", sram.rdata);
        $finish(1);
      end
      if (pad.padIn != 4'h5 || !clk.locked || clk.curDiv != 4 || !pwr.pwrAck || !phy.linkUp) begin
        $display("FAIL Fpga Pad/Clk/Pwr/Phy check");
        $finish(1);
      end
    end
    if (st == 5) begin
      if (!grp.pllLock || grp.cdrLock != 2'b11 || grp.rxSym != {10'h0FA, 10'h305}) begin
        $display("FAIL FpgaHardSerdesShell");
        $finish(1);
      end
      if (!spi.piLocked || sfe.rxSample != 8'hAA || sio.losDetect != 2'b00) begin
        $display("FAIL Fpga SerDes leaves pi=%b rx=%h los=%b", spi.piLocked, sfe.rxSample, sio.losDetect);
        $finish(1);
      end
      if (!ssd.tx_ready || !ssd.rx_valid || ssd.rx_flit != 16'hA55A) begin
        $display("FAIL FpgaSourceSyncDdrShell");
        $finish(1);
      end
      $display("PASS FpgaTechTb: TechAbi + HardSerdes + Leaves + SourceSyncDDR verified");
      $finish(0);
    end
    st <= st + 1;
  endrule
endmodule

endpackage
