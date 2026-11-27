@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul
title iPhone no navegador - Hackintosh Auto
set "CFG=%USERPROFILE%\.hackintosh_sim.txt"
set "MACIP=" & set "MACUSER=estevao"
if exist "%CFG%" ( for /f "usebackq tokens=1,2 delims=," %%a in ("%CFG%") do ( set "MACIP=%%a" & set "MACUSER=%%b" ) )
where ssh >nul 2>&1
if errorlevel 1 ( echo OpenSSH client not found. Settings ^> Apps ^> Optional features ^> OpenSSH Client. & pause & exit /b 1 )

echo ============================================================
echo  iPhone in your browser (simulator runs on the Mac/Hackintosh)
echo ============================================================
if defined MACIP (
  echo Saved Mac: %MACUSER%@%MACIP%
  set /p "CH=Press Enter to use it, or N to change: "
  if /i "!CH!"=="N" set "MACIP="
)
if not defined MACIP (
  echo.
  echo On the Mac: System Settings ^> General ^> Sharing ^> turn ON "Remote Login".
  set /p "MACIP=Mac IP address (e.g. 192.168.0.20): "
  set /p "MACUSER=Mac user name (Enter = estevao): "
  if not defined MACUSER set "MACUSER=estevao"
  >"%CFG%" echo !MACIP!,!MACUSER!
)
set "T=%MACUSER%@%MACIP%"
set "KEY=%USERPROFILE%\.ssh\id_ed25519"
set "DONE=%USERPROFILE%\.hackintosh_sim_key_%MACIP%.ok"
if not exist "%KEY%" ssh-keygen -t ed25519 -N "" -f "%KEY%"
if not exist "%DONE%" (
  echo One-time setup: type the Mac password ONCE so the next logins need no password.
  type "%KEY%.pub" | ssh %T% "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys" && echo ok>"%DONE%"
)
set "RAW=https://raw.githubusercontent.com/estevaofunciona-collab/Hackintosh_Auto/main/macos"

echo.
echo [1/3] Creating/starting the iPhone on the Mac (password asked; first time downloads iOS)...
ssh -t %T% "curl -fsSL %RAW%/iPhone_Simulator.command -o /tmp/iPhone_Simulator.command && bash /tmp/iPhone_Simulator.command"
echo.
echo [2/3] Starting the web viewer on the Mac...
ssh %T% "pkill -f '[i]phone_web.py'; curl -fsSL %RAW%/iphone_web.py -o /tmp/iphone_web.py && (nohup python3 /tmp/iphone_web.py >/tmp/iphone_web.log 2>&1 </dev/null &)"
echo.
echo [3/3] Opening the tunnel and your browser (password asked once more)...
start "iPhone tunnel - leave open" ssh -N -L 8765:127.0.0.1:8765 %T%
echo Type the Mac password in the "iPhone tunnel" window, wait until it just sits there, then come back here.
pause
start "" "http://127.0.0.1:8765"
echo.
echo The iPhone is now in your browser. Close the "iPhone tunnel" window to stop.
pause
