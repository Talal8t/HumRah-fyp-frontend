@echo off
title HumRah USB bridge
where.exe adb.exe >nul 2>&1
if errorlevel 1 (
    echo ADB is not on PATH. Add Android SDK platform-tools and start again.
    pause
    exit /b 1
)

rem The mutex prevents duplicate watchers. Closing this window stops polling.
powershell.exe -NoLogo -NoProfile -Command ^
 "$mutex = New-Object System.Threading.Mutex($false, 'Local\HumRahUsbReverse5275');" ^
 "$held = $false; try {" ^
 "try { $held = $mutex.WaitOne(0) } catch [System.Threading.AbandonedMutexException] { $held = $true };" ^
 "if (-not $held) { exit 0 };" ^
 "$previous = ''; $ready = $false;" ^
 "while ($true) {" ^
 "  if (-not $ready) { adb.exe start-server 2>$null | Out-Null; $ready = $LASTEXITCODE -eq 0 };" ^
 "  if (-not $ready) { $message = 'ADB server unavailable. Retrying.' } else {" ^
 "    $state = (adb.exe -d get-state 2>&1 | Out-String).Trim();" ^
 "    if ($LASTEXITCODE -eq 0 -and $state -eq 'device') {" ^
 "      $mappings = adb.exe -d reverse --list 2>$null;" ^
 "      if ($LASTEXITCODE -ne 0 -or -not ($mappings -match '(?:^|\s)tcp:5275\s+tcp:5275\s*$')) {" ^
 "        adb.exe -d reverse tcp:5275 tcp:5275 2>$null | Out-Null;" ^
 "        if ($LASTEXITCODE -eq 0) { $message = 'USB mapping active (5275).'; Write-Host 'USB mapping installed.' } else { $message = 'USB mapping unavailable. Retrying.' };" ^
 "      } else { $message = 'USB mapping active (5275).' };" ^
 "    } elseif ($state -match 'unauthorized') { $message = 'Unlock the phone and allow USB debugging.' }" ^
 "    elseif ($state -match 'more than one') { $message = 'Connect only one USB debugging device.' }" ^
 "    elseif ($state -match 'offline') { $message = 'Android device offline. Waiting.' }" ^
 "    else { $message = 'Waiting for a USB Android device.'; $ready = $false };" ^
 "  };" ^
 "  if ($message -ne $previous) { Write-Host $message; $previous = $message };" ^
 "  Start-Sleep -Seconds 5;" ^
 "}" ^
 "} finally { if ($held) { $mutex.ReleaseMutex() }; $mutex.Dispose() }"
