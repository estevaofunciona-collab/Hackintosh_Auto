@echo off
title Android no PC - Hackintosh Auto
where scrcpy >nul 2>&1
if errorlevel 1 (
  echo Installing scrcpy (Android screen control) with winget...
  winget install -e --id Genymobile.scrcpy --accept-package-agreements --accept-source-agreements
  echo.
  echo Installed. Close this window and run this file again.
  pause & exit /b 0
)
echo On the phone: Settings ^> About phone ^> tap Build number 7 times, then
echo Developer options ^> turn ON "USB debugging". Plug the USB cable and tap Allow.
echo.
scrcpy --stay-awake --turn-screen-off
if errorlevel 1 ( echo. & echo Could not connect. Check the cable, USB debugging and the Allow prompt on the phone. )
pause
