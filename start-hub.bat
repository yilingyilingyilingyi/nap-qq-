@echo off
setlocal
chcp 65001 >nul
cd /d "%~dp0"

REM Strip inherited proxy variables so localhost & local probes stay direct
set HTTP_PROXY=
set HTTPS_PROXY=
set ALL_PROXY=
set http_proxy=
set https_proxy=
set all_proxy=
set NO_PROXY=127.0.0.1,localhost,::1,0.0.0.0,*.local
set no_proxy=127.0.0.1,localhost,::1,0.0.0.0,*.local

if not exist "node_modules" (
  echo [Unified IM Hub] node_modules not found. Please run: npm.cmd install
  pause
  exit /b 1
)

echo ============================================================
echo   Unified IM Hub v0.1 - Local Control Plane
echo   URL: http://127.0.0.1:18900
echo   Use "start-hub.bat --open" to auto-open and pair in browser
echo   Press Ctrl+C to stop (does NOT kill running QQ/NapCat)
echo ============================================================

call npx.cmd tsx src/index.ts %*
endlocal
