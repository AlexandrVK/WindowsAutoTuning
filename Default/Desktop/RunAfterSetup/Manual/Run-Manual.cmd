@echo off
setlocal DisableDelayedExpansion

:: Run-Manual.cmd -- analog of injector.cmd for manual re-run
::
:: Runs all scripts from the parent folder (RunAfterSetup\)
:: Does NOT delete itself. Does NOT hide the RunAfterSetup folder.
:: Asks for confirmation once before running (passed across UAC via /confirmed).
:: Prevents duplicate runs via a PID-validated lock file in TEMP.
::
:: Location: RunAfterSetup\Manual\Run-Manual.cmd
:: Skips injector.cmd and itself.

set "CONFIRMED=0"
if /I "%~1"=="/confirmed" set "CONFIRMED=1"

:: --- Lock: prevent duplicate run (auto-recovers from stale lock) ---
set "LOCK_FILE=%TEMP%\RunManual.lock"
if not exist "%LOCK_FILE%" goto :lock_create

set "OLD_PID="
set /p "OLD_PID=" < "%LOCK_FILE%"
if not defined OLD_PID goto :lock_stale

powershell -NoProfile -Command "$p = Get-Process -Id $env:OLD_PID -ErrorAction SilentlyContinue; if ($p -and $p.ProcessName -eq 'cmd') { exit 0 } else { exit 1 }" >nul 2>&1
if %errorlevel% neq 0 goto :lock_stale

echo.
echo  [!] Already running (PID %OLD_PID%). If not, delete: %LOCK_FILE%
echo.
pause
exit /b 1

:lock_stale
del "%LOCK_FILE%" >nul 2>&1

:lock_create

set "MY_PID="
for /f "usebackq delims=" %%p in (`powershell -NoProfile -Command "(Get-CimInstance Win32_Process -Filter ('ProcessId='+$PID)).ParentProcessId" 2^>nul`) do set "MY_PID=%%p"
if defined MY_PID (
    >"%LOCK_FILE%" echo %MY_PID%
) else (
    >"%LOCK_FILE%" echo 0
)

:: --- Script dir: one level up from this file ---
for %%i in ("%~dp0..") do set "SCRIPT_DIR=%%~fi"

set "LOG_FILE=%TEMP%\RunManual.log"
set "TMP_OUT=%TEMP%\_run_output.tmp"

:: --- Confirmation prompt (asked once, before UAC) ---
if "%CONFIRMED%"=="0" (
    echo.
    echo  +----------------------------------------------------------+
    echo  ^|       RunAfterSetup -- manual run                        ^|
    echo  +----------------------------------------------------------+
    echo.
    echo  Scripts folder: %SCRIPT_DIR%
    echo  Order: .bat/.cmd -^> .reg -^> .ps1
    echo  Log: %LOG_FILE%
    echo.
    set /p "CONFIRM= Continue? (Y/N): "
)
if "%CONFIRMED%"=="0" (
    if /I not "%CONFIRM%"=="Y" (
        echo  Cancelled.
        del "%LOCK_FILE%" >nul 2>&1
        exit /b 0
    )
)

:: --- UAC elevation check ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo  Administrator rights required. Restarting via UAC...
    del "%LOCK_FILE%" >nul 2>&1
    set "ELEV_TARGET=%~f0"
    powershell -NoProfile -Command "Start-Process -FilePath $env:ELEV_TARGET -ArgumentList '/confirmed' -Verb RunAs"
    exit /b
)

echo.
echo =========================================== > "%LOG_FILE%"
echo [Start] %DATE% %TIME% >> "%LOG_FILE%"
echo Scripts from: %SCRIPT_DIR% >> "%LOG_FILE%"
echo =========================================== >> "%LOG_FILE%"
echo. >> "%LOG_FILE%"

:: ========= 1. .bat / .cmd =========
for %%f in ("%SCRIPT_DIR%\*.cmd" "%SCRIPT_DIR%\*.bat") do (
    if /I not "%%~nxf"=="injector.cmd" (
        if /I not "%%~nxf"=="Run-Manual.cmd" (
            call :run_bat "%%~ff"
        )
    )
)

:: ========= 2. .reg =========
for %%r in ("%SCRIPT_DIR%\*.reg") do (
    call :run_reg "%%~fr"
)

:: ========= 3. .ps1 =========
for %%p in ("%SCRIPT_DIR%\*.ps1") do (
    call :run_ps1 "%%~fp"
)

:: --- Done ---
del "%TMP_OUT%" >nul 2>&1
del "%LOCK_FILE%" >nul 2>&1

echo. >> "%LOG_FILE%"
echo [END] %DATE% %TIME% >> "%LOG_FILE%"
echo =========================================== >> "%LOG_FILE%"

echo.
echo  Done. Log: %LOG_FILE%
echo.
pause
endlocal
exit /b 0

:run_bat
echo  [bat] %~nx1
echo [RUNNING] %~1 >> "%LOG_FILE%"
call "%~1" >"%TMP_OUT%" 2>&1
set "RC=%errorlevel%"
if %RC% neq 0 (
    echo  [ERROR] %~nx1 -- code %RC%
    echo [ERROR] %~1 code=%RC% >> "%LOG_FILE%"
    type "%TMP_OUT%" >> "%LOG_FILE%"
) else (
    echo  [OK]    %~nx1
    echo [OK] %~1 >> "%LOG_FILE%"
)
exit /b 0

:run_reg
echo  [reg] %~nx1
echo [IMPORT] %~1 >> "%LOG_FILE%"
reg import "%~1" >"%TMP_OUT%" 2>&1
set "RC=%errorlevel%"
if %RC% neq 0 (
    echo  [ERROR] %~nx1 -- code %RC%
    echo [ERROR] %~1 code=%RC% >> "%LOG_FILE%"
    type "%TMP_OUT%" >> "%LOG_FILE%"
) else (
    echo  [OK]    %~nx1
    echo [OK] %~1 >> "%LOG_FILE%"
)
exit /b 0

:run_ps1
echo  [ps1] %~nx1
echo [RUNNING] %~1 >> "%LOG_FILE%"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~1" >"%TMP_OUT%" 2>&1
set "RC=%errorlevel%"
if %RC% neq 0 (
    echo  [ERROR] %~nx1 -- code %RC%
    echo [ERROR] %~1 code=%RC% >> "%LOG_FILE%"
    type "%TMP_OUT%" >> "%LOG_FILE%"
) else (
    echo  [OK]    %~nx1
    echo [OK] %~1 >> "%LOG_FILE%"
)
exit /b 0
