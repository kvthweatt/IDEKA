@echo off
setlocal EnableDelayedExpansion

set "SCRIPT_DIR=%~dp0"
set "VERSION_FILE=%SCRIPT_DIR%version.txt"
if not "%~1"=="" set "VERSION_FILE=%~1"

if not exist "%VERSION_FILE%" (
    echo [ERROR] version.txt not found: %VERSION_FILE%
    exit /b 1
)

if not defined IDEKA_SRCDIR (
    echo [ERROR] IDEKA_SRCDIR is not set.
    exit /b 1
)

REM --- Extract IDEKA_COMPILER_VERSION ---
set "VER="
for /f "usebackq tokens=1,* delims==" %%A in ("%VERSION_FILE%") do (
    set "LINE=%%A"
    set "REST=%%B"
    if not "!LINE!"=="" (
        echo !LINE! | findstr /r /c:"IDEKA_COMPILER_VERSION" >nul
        if not errorlevel 1 (
            set "REST=!REST:*"=!"
            for /f "tokens=1 delims=," %%V in ("!REST!") do set "VER=%%V"
        )
    )
)

if defined VER set "VER=!VER:"=!"

if not defined VER (
    echo [ERROR] Could not parse IDEKA_COMPILER_VERSION from %VERSION_FILE%
    exit /b 1
)

echo [INFO] IDEKA_COMPILER_VERSION = !VER!

set "SRC_ROOT=%IDEKA_SRCDIR%\src\compiler\v!VER!"
set "DST_CORE=%IDEKA_SRCDIR%\src\compiler"
set "DST_ENTRY=%IDEKA_SRCDIR%"

if not exist "%SRC_ROOT%\core" (
    echo [ERROR] Missing: %SRC_ROOT%\core
    exit /b 1
)
if not exist "%SRC_ROOT%\entrypoint" (
    echo [ERROR] Missing: %SRC_ROOT%\entrypoint
    exit /b 1
)

echo [INFO] Copying core -> %DST_CORE%
if not exist "%DST_CORE%\core" mkdir "%DST_CORE%\core"
for %%F in ("%SRC_ROOT%\core\*") do (
    copy /Y "%%F" "%DST_CORE%\core\" >nul
    if errorlevel 1 ( echo [ERROR] failed: %%F & exit /b 1 )
)

echo [INFO] Copying entrypoint -> %DST_ENTRY%
if not exist "%DST_ENTRY%\entrypoint" mkdir "%DST_ENTRY%\entrypoint"
for %%F in ("%SRC_ROOT%\entrypoint\*") do (
    copy /Y "%%F" "%DST_ENTRY%\entrypoint\" >nul
    if errorlevel 1 ( echo [ERROR] failed: %%F & exit /b 1 )
)

echo [OK] Done. Version = !VER!
endlocal
exit /b 0