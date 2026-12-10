@echo off
title SmartRental Frontend
cd /d "%~dp0frontend"
echo ============================================================
echo  Smart Property Rental - frontend
echo  http://localhost:5173
echo ============================================================
echo.
echo Press Ctrl+C to stop the frontend.
echo.
npm run dev
echo.
echo Frontend stopped. Press any key to close this window.
pause >nul
