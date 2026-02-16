@echo off
REM ============================================================
REM RCOM - Nightly ROCm 7.12 gfx103x Environment Setup
REM ============================================================
REM This script creates a UV virtual environment with the nightly
REM AMD ROCm 7.12 PyTorch wheels specifically built for gfx103x GPUs.
REM
REM GPU Compatibility:
REM   - gfx1030: RX 6800, RX 6800 XT, RX 6900 XT
REM   - gfx1031: RX 6800M (mobile)
REM   - gfx1032: RX 6600, RX 6600 XT, RX 6600M
REM
REM These are "semi-official" builds from AMD's therock project.
REM They are more likely to work on RX 6000 series than official wheels.
REM ============================================================

setlocal EnableDelayedExpansion

echo.
echo ============================================================
echo   RCOM - Nightly ROCm 7.12 gfx103x Environment Setup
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
echo [STEP 1/5] Creating virtual environment with Python 3.12...
if exist ".venv-nightly" (
    echo [WARN] .venv-nightly already exists. Removing...
    rmdir /s /q ".venv-nightly"
)

uv venv --python 3.12 .venv-nightly
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to create virtual environment.
    exit /b 1
)
echo [OK] Virtual environment created at .venv-nightly
echo.

REM Activate virtual environment
echo [STEP 2/5] Activating virtual environment...
call ".venv-nightly\Scripts\activate.bat"
echo [OK] Virtual environment activated
echo.

REM Upgrade pip
echo [STEP 3/5] Upgrading pip...
uv pip install --upgrade pip
echo.

REM Install ROCm SDK
echo [STEP 4/5] Installing ROCm 7.12 SDK for gfx103x...
echo [INFO] This may take several minutes...
echo.

uv pip install --no-cache-dir ^
    https://rocm.nightlies.amd.com/v2-staging/gfx103X-dgpu/rocm-7.12.0a20260204.tar.gz ^
    https://rocm.nightlies.amd.com/v2-staging/gfx103X-dgpu/rocm_sdk_core-7.12.0a20260204-py3-none-win_amd64.whl ^
    https://rocm.nightlies.amd.com/v2-staging/gfx103X-dgpu/rocm_sdk_devel-7.12.0a20260204-py3-none-win_amd64.whl ^
    https://rocm.nightlies.amd.com/v2-staging/gfx103X-dgpu/rocm_sdk_libraries_gfx103x_dgpu-7.12.0a20260204-py3-none-win_amd64.whl

if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install ROCm SDK packages.
    exit /b 1
)

echo.
echo [INFO] Installing PyTorch 2.10 wheels for gfx103x...
uv pip install --no-cache-dir ^
    https://rocm.nightlies.amd.com/v2-staging/gfx103X-dgpu/torch-2.10.0%%2Brocm7.12.0a20260204-cp312-cp312-win_amd64.whl ^
    https://rocm.nightlies.amd.com/v2-staging/gfx103X-dgpu/torchaudio-2.10.0%%2Brocm7.12.0a20260204-cp312-cp312-win_amd64.whl ^
    https://rocm.nightlies.amd.com/v2-staging/gfx103X-dgpu/torchvision-0.25.0%%2Brocm7.12.0a20260204-cp312-cp312-win_amd64.whl

if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install PyTorch packages.
    exit /b 1
)

echo.
echo [STEP 5/5] Installing additional dependencies...
uv pip install triton-windows==3.6.0.post25 numpy pillow tqdm

if %ERRORLEVEL% neq 0 (
    echo [WARN] Failed to install triton-windows. Continuing without it.
)

echo.
echo ============================================================
echo   Installation Complete!
echo ============================================================
echo.
echo Environment: .venv-nightly
echo PyTorch: 2.10.0+rocm7.12.0a20260204
echo ROCm: 7.12 (nightly)
echo Target: gfx103x (RX 6800/6900/6600 series)
echo.
echo ============================================================
echo   Note: No HSA_OVERRIDE Required
echo ============================================================
echo.
echo The nightly wheels are built specifically for gfx103x GPUs.
echo No environment variable override should be needed.
echo.
echo To test your GPU, run:
echo   run-test.bat nightly
echo.
echo Or manually:
echo   .venv-nightly\Scripts\activate
echo   python scripts\test-gpu.py
echo.

pause
