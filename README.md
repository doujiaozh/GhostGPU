# GhostGPU

![GhostGPU banner](docs/assets/banner.svg)

[![CI](https://github.com/doujiaozh/GhostGPU/actions/workflows/ci.yml/badge.svg)](https://github.com/doujiaozh/GhostGPU/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-Apache--2.0-green.svg)](LICENSE)
[![Regression](https://img.shields.io/badge/regression-PASS%20%2F%20PIX%2013-brightgreen.svg)](scripts/regress.py)
[![VCD](https://img.shields.io/badge/waveform-VCD-blue.svg)](scripts/regress.py)



一个纯 RTL 手搓的极简虚拟 GPU。

## 架构

- 纯 Verilog 实现，无第三方 GPU 源码。
- 包含 8x8 矩阵乘法加速（64 个并发 MAC）与 8x8 三角形光栅化。
- 显存模型：512x32。

## 资源占用

- 仿真环境：Icarus Verilog v12
- 峰值内存：随宿主环境变化，Win7 PowerShell 2.0 本机实测约 73.8 MB；早期记录为 101.8 MB。

## 验证结果

矩阵乘法（节选）：

    C0 335 452 231 439 348 283 426 322

三角形光栅化（节选）：

    .#####..
    ..###...
    PIX 13

## 本地运行

### Windows

需要 Icarus Verilog v12 的 `iverilog.exe` 和 `vvp.exe`。脚本按以下顺序查找：

1. 环境变量 `IVERILOG_BIN`
2. `tools\iverilog\bin`
3. `D:\iverilog\bin`
4. `PATH` 中的 `iverilog.exe`

执行：

    run.cmd

兼容 Windows 7 自带的 PowerShell 2.0。

### Linux/macOS

安装 `iverilog` 后执行：

    python3 scripts/gen_data.py
    mkdir -p build
    iverilog -g2012 -o build/sim.vvp rtl/*.v tb/t.v
    vvp build/sim.vvp

预期输出包含 `PASS` 和 `PIX 13`。

## CI

GitHub Actions 会在 Ubuntu 上安装 Icarus Verilog，生成测试数据并运行仿真。

## 许可证

Apache-2.0


## 波形与回归

运行回归并导出 VCD 波形：

    regress.cmd --vcd --json build/regression.json

在 Linux/macOS：

    python3 scripts/regress.py --vcd --json build/regression.json

输出：

- 检查 `PASS`、`PIX 13`、矩阵 `C0` 行
- 生成 `build/wave.vcd`
- 写入 `build/regression.json`，包含 stdout SHA-256 与波形文件信息

不加 `--vcd` 时只跑回归，不生成波形：

    regress.cmd


**视频演示**：[B站：纯 Verilog 手搓虚拟 GPU](https://www.bilibili.com/video/BV1htUzzTEZZ/)

## 回归与波形证据

![GhostGPU regression proof](docs/assets/ghostgpu-regression.png)

运行回归并生成 VCD：

```cmd
regress.cmd --vcd --json build\regression.json
```

预期输出：`PASS`、`PIX 13`，`build\regression.json` 中 `checks` 全为 `true`。

## Z Universe

- [Z-OS](https://github.com/doujiaozh/Z-OS) — from-scratch x86_64 64-bit OS
- [Z-Lang](https://github.com/doujiaozh/Z-Lang) — self-hosting compiler
- [GhostGPU](https://github.com/doujiaozh/GhostGPU) — pure Verilog RTL GPU
- [RISC-V-Emu](https://github.com/doujiaozh/RISC-V-Emu) — RV32 interpreter + JIT emulator
- [gpu-portability-kit](https://github.com/doujiaozh/gpu-portability-kit) — GPU portability scanner with SARIF
- [win-disk-reclaim](https://github.com/doujiaozh/win-disk-reclaim) — whitelist disk scanner

