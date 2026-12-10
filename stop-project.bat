@echo off
setlocal
title SmartRental Stop
echo ============================================================
echo   Smart Property Rental - stop local servers
echo ============================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$root=(Get-Location).Path; Get-CimInstance Win32_Process | Where-Object { $_.Name -eq 'node.exe' -and $_.CommandLine -and $_.CommandLine.Contains($root) } | ForEach-Object { Write-Host ('Stopping project process PID ' + $_.ProcessId); Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }; Get-CimInstance Win32_Process | Where-Object { $_.Name -eq 'cmd.exe' -and $_.CommandLine -and $_.CommandLine.Contains($root) -and $_.CommandLine -notmatch 'stop-project' } | ForEach-Object { Write-Host ('Closing project window PID ' + $_.ProcessId); Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }; foreach($p in 3000,5173){ $c=Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue; if($c){ foreach($id in ($c.OwningProcess | Sort-Object -Unique)){ $proc=Get-CimInstance Win32_Process -Filter ('ProcessId=' + $id) -ErrorAction SilentlyContinue; $cmd=if($proc){$proc.CommandLine}else{''}; if($cmd -and $cmd.Contains($root)){ Write-Host ('Stopping PID ' + $id + ' on port ' + $p); Stop-Process -Id $id -Force -ErrorAction SilentlyContinue } else { Write-Host ('WARNING: port ' + $p + ' is used by another program (PID ' + $id + '). Not stopping it.'); Write-Host ('  ' + $cmd) } } } else { Write-Host ('Port ' + $p + ' is already free.') } }"
echo.
echo Done. PostgreSQL keeps running as a Windows service.
ping -n 5 127.0.0.1 >nul
endlocal
