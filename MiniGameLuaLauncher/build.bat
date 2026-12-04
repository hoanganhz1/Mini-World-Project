@echo off
setlocal EnableExtensions
chcp 65001 >nul

set "SRC_DIR=%~dp0"
if "%SRC_DIR:~-1%"=="\" set "SRC_DIR=%SRC_DIR:~0,-1%"
cd /d "%SRC_DIR%"

if "%~1"=="" (
    set "OUT_DIR=%SRC_DIR%\Release"
) else (
    for %%I in ("%~1") do set "OUT_DIR=%%~fI"
)

set "TMP_DIR=%TEMP%\MiniGameLuaLauncher_CppTmp"
if exist "%TMP_DIR%" rmdir /s /q "%TMP_DIR%" 2>nul
mkdir "%TMP_DIR%" >nul 2>nul

if not exist "%OUT_DIR%\bin" mkdir "%OUT_DIR%\bin"
if not exist "%OUT_DIR%\scripts" mkdir "%OUT_DIR%\scripts"
if not exist "%OUT_DIR%\logs" mkdir "%OUT_DIR%\logs"

echo [C++] Thu muc dau ra: "%OUT_DIR%"

set "HAS_MSVC_X86=0"
where cl >nul 2>nul
if %errorlevel%==0 (
    cl 2>&1 | findstr /C:"for x86" >nul 2>nul
    if not errorlevel 1 set "HAS_MSVC_X86=1"
)

if "%HAS_MSVC_X86%"=="1" goto :build_msvc

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" goto :try_mingw

set "VS_PATH="
for /f "usebackq delims=" %%I in (`"%VSWHERE%" -latest -prerelease -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VS_PATH=%%I"
if "%VS_PATH%"=="" (
    for /f "usebackq delims=" %%I in (`"%VSWHERE%" -latest -prerelease -products * -property installationPath`) do set "VS_PATH=%%I"
)
if "%VS_PATH%"=="" goto :try_mingw

if exist "%VS_PATH%\VC\Auxiliary\Build\vcvars32.bat" (
    echo [MSVC] Dang nap moi truong x86 tu: "%VS_PATH%"
    call "%VS_PATH%\VC\Auxiliary\Build\vcvars32.bat" >nul
    cd /d "%SRC_DIR%"
) else if exist "%VS_PATH%\VC\Auxiliary\Build\vcvarsall.bat" (
    echo [MSVC] Dang nap moi truong x86 tu: "%VS_PATH%"
    call "%VS_PATH%\VC\Auxiliary\Build\vcvarsall.bat" x86 >nul
    cd /d "%SRC_DIR%"
)

where cl >nul 2>nul
if %errorlevel%==0 (
    cl 2>&1 | findstr /C:"for x86" >nul 2>nul
    if not errorlevel 1 goto :build_msvc
)

:try_mingw
where i686-w64-mingw32-g++ >nul 2>nul
if %errorlevel%==0 goto :build_mingw

echo [LOI] Khong tim thay trinh bien dich x86 (cl.exe hoac i686-w64-mingw32-g++).
echo Hay cai dat Visual Studio C++ Build Tools (x86) hoac chay trong "x86 Native Tools Command Prompt for VS".
if exist "%TMP_DIR%" rmdir /s /q "%TMP_DIR%" 2>nul
exit /b 1

:build_msvc
echo [MSVC x86] Dang bien dich LuaBridge.dll va Injector.exe...
cl /nologo /O2 /MT /LD /EHa "%SRC_DIR%\dll\LuaBridge.cpp" /Fe:"%OUT_DIR%\bin\LuaBridge.dll" /Fo:"%TMP_DIR%\LuaBridge.obj" /link /DLL /IMPLIB:"%TMP_DIR%\LuaBridge.lib"
if errorlevel 1 goto :build_fail

cl /nologo /O2 /MT /EHsc "%SRC_DIR%\injector\Injector.cpp" /Fe:"%OUT_DIR%\bin\Injector.exe" /Fo:"%TMP_DIR%\Injector.obj" /link shell32.lib user32.lib
if errorlevel 1 goto :build_fail

if exist "%TMP_DIR%" rmdir /s /q "%TMP_DIR%" 2>nul
echo [C++] Hoan tat! File nam tai "%OUT_DIR%\bin\"
exit /b 0

:build_mingw
echo [MinGW x86] Dang bien dich LuaBridge.dll va Injector.exe...
i686-w64-mingw32-g++ -O2 -shared -static -std=c++17 "%SRC_DIR%\dll\LuaBridge.cpp" -o "%OUT_DIR%\bin\LuaBridge.dll"
if errorlevel 1 goto :build_fail

i686-w64-mingw32-g++ -O2 -static -std=c++17 "%SRC_DIR%\injector\Injector.cpp" -o "%OUT_DIR%\bin\Injector.exe" -lshell32 -luser32
if errorlevel 1 goto :build_fail

if exist "%TMP_DIR%" rmdir /s /q "%TMP_DIR%" 2>nul
echo [C++] Hoan tat! File nam tai "%OUT_DIR%\bin\"
exit /b 0

:build_fail
if exist "%TMP_DIR%" rmdir /s /q "%TMP_DIR%" 2>nul
exit /b 1
