@echo off

title Level 5 DR - Automation Launcher

echo ==========================================
echo       LEVEL 5 DR AUTOMATION
echo ==========================================

cd /d "C:\Users\hp\Level5-DR-Automation"

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "setup-dr-automation.ps1"

if errorlevel 1 (
    echo.
    echo Automation setup failed.
    pause
    exit /b 1
)

echo.
echo Automation setup completed successfully.
pause