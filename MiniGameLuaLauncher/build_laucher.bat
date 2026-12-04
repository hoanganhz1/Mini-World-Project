@echo off
setlocal EnableExtensions
chcp 65001 >nul

set "SRC_DIR=%~dp0"
if "%SRC_DIR:~-1%"=="\" set "SRC_DIR=%SRC_DIR:~0,-1%"
cd /d "%SRC_DIR%"

set "OUT_ARG="
set "NO_PAUSE=0"

:parse_args
if "%~1"=="" goto :args_done
if /I "%~1"=="--no-pause" (
    set "NO_PAUSE=1"
) else if "%OUT_ARG%"=="" (
    set "OUT_ARG=%~1"
)
shift
goto :parse_args

:args_done
if "%OUT_ARG%"=="" (
    set "OUT_DIR=%SRC_DIR%\Release"
) else (
    for %%I in ("%OUT_ARG%") do set "OUT_DIR=%%~fI"
)

set "TMP_DIR=%TEMP%\MiniGameLuaLauncher_PyTmp"
if exist "%TMP_DIR%" rmdir /s /q "%TMP_DIR%" 2>nul
mkdir "%TMP_DIR%" >nul 2>nul

echo ============================================================================
echo   BUILD RELEASE: MiniGameLuaLauncher
echo   Source : "%SRC_DIR%"
echo   Output : "%OUT_DIR%"
echo ============================================================================

echo [1/4] Bien dich LuaBridge.dll va Injector.exe (x86)...
call "%SRC_DIR%\build.bat" "%OUT_DIR%"
if errorlevel 1 goto :fail

echo [2/4] Kiem tra Python va PyInstaller...
where python >nul 2>nul
if errorlevel 1 (
    echo [LOI] Khong tim thay Python trong PATH!
    goto :fail
)
python -m pip show pyinstaller >nul 2>nul
if errorlevel 1 (
    echo [INFO] Dang cai dat PyInstaller...
    python -m pip install pyinstaller
    if errorlevel 1 goto :fail
)

echo [3/4] Dong goi MiniGameLuaLauncher.exe vao thu muc Release...
python -m PyInstaller --noconfirm --clean --onefile --windowed --uac-admin ^
    --name "MiniGameLuaLauncher" ^
    --distpath "%OUT_DIR%" ^
    --workpath "%TMP_DIR%\pyi_work" ^
    --specpath "%TMP_DIR%" ^
    "%SRC_DIR%\launcher.py"
if errorlevel 1 goto :fail

echo [4/4] Hoan thien cau truc thu muc Release va don tep tam...
if not exist "%OUT_DIR%\scripts" mkdir "%OUT_DIR%\scripts"
if not exist "%OUT_DIR%\logs" mkdir "%OUT_DIR%\logs"
if exist "%SRC_DIR%\scripts\*.lua" (
    if /I not "%SRC_DIR%"=="%OUT_DIR%" (
        xcopy /E /I /Y "%SRC_DIR%\scripts" "%OUT_DIR%\scripts" >nul
    )
)
if exist "%TMP_DIR%" rmdir /s /q "%TMP_DIR%" 2>nul

echo.
echo [HOAN TAT] Ban build doc lap da san sang tai:
echo   "%OUT_DIR%"
echo   - "%OUT_DIR%\MiniGameLuaLauncher.exe"
echo   - "%OUT_DIR%\bin\Injector.exe"
echo   - "%OUT_DIR%\bin\LuaBridge.dll"
echo   - "%OUT_DIR%\scripts\"
echo   - "%OUT_DIR%\logs\"
echo.
if "%NO_PAUSE%"=="0" pause
exit /b 0

:fail
if exist "%TMP_DIR%" rmdir /s /q "%TMP_DIR%" 2>nul
echo.
echo [LOI] Qua trinh build that bai!
if "%NO_PAUSE%"=="0" pause
exit /b 1
