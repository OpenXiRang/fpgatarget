<div align="center">

<h1>fpgatarget</h1>

<a href="https://github.com/OpenXiRang/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v2.0.0-4C6A92?style=flat-square"></a>
<img alt="kind" src="https://img.shields.io/badge/kind-target-5E81AC?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>Target-neutral FPGA TechABI provider, multi-board BGA profiles, and ECP5 / Xilinx xc7 PriceABI resource models.</sub>

</div>

<hr>

### Capabilities

`provides`: `tech.sram`, `tech.pad`, `tech.clk`, `tech.pwr`, `tech.phy`, `tech.phy.oversample`, `tech.phy.lvds_io`, `tech.phy.hard_serdes`, `tech.phy.ddr_dfi`, `tech.flow`.

### PriceABI Calibration

- **ECP5 LUT4 (`price/fpgatarget.yaml`)**: `122` measured modules (`yosys synth_ecp5`, LUT4/FF/DP16KD/MULT18X18D).
- **Xilinx 7-Series LUT6 (`price/xc7.yaml`)**: `122` measured modules (`yosys synth_xilinx -family xc7`, LUT6/FD/RAMB36E1/DSP48E1).

### Declarative Board Profiles & Target Shells

- `boards/ecp5_85f.yaml`: Lattice `LFE5U-85F-6BG381C` (`83,640` LUT4, open-source `yosys + nextpnr-ecp5`).
- `boards/alinx_pi_zn020.yaml`: ALINX `PI-ZN020-F1-1` (`xc7z020clg400-1`, `53,200` LUT6, `50 MHz` PL clock `U18`, `256 MB` DDR3 PS7).
- `boards/alinx_ax7203.yaml`: ALINX `AX7203` (`xc7a200tfbg484-2`, `134,600` LUT6, `200 MHz` differential `R4/T4` `DIFF_SSTL15`, `PCIe Gen2 x4`).
- `rtl/`: `ecp5_serdes_shell.v`, `artix7_serdes_shell.v`, `artix7_board_clk_rst.v` (`IBUFDS`/`MMCME2_ADV`/`BUFG`), `zynq7_ps_pl_shell.v` (`BUFG`/`BUFGMUX`).

### Usage

```console
$ ran lint fpgatarget
$ ran test fpgatarget
$ ran export <top> -f xdc
$ ran tui <top> --board boards/alinx_ax7203.yaml
```

<hr>

### License

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).
