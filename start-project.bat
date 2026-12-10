@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title SmartRental Launcher

echo ============================================================
echo   Smart Property Rental - local launcher
echo ============================================================
echo.

where npm >nul 2>nul
if errorlevel 1 (
  echo ERROR: npm was not found on PATH.
  echo Install Node.js 20 or newer, then reopen this window.
  pause
  exit /b 1
)

if not exist "backend\node_modules" (
  echo ERROR: backend dependencies are missing.
  echo Run this once:  cd backend  ^&^&  npm ci
  pause
  exit /b 1
)

if not exist "frontend\node_modules" (
  echo ERROR: frontend dependencies are missing.
  echo Run this once:  cd frontend  ^&^&  npm ci
  pause
  exit /b 1
)

if not exist "backend\.env" (
  echo ERROR: backend\.env is missing.
  echo Copy backend\.env.example to backend\.env and set DB_PASS.
  pause
  exit /b 1
)

echo Checking the PostgreSQL service...
sc query postgresql-x64-18 | findstr /I "RUNNING" >nul
if errorlevel 1 (
  echo PostgreSQL is not running. Trying to start postgresql-x64-18...
  net start postgresql-x64-18 >nul 2>nul
  if errorlevel 1 (
    echo WARNING: could not start the service automatically.
    echo Start "postgresql-x64-18" from Services, or run this file as Administrator.
    echo.
  )
) else (
  echo PostgreSQL service is running.
)

echo.
echo Checking ports 3000 and 5173...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$root=(Get-Location).Path; foreach($p in 3000,5173){ $c=Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue; if($c){ $id=($c.OwningProcess | Select-Object -First 1); $proc=Get-CimInstance Win32_Process -Filter ('ProcessId=' + $id) -ErrorAction SilentlyContinue; if(-not ($proc -and $proc.CommandLine -and $proc.CommandLine.Contains($root))){ Write-Host ('Port ' + $p + ' is used by another program: ' + $proc.CommandLine); exit 2 } } }; exit 0"
if errorlevel 2 (
  echo ERROR: a required port is busy. Close that program and try again.
  echo If it is a leftover server from this folder, run stop-project.bat first.
  pause
  exit /b 1
)

powershell -NoProfile -Command "if (Get-NetTCPConnection -LocalPort 3000 -State Listen -ErrorAction SilentlyContinue) { exit 0 } else { exit 1 }"
if errorlevel 1 (
  echo Starting backend in a new window...
  start "SmartRental Backend" "%~dp0start-backend.bat"
) else (
  echo Backend is already running on port 3000.
)

powershell -NoProfile -Command "if (Get-NetTCPConnection -LocalPort 5173 -State Listen -ErrorAction SilentlyContinue) { exit 0 } else { exit 1 }"
if errorlevel 1 (
  echo Starting frontend in a new window...
  start "SmartRental Frontend" "%~dp0start-frontend.bat"
) else (
  echo Frontend is already running on port 5173.
)

echo.
echo Waiting for the API and the UI to become ready...
powershell -NoProfile -Command "$api=$false; $ui=$false; for($i=0;$i -lt 60;$i++){ if(-not $api){ try { $r=Invoke-WebRequest 'http://localhost:3000/api/health' -UseBasicParsing -TimeoutSec 2; if($r.StatusCode -eq 200){$api=$true} } catch {} }; if(-not $ui){ try { $r=Invoke-WebRequest 'http://localhost:5173' -UseBasicParsing -TimeoutSec 2; if($r.StatusCode -eq 200){$ui=$true} } catch {} }; if($api -and $ui){break}; Start-Sleep -Milliseconds 750 }; if($api){Write-Host 'API: ready'}else{Write-Host 'API: not ready - check the backend window'}; if($ui){Write-Host 'UI: ready'}else{Write-Host 'UI: not ready - check the frontend window'}"

echo.
echo Opening http://localhost:5173 ...
start "" http://localhost:5173
echo.
echo Demo logins:
echo   admin@rental.test  / Admin@123
echo   owner@rental.test  / Owner@123
echo   tenant@rental.test / Tenant@123
echo.
echo Close this launcher window when you are done.
echo To stop both servers later, run stop-project.bat.
ping -n 11 127.0.0.1 >nul
endlocal
