@echo off
REM ============================================================
REM RCOM - Activate Nightly Environment
REM ============================================================
REM Quick activation script for the nightly ROCm environment.
REM Usage: activate.bat
REM ============================================================

setlocal

set "PROJECT_ROOT=%~dp0"
cd /d "%PROJECT_ROOT%"

if not exist ".venv-nightly" (
    echo [ERROR] .venv-nightly not found.
    echo Run scripts\setup-nightly.bat first.
    exit /b 1
)

echo.
echo ============================================================
echo   RCOM - ROCm PyTorch Environment
echo ============================================================
echo.
echo   Python:    3.12.9
echo   PyTorch:   2.10.0+rocm7.12
echo   GPU:       RX 6800 (gfx1030)
echo.
echo   Ready to use. Try:
echo     python -c "import torch; print(torch.cuda.get_device_name(0))"
echo.
echo ============================================================
echo.

call ".venv-nightly\Scripts\activate.bat"

cmd /k
