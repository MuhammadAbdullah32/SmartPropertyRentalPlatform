@echo off
title SmartRental Backend
cd /d "%~dp0backend"
rem Always use backend\.env for the local demo database.
rem Clear any stale DATABASE_URL inherited from another terminal session.
set "DATABASE_URL="
echo ============================================================
echo  Smart Property Rental - backend
echo  http://localhost:3000/api
echo ============================================================
echo.
echo Press Ctrl+C to stop the backend.
echo.
npm run start:dev
echo.
echo Backend stopped. Press any key to close this window.
pause >nul
