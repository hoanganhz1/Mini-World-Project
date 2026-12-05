@echo off
setlocal
cd /d "%~dp0"

if /i "%VSCMD_ARG_TGT_ARCH%"=="x86" (
    where cl.exe >nul 2>&1
    if not errorlevel 1 goto :do_build
)

set "VSWHERE_DIR=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer"
set "VSWHERE=%VSWHERE_DIR%\vswhere.exe"
if not exist "%VSWHERE%" (
    echo [LOI] Khong tim thay vswhere.exe.
    exit /b 1
)

set "PATH=%VSWHERE_DIR%;%PATH%"
set "VSDIR="
for /f "usebackq delims=" %%i in (`vswhere.exe -latest -prerelease -products * -property installationPath`) do set "VSDIR=%%i"
if "%VSDIR%"=="" (
    echo [LOI] Khong tim thay thu muc Visual Studio.
    exit /b 1
)

if not exist "%VSDIR%\VC\Auxiliary\Build\vcvars32.bat" (
    echo [LOI] Khong tim thay vcvars32.bat trong "%VSDIR%".
    exit /b 1
)

call "%VSDIR%\VC\Auxiliary\Build\vcvars32.bat" >nul
if errorlevel 1 exit /b 1

:do_build
if not exist obj mkdir obj
if not exist ..\bin mkdir ..\bin
set "IMGUI=third_party\imgui"
set "MH=third_party\minhook"

echo [1/3] Bien dich MinHook - C, x86...
cl /nologo /c /O2 /MT /Foobj\ ^
    /I"%MH%\include" /I"%MH%\src" ^
    "%MH%\src\buffer.c" ^
    "%MH%\src\hook.c" ^
    "%MH%\src\trampoline.c" ^
    "%MH%\src\hde\hde32.c"
if errorlevel 1 exit /b 1

echo [2/3] Bien dich Dear ImGui + PianoOverlay - C++, x86...
cl /nologo /c /O2 /MT /EHsc /std:c++17 /utf-8 /DNOMINMAX /Foobj\ ^
    /I"%IMGUI%" /I"%IMGUI%\backends" /I"%MH%\include" /I"%MH%\src" ^
    "%IMGUI%\imgui.cpp" ^
    "%IMGUI%\imgui_draw.cpp" ^
    "%IMGUI%\imgui_tables.cpp" ^
    "%IMGUI%\imgui_widgets.cpp" ^
    "%IMGUI%\backends\imgui_impl_win32.cpp" ^
    "%IMGUI%\backends\imgui_impl_dx11.cpp" ^
    "src\dllmain.cpp"
if errorlevel 1 exit /b 1

echo [3/3] Lien ket bin\PianoOverlay.dll...
link /nologo /DLL /OUT:"..\bin\PianoOverlay.dll" obj\*.obj d3d11.lib dxgi.lib user32.lib gdi32.lib
if errorlevel 1 exit /b 1

echo.
echo [THANH CONG] Da tao: ..\bin\PianoOverlay.dll