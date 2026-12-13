# RCOM - ROCm PyTorch for gfx1030 on Windows

A UV-managed Python project for running PyTorch with AMD ROCm on Windows, specifically optimized for **RX 6800/6900 (gfx1030)** GPUs.

## ✅ Tested & Working on Windows

| GPU | Nightly Env | Official Env |
|-----|-------------|--------------|
| **RX 6800** | ✅ Working | ❌ Not detected |
| **RX 6800 XT** | ✅ Working | ❌ Not detected |
| **RX 6900 XT** | ✅ Should work | ❌ Not detected |
| **RX 6600/6600 XT** | ✅ Should work | ❌ Not detected |

> **Recommendation for RX 6000 series**: Use the **Nightly** environment. The official AMD wheels do not detect gfx1030 GPUs on Windows.

## Quick Start

```powershell
# 1. Setup nightly environment (recommended for RX 6800/6900)
.\scripts\setup-nightly.bat

# 2. Test GPU detection
.\scripts\run-test.bat nightly

# 3. Activate and use
.\activate.bat
python -c "import torch; print(torch.cuda.get_device_name(0))"
# Output: AMD Radeon RX 6800
```

---

## Table of Contents

- [Tested GPUs](#tested--working-on-windows)
- [Overview](#overview)
- [Supported GPUs](#supported-gpus)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Testing](#testing)
- [Project Structure](#project-structure)
- [Environment Variables](#environment-variables)
- [Troubleshooting](#troubleshooting)
- [References](#references)

---

## Overview

This project provides two PyTorch environments for AMD GPUs on Windows:

| Environment | ROCm Version | PyTorch Version | Target GPUs | Windows Status |
|-------------|--------------|-----------------|-------------|----------------|
| **Nightly** | 7.12 | 2.10.0 | gfx103x (RX 6800/6900/6600) | ✅ **Working** |
| **Official** | 7.2 | 2.9.1 | gfx1100/gfx1101 (RX 7000) | ⚠️ RX 6000 not detected |

### Why Two Environments?

AMD's **official** PyTorch wheels for Windows only support RDNA3 (RX 7000) and RDNA4 (RX 9000) GPUs. The RX 6000 series (RDNA2, gfx1030) is supported by the HIP SDK but NOT by the official PyTorch wheels.

This project offers two approaches:

1. **Nightly gfx103x** ✅ **RECOMMENDED**: Uses AMD's semi-official nightly builds specifically compiled for gfx103x GPUs. **Tested and working on RX 6800.**

2. **Official + HSA Override** ❌: Uses the official wheels with `HSA_OVERRIDE_GFX_VERSION=10.3.0`. **Does not work on RX 6800 - GPU not detected.**

---

## Supported GPUs

### Official Environment (ROCm 7.2)
| GPU | Architecture | Support |
|-----|--------------|---------|
| RX 7900 XTX | gfx1100 | ✅ Official |
| RX 7900 XT | gfx1100 | ✅ Official |
| RX 7800 XT | gfx1101 | ✅ Official |
| RX 7700 XT | gfx1101 | ✅ Official |
| RX 9070 / 9070 XT | gfx1200/1201 | ✅ Official |
| **RX 6800 / 6800 XT** | gfx1030 | ⚠️ Requires HSA override |
| **RX 6900 XT** | gfx1030 | ⚠️ Requires HSA override |

### Nightly Environment (ROCm 7.12)
| GPU | Architecture | Support |
|-----|--------------|---------|
| **RX 6800 / 6800 XT** | gfx1030 | ✅ |
| **RX 6900 XT** | gfx1030 | ✅ |
| RX 6800M | gfx1031 | ✅ |
| RX 6600 / 6600 XT | gfx1032 | ✅ |
| RX 6600M | gfx1032 | ✅ |

---

## Prerequisites

### Required Software

1. **UV Package Manager** (will auto-install Python 3.12)
   ```powershell
   pip install uv
   # OR
   pipx install uv
   # OR
   winget install --id=astral-sh.uv -e
   ```
   - UV automatically downloads and manages Python 3.12
   - No manual Python installation needed!
   - After installing uv, **close and reopen your terminal**. Otherwise `setup-nightly.bat` stops with "UV is not installed or not in PATH".

2. **AMD HIP SDK** (optional for the nightly environment)
   - Not needed for the nightly environment: its pip packages ship their own ROCm runtime. Tested on an RX 6800 XT with no HIP SDK installed.
   - Download: https://rocm.docs.amd.com/projects/install-on-windows/en/latest/

3. **AMD Graphics Driver**
   - Minimum: Version 26.1.1
   - Download: https://www.amd.com/en/resources/support-articles/release-notes/RN-RAD-WIN-26-1-1.html

### Optional Software

- **Python 3.12** (if you want system-wide installation): https://www.python.org/ftp/python/3.12.10/python-3.12.10-amd64.exe
- **Git** (for cloning): https://git-scm.com/download/win
- **Visual C++ Redistributable**: https://aka.ms/vs/17/release/vc_redist.x64.exe
- **Visual Studio Build Tools** (for compiling extensions): https://aka.ms/vs/17/release/vs_BuildTools.exe

---

## Quick Start

```powershell
# 1. Setup the nightly environment (WORKS for RX 6800)
.\scripts\setup-nightly.bat

# 2. Test GPU detection
.\scripts\run-test.bat nightly

# 3. Activate and use
.\activate.bat
python -c "import torch; print(torch.cuda.get_device_name(0))"
# Output: AMD Radeon RX 6800
```

---

## Installation

### Option A: Nightly Environment ✅ WORKS for RX 6000 Series

```powershell
.\scripts\setup-nightly.bat
```

This will:
1. Create `.venv-nightly` with Python 3.12 (UV auto-downloads if needed)
2. Install ROCm 7.12 SDK for gfx103x
3. Install PyTorch 2.10.0 built specifically for gfx103x
4. Install triton-windows and other dependencies

**Tested on**: RX 6800 - ✅ GPU detected and working

### Option B: Official Environment ❌ Does NOT Work for RX 6000

```powershell
.\scripts\setup-official.bat
```

**Status**: ❌ **GPU not detected on RX 6800** even with HSA_OVERRIDE_GFX_VERSION

The official AMD wheels (ROCm 7.2) only support gfx1100/gfx1101 (RX 7000 series) and gfx120x (RX 9000 series) on Windows. RX 6000 series users should use the nightly environment.

---

## Testing

### Test Nightly Environment (Recommended)

```powershell
.\scripts\run-test.bat nightly
```

### Expected Output (RX 6800)

```
============================================================
  RCOM GPU Detection Test
============================================================

--- System Information ---

  OS: Windows 11
  Python: 3.12.9
  Architecture: AMD64

--- GPU Detection ---

  CUDA Available: True
  ROCm/HIP Version: 7.2.0
  Device Count: 1
  Device Name: AMD Radeon RX 6800

  [SUCCESS] GPU detected!

--- Tensor Operations Test ---

  [OK] Success! Result shape: (1000, 1000), dtype: float32

--- Memory Test ---

  [OK] Total GPU Memory: 16368 MB

============================================================
  All Tests Passed!
============================================================
```

---

## Project Structure

```
RCOM/
├── pyproject.toml              # UV project configuration
├── .python-version             # Python version pin (3.12)
├── README.md                   # This file
├── activate.bat                # Quick activation script
├── quick-start.bat             # Setup both environments
│
├── envs/
│   ├── official/
│   │   └── requirements.txt    # Official ROCm 7.2 wheel URLs
│   └── nightly/
│       └── requirements.txt    # Nightly gfx103x wheel URLs
│
├── scripts/
│   ├── setup-official.bat      # Setup official environment
│   ├── setup-nightly.bat       # Setup nightly environment
│   ├── run-test.bat            # Test runner for both envs
│   └── test-gpu.py             # GPU detection test script
│
├── .venv-official/             # Official environment (created by setup)
└── .venv-nightly/              # Nightly environment (created by setup)
```

---

## Environment Variables

### HSA_OVERRIDE_GFX_VERSION

Overrides GPU architecture detection. Required for RX 6000 series with official wheels.

| GPU Series | Value | Architecture |
|------------|-------|--------------|
| RX 6800/6800 XT/6900 XT | `10.3.0` | gfx1030 |
| RX 6600/6600 XT | `10.3.2` | gfx1032 |
| RX 7900 XTX/XT | `11.0.0` | gfx1100 |
| RX 7800 XT | `11.0.1` | gfx1101 |
| RX 7700 XT | `11.0.1` | gfx1101 |

#### Setting in CMD
```batch
set HSA_OVERRIDE_GFX_VERSION=10.3.0
python your_script.py
```

#### Setting in PowerShell
```powershell
$env:HSA_OVERRIDE_GFX_VERSION = "10.3.0"
python your_script.py
```

### Other Useful Variables

```batch
# ROCm debug logging
set MIOPEN_LOG_LEVEL=5
set MIOPEN_FIND_MODE=5

# Triton cache directory
set TRITON_CACHE_DIR=C:\path\to\cache
```
---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| "UV is not installed or not in PATH" right after installing uv | Close the terminal window and open a new one. |
| `$env:NAME = "x"` fails after `.\activate.bat` | `activate.bat` opens a cmd-style prompt. Use `set NAME=x` there. |
| The activation banner shows the wrong GPU or Python version | The banner is fixed text. Check the real values with `python -c "import torch; print(torch.cuda.get_device_name(0))"` and `python --version`. |
| `torch.version.hip` says `7.2.0` in the ROCm 7.12 environment | Cosmetic. The GPU still works. |
| Two GPUs show up (`Device Count: 2`) | A Ryzen CPU's integrated graphics is the second device (for example gfx1036). Use `set HIP_VISIBLE_DEVICES=0` to keep work on the discrete card. |
| Warning: `Torch was not compiled with memory efficient attention` | Expected on gfx103x. Attention uses the slower math fallback. |
| Audio models stall for 3-4 s on every new input length | MIOpen searches for a kernel for each new Conv1d shape. Set `torch.backends.cudnn.enabled = False` before loading the model. |
| A package install replaced the ROCm PyTorch with a CPU build | Some packages pin their own `torch`. Install them with `--no-deps` after their other dependencies, then check that `torch.__version__` contains `+rocm`. |

---

## References

### Official Documentation
- [AMD ROCm Documentation](https://rocm.docs.amd.com/)
- [HIP SDK for Windows](https://rocm.docs.amd.com/projects/install-on-windows/en/latest/)
- [PyTorch ROCm Installation](https://rocm.docs.amd.com/projects/radeon-ryzen/en/latest/docs/install/installrad/windows/install-pytorch.html)
- [System Requirements](https://rocm.docs.amd.com/projects/install-on-windows/en/latest/reference/system-requirements.html)

### Community Resources
- [ComfyUI-Zluda gfx103x Guide](https://github.com/patientx/ComfyUI-Zluda/issues/431)
- [rocm-windows-rdna2](https://github.com/Trooper-code/rocm-windows-rdna2): RX 6800 XT test report, using this environment's ROCm runtime for native apps like llama.cpp, and ROCm vs Vulkan benchmarks
- [ROCm GitHub](https://github.com/ROCm/ROCm)
- [r/ROCm on Reddit](https://www.reddit.com/r/ROCm/)

### Wheel Sources
- **Official ROCm 7.2**: https://repo.radeon.com/rocm/windows/rocm-rel-7.2/
- **Nightly gfx103x**: https://rocm.nightlies.amd.com/v2-staging/gfx103X-dgpu/

---

## Contributing

1. Test on your AMD GPU
2. Report issues with GPU model, driver version, and error messages
3. Submit PRs for improvements
