@echo off
setlocal DisableDelayedExpansion

:: injector.cmd -- runs on first user login, applies all RunAfterSetup scripts
:: Requests UAC elevation, processes scripts, hides the folder, deletes itself.

:: --- UAC elevation check ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Administrator rights required. Restarting via UAC...
    set "ELEV_TARGET=%~f0"
    powershell -NoProfile -Command "Start-Process -FilePath $env:ELEV_TARGET -Verb RunAs"
    exit /b
)

:: --- Resolve Desktop folder (supports OneDrive / redirected Desktop) ---
set "DESKTOP_DIR=%USERPROFILE%\Desktop"
for /f "usebackq delims=" %%d in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')" 2^>nul`) do (
    if not "%%d"=="" set "DESKTOP_DIR=%%d"
)

set "SCRIPT_DIR=%DESKTOP_DIR%\RunAfterSetup"
set "LOG_FILE=%TEMP%\RunAfterSetup.log"
set "TMP_OUT=%TEMP%\_run_output.tmp"

echo =========================================== > "%LOG_FILE%"
echo [Start] %DATE% %TIME% >> "%LOG_FILE%"
echo Scripts from: %SCRIPT_DIR% >> "%LOG_FILE%"
echo =========================================== >> "%LOG_FILE%"
echo. >> "%LOG_FILE%"

if not exist "%SCRIPT_DIR%\" (
    echo [ERROR] Folder not found: %SCRIPT_DIR% >> "%LOG_FILE%"
    echo [ERROR] Folder not found: %SCRIPT_DIR%
    exit /b 1
)

:: ========= 1. .bat / .cmd =========
for %%f in ("%SCRIPT_DIR%\*.cmd" "%SCRIPT_DIR%\*.bat") do (
    if /I not "%%~nxf"=="injector.cmd" (
        call :run_bat "%%~ff"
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

del "%TMP_OUT%" >nul 2>&1

echo. >> "%LOG_FILE%"
echo [END] %DATE% %TIME% >> "%LOG_FILE%"
echo =========================================== >> "%LOG_FILE%"

:: --- Hide RunAfterSetup folder ---
attrib +h "%SCRIPT_DIR%" >nul 2>&1
echo [HIDDEN] %SCRIPT_DIR% >> "%LOG_FILE%"

:: --- Delete self cleanly ---
(goto) 2>nul & del "%~f0"

:run_bat
echo Running %~1...
echo [RUNNING] %~1 >> "%LOG_FILE%"
call "%~1" >"%TMP_OUT%" 2>&1
set "RC=%errorlevel%"
if %RC% neq 0 (
    echo [ERROR] %~1 code=%RC% >> "%LOG_FILE%"
    type "%TMP_OUT%" >> "%LOG_FILE%"
) else (
    echo [OK] %~1 >> "%LOG_FILE%"
)
exit /b 0

:run_reg
echo Importing %~1...
echo [IMPORT] %~1 >> "%LOG_FILE%"
reg import "%~1" >"%TMP_OUT%" 2>&1
set "RC=%errorlevel%"
if %RC% neq 0 (
    echo [ERROR] %~1 code=%RC% >> "%LOG_FILE%"
    type "%TMP_OUT%" >> "%LOG_FILE%"
) else (
    echo [OK] %~1 >> "%LOG_FILE%"
)
exit /b 0

:run_ps1
echo Running %~1...
echo [RUNNING] %~1 >> "%LOG_FILE%"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~1" >"%TMP_OUT%" 2>&1
set "RC=%errorlevel%"
if %RC% neq 0 (
    echo [ERROR] %~1 code=%RC% >> "%LOG_FILE%"
    type "%TMP_OUT%" >> "%LOG_FILE%"
) else (
    echo [OK] %~1 >> "%LOG_FILE%"
)
exit /b 0
