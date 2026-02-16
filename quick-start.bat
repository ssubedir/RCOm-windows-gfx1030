@echo off
REM ============================================================
REM RCOM - Quick Start Script
REM ============================================================
REM This script sets up and tests both environments in sequence.
REM Run this after installing prerequisites (Python 3.12, UV, HIP SDK).
REM ============================================================

setlocal EnableDelayedExpansion

echo.
echo ============================================================
echo   RCOM - ROCm PyTorch for AMD RX 6000 Series
echo ============================================================
echo.
echo This script will:
echo   1. Create and setup both virtual environments
echo   2. Install PyTorch with ROCm support
echo   3. Test GPU detection
echo.
echo Prerequisites:
echo   - UV package manager installed (pip install uv)
echo   - AMD HIP SDK installed
echo   - AMD Graphics Driver 26.1.1+
echo.
echo NOTE: UV will automatically download Python 3.12 if needed.
echo.

pause

echo.
echo ============================================================
echo   Step 1: Setting up Official Environment
echo ============================================================
echo.
call scripts\setup-official.bat

echo.
echo ============================================================
echo   Step 2: Setting up Nightly Environment
echo ============================================================
echo.
call scripts\setup-nightly.bat

echo.
echo ============================================================
echo   Step 3: Testing Both Environments
echo ============================================================
echo.
call scripts\run-test.bat both

echo.
echo ============================================================
echo   Setup Complete!
echo ============================================================
echo.
echo Next steps:
echo.
echo 1. If NIGHTLY test passed, use that environment:
echo    .venv-nightly\Scripts\activate
echo    python your_script.py
echo.
echo 2. If OFFICIAL test passed, you can use either:
echo    .venv-official\Scripts\activate
echo    set HSA_OVERRIDE_GFX_VERSION=10.3.0
echo    python your_script.py
echo.
echo 3. If both failed, check:
echo    - HIP SDK is installed
echo    - Graphics driver is up to date
echo    - UV can access the internet to download Python 3.12
echo.

pause
