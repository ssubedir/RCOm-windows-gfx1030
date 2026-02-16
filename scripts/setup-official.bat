@echo off
REM ============================================================
REM RCOM - Official AMD ROCm 7.2 Environment Setup
REM ============================================================
REM This script creates a UV virtual environment with the official
REM AMD ROCm 7.2 PyTorch wheels for Windows.
REM
REM GPU Compatibility:
REM   - Official support: gfx1100, gfx1101, gfx1200, gfx1201 (RDNA3/RDNA4)
REM   - Unofficial support: gfx1030 (RX 6800/6900) via HSA_OVERRIDE_GFX_VERSION
REM
REM If this environment fails to detect your RX 6800, try the nightly
REM environment instead (setup-nightly.bat)
REM ============================================================

setlocal EnableDelayedExpansion

echo.
echo ============================================================
echo   RCOM - Official ROCm 7.2 Environment Setup
echo ============================================================
echo.

REM Get the project root directory
set "PROJECT_ROOT=%~dp0.."
cd /d "%PROJECT_ROOT%"

REM Check for UV
where uv >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [ERROR] UV is not installed or not in PATH.
    echo.
    echo Install UV with one of these methods:
    echo   pip install uv
    echo   pipx install uv
    echo.
    echo Or visit: https://docs.astral.sh/uv/getting-started/installation/
    exit /b 1
)

echo [INFO] UV found: 
uv --version
echo.

REM UV will automatically download Python 3.12 if not installed
echo [INFO] UV will automatically download Python 3.12 if not already installed.
echo.

REM Create virtual environment
echo [STEP 1/4] Creating virtual environment with Python 3.12...
if exist ".venv-official" (
    echo [WARN] .venv-official already exists. Removing...
    rmdir /s /q ".venv-official"
)

uv venv --python 3.12 .venv-official
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to create virtual environment.
    exit /b 1
)
echo [OK] Virtual environment created at .venv-official
echo.

REM Activate virtual environment
echo [STEP 2/4] Activating virtual environment...
call ".venv-official\Scripts\activate.bat"
echo [OK] Virtual environment activated
echo.

REM Upgrade pip
echo [STEP 3/4] Upgrading pip...
uv pip install --upgrade pip
echo.

REM Install requirements
echo [STEP 4/4] Installing official ROCm 7.2 wheels...
echo [INFO] This may take several minutes...
echo.

uv pip install --no-cache-dir ^
    https://repo.radeon.com/rocm/windows/rocm-rel-7.2/rocm_sdk_core-7.2.0.dev0-py3-none-win_amd64.whl ^
    https://repo.radeon.com/rocm/windows/rocm-rel-7.2/rocm_sdk_devel-7.2.0.dev0-py3-none-win_amd64.whl ^
    https://repo.radeon.com/rocm/windows/rocm-rel-7.2/rocm_sdk_libraries_custom-7.2.0.dev0-py3-none-win_amd64.whl ^
    https://repo.radeon.com/rocm/windows/rocm-rel-7.2/rocm-7.2.0.dev0.tar.gz

if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install ROCm SDK packages.
    exit /b 1
)

echo.
echo [INFO] Installing PyTorch wheels...
uv pip install --no-cache-dir ^
    https://repo.radeon.com/rocm/windows/rocm-rel-7.2/torch-2.9.1%%2Brocmsdk20260116-cp312-cp312-win_amd64.whl ^
    https://repo.radeon.com/rocm/windows/rocm-rel-7.2/torchaudio-2.9.1%%2Brocmsdk20260116-cp312-cp312-win_amd64.whl ^
    https://repo.radeon.com/rocm/windows/rocm-rel-7.2/torchvision-0.24.1%%2Brocmsdk20260116-cp312-cp312-win_amd64.whl

if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install PyTorch packages.
    exit /b 1
)

echo.
echo [INFO] Installing additional dependencies...
uv pip install numpy pillow tqdm

echo.
echo ============================================================
echo   Installation Complete!
echo ============================================================
echo.
echo Environment: .venv-official
echo PyTorch: 2.9.1+rocmsdk20260116
echo ROCm: 7.2
echo.
echo ============================================================
echo   IMPORTANT: HSA_OVERRIDE_GFX_VERSION Required for RX 6800
echo ============================================================
echo.
echo For RX 6800/6900 (gfx1030), you MUST set this environment
echo variable before running PyTorch:
echo.
echo   PowerShell: $env:HSA_OVERRIDE_GFX_VERSION = "10.3.0"
echo   CMD:        set HSA_OVERRIDE_GFX_VERSION=10.3.0
echo.
echo The test script (run-test.bat) sets this automatically.
echo.
echo To test your GPU, run:
echo   run-test.bat official
echo.
echo Or manually:
echo   .venv-official\Scripts\activate
echo   set HSA_OVERRIDE_GFX_VERSION=10.3.0
echo   python scripts\test-gpu.py
echo.

pause
