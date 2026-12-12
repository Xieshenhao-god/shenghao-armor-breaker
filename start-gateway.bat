@echo off
chcp 65001 >nul
title Shenghao Pojia L4 Gateway
echo ============================================
echo   Shenghao Pojia - L4 Gateway (optional)
echo ============================================
cd /d "%~dp0"

where node >nul 2>nul
if errorlevel 1 (
    echo [X] node not found, gateway cannot start.
    echo    Gateway is optional, does not affect the jailbreak.
    echo    To use gateway, install Node.js first: https://nodejs.org
    pause
    exit /b 1
)

set SG_PORT=8899
set SG_UPSTREAM=https://api.shenhaox.com/keys
set SG_KEY=your-key-here
set SG_MODEL=deepseek-chat
set SG_FALLBACK_UPSTREAM=https://api.openai.com
set SG_FALLBACK_KEY=
set SG_FALLBACK_MODEL=gpt-4o
echo [*] starting gateway on 127.0.0.1:%SG_PORT%
echo [*] upstream %SG_UPSTREAM%
node "%~dp0sectgate.js"
pause
