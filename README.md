<div align="center">

<h1>fpgatarget</h1>

<a href="https://github.com/OpenXiRang/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v2.0.0-4C6A92?style=flat-square"></a>
<img alt="kind" src="https://img.shields.io/badge/kind-target-5E81AC?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>Target-neutral FPGA TechABI provider and LUT/FF/BRAM/DSP PriceABI resource model.</sub>

</div>

<hr>

### Capabilities

`provides`: `tech.sram`, `tech.pad`, `tech.clk`, `tech.pwr`, `tech.phy`, `tech.flow`.

### PriceABI Calibration

- **Entries**: `120` measured modules (`price/fpgatarget.yaml`, `yosys synth_ecp5`, LUT4/FF/DP16KD/MULT18X18D).
- **Scope**: `oss-cad-suite 20260827` target-neutral FPGA resource model.

### Usage

```console
$ ran lint fpgatarget
$ ran test fpgatarget
$ ran build <target> --target fpgatarget
```

<hr>

### License

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).
