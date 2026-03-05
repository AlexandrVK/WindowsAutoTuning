@echo off
setlocal EnableDelayedExpansion

:: injector.cmd -- runs on first user login, applies all RunAfterSetup scripts
:: Requests UAC elevation, processes scripts, hides the folder, deletes itself.

:: --- UAC elevation check ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Administrator rights required. Restarting via UAC...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

set "SCRIPT_DIR=%USERPROFILE%\Desktop\RunAfterSetup"
set "LOG_FILE=%TEMP%\RunAfterSetup.log"
set "TMP_OUT=%TEMP%\_run_output.tmp"

echo =========================================== > "%LOG_FILE%"
echo [Start] %DATE% %TIME% >> "%LOG_FILE%"
echo Scripts from: %SCRIPT_DIR% >> "%LOG_FILE%"
echo =========================================== >> "%LOG_FILE%"
echo. >> "%LOG_FILE%"

:: ========= .bat / .cmd =========
for %%f in ("%SCRIPT_DIR%\*.cmd" "%SCRIPT_DIR%\*.bat") do (
    if /I not "%%~nxf"=="injector.cmd" (
        echo Running %%f...
        echo [RUNNING] %%f >> "%LOG_FILE%"
        call "%%f" >"%TMP_OUT%" 2>&1
        if !errorlevel! neq 0 (
            echo [ERROR] %%f code=!errorlevel! >> "%LOG_FILE%"
            type "%TMP_OUT%" >> "%LOG_FILE%"
        ) else (
            echo [OK] %%f >> "%LOG_FILE%"
        )
    )
)

:: ========= .reg =========
for %%r in ("%SCRIPT_DIR%\*.reg") do (
    echo Importing %%r...
    echo [IMPORT] %%r >> "%LOG_FILE%"
    regedit /s "%%r" >"%TMP_OUT%" 2>&1
    if !errorlevel! neq 0 (
        echo [ERROR] %%r code=!errorlevel! >> "%LOG_FILE%"
        type "%TMP_OUT%" >> "%LOG_FILE%"
    ) else (
        echo [OK] %%r >> "%LOG_FILE%"
    )
)

:: ========= gpupdate =========
echo [GPUPDATE] Applying group policies... >> "%LOG_FILE%"
gpupdate /force >"%TMP_OUT%" 2>&1
echo [GPUPDATE] Done >> "%LOG_FILE%"
echo.

:: ========= .ps1 =========
for %%p in ("%SCRIPT_DIR%\*.ps1") do (
    echo Running %%p...
    echo [RUNNING] %%p >> "%LOG_FILE%"
    powershell -NoProfile -ExecutionPolicy Bypass -File "%%p" >"%TMP_OUT%" 2>&1
    if !errorlevel! neq 0 (
        echo [ERROR] %%p code=!errorlevel! >> "%LOG_FILE%"
        type "%TMP_OUT%" >> "%LOG_FILE%"
    ) else (
        echo [OK] %%p >> "%LOG_FILE%"
    )
)

del "%TMP_OUT%" >nul 2>&1

echo. >> "%LOG_FILE%"
echo [END] %DATE% %TIME% >> "%LOG_FILE%"
echo =========================================== >> "%LOG_FILE%"

:: --- Hide RunAfterSetup folder ---
attrib +h "%SCRIPT_DIR%" >nul 2>&1
echo [HIDDEN] %SCRIPT_DIR% >> "%LOG_FILE%"

:: --- Delete self ---
del "%~f0"

endlocal
exit /b
