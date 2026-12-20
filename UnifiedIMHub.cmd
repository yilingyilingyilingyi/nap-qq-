@echo off
chcp 65001 >nul
setlocal DisableDelayedExpansion
cd /d "%~dp0" || exit /b 1
for %%V in (HTTP_PROXY HTTPS_PROXY ALL_PROXY http_proxy https_proxy all_proxy npm_config_proxy npm_config_https_proxy) do set "%%V="
set "NO_PROXY=127.0.0.1,localhost,::1,0.0.0.0,*.local"
set "no_proxy=%NO_PROXY%"
set "ELECTRON_ENABLE_LOGGING=1"

for %%F in ("runtime\electron\UnifiedIMHub.exe" "runtime\node\node.exe" "desktop\main.cjs" "dist\index.js") do (
    if not exist "%%~F" (
        echo Missing required file: "%%~F"
        echo Build dist and run node scripts/bundle-runtime.mjs first.
        exit /b 1
    )
)
set "EXTRA_ARG="
:parse_args
if "%~1"=="" goto launch
if "%~1"=="--minimized" (
    set "EXTRA_ARG=--minimized"
    shift
    goto parse_args
)
echo Unsupported argument: "%~1". Only --minimized is allowed.
exit /b 1

:launch
if defined EXTRA_ARG (
    "%~dp0runtime\electron\UnifiedIMHub.exe" "%~dp0desktop" --minimized
) else (
    "%~dp0runtime\electron\UnifiedIMHub.exe" "%~dp0desktop"
)
exit /b %errorlevel%
