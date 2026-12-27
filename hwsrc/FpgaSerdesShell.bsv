package FpgaSerdesShell;

import Vector::*;
import SerdesAbi::*;
import DfiAbi::*;
import TechAbi::*;

// FPGA hard-macro / I/O primitive shells implementing B11 PhyLinkABI sockets.
// Bind vendor primitives (ECP5 DCUA / Artix-7 GTPE2_CHANNEL / OSERDESE2+ISERDESE2)
// in board constraints or blackbox wrappers without touching upper PCS/MAC RTL.
module mkFpgaHardSerdesShell(TechPhyGroupIfc#(lanes, sw))
  provisos(Add#(1, _a, TMul#(lanes, sw)));
  Reg#(Bool)                   txEnR <- mkReg(False);
  Reg#(Bool)                   rxEnR <- mkReg(False);
  Reg#(Bit#(3))                rateR <- mkReg(0);
  Reg#(Bit#(2))                pdR   <- mkReg(0);
  Reg#(Bit#(TMul#(lanes, sw))) bufR  <- mkReg(0);
  Wire#(Bool)                   wCtrlV <- mkDWire(False);
  Wire#(Bool)                   wTxEn  <- mkDWire(False);
  Wire#(Bool)                   wRxEn  <- mkDWire(False);
  Wire#(Bit#(3))                wRate  <- mkDWire(0);
  Wire#(Bit#(2))                wPd    <- mkDWire(0);
  Wire#(Bool)                   wSymV  <- mkDWire(False);
  Wire#(Bit#(TMul#(lanes, sw))) wSym   <- mkDWire(0);

  rule grp_step;
    if (wCtrlV) begin
      txEnR <= wTxEn;
      rxEnR <= wRxEn;
      rateR <= wRate;
      pdR   <= wPd;
    end
    if (wSymV) bufR <= wSym;
  endrule

  method Action laneCtrl(Bool txEn, Bool rxEn, Bit#(3) rate, Bit#(2) pd);
    wCtrlV <= True;
    wTxEn  <= txEn;
    wRxEn  <= rxEn;
    wRate  <= rate;
    wPd    <= pd;
  endmethod
  method Action txSym(Bit#(TMul#(lanes, sw)) sym);
    wSymV <= True;
    wSym  <= sym;
  endmethod
  method Bit#(TMul#(lanes, sw)) rxSym = bufR;
  method Bit#(lanes) cdrLock = (rxEnR && pdR == 0) ? ~0 : 0;
  method Bool pllLock = (txEnR || rxEnR) && (pdR != 2'b11);
endmodule

// Wave 7 (BP38): Fine-grained SerDes leaf sockets mapped to FPGA MMCM/IDELAY/IOBUFDS.
module mkFpgaSerdesPi(TechPiIfc#(lanes, pi_bits))
  provisos(Add#(1, _a, TMul#(lanes, pi_bits)));
  Reg#(Bit#(TMul#(lanes, pi_bits))) codeR <- mkReg(0);
  Reg#(UInt#(4))                    lockR <- mkReg(0);
  Wire#(Bit#(TMul#(lanes, pi_bits))) wCode <- mkDWire(0);
  Wire#(Bool)                        wEn   <- mkDWire(False);

  rule pi_step;
    if (wEn) begin
      codeR <= wCode;
      if (lockR < 4'd4) lockR <= lockR + 4'd1;
    end else begin
      lockR <= 4'd0;
    end
  endrule

  method Action setPhaseCode(Bit#(TMul#(lanes, pi_bits)) code, Bool en);
    wCode <= code;
    wEn   <= en;
  endmethod
  method Bool piLocked = (lockR >= 4'd4);
endmodule

module mkFpgaSerdesFrontEnd(TechFrontEndIfc#(lanes, adc_bits, sst_segs))
  provisos(Add#(1, _a, TMul#(lanes, adc_bits)), Add#(1, _b, TMul#(lanes, sst_segs)),
           Add#(1, _c, TMul#(lanes, 6)), Add#(TMul#(lanes, adc_bits), _d, TAdd#(64, TMul#(lanes, sst_segs))));
  Reg#(Bit#(TMul#(lanes, sst_segs))) segR  <- mkReg(0);
  Reg#(Bit#(TMul#(lanes, 6)))        vrefR <- mkReg(0);
  Reg#(Bit#(TMul#(lanes, adc_bits))) rxR   <- mkReg(0);
  Wire#(Bool)                        wSstV <- mkDWire(False);
  Wire#(Bit#(TMul#(lanes, sst_segs))) wSeg <- mkDWire(0);
  Wire#(Bool)                        wIdle <- mkDWire(True);
  Wire#(Bool)                        wVrV  <- mkDWire(False);
  Wire#(Bit#(TMul#(lanes, 6)))       wVr   <- mkDWire(0);

  rule fe_step;
    if (wSstV) begin
      segR <= wSeg;
      rxR  <= wIdle ? 0 : truncate({64'b0, wSeg});
    end
    if (wVrV) vrefR <= wVr;
  endrule

  method Action driveTxSst(Bit#(TMul#(lanes, sst_segs)) segTherm, Bool elecIdle);
    wSstV <= True;
    wSeg  <= segTherm;
    wIdle <= elecIdle;
  endmethod
  method Action setVrefOffset(Bit#(TMul#(lanes, 6)) signedOffset);
    wVrV <= True;
    wVr  <= signedOffset;
  endmethod
  method Bit#(TMul#(lanes, adc_bits)) rxSample = rxR;
endmodule

module mkFpgaSerdesDiffIo(TechDiffIoIfc#(lanes))
  provisos(Add#(1, _a, lanes));
  Reg#(Bool) txEnR   <- mkReg(False);
  Reg#(Bool) term50R <- mkReg(False);
  Reg#(Bool) cmEnR   <- mkReg(False);
  Wire#(Bool) wV     <- mkDWire(False);
  Wire#(Bool) wTx    <- mkDWire(False);
  Wire#(Bool) wT50   <- mkDWire(False);
  Wire#(Bool) wCm    <- mkDWire(False);

  rule dio_step;
    if (wV) begin
      txEnR   <= wTx;
      term50R <= wT50;
      cmEnR   <= wCm;
    end
  endrule

  method Action ioCtrl(Bool txDiffEn, Bool term50En, Bool cmEn);
    wV   <= True;
    wTx  <= txDiffEn;
    wT50 <= term50En;
    wCm  <= cmEn;
  endmethod
  method Bit#(lanes) losDetect = (txEnR && term50R && cmEnR) ? 0 : ~0;
endmodule

// Source-synchronous DDR shell matching ODDRX2F/IDDRX2F & OSERDESE2/ISERDESE2.
module mkFpgaSourceSyncDdrShell(SourceSyncDdrIfc#(lanes, dw))
  provisos(Add#(1, _a, lanes), Add#(1, _b, dw));
  Reg#(Bit#(dw))    flitR <- mkReg(0);
  Reg#(Bool)        valR  <- mkReg(False);
  Reg#(Bit#(lanes)) maskR <- mkReg(~0);
  Wire#(Bit#(dw))    wFlit <- mkDWire(0);
  Wire#(Bool)        wVal  <- mkDWire(False);
  Wire#(Bit#(lanes)) wMask <- mkDWire(~0);

  rule ssd_step;
    flitR <= wFlit;
    valR  <= wVal;
    maskR <= (wMask == 0) ? 1 : wMask;
  endrule

  method Action tx_flit(Bit#(dw) d);
    wFlit <= d;
  endmethod
  method Action tx_valid(Bool v);
    wVal <= v;
  endmethod
  method Bool        tx_ready = (maskR != 0);
  method Bit#(dw)    rx_flit  = flitR;
  method Bool        rx_valid = valR;
  method Action credit_ret(Bool c);
    noAction;
  endmethod
  method Action lane_mask(Bit#(lanes) m);
    wMask <= m;
  endmethod
endmodule

endpackage
