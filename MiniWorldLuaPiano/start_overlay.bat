@echo off
setlocal
cd /d "%~dp0"

set "GAME_PID="
for /f "tokens=2 delims=|" %%p in ('bin\Injector.exe --list MiniGameApp.exe PianoOverlay.dll ^| findstr /b "PID|"') do (
    set "GAME_PID=%%p"
)

if "%GAME_PID%"=="" (
    echo [LOI] Khong tim thay MiniGameApp.exe dang chay. Hay mo Mini World truoc.
    pause
    exit /b 1
)

echo [GAME] Tim thay MiniGameApp.exe (PID=%GAME_PID%)

for /f "tokens=3 delims=|" %%s in ('bin\Injector.exe --list MiniGameApp.exe PianoOverlay.dll ^| findstr /b "PID|%GAME_PID%|"') do (
    if "%%s"=="0" (
        echo [NAP] Dang nap PianoOverlay.dll doc lap...
        bin\Injector.exe --pid %GAME_PID% "%cd%\bin\PianoOverlay.dll"
    ) else (
        echo [THONG BAO] PianoOverlay.dll da nap san. Bam 'Go DLL' trong game neu muon nap ban moi.
    )
)

echo [XONG] Ngoi vao dan Piano trong game de giao dien moi tu hien.