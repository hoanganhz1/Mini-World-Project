# MiniGameLuaLauncher (`MiniGameApp Lua Launcher v4`)

Công cụ tiêm DLL, móc nối hàm nội tiến trình (mid-function hook) và thực thi mã Lua trực tiếp trên **Main Thread** của game `MiniGameApp.exe` (x86 / 32-bit), hỗ trợ **Multi-PID / Multi-Tab Game**, **streaming log thời gian thực**, **hàng đợi FIFO**, **bảo vệ chống treo bằng `lua_sethook`** và vòng đời **`on_stop` / `Stop All`**, kèm IDE nhẹ bằng Python/Tkinter và bộ phím tắt toàn cục qua Win32 API.

Tài liệu này mô tả chi tiết **kiến trúc tổng thể**, **các lõi kỹ thuật chuyên sâu**, **giao thức nhị phân**, **quy trình biên dịch/đóng gói** và **lưu ý bảo trì về sau**.

---

## Mục lục

1. [Tổng quan kiến trúc hệ thống](#1-tổng-quan-kiến-trúc-hệ-thống)
2. [Cấu trúc thư mục & thành phần tệp](#2-cấu-trúc-thư-mục--thành-phần-tệp)
3. [Phân tích các lõi kỹ thuật](#3-phân-tích-các-lõi-kỹ-thuật)
   - [Lõi 1: Process Discovery & DLL Injector (`injector/Injector.cpp`)](#31-lõi-1-process-discovery--dll-injector-injectorinjectorcpp)
   - [Lõi 2: In-Process Hook, Thread Sync, Guard Hook & Streaming Log (`dll/LuaBridge.cpp`)](#32-lõi-2-in-process-hook-thread-sync-guard-hook--streaming-log-dllluabridgecpp)
   - [Lõi 3: Giao thức Named Pipe nhị phân](#33-lõi-3-giao-thức-named-pipe-nhị-phân)
   - [Lõi 4: Launcher IDE, Multi-Tab Game, Hotkey Engine & Log Reader (`launcher.py`)](#34-lõi-4-launcher-ide-multi-tab-game-hotkey-engine--log-reader-launcherpy)
4. [Hướng dẫn Build, Đóng gói & Chạy](#4-hướng-dẫn-build-đóng-gói--chạy)
5. [Cấu hình & Dữ liệu bền vững (`launcher_config.json`)](#5-cấu-hình--dữ-liệu-bền-vững-launcher_configjson)
6. [Bảng phím tắt & Quy ước Script](#6-bảng-phím-tắt--quy-ước-script)
7. [Giới hạn hiện tại & Lưu ý kỹ thuật khi bảo trì](#7-giới-hạn-hiện-tại--lưu-ý-kỹ-thuật-khi-bảo-trì)
8. [Định hướng phát triển về sau (Roadmap)](#8-định-hướng-phát-triển-về-sau-roadmap)

---

## 1. Tổng quan kiến trúc hệ thống

Hệ thống được thiết kế theo mô hình **3 tầng tách biệt**, hỗ trợ kết nối và điều phối **song song nhiều tiến trình `MiniGameApp.exe`** thông qua 2 kênh Named Pipe độc lập trên mỗi PID (1 kênh lệnh hai chiều + 1 kênh log streaming một chiều):

```mermaid
flowchart LR
    subgraph Launcher["Tầng 1: GUI & Điều phối (launcher.py)"]
        UI["4-Tab IDE / Multi-PID / + Game / Stop All"]
        HK["HotkeyEngine (GetAsyncKeyState)"]
        IPC_Client["Win32 Named Pipe Client (CMD_EXEC_EX / CMD_STOP)"]
        LOG_Reader["LogPipeManager (Reader theo PID)"]
    end

    subgraph Injector["Tầng 2: Nạp & Khám phá tiến trình (bin/Injector.exe)"]
        LIST["--list (Toolhelp32 + EnumWindows)"]
        GPATH["--game-path (QueryFullProcessImageNameW)"]
        INJ["--pid (NtCreateThreadEx / CreateRemoteThread + LoadLibraryW)"]
    end

    subgraph Game["Tầng 3: Bên trong mỗi MiniGameApp.exe (x86)"]
        PIPE["PipeServerThread (PIPE_UNLIMITED_INSTANCES)"]
        QUEUE["ExecWorkerThread (FIFO Queue <= 16)"]
        LOGP["LogPipeThread (Stream Queue <= 1024)"]
        HOOK["ASM HookStub tại DebugDataMgr::renderUI + 0x81"]
        MAIN["ExecutePendingOnMainThread + LuaExecGuardHook"]
        LUA["Lua VM (liblua.dll / lua51.dll)"]
    end

    UI -->|"Quét PID / Dò đường dẫn game"| LIST
    UI -->|"Lấy path .exe đang chạy"| GPATH
    UI -->|"Inject song song đa PID"| INJ
    INJ -->|"NtCreateThreadEx(LoadLibraryW)"| PIPE
    HK -->|"Trigger tới các PID mục tiêu"| IPC_Client
    UI -->|"F5 / Shift+F5 / Ping / Unload"| IPC_Client
    IPC_Client <-->|"\\.\pipe\MiniGameLuaBridge_<PID>"| PIPE
    PIPE -->|"CMD_EXEC / CMD_EXEC_EX / CMD_STOP"| QUEUE
    PIPE -->|"CMD_STOP: đặt g_cancelRequested = 1"| MAIN
    QUEUE -->|"g_status = STATE_QUEUED + Wait Event"| HOOK
    HOOK -->|"fxsave / align stack"| MAIN
    MAIN -->|"xpcall + setfenv + lua_sethook + SEH"| LUA
    LUA -->|"__lb_pipe_emit(print)"| LOGP
    LOGP -->|"\\.\pipe\MiniGameLuaLog_<PID>"| LOG_Reader
    MAIN -->|"SetEvent(g_doneEvent)"| QUEUE
```

### Luồng vòng đời thực thi & dừng script (`CMD_EXEC_EX` / `CMD_STOP`)

```mermaid
sequenceDiagram
    participant User as Người dùng / HotkeyEngine
    participant Py as launcher.py
    participant Pipe as PipeServerThread
    participant Exec as ExecWorkerThread
    participant LogT as LogPipeThread
    participant Main as Main Thread (HookStub)
    participant VM as Lua VM

    User->>Py: Nhấn F5 / Shift+F5 hoặc Hotkey
    Py->>Py: validate_lua() (trống, >4MiB, byte NUL)
    Py->>Pipe: Packet [CMD_EXEC_EX, len, flags, guardTimeoutMs, UTF-8 Lua]
    Pipe->>Pipe: ValidateScript() -> đẩy ExecJob vào g_execQueue (FIFO)
    Exec->>Exec: Pop ExecJob -> WrapUserScript() (1-line prologue + setfenv)
    Exec->>Exec: ResetEvent(g_doneEvent), g_status = STATE_QUEUED (1)

    Note over Main: Frame tiếp theo tại DebugDataMgr::renderUI + 0x81
    Main->>Main: g_busy = 1, fxsave, căn chỉnh stack 16-byte
    Main->>VM: Resolve Director -> lua_State -> RegisterCEmitHelper()
    Main->>VM: Bật lua_sethook(LUA_MASKCOUNT, 50000) + xpcall [__try/__except]
    VM-->>LogT: print() -> __lb_pipe_emit -> g_logQueue
    LogT-->>Py: Stream frame [len, UTF-8] qua MiniGameLuaLog_<PID>
    VM-->>Main: return value hoặc Traceback (đã làm sạch số dòng)
    Main->>VM: Tắt lua_sethook(nullptr, 0, 0)
    Main->>Main: g_status = STATE_DONE / STATE_ERROR, SetEvent(g_doneEvent)
    Main->>Main: fxrstor, g_busy = 0, jmp g_prevEntry

    Exec->>Exec: Ghi capturedPrints + reply ra logs\last_output.txt
    Exec-->>Py: Packet [status_code, msg_len, msg (<=128KiB)]
    Py-->>User: Cập nhật LogPanel & Status Bar

    Note over User,VM: Khi nhấn Stop All (Shift+F5)
    Py->>Pipe: CMD_STOP
    Pipe->>Main: g_cancelRequested = 1 (LuaExecGuardHook ngắt ngay frame đang chạy)
    Pipe->>Exec: Xả queue cũ (-8), đẩy BuildStopAllScript() tăng epoch + chạy on_stop()
```

---

## 2. Cấu trúc thư mục & thành phần tệp

### Mã nguồn hiện có trong repository

| Đường dẫn | Ngôn ngữ / Công cụ | Vai trò |
|---|---|---|
| [`launcher.py`](launcher.py) | Python 3, Tkinter, Win32 `ctypes` | Ứng dụng IDE 4 tab (~4,122 dòng): hỗ trợ Multi-PID, mở thêm cửa sổ game (`+ Game`), `LogPipeManager` đọc log streaming, `Stop All`, `LuaEditorPane` tô màu theo viewport & tìm kiếm Regex, `HotkeyEngine`, `ConfigStore`. |
| [`dll/LuaBridge.cpp`](dll/LuaBridge.cpp) | C++17 (x86), Inline ASM, Win32 API | DLL nội tiến trình (~1,473 dòng): resolve địa chỉ game + optional Lua C-API (`lua_sethook`, `lua_pushcclosure`, `lua_setfield`...), mid-function hook, SEH, hàng đợi FIFO, streaming log pipe, sandbox `setfenv`, epoch `on_stop`. |
| [`injector/Injector.cpp`](injector/Injector.cpp) | C++17 (x86), Win32 API | CLI (~285 dòng): liệt kê `MiniGameApp.exe` (`--list`), lấy đường dẫn `.exe` đang chạy (`--game-path`), và inject DLL qua `NtCreateThreadEx` (fallback `CreateRemoteThread`) + `LoadLibraryW` (`--pid`). |
| [`build.bat`](build.bat) | Batch (MSVC / MinGW x86) | Tự tìm Visual Studio x86 qua `vswhere` (hoặc MinGW), biên dịch `bin\LuaBridge.dll` & `bin\Injector.exe` ra thư mục đích (mặc định `..\MiniGameLuaLauncher_Release`); tệp trung gian đặt trong `%TEMP%`. |
| [`build_laucher.bat`](build_laucher.bat) | Batch + PyInstaller | Build toàn bộ dự án chỉ với 1 lần chạy: gọi `build.bat` + đóng gói `MiniGameLuaLauncher.exe` (UAC admin) ra thư mục đích (mặc định `..\MiniGameLuaLauncher`), tự bỏ qua `xcopy scripts` nếu build thẳng vào thư mục nguồn. *(Lưu ý tên tệp gốc là `build_laucher.bat`)*. |

### Cấu trúc thư mục khi build / runtime

```text
MiniGameLuaLauncher/              # Hoặc thư mục Release chỉ định riêng khi build
├── MiniGameLuaLauncher.exe       # Bản đóng gói PyInstaller (1-file, UAC admin)
├── bin/
│   ├── Injector.exe              # Tool CLI x86 để list PID, lấy game path & inject DLL
│   └── LuaBridge.dll             # DLL x86 tiêm vào MiniGameApp.exe
├── scripts/                      # Thư mục lưu các file .lua người dùng
├── logs/
│   └── last_output.txt           # Output/lỗi đầy đủ (gồm cả print streaming) của lần chạy gần nhất
└── launcher_config.json          # Tự sinh khi chạy: cấu hình, game_exe_path, tab mở, ghim và hotkeys
```

---

## 3. Phân tích các lõi kỹ thuật

### 3.1. Lõi 1: Process Discovery & DLL Injector (`injector/Injector.cpp`)

`Injector.exe` biên dịch ở kiến trúc **32-bit x86** (`_WIN32_WINNT 0x0600`) để đồng bộ không gian địa chỉ, bảng export `LoadLibraryW` và định dạng PE với tiến trình đích `MiniGameApp.exe`.

#### Các chế độ dòng lệnh (CLI Modes)

Phân tích tham số Unicode qua `CommandLineToArgvW`:

1. **Liệt kê tiến trình (`--list`)**:
   ```text
   Injector.exe --list [ProcessName] [DllBaseName]
   ```
   - Mặc định: `ProcessName = MiniGameApp.exe`, `DllBaseName = LuaBridge.dll`.
   - Quét PID bằng `CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0)`.
   - Kiểm tra DLL đã nạp hay chưa bằng `CreateToolhelp32Snapshot(TH32CS_SNAPMODULE | TH32CS_SNAPMODULE32, pid)`.
   - Lấy tiêu đề cửa sổ chính đầu tiên đang hiển thị qua `EnumWindows` (thay ký tự `|`, `\r`, `\n` thành khoảng trắng).
   - Chuẩn đầu ra `stdout` (UTF-8):
     ```text
     PID|<pid>|<0 hoặc 1>|<WindowTitle>
     ```

2. **Lấy đường dẫn tệp thực thi đang chạy (`--game-path`)**:
   ```text
   Injector.exe --game-path [ProcessName]
   ```
   - Mở tiến trình khớp `ProcessName` đầu tiên với quyền `PROCESS_QUERY_LIMITED_INFORMATION` và gọi `QueryFullProcessImageNameW`.
   - In đường dẫn đầy đủ dạng UTF-8 ra `stdout` (dùng cho tính năng **+ Game** mở nhiều cửa sổ game mà không phụ thuộc đường dẫn cố định).

3. **Inject theo PID chỉ định (`--pid`)**:
   ```text
   Injector.exe --pid <PID> <DllPath>
   ```
   - Tránh nạp trùng thông qua `IsModuleLoaded(pid, baseName)`.
   - Cấp phát vùng nhớ đường dẫn UTF-16 (`VirtualAllocEx` -> `WriteProcessMemory`).
   - Resolve `NtCreateThreadEx` từ `ntdll.dll` để tạo luồng từ xa gọi `kernel32!LoadLibraryW`; tự động fallback sang `CreateRemoteThread` nếu `NtCreateThreadEx` không khả dụng hoặc thất bại.
   - Đợi tối đa `10,000 ms` (`WaitForSingleObject`) và đọc `GetExitCodeThread`: nếu `exitCode == 0`, kết luận `LoadLibraryW` thất bại.

4. **Chế độ tương thích cũ**:
   ```text
   Injector.exe [ProcessName] [DllPath]
   ```
   - Tự tìm PID đầu tiên khớp `ProcessName` và gọi `InjectIntoPid`.

#### Mã thoát (Exit Codes) của `Injector.exe`

| Mã thoát | Ý nghĩa |
|---|---|
| `0` | Thành công (hoặc DLL đã được nạp sẵn vào PID đó; hoặc tìm thấy đường dẫn ở `--game-path`). |
| `1` | Không đọc được tham số dòng lệnh hoặc không tìm thấy file DLL. |
| `2` | PID không hợp lệ hoặc tiến trình đích chưa chạy. |
| `3` | `OpenProcess` thất bại (thường do thiếu quyền Administrator). |
| `4` | `VirtualAllocEx` thất bại. |
| `5` | `WriteProcessMemory` thất bại. |
| `6` | Tạo luồng từ xa thất bại (`NtCreateThreadEx` và `CreateRemoteThread` đều lỗi). |
| `7` | `LoadLibraryW` trong tiến trình đích trả về `0` (sai kiến trúc hoặc lỗi `DllMain`/dependency). |

---

### 3.2. Lõi 2: In-Process Hook, Thread Sync, Guard Hook & Streaming Log (`dll/LuaBridge.cpp`)

#### A. Khởi tạo an toàn ngoài Loader Lock
Trong `DllMain` (`DLL_PROCESS_ATTACH`), DLL chỉ gọi `DisableThreadLibraryCalls` và tạo `PipeServerThread`. Toàn bộ việc resolve module, cài hook, khởi tạo `CRITICAL_SECTION` (`g_execCs`, `g_logCs`, `g_jobLogCs`), và khởi tạo 2 luồng nền (`LogPipeThread`, `ExecWorkerThread`) đều thực hiện bên ngoài Loader Lock.

#### B. Phân giải địa chỉ & Hàm Lua C-API mở rộng (`ResolveGameFunctions`)
1. **Các hàm bắt buộc (kiểm tra chữ ký byte)**:

| Module | Thành phần | RVA / Cơ chế tìm | Chữ ký byte kiểm tra | Kiểu gọi / Ghi chú |
|---|---|---|---|---|
| `libSandboxEngineDriver.dll` | `GetDriver` | RVA `0x058420` | `A1` | `__cdecl void* ()` |
| `libSandboxEngineDriver.dll` | `Director::getLuaState` | RVA `0x20B4A0` | `8B 49 08` | `__thiscall void* (void* director)` (`director = *(driver + 0x0C)`) |
| `libMiniBaseEngine.dll` | `IsMainThread` | RVA `0x24EE10` | `55 8B EC 6A FF` | `__cdecl uint8_t (void* L)` |
| `liblua.dll` / `lua51.dll` | `lua_gettop`, `lua_settop`, `luaL_loadstring`, `lua_vcontext`, `lua_vpcall` | `GetProcAddress` -> fallback RVA (nếu `liblua.dll`) | Prologs x86 chuẩn | RVA `0x17F0`, `0x2330`, `0x35B0`, `0x2740`, `0x2750` |
| `liblua.dll` / `lua51.dll` | `lua_tolstring` | `GetProcAddress` | — | Đọc chuỗi output/lỗi/tham số từ Lua stack |

2. **Các hàm Lua 5.1 C-API tùy chọn (chỉ qua `GetProcAddress`, không fail attach nếu thiếu)**:
   - `lua_pushcclosure`, `lua_setfield`, `lua_rawset`, `lua_pushlstring`: dùng để `RegisterCEmitHelper(L)` đăng ký closure C `_G.__lb_pipe_emit` (đẩy dòng `print()` trực tiếp vào `g_logQueue` -> `LogPipeThread`).
   - `lua_sethook`, `lua_error`, `luaL_error`: dùng cho `LuaExecGuardHook` ngắt script vượt ngưỡng thời gian hoặc khi có `CMD_STOP`.

#### C. Mid-Function Hook & Trampoline (`InstallHook` / `HookStub`)
- Vẫn giữ nguyên cơ chế mid-function hook tại `DebugDataMgr::renderUI + 0x81` (`libSandboxEngine.dll`):
  - Hỗ trợ cấp trampoline 16-byte cho 5 byte gốc `{0xF3, 0x0F, 0x10, 0x40, 0x2C}` hoặc hook chaining nếu đã có `JMP E9`.
  - Dùng `FreezeOtherThreads()` tạm dừng tối đa 256 luồng khác trong khi vá 5 byte và `FlushInstructionCache`.
  - ASM `HookStub` bảo toàn cờ, thanh ghi (`pushfd`/`pushad`), lưu/khôi phục FPU/MMX/SSE (`fxsave`/`fxrstor`), căn chỉnh stack 16-byte rồi gọi `ExecutePendingOnMainThread()`.

#### D. Hàng đợi FIFO (`ExecWorkerThread`), Streaming Log (`LogPipeThread`) & Unload sạch
- **`PipeServerThread`**: mở Named Pipe với `PIPE_UNLIMITED_INSTANCES` để luôn nhận ngay các lệnh `CMD_PING`, `CMD_STOP`, `CMD_UNLOAD` và `CMD_EXEC`/`CMD_EXEC_EX` mà không bị block khi một script khác đang chạy.
- **`ExecWorkerThread`**: lấy tuần tự từng `ExecJob` từ `g_execQueue` (tối đa `MAX_EXEC_QUEUE = 16`), bọc script, đặt `g_status = STATE_QUEUED`, chờ `g_doneEvent` (timeout `max(5000, guardTimeoutMs + 2500)` ms), tổng hợp `g_jobCapturedPrints` + `g_replyText`, ghi `logs\last_output.txt` (tối đa `2 MiB` phần captured prints), rồi phản hồi cho `hPipe` tương ứng.
- **`LogPipeThread`**: phục vụ `\\.\pipe\MiniGameLuaLog_<PID>`, đánh thức qua `g_logEvent` và gửi các bản ghi từ `g_logQueue` (tối đa `MAX_LOG_QUEUE = 1024`) theo thời gian thực ngay khi client kết nối.
- **Gỡ hook (`CMD_UNLOAD`)**:
  - `UninstallHook()` đặt `g_active = 0`, `g_cancelRequested = 1`, đợi `g_busy == 0` (tối đa `500 ms`), kiểm tra `OwnsHookJmp()`, khôi phục 5 byte gốc, đợi `60 ms` và giải phóng `g_trampoline`.
  - `StopWorkerThreadsBeforeUnload()` đặt `g_shuttingDown = 1`, kích hoạt các event chờ (và thực hiện dummy connect vào `LogPipe` để thoát `ConnectNamedPipe`), đợi `ExecWorkerThread` và `LogPipeThread` kết thúc, xả các job tồn với mã `-7`, rồi gọi `FreeLibraryAndExitThread`.

#### E. Bảo vệ Anti-Freeze (`LuaExecGuardHook`), Sandbox `setfenv` & Epoch `on_stop` (`WrapUserScript`)
1. **Thay thế bộ lọc Regex `while true` bằng Hook Guard**:
   - Trước khi chạy `lua_vpcall`, nếu `enableGuard == true` (hoặc có cờ cancel) và resolve được `lua_sethook`: gắn `LuaExecGuardHook` với `LUA_MASKCOUNT (8)` mỗi `50,000` VM instructions.
   - Trong `LuaExecGuardHook`: nếu `g_cancelRequested != 0` hoặc `GetTickCount64() - g_execStartTick >= g_currentJobTimeoutMs` (mặc định `2500 ms` trên một frame Main Thread), gọi `luaL_error` (hoặc `lua_pushlstring` + `lua_error`) để thoát sạch về `xpcall`.
   - Nếu `liblua.dll` không export `lua_sethook`, `WrapUserScript` tự chèn fallback dùng `debug.sethook` + `os.clock()` (mỗi `100,000` instructions) và gỡ trong `__lb_fin`.
   - Các vòng lặp chạy nền trong `threadpool:work(function() while true do ... threadpool:wait(0.1) end end)` không giữ Main Thread nên **chạy bình thường mà không bị chặn**.
2. **Sandbox `setfenv` & Streaming `print()` không làm hỏng `_G.print` gốc**:
   - Toàn bộ prologue của `WrapUserScript` nằm trên **1 dòng duy nhất** để bảo toàn số dòng lỗi 1-to-1.
   - Đóng gói code người dùng thành `local function __lb_user(...) <code>\nend` và gán môi trường bằng `setfenv(__lb_user, __lb_env)` với metatable `{__index = _G, __newindex = _G}`:
     - `_G.print` của game hoàn toàn không bị ghi đè (an toàn ngay cả khi xảy ra SEH exception).
     - Các callback/timer/sự kiện do script người dùng tạo ra tự kế thừa `__lb_env.print`: mọi lời gọi `print(...)` sau khi script chính trả về vẫn tiếp tục stream về Console qua `_G.__lb_pipe_emit`.
     - Khi không có client nối `LogPipe` (`g_logClientConnected == 0`), `print()` tự động gom vào `__lb_o` để trả về qua `CMD_EXEC`/`CMD_EXEC_EX` như trước.
   - Hàm `__lb_clean` (và `CleanLuaErrorText` phía C++) chuẩn hóa `[string "..."]:<line>:` thành `line <line>: `.
3. **Vòng đời `on_stop` & Theo dõi biến cờ tự động**:
   - Cung cấp `on_stop(cb)`, `LuaExecOnStop(cb)`, `should_run()`, `luaexec_should_run()` dựa trên `_G.__lb_stop_epoch` và `_G.__lb_stop_cbs`.
   - Khi bật `trackStopGlobals`, `ExtractTrackedStopGlobals()` quét `_G.<name> =` / `_G["<name>"] =` với các hậu tố `_enabled`, `_running`, `_active`, `_loop`, `flag`, hoặc biến `generation` / dạng tăng counter `(_G.x or 0) + 1` để tự đăng ký callback reset khi nhấn **Stop All**.
   - Khi nhận `CMD_STOP`, `BuildStopAllScript()` tăng `_G.__lb_stop_epoch`, gọi ngược thứ tự toàn bộ `on_stop` callbacks qua `pcall`, và dọn luôn các hook chuẩn của Launcher (`_G.__ORIG_ONCLICK_ANIM`, `_G.__LIGHTNING_MOUSE_LISTENER`, `_G.__LIVE_ORIG`).

---

### 3.3. Lõi 3: Giao thức Named Pipe nhị phân

Hệ thống sử dụng 2 Named Pipe cho mỗi tiến trình game (`<PID>`):
- **Kênh lệnh (Duplex)**: `\\.\pipe\MiniGameLuaBridge_<PID>` (`PIPE_ACCESS_DUPLEX`, `PIPE_TYPE_BYTE | PIPE_READMODE_BYTE | PIPE_WAIT`, `PIPE_UNLIMITED_INSTANCES`, buffer `256 KiB`).
- **Kênh log real-time (Outbound)**: `\\.\pipe\MiniGameLuaLog_<PID>` (`PIPE_ACCESS_OUTBOUND`, `PIPE_TYPE_BYTE | PIPE_READMODE_BYTE | PIPE_WAIT`, `1` instance, buffer `256 KiB`).

#### Định dạng gói tin kênh lệnh (Little-Endian)

**Request (`launcher.py` -> `LuaBridge.dll`)**:
```text
+-------------------+-------------------+-------------------------------+
| cmd (uint32, 4B)  | len (uint32, 4B)  | payload (bytes, len B)        |
+-------------------+-------------------+-------------------------------+
```
- `CMD_EXEC = 1`: `payload` là mã Lua UTF-8 (`< 4 MiB`, không trống, không byte `0x00`), chạy với cấu hình mặc định (`guard = true`, `trackGlobals = true`, `guardTimeoutMs = 2500`).
- `CMD_PING = 2`: `len = 0`, kiểm tra sức khỏe hook và trả `PONG - LuaBridge v4 san sang (...)`.
- `CMD_UNLOAD = 3`: `len = 0`, tháo mid-function hook, dừng worker threads và unload `LuaBridge.dll`.
- `CMD_STOP = 4`: `len = 0`, đặt `g_cancelRequested = 1` ngay lập tức, hủy các job chờ trong `g_execQueue` (trả mã `-8`), và chạy `BuildStopAllScript()` trên Main Thread.
- `CMD_EXEC_EX = 5`: `payload` gồm **8 byte header** + mã Lua UTF-8:
  ```text
  +--------------------+-------------------------+---------------------------+
  | flags (uint32, 4B) | guardTimeoutMs (u32,4B) | lua_code (UTF-8, len-8 B) |
  +--------------------+-------------------------+---------------------------+
  ```
  - `EXEC_FLAG_GUARD (1 << 0)`: bật/tắt `LuaExecGuardHook` theo cài đặt `block_infinite_loop`.
  - `EXEC_FLAG_TRACK_GLOBAL (1 << 1)`: bật/tắt tự theo dõi biến `_G.*` cho `Stop All`.
  - `guardTimeoutMs`: giới hạn ms mỗi frame trên Main Thread (hợp lệ trong khoảng `200..30000 ms`).

**Response (`LuaBridge.dll` -> `launcher.py`)**:
```text
+---------------------+---------------------+-----------------------------+
| status (int32, 4B)  | msg_len (uint32, 4B)| msg (UTF-8 bytes, msg_len B)|
+---------------------+---------------------+-----------------------------+
```
- Kết quả đầy đủ (bao gồm `g_jobCapturedPrints` + return/error) luôn được ghi ra `logs\last_output.txt`.
- Nếu `msg` vượt quá `128 KiB` (`MAX_PIPE_REPLY`), phản hồi qua Pipe được cắt gọn kèm thông báo trỏ về `logs\last_output.txt`.

#### Định dạng gói tin kênh log streaming (`MiniGameLuaLog_<PID>`)

```text
+-----------------------+-----------------------------------+
| msg_len (uint32, 4B)  | line (UTF-8 bytes, msg_len B)     |
+-----------------------+-----------------------------------+
```

#### Bảng mã trạng thái trả về (`status` & `phase`)

| `status` | Ý nghĩa |
|---|---|
| `0` | Thực thi / Ping / Stop All / Unload thành công. |
| `-1` | Lỗi khởi tạo hook (`g_initError`: thiếu DLL game hoặc sai chữ ký byte offset). |
| `-2` | Không thể gỡ hook an toàn (Main Thread vẫn đang bận hoặc có hook khác chèn lên `renderUI + 0x81`). |
| `-3` | `ValidateScript` từ chối hoặc `CMD_EXEC_EX` thiếu header (`trống`, `> 4 MiB`, chứa NUL). |
| `-4` | Hàng đợi `g_execQueue` đã đầy (`>= 16` lệnh) hoặc `g_status != STATE_IDLE`. |
| `-5` | Quá thời gian chờ (`max(5000, guardTimeoutMs + 2500)` ms) và đã kích hoạt `g_cancelRequested = 1`. |
| `-6` hoặc `> 0` | Lỗi Lua / Engine (`phase=1`: lỗi load/cú pháp; `phase=2`: lỗi runtime/xpcall/ngắt guard; `phase=11`: sai Main Thread; `phase=12..14`: không lấy được Driver/Director/`lua_State`; `phase=99`: SEH Exception). |
| `-7` | `LuaBridge.dll` đang trong quá trình gỡ bỏ (`CMD_UNLOAD`). |
| `-8` | Lệnh đang nằm trong hàng đợi bị hủy do nhận yêu cầu `CMD_STOP` (`Stop All`). |
| `-99` | Lệnh `cmd` không hợp lệ (Launcher tự fallback sang `CMD_EXEC` hoặc `CLEANUP_HOOKS_LUA` nếu gặp DLL v3 cũ). |
| `-100` | Độ dài payload vượt quá giới hạn `4 MiB`. |
| `-101` | Lỗi đọc dữ liệu từ Pipe. |

---

### 3.4. Lõi 4: Launcher IDE, Multi-Tab Game, Hotkey Engine & Log Reader (`launcher.py`)

`launcher.py` (`4,122` dòng) giữ bố cục **Dark Mode Slate Zero-Sidebar 4-Tab** (`Code & Log`, `Phím tắt`, `Thư viện`, `Cài đặt`) với các năng lực nâng cao:

1. **Quản lý Multi-PID & Mở nhiều cửa sổ game (`+ Game` / `MultiPidDialog`)**:
   - **Mở nhiều tab game (`on_launch_game_instance`)**: Nút `+ Game` trên thanh đỉnh (và trong `MultiPidDialog`) tự động tìm `MiniGameApp.exe` qua `Injector.exe --game-path` (tự lưu vào `game_exe_path`), fallback sang `%APPDATA%\miniworldOverseasgame\MiniGameApp.exe` / `%APPDATA%\miniworldgame\MiniGameApp.exe` hoặc hộp thoại chọn file, rồi khởi chạy tiến trình game mới với tham số `game_launch_args` (mặc định `parenthwnd=0`, `cwd` đặt tại thư mục chứa game).
   - **Chọn nhiều tiến trình (`MultiPidDialog`)**: Cho phép chọn 1 hoặc nhiều `PID` đang chạy; các thao tác **Attach**, **Chạy (`F5` / Hotkey)**, **Stop All (`Shift+F5`)** và **Gỡ Hook** thực thi **song song đa luồng** trên tất cả các PID mục tiêu.
   - **Auto-Attach đa cửa sổ (`auto_attach_all`)**: Trong vòng kiểm tra sức khỏe mỗi `1500 ms`, có `auto_attach_backoff_map` theo từng PID để tự động Attach cả những cửa sổ game mới mở thêm mà không spam khi attach lỗi.

2. **`LogPipeManager` & `LogPanel` lọc theo PID**:
   - `LogPipeManager` tự đồng bộ các luồng nền đọc `\\.\pipe\MiniGameLuaLog_<PID>` theo tập `connected_pids` và đẩy log về `ui_queue` (rút mỗi `40 ms`).
   - `LogPanel` lưu `(ts, level, text, pid)`, hỗ trợ bộ lọc mức (`Tất cả`, `Lỗi`, `OK`, `Hotkey`), bộ lọc **theo từng PID** (`Mọi PID` / `PID <id>`), tìm kiếm real-time, và xem file `logs\last_output.txt` (tối đa `512 KiB`).

3. **`HotkeyEngine` hỗ trợ Multi-PID (`GetAsyncKeyState`)**:
   - Poll theo chu kỳ `hotkey_poll_ms` (`10–100 ms`), bắt cạnh lên, hỗ trợ `CTRL / ALT / SHIFT`, `cooldown_ms`, chế độ `1 chạm` / `Bật/Tắt` (`toggle`).
   - Với phạm vi `"game"`, kiểm tra `GetForegroundWindow()` thuộc **bất kỳ PID nào trong tập PID mục tiêu** (`_get_hotkey_target_pids()`).

4. **`LuaEditorPane` (Tối ưu cho script lớn & Tìm kiếm Regex)**:
   - **Viewport Syntax Highlighting**: File `<= 45,000` ký tự tô toàn bộ; file lớn hơn (`> 45,000` ký tự, ví dụ menu vài trăm KB) chỉ tô màu vùng đang hiển thị `±80` dòng quanh viewport với debounce `50–80 ms` để giữ mượt khi cuộn/gõ.
   - **Tìm & Thay thế Regex (`.*`)**: Thanh `Ctrl+F` / `Ctrl+H` hỗ trợ bật/tắt Regex, đếm kết quả (tối đa 2000 highlight) và Replace/Replace All theo Regex.
   - **Tiện ích IDE**: Menu chuột phải (`Undo`, `Redo`, `Cut`, `Copy`, `Paste`, `Xóa`, `Select All`), phóng to/thu nhỏ cỡ chữ (`Ctrl+MouseWheel`, `Ctrl+=`/`Ctrl+-`, `8–22 pt`), nút `▾` chuyển nhanh giữa các tab khi mở nhiều tab, Quick Open (`Ctrl+P`) và Tab Thư viện (`@desc`, ghim script, đồng bộ đổi tên file).

---

## 4. Hướng dẫn Build, Đóng gói & Chạy

### Yêu cầu môi trường
- **Hệ điều hành**: Windows (Win32 API cho cả C++ và Python `ctypes`).
- **Biên dịch C++ (32-bit x86)** — chọn 1 trong 2:
  - **Khuyên dùng**: Visual Studio C++ Build Tools (`cl.exe` x86 — hỗ trợ đầy đủ SEH `__try/__except` qua cờ `/EHa`; `build.bat` tự tìm và nạp `vcvars32.bat` qua `vswhere`).
  - Hoặc MinGW-w64 32-bit (`i686-w64-mingw32-g++`) — *lưu ý: bản build MinGW không kích hoạt nhánh `#if defined(_MSC_VER)` SEH trong `RunLuaProtected`*.
- **Python**: Python 3.10+ (chỉ dùng thư viện chuẩn `tkinter`, `ctypes`, `json`, `subprocess` để chạy trực tiếp `launcher.py`).
- **Đóng gói `.exe`** (tùy chọn): `pyinstaller` (tự động kiểm tra/cài đặt bởi `build_laucher.bat`).

### Các bước Build

1. **Build toàn bộ bản Release (`LuaBridge.dll`, `Injector.exe`, `MiniGameLuaLauncher.exe`)**:
   ```bat
   build_laucher.bat --no-pause
   ```
   - Mặc định xuất ra `..\MiniGameLuaLauncher` (tức thư mục dự án hiện tại nếu thư mục gốc tên `MiniGameLuaLauncher`), hoặc truyền đường dẫn đích riêng:
     ```bat
     build_laucher.bat "D:\Tools\MiniGameLuaLauncher" --no-pause
     ```
   - Toàn bộ tệp trung gian (`.obj`, `.lib`, `.spec`, PyInstaller `workpath`) đặt trong `%TEMP%` và tự dọn sau khi build.
   > **Quan trọng**: `MiniGameLuaLauncher.exe` **không** nhúng thư mục `bin\` vào bên trong file `.exe`. Khi di chuyển bản build, hãy giữ thư mục `bin\` nằm cùng cấp với `MiniGameLuaLauncher.exe`.

2. **Chỉ biên dịch lại phần C++ (`LuaBridge.dll` & `Injector.exe`)**:
   ```bat
   build.bat
   ```
   - Mặc định xuất ra `..\MiniGameLuaLauncher_Release\bin\`, hoặc truyền đường dẫn đích (`build.bat .` để build thẳng vào `bin\` tại thư mục nguồn).

3. **Chạy trực tiếp từ mã nguồn Python (chế độ dev)**:
   - Chạy `build.bat .` để cập nhật `bin\` tại chỗ và khởi chạy `python launcher.py` với quyền **Administrator**.

---

## 5. Cấu hình & Dữ liệu bền vững (`launcher_config.json`)

Tệp `launcher_config.json` nằm tại thư mục gốc (`app_dir()`), được ghi nguyên tử (atomic write qua tệp `.tmp` + `os.replace`):

```json
{
  "settings": {
    "auto_attach": false,
    "auto_attach_all": true,
    "unload_on_exit": true,
    "block_infinite_loop": true,
    "guard_timeout_ms": 2500,
    "track_stop_globals": true,
    "game_exe_path": "",
    "game_launch_args": "parenthwnd=0",
    "hotkey_master_enabled": true,
    "hotkey_default_scope": "game",
    "hotkey_poll_ms": 20,
    "hotkey_default_cooldown_ms": 250,
    "hotkey_prefer_tab_buffer": true,
    "editor_font_size": 11,
    "restore_session": true,
    "auto_save_on_run": false,
    "log_max_lines": 1000
  },
  "ui": {
    "geometry": "1160x720",
    "log_collapsed": false,
    "sash_ratio": 0.70
  },
  "session": {
    "open_files": [],
    "active_file": "",
    "recent_files": [],
    "pinned_scripts": []
  },
  "hotkeys": [
    {
      "id": "hk_...",
      "enabled": true,
      "script_path": "...",
      "modifiers": ["ALT"],
      "vk": 81,
      "mode": "run",
      "off_script_path": "__CLEANUP_HOOKS__",
      "scope": "game",
      "cooldown_ms": 250
    }
  ]
}
```

---

## 6. Bảng phím tắt & Quy ước Script

### Phím tắt bên trong Launcher

| Phím tắt | Chức năng |
|---|---|
| `F5` | Thực thi Lua trong tab đang mở tới các PID mục tiêu |
| `Shift+F5` | **Stop All** — ngắt script đang chạy (`CMD_STOP`), kích hoạt `on_stop` & dọn hook |
| `Ctrl+P` | Mở hộp thoại Quick Open (`Enter`: mở tab, `Shift+Enter`: chạy ngay) |
| `Ctrl+N` / `Ctrl+O` | Tạo tab mới / Mở file `.lua` |
| `Ctrl+S` / `Ctrl+Shift+S` | Lưu / Lưu thành... |
| `Ctrl+W` / `Ctrl+Shift+T` | Đóng tab / Mở lại tab vừa đóng |
| `Ctrl+Tab` / `Ctrl+Shift+Tab` | Chuyển tab tiếp theo / trước đó |
| `Ctrl+F` / `Ctrl+H` | Tìm kiếm / Tìm & Thay thế (hỗ trợ Regex `.*`) |
| `Ctrl+=` / `Ctrl+-` / `Ctrl+MouseWheel` | Phóng to / thu nhỏ cỡ chữ trình soạn thảo (`8–22 pt`) |
| `Ctrl+\`` | Thu gọn / Mở rộng bảng Log |
| `Ctrl+L` | Xóa sạch Console Log hiện tại |

### Quy ước viết Script trong `scripts\`

- Đặt metadata mô tả ở đầu file để hiển thị trong tab **Thư viện** và **Quick Open**:
  ```lua
  -- @desc Mô tả ngắn chức năng của script
  print("Đang chạy script...")
  return 123
  ```
- **Vòng lặp & Chống treo**: Không còn cấm từ khóa `while true do`; các vòng lặp chạy nền bất đồng bộ (như `threadpool:work(function() while should_run() do ... threadpool:wait(0.1) end end)`) chạy bình thường. Chỉ những vòng lặp chạy đồng bộ làm treo Main Thread quá `guard_timeout_ms` (mặc định `2500 ms`) mới bị `LuaExecGuardHook` ngắt khi bật bảo vệ.
- **Hỗ trợ `Stop All` chuẩn hóa**:
  - Có thể dùng hàm `should_run()` / `luaexec_should_run()` làm điều kiện thoát vòng lặp nền, và đăng ký hàm dọn dẹp qua `on_stop(function() ... end)` / `LuaExecOnStop(...)`.
  - Ngoài ra, các biến cờ đặt trên `_G` có hậu tố `_enabled`, `_running`, `_active`, `_loop`, `flag`, biến `generation`, hoặc các hook tiêu chuẩn (`_G.__ORIG_ONCLICK_ANIM`, `_G.__LIGHTNING_MOUSE_LISTENER`, `_G.__LIVE_ORIG`) cũng tự động được đặt lại khi bấm **Stop All**.

---

## 7. Giới hạn hiện tại & Lưu ý kỹ thuật khi bảo trì

Các điểm cần nắm rõ khi đọc code và bảo trì về sau:

1. **Phụ thuộc Offset cứng khi game cập nhật**:
   - Toàn bộ offset nằm tại `namespace Offsets` trong [`dll/LuaBridge.cpp`](dll/LuaBridge.cpp) (`HOOK_RENDERUI_OFFSET`, `HOOK_ORIG_BYTES`, `DRIVER_GET_DRIVER`, `DRIVER_GET_LUA_STATE`, `BASE_IS_MAIN_THREAD`, `LUA_*`) và offset đọc `director` tại `driver + 0x0C`.
   - Khi `MiniGameApp.exe` hoặc các DLL engine cập nhật phiên bản mới làm đổi địa chỉ, `ResolveGameFunctions()` hoặc `InstallHook()` sẽ báo lỗi chữ ký byte để bảo vệ tiến trình; cần reverse lại các RVA tương ứng.

2. **Nạp DLL chuẩn qua `LoadLibraryW`**:
   - `Injector.exe` sử dụng `NtCreateThreadEx` (fallback `CreateRemoteThread`) + `LoadLibraryW` với file `bin\LuaBridge.dll` trên đĩa, nên module vẫn xuất hiện trong danh sách PEB (`CreateToolhelp32Snapshot`).

3. **Dùng chung thư mục dữ liệu gốc khi mở Multi-Tab Game**:
   - Chức năng `+ Game` khởi chạy thêm tiến trình `MiniGameApp.exe` với `parenthwnd=0` ngay tại thư mục cài đặt gốc của game. Các cửa sổ game chia sẻ chung cache/tài nguyên/cài đặt cục bộ và không cô lập thư mục data riêng.

4. **Bắt buộc build bằng MSVC để có SEH**:
   - MinGW (`i686-w64-mingw32-g++`) trong `build.bat` là fallback để tiện biên dịch nhanh, nhưng nhánh `#if defined(_MSC_VER)` sẽ không kích hoạt `__try / __except`. Bản phát hành chính thức nên luôn build bằng `cl.exe` (x86).

5. **Phụ thuộc export của `liblua.dll` cho tính năng mở rộng**:
   - Streaming log `_G.__lb_pipe_emit` và C-level `lua_sethook` phụ thuộc vào việc `liblua.dll` có export các ký hiệu Lua 5.1 chuẩn hay không; nếu thiếu, `LuaBridge.dll` tự fallback sang trả log đồng bộ qua `CMD_EXEC` và `debug.sethook` trong Lua.

6. **Lưu đường dẫn tuyệt đối trong `launcher_config.json`**:
   - `open_files`, `pinned_scripts`, `game_exe_path` và `hotkeys[].script_path` lưu đường dẫn đầy đủ theo hệ thống tệp; nếu di chuyển toàn bộ thư mục dự án sang ổ đĩa/đường dẫn mới, các tham chiếu này cần được cập nhật lại.

---

## 8. Định hướng phát triển về sau (Roadmap)

Dưới đây là các hướng nâng cấp tiếp theo dựa trên nền tảng v4 hiện tại:

1. **Thay Offset cứng bằng Pattern Scanning (AOB Scan)**:
   - Quét mảng byte (Array of Bytes với wildcard) trong `.text` của `libSandboxEngineDriver.dll`, `libMiniBaseEngine.dll`, `libSandboxEngine.dll` và `liblua.dll` lúc attach để giảm công sức cập nhật mỗi khi game ra bản vá.
2. **Chuẩn hóa đường dẫn tương đối & tên script build**:
   - Lưu đường dẫn tương đối so với `scripts\` trong `launcher_config.json` để dễ mang thư mục Release sang máy khác.
   - Cân nhắc chuẩn hóa tên `build_laucher.bat` -> `build_launcher.bat` nếu không còn phụ thuộc thói quen gọi cũ.
3. **Nâng cấp IDE & Quan sát Lua VM**:
   - Thêm tính năng tự động gợi ý (Auto-complete) cho các API đặc thù của engine (`CurWorld`, `CurMainPlayer`, `ScriptSupportTask`, `DefMgr`, `AccountManager`, `FairyGUI`, ...).
   - Cho phép truy vấn/inspect nhanh cây `_G` hoặc giá trị biến từ Lua VM ngay trên một panel riêng.
4. **Hỗ trợ tách cấu hình/log khi chạy nhiều cửa sổ game**:
   - Cho phép lưu riêng nhóm Hotkey hoặc tên nhãn/profile theo từng cửa sổ game nếu chạy đồng thời nhiều tài khoản.
