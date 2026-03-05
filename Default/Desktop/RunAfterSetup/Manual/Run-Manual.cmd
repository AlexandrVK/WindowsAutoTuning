@echo off
setlocal EnableDelayedExpansion

:: Run-Manual.cmd -- analog of injector.cmd for manual re-run
::
:: Runs all scripts from the parent folder (RunAfterSetup\)
:: Does NOT delete itself. Does NOT hide the RunAfterSetup folder.
:: Asks for confirmation before running.
:: Prevents duplicate runs via a lock file in TEMP.
::
:: Location: RunAfterSetup\Manual\Run-Manual.cmd
:: Skips injector.cmd and itself.

:: --- Lock: prevent duplicate run ---
set "LOCK_FILE=%TEMP%\RunManual.lock"
if exist "%LOCK_FILE%" (
    echo.
    echo  [!] Already running. If not, delete: %LOCK_FILE%
    echo.
    pause
    exit /b 1
)
echo %TIME% > "%LOCK_FILE%"

:: --- Script dir: one level up from this file ---
for %%i in ("%~dp0..") do set "SCRIPT_DIR=%%~fi"

set "LOG_FILE=%TEMP%\RunManual.log"
set "TMP_OUT=%TEMP%\_run_output.tmp"

:: --- Confirmation prompt ---
echo.
echo  +----------------------------------------------------------+
echo  ^|       RunAfterSetup -- manual run                        ^|
echo  +----------------------------------------------------------+
echo.
echo  Scripts folder: %SCRIPT_DIR%
echo  Order: .bat/.cmd -^> .reg -^> gpupdate /force -^> .ps1
echo  Log: %LOG_FILE%
echo.
set /p "CONFIRM= Continue? (Y/N): "
if /I not "%CONFIRM%"=="Y" (
    echo  Cancelled.
    del "%LOCK_FILE%" >nul 2>&1
    exit /b 0
)

:: --- UAC elevation check ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo  Administrator rights required. Restarting via UAC...
    del "%LOCK_FILE%" >nul 2>&1
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

echo.
echo =========================================== > "%LOG_FILE%"
echo [Start] %DATE% %TIME% >> "%LOG_FILE%"
echo Scripts from: %SCRIPT_DIR% >> "%LOG_FILE%"
echo =========================================== >> "%LOG_FILE%"
echo. >> "%LOG_FILE%"

:: ========= .bat / .cmd =========
for %%f in ("%SCRIPT_DIR%\*.cmd" "%SCRIPT_DIR%\*.bat") do (
    if /I not "%%~nxf"=="injector.cmd" (
        if /I not "%%~nxf"=="Run-Manual.cmd" (
            echo  [bat] %%~nxf
            echo [RUNNING] %%f >> "%LOG_FILE%"
            call "%%f" >"%TMP_OUT%" 2>&1
            if !errorlevel! neq 0 (
                echo  [ERROR] %%~nxf -- code !errorlevel!
                echo [ERROR] %%f code=!errorlevel! >> "%LOG_FILE%"
                type "%TMP_OUT%" >> "%LOG_FILE%"
            ) else (
                echo  [OK]    %%~nxf
                echo [OK] %%f >> "%LOG_FILE%"
            )
        )
    )
)

:: ========= .reg =========
for %%r in ("%SCRIPT_DIR%\*.reg") do (
    echo  [reg] %%~nxr
    echo [IMPORT] %%r >> "%LOG_FILE%"
    regedit /s "%%r" >"%TMP_OUT%" 2>&1
    if !errorlevel! neq 0 (
        echo  [ERROR] %%~nxr -- code !errorlevel!
        echo [ERROR] %%r code=!errorlevel! >> "%LOG_FILE%"
        type "%TMP_OUT%" >> "%LOG_FILE%"
    ) else (
        echo  [OK]    %%~nxr
        echo [OK] %%r >> "%LOG_FILE%"
    )
)

:: ========= gpupdate =========
echo  [gpupdate] applying group policies...
echo [GPUPDATE] >> "%LOG_FILE%"
gpupdate /force >"%TMP_OUT%" 2>&1
echo [GPUPDATE] Done >> "%LOG_FILE%"
echo.

:: ========= .ps1 =========
for %%p in ("%SCRIPT_DIR%\*.ps1") do (
    echo  [ps1] %%~nxp
    echo [RUNNING] %%p >> "%LOG_FILE%"
    powershell -NoProfile -ExecutionPolicy Bypass -File "%%p" >"%TMP_OUT%" 2>&1
    if !errorlevel! neq 0 (
        echo  [ERROR] %%~nxp -- code !errorlevel!
        echo [ERROR] %%p code=!errorlevel! >> "%LOG_FILE%"
        type "%TMP_OUT%" >> "%LOG_FILE%"
    ) else (
        echo  [OK]    %%~nxp
        echo [OK] %%p >> "%LOG_FILE%"
    )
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
exit /b
