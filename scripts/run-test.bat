@echo off
REM ============================================================
REM RCOM - GPU Test Runner
REM ============================================================
REM This script runs the GPU detection test in the specified
REM environment (official or nightly).
REM
REM Usage:
REM   run-test.bat official   - Test the official ROCm 7.2 env
REM   run-test.bat nightly    - Test the nightly gfx103x env
REM   run-test.bat both       - Test both environments
REM ============================================================

setlocal EnableDelayedExpansion

set "PROJECT_ROOT=%~dp0.."
cd /d "%PROJECT_ROOT%"

set "ENV=%~1"

if "%ENV%"=="" (
    echo.
    echo Usage: run-test.bat [official^|nightly^|both]
    echo.
    echo   official - Test the official ROCm 7.2 environment
    echo   nightly  - Test the nightly gfx103x environment  
    echo   both     - Test both environments
    echo.
    exit /b 1
)

if /i "%ENV%"=="official" goto test_official
if /i "%ENV%"=="nightly" goto test_nightly
if /i "%ENV%"=="both" goto test_both

echo [ERROR] Unknown environment: %ENV%
echo Use: official, nightly, or both
exit /b 1

:test_official
echo.
echo ============================================================
echo   Testing Official ROCm 7.2 Environment
echo ============================================================
echo.

if not exist ".venv-official" (
    echo [ERROR] .venv-official not found.
    echo Run setup-official.bat first.
    if /i not "%ENV%"=="both" exit /b 1
    goto :eof
)

call ".venv-official\Scripts\activate.bat"

REM Set HSA override for RX 6800/6900
set HSA_OVERRIDE_GFX_VERSION=10.3.0
echo [INFO] Setting HSA_OVERRIDE_GFX_VERSION=10.3.0 for gfx1030
echo.

python scripts\test-gpu.py --verbose
set OFFICIAL_RESULT=%ERRORLEVEL%

if %OFFICIAL_RESULT% neq 0 (
    echo.
    echo [FAIL] Official environment test failed.
    echo This is expected for RX 6800/6900 with official wheels.
    echo Try the nightly environment instead.
) else (
    echo.
    echo [SUCCESS] Official environment test passed!
)

if /i not "%ENV%"=="both" exit /b %OFFICIAL_RESULT%
goto :eof

:test_nightly
echo.
echo ============================================================
echo   Testing Nightly ROCm 7.12 gfx103x Environment
echo ============================================================
echo.

if not exist ".venv-nightly" (
    echo [ERROR] .venv-nightly not found.
    echo Run setup-nightly.bat first.
    if /i not "%ENV%"=="both" exit /b 1
    goto :eof
)

call ".venv-nightly\Scripts\activate.bat"

echo [INFO] No HSA override needed for nightly gfx103x wheels
echo.

python scripts\test-gpu.py --verbose
set NIGHTLY_RESULT=%ERRORLEVEL%

if %NIGHTLY_RESULT% neq 0 (
    echo.
    echo [FAIL] Nightly environment test failed.
) else (
    echo.
    echo [SUCCESS] Nightly environment test passed!
)

if /i not "%ENV%"=="both" exit /b %NIGHTLY_RESULT%
goto :eof

:test_both
echo.
echo ============================================================
echo   Testing Both Environments
echo ============================================================

call :test_official
call :test_nightly

echo.
echo ============================================================
echo   Test Summary
echo ============================================================
echo.
echo Official: %OFFICIAL_RESULT%
echo Nightly:  %NIGHTLY_RESULT%
echo.

if %OFFICIAL_RESULT% equ 0 (
    echo Official environment: WORKING
) else (
    echo Official environment: FAILED
)

if %NIGHTLY_RESULT% equ 0 (
    echo Nightly environment: WORKING
) else (
    echo Nightly environment: FAILED
)

echo.

if %NIGHTLY_RESULT% equ 0 (
    echo [RECOMMENDATION] Use the nightly environment for RX 6800/6900
    echo.
    echo To activate:
    echo   .venv-nightly\Scripts\activate
    echo   python your_script.py
)

exit /b 0
