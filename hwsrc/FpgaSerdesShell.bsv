package FpgaSerdesShell;

import Vector::*;
import SerdesAbi::*;
import DfiAbi::*;
import TechAbi::*;

// FPGA hard-macro / I/O primitive shells implementing B11 PhyLinkABI sockets.
// Bind vendor primitives (ECP5 DCUA / Artix-7 GTPE2_CHANNEL / OSERDESE2+ISERDESE2)
// in board constraints or blackbox wrappers without touching upper PCS/MAC RTL.
module mkFpgaHardSerdesShell#(numeric type lanes, numeric type sw)(TechPhyGroupIfc#(lanes, sw))
  provisos(Add#(1, _a, TMul#(lanes, sw)));
  Reg#(Bool)                  txEnR <- mkReg(False);
  Reg#(Bool)                  rxEnR <- mkReg(False);
  Reg#(Bit#(3))               rateR <- mkReg(0);
  Reg#(Bit#(2))               pdR   <- mkReg(0);
  Reg#(Bit#(TMul#(lanes, sw))) bufR <- mkReg(0);

  method Action laneCtrl(Bool txEn, Bool rxEn, Bit#(3) rate, Bit#(2) pd);
    txEnR <= txEn;
    rxEnR <= rxEn;
    rateR <= rate;
    pdR   <= pd;
  endmethod
  method Action txSym(Bit#(TMul#(lanes, sw)) sym);
    bufR <= sym;
  endmethod
  method Bit#(TMul#(lanes, sw)) rxSym = bufR;
  method Bit#(lanes) cdrLock = (rxEnR && pdR == 0) ? ~0 : 0;
  method Bool pllLock = (txEnR || rxEnR) && (pdR != 2'b11);
endmodule

endpackage
