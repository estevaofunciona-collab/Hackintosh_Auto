@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul
title iPhone Simulator Bridge - Hackintosh Auto
set "CFG=%USERPROFILE%\.hackintosh_sim.txt"
set "MACIP=" & set "MACUSER="
if exist "%CFG%" ( for /f "usebackq tokens=1,2 delims=," %%a in ("%CFG%") do ( set "MACIP=%%a" & set "MACUSER=%%b" ) )

where ssh >nul 2>&1
if errorlevel 1 (
  echo OpenSSH client not found. Install: Settings ^> Apps ^> Optional features ^> OpenSSH Client.
  pause & exit /b 1
)

echo ============================================================
echo  iPhone Simulator Bridge
echo  The simulator runs on your Hackintosh/Mac (Xcode) and is
echo  controlled and shown from this Windows PC.
echo  The iOS Simulator cannot run natively on Windows (Apple license).
echo ============================================================
echo.
if defined MACIP (
  echo Saved Mac: %MACUSER%@%MACIP%
  set /p "CH=Press Enter to use it, or type N to change: "
  if /i "!CH!"=="N" ( set "MACIP=" )
)
if not defined MACIP (
  echo.
  echo On the Mac: System Settings ^> General ^> Sharing ^> turn ON "Remote Login"
  echo and "Screen Sharing". The IP is in System Settings ^> Network.
  set /p "MACIP=Mac IP address (e.g. 192.168.0.20): "
  set /p "MACUSER=Mac user name: "
  >"%CFG%" echo !MACIP!,!MACUSER!
)
set "T=%MACUSER%@%MACIP%"
set "RAW=https://raw.githubusercontent.com/estevaofunciona-collab/Hackintosh_Auto/main/macos/iPhone_Simulator.command"

:menu
echo.
echo  1 - Create and start the iPhone simulator on the Mac
echo  2 - Take a screenshot of the iPhone and open it here
echo  3 - Open the Mac screen here (VNC viewer)
echo  4 - Open a website inside the simulated iPhone
echo  5 - Shut down the simulator
echo  0 - Exit
set /p "OP=Choose: "
if "%OP%"=="1" goto create
if "%OP%"=="2" goto shot
if "%OP%"=="3" goto vnc
if "%OP%"=="4" goto url
if "%OP%"=="5" goto off
if "%OP%"=="0" exit /b 0
goto menu

:create
echo Connecting (it will ask for the Mac password; the Mac may ask for sudo too)...
ssh -t %T% "curl -fsSL %RAW% -o /tmp/iPhone_Simulator.command && bash /tmp/iPhone_Simulator.command"
goto menu

:shot
ssh %T% "xcrun simctl io booted screenshot /tmp/ah_iphone.png" && scp %T%:/tmp/ah_iphone.png "%USERPROFILE%\Downloads\iphone_simulado.png" && start "" "%USERPROFILE%\Downloads\iphone_simulado.png"
goto menu

:vnc
set "VNC="
for %%p in ("%ProgramFiles%\TightVNC\tvnviewer.exe" "%ProgramFiles(x86)%\TightVNC\tvnviewer.exe" "%ProgramFiles%\RealVNC\VNC Viewer\vncviewer.exe") do if exist %%p set "VNC=%%~p"
if not defined VNC (
  echo No VNC viewer found. Installing TightVNC with winget...
  winget install -e --id GlavSoft.TightVNC --accept-package-agreements --accept-source-agreements
  for %%p in ("%ProgramFiles%\TightVNC\tvnviewer.exe") do if exist %%p set "VNC=%%~p"
)
if not defined VNC ( echo Could not find a VNC viewer. Install TightVNC or RealVNC Viewer and run again. & goto menu )
echo In the viewer use host %MACIP% and the Mac user password (or the VNC password you set).
start "" "!VNC!" %MACIP%
goto menu

:url
set /p "U=Website (https://...): "
ssh %T% "xcrun simctl openurl booted '!U!'"
goto menu

:off
ssh %T% "xcrun simctl shutdown all"
goto menu
