#ifndef _WIN32_WINNT
#define _WIN32_WINNT 0x0600
#endif
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <tlhelp32.h>
#include <algorithm>
#include <cctype>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <deque>
#include <regex>
#include <set>
#include <string>
#include <vector>

// ============================================================================
// CẤU HÌNH & GIỚI HẠN
// ============================================================================
namespace Limits {
    constexpr uint32_t MAX_SCRIPT_BYTES    = 4 * 1024 * 1024; // 4 MiB
    constexpr size_t   MAX_PIPE_REPLY      = 128 * 1024;      // 128 KiB gửi về UI qua CMD_EXEC
    constexpr size_t   MAX_DISK_CAPTURE    = 2 * 1024 * 1024; // 2 MiB tối đa cho last_output.txt
    constexpr DWORD    PIPE_BUF_SIZE       = 256 * 1024;      // 256 KiB buffer Pipe
    constexpr size_t   MAX_EXEC_QUEUE      = 16;              // Hàng đợi FIFO lệnh EXEC
    constexpr size_t   MAX_LOG_QUEUE       = 1024;            // Hàng đợi log streaming
    constexpr bool     ALLOW_EMPTY_SCRIPT  = false;
    constexpr bool     BLOCK_NULL_BYTE     = true;
    constexpr DWORD    EXEC_TIMEOUT_MS     = 5000;
    constexpr uint32_t DEFAULT_GUARD_MS    = 2500;            // Giới hạn 1 frame trên Main Thread
    constexpr int      LUA_HOOK_COUNT_STEP = 50000;           // Kiểm tra guard mỗi 50k VM instructions
}

namespace Offsets {
    constexpr uintptr_t HOOK_RENDERUI_OFFSET = 0x81;
    constexpr uint8_t   HOOK_ORIG_BYTES[5]   = {0xF3, 0x0F, 0x10, 0x40, 0x2C};

    constexpr uintptr_t DRIVER_GET_DRIVER    = 0x058420; // libSandboxEngineDriver.dll
    constexpr uintptr_t DRIVER_GET_LUA_STATE = 0x20B4A0; // libSandboxEngineDriver.dll
    constexpr uintptr_t BASE_IS_MAIN_THREAD  = 0x24EE10; // libMiniBaseEngine.dll

    constexpr uintptr_t LUA_GETTOP           = 0x17F0;   // liblua.dll
    constexpr uintptr_t LUA_SETTOP           = 0x2330;   // liblua.dll
    constexpr uintptr_t LUA_LOADSTRING       = 0x35B0;   // liblua.dll
    constexpr uintptr_t LUA_VCONTEXT         = 0x2740;   // liblua.dll
    constexpr uintptr_t LUA_VPCALL           = 0x2750;   // liblua.dll
}

enum PipeCmd : uint32_t {
    CMD_EXEC    = 1,
    CMD_PING    = 2,
    CMD_UNLOAD  = 3,
    CMD_STOP    = 4,
    CMD_EXEC_EX = 5
};

enum ExecFlags : uint32_t {
    EXEC_FLAG_GUARD        = 1u << 0,
    EXEC_FLAG_TRACK_GLOBAL = 1u << 1
};

enum BridgeState : int32_t {
    STATE_IDLE    = 0,
    STATE_QUEUED  = 1,
    STATE_RUNNING = 2,
    STATE_DONE    = 3,
    STATE_ERROR   = 4
};

constexpr int kLuaGlobalsIndex = -10002; // Lua 5.1 LUA_GLOBALSINDEX
constexpr int kLuaMaskCount    = 8;      // Lua 5.1 LUA_MASKCOUNT (1 << 3)

// ============================================================================
// KIỂU HÀM GAME (x86)
// ============================================================================
using FnGetDriver       = void*       (__cdecl*)();
using FnDirectorGetL    = void*       (__thiscall*)(void* director);
using FnIsMainThread    = uint8_t     (__cdecl*)(void* L);
using FnLuaGetTop       = int         (__cdecl*)(void* L);
using FnLuaSetTop       = void        (__cdecl*)(void* L, int idx);
using FnLuaLoadString   = int         (__cdecl*)(void* L, const char* s);
using FnLuaVContext     = void*       (__cdecl*)(void* L);
using FnLuaVPCall       = int         (__cdecl*)(void* L, int nargs, int nresults, int errfunc, void* vctx);
using FnLuaToLString    = const char* (__cdecl*)(void* L, int idx, size_t* len);

// Optional Lua 5.1 C-API (qua GetProcAddress) cho hook guard & streaming print
using FnLuaSetHook      = int         (__cdecl*)(void* L, void* func, int mask, int count);
using FnLuaPushCClosure = void        (__cdecl*)(void* L, void* fn, int n);
using FnLuaSetField     = void        (__cdecl*)(void* L, int idx, const char* k);
using FnLuaRawSet       = void        (__cdecl*)(void* L, int idx);
using FnLuaPushLString  = void        (__cdecl*)(void* L, const char* s, size_t len);
using FnLuaError        = int         (__cdecl*)(void* L);
using FnLuaLError       = int         (__cdecl*)(void* L, const char* fmt, ...);

static FnGetDriver       g_fnGetDriver       = nullptr;
static FnDirectorGetL    g_fnDirectorGetL    = nullptr;
static FnIsMainThread    g_fnIsMainThread    = nullptr;
static FnLuaGetTop       g_fnLuaGetTop       = nullptr;
static FnLuaSetTop       g_fnLuaSetTop       = nullptr;
static FnLuaLoadString   g_fnLuaLoadStr      = nullptr;
static FnLuaVContext     g_fnLuaVContext     = nullptr;
static FnLuaVPCall       g_fnLuaVPCall       = nullptr;
static FnLuaToLString    g_fnLuaToLString    = nullptr;

static FnLuaSetHook      g_fnLuaSetHook      = nullptr;
static FnLuaPushCClosure g_fnLuaPushCClosure = nullptr;
static FnLuaSetField     g_fnLuaSetField     = nullptr;
static FnLuaRawSet       g_fnLuaRawSet       = nullptr;
static FnLuaPushLString  g_fnLuaPushLString  = nullptr;
static FnLuaError        g_fnLuaError        = nullptr;
static FnLuaLError       g_fnLuaLError       = nullptr;

// ============================================================================
// TRẠNG THÁI CHIA SẺ VỚI ASM STUB
// ============================================================================
extern "C" {
    alignas(16) uint8_t g_fxState[512] = {};
    volatile uint32_t   g_active       = 0;
    volatile uint32_t   g_busy         = 0;
    volatile int32_t    g_status       = STATE_IDLE;
    uintptr_t           g_prevEntry    = 0;

    void __cdecl ExecutePendingOnMainThread();
}

struct ExecJob {
    HANDLE      hPipe            = INVALID_HANDLE_VALUE;
    std::string rawLua;
    bool        enableGuard      = true;
    uint32_t    guardTimeoutMs   = Limits::DEFAULT_GUARD_MS;
    bool        trackStopGlobals = true;
    bool        isStopCmd        = false;
};

static HMODULE             g_hModule            = nullptr;
static HANDLE              g_doneEvent          = nullptr;
static HANDLE              g_execWakeEvent      = nullptr;
static HANDLE              g_logEvent           = nullptr;
static HANDLE              g_hExecThread        = nullptr;
static HANDLE              g_hLogThread         = nullptr;
static CRITICAL_SECTION    g_execCs;
static CRITICAL_SECTION    g_logCs;
static CRITICAL_SECTION    g_jobLogCs;
static bool                g_csInitialized      = false;

static uintptr_t           g_hookAddr           = 0;
static void*               g_trampoline         = nullptr;
static uint8_t             g_savedBytes[5]      = {};

static std::string         g_scriptBuffer;
static std::string         g_replyText;
static std::string         g_jobCapturedPrints;
static std::string         g_initError;
static std::deque<ExecJob> g_execQueue;
static std::deque<std::string> g_logQueue;

static volatile int32_t    g_result             = 0;
static volatile int32_t    g_phase              = 0;
static volatile LONG       g_shuttingDown       = 0;
static volatile LONG       g_cancelRequested    = 0;
static volatile LONG       g_logClientConnected = 0;
static volatile LONG       g_captureJobPrints   = 0;

static volatile bool       g_currentJobGuard    = true;
static volatile uint32_t   g_currentJobTimeoutMs = Limits::DEFAULT_GUARD_MS;
static volatile ULONGLONG  g_execStartTick      = 0;
static volatile bool       g_cEmitSupported     = true;
static volatile bool       g_cEmitRegistered    = false;

// ============================================================================
// TIỆN ÍCH CHUỖI, FILE & LOG STREAMING
// ============================================================================
static std::string GetPipeName() {
    return std::string(R"(\\.\pipe\MiniGameLuaBridge_)") + std::to_string(GetCurrentProcessId());
}

static std::string GetLogPipeName() {
    return std::string(R"(\\.\pipe\MiniGameLuaLog_)") + std::to_string(GetCurrentProcessId());
}

static std::wstring GetOutputLogPath() {
    wchar_t modPath[MAX_PATH] = {};
    if (GetModuleFileNameW(g_hModule, modPath, MAX_PATH)) {
        std::wstring dir(modPath);
        size_t p1 = dir.find_last_of(L"\\/");
        if (p1 != std::wstring::npos) {
            dir = dir.substr(0, p1);
            size_t p2 = dir.find_last_of(L"\\/");
            if (p2 != std::wstring::npos) {
                std::wstring leaf = dir.substr(p2 + 1);
                if (_wcsicmp(leaf.c_str(), L"bin") == 0) {
                    dir = dir.substr(0, p2);
                }
            }
            std::wstring logsDir = dir + L"\\logs";
            CreateDirectoryW(logsDir.c_str(), nullptr);
            return logsDir + L"\\last_output.txt";
        }
    }
    return L"C:\\Users\\Public\\MiniGame_LastOutput.txt";
}

static void WriteOutputToDisk(const std::string& content) {
    if (content.empty()) return;
    std::wstring path = GetOutputLogPath();
    HANDLE hFile = CreateFileW(
        path.c_str(), GENERIC_WRITE, FILE_SHARE_READ, nullptr,
        CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr
    );
    if (hFile != INVALID_HANDLE_VALUE) {
        DWORD written = 0;
        WriteFile(hFile, content.data(), static_cast<DWORD>(content.size()), &written, nullptr);
        CloseHandle(hFile);
    }
}

static std::string CleanLuaErrorText(const std::string& input) {
    if (input.empty()) return input;
    try {
        static const std::regex reWrapper(R"(\[string\s+"[^"]*"\]:(\d+):\s*)");
        return std::regex_replace(input, reWrapper, "line $1: ");
    } catch (...) {
        return input;
    }
}

static void PushStreamLog(const char* data, size_t len) {
    std::string raw(data ? data : "", len);
    std::string msg = CleanLuaErrorText(raw);

    if (InterlockedCompareExchange(&g_captureJobPrints, 0, 0) != 0) {
        EnterCriticalSection(&g_jobLogCs);
        if (g_jobCapturedPrints.size() < Limits::MAX_DISK_CAPTURE) {
            if (!g_jobCapturedPrints.empty()) {
                g_jobCapturedPrints.push_back('\n');
            }
            size_t avail = Limits::MAX_DISK_CAPTURE - g_jobCapturedPrints.size();
            if (msg.size() <= avail) {
                g_jobCapturedPrints.append(msg);
            } else {
                g_jobCapturedPrints.append(msg.data(), avail);
            }
        }
        LeaveCriticalSection(&g_jobLogCs);
    }

    EnterCriticalSection(&g_logCs);
    if (g_logQueue.size() >= Limits::MAX_LOG_QUEUE) {
        g_logQueue.pop_front();
    }
    g_logQueue.push_back(std::move(msg));
    if (g_logEvent) SetEvent(g_logEvent);
    LeaveCriticalSection(&g_logCs);
}

// ============================================================================
// ĐÓNG BĂNG / MỞ ĐÓNG BĂNG LUỒNG KHI GHI PATCH HOOK
// ============================================================================
struct FrozenThreads {
    HANDLE handles[256];
    size_t count = 0;
};

static void FreezeOtherThreads(FrozenThreads& ft) {
    ft.count = 0;
    DWORD curPid = GetCurrentProcessId();
    DWORD curTid = GetCurrentThreadId();
    HANDLE snap = CreateToolhelp32Snapshot(TH32CS_SNAPTHREAD, 0);
    if (snap == INVALID_HANDLE_VALUE) return;

    THREADENTRY32 te{};
    te.dwSize = sizeof(te);
    if (Thread32First(snap, &te)) {
        do {
            if (te.th32OwnerProcessID == curPid && te.th32ThreadID != curTid) {
                if (ft.count >= 256) break;
                HANDLE hT = OpenThread(THREAD_SUSPEND_RESUME, FALSE, te.th32ThreadID);
                if (hT) {
                    if (SuspendThread(hT) != static_cast<DWORD>(-1)) {
                        ft.handles[ft.count++] = hT;
                    } else {
                        CloseHandle(hT);
                    }
                }
            }
        } while (Thread32Next(snap, &te));
    }
    CloseHandle(snap);
}

static void UnfreezeThreads(FrozenThreads& ft) {
    for (size_t i = 0; i < ft.count; ++i) {
        ResumeThread(ft.handles[i]);
        CloseHandle(ft.handles[i]);
    }
    ft.count = 0;
}

// ============================================================================
// HÀM HỖ TRỢ PE EXPORT & NẠP ĐỊA CHỈ HÀM GAME
// ============================================================================
static uintptr_t FindExportContaining(HMODULE hMod, const char* part1, const char* part2) {
    if (!hMod) return 0;
    auto base = reinterpret_cast<uintptr_t>(hMod);
    auto dos  = reinterpret_cast<IMAGE_DOS_HEADER*>(base);
    if (dos->e_magic != IMAGE_DOS_SIGNATURE) return 0;

    auto nt = reinterpret_cast<IMAGE_NT_HEADERS32*>(base + dos->e_lfanew);
    if (nt->Signature != IMAGE_NT_SIGNATURE) return 0;

    auto& dir = nt->OptionalHeader.DataDirectory[IMAGE_DIRECTORY_ENTRY_EXPORT];
    if (!dir.VirtualAddress) return 0;

    auto exp       = reinterpret_cast<IMAGE_EXPORT_DIRECTORY*>(base + dir.VirtualAddress);
    auto names     = reinterpret_cast<uint32_t*>(base + exp->AddressOfNames);
    auto ordinals  = reinterpret_cast<uint16_t*>(base + exp->AddressOfNameOrdinals);
    auto functions = reinterpret_cast<uint32_t*>(base + exp->AddressOfFunctions);

    for (DWORD i = 0; i < exp->NumberOfNames; ++i) {
        const char* name = reinterpret_cast<const char*>(base + names[i]);
        if (std::strstr(name, part1) && std::strstr(name, part2)) {
            return base + functions[ordinals[i]];
        }
    }
    return 0;
}

static bool VerifyBytes(uintptr_t addr, const uint8_t* expected, size_t len) {
    if (!addr) return false;
    return std::memcmp(reinterpret_cast<const void*>(addr), expected, len) == 0;
}

static uintptr_t ResolveLuaFunc(
    HMODULE hLua, bool allowOffsetFallback, const char* exportName,
    uintptr_t fallbackOffset, const uint8_t* sig, size_t sigLen
) {
    if (auto p = reinterpret_cast<uintptr_t>(GetProcAddress(hLua, exportName))) {
        return p;
    }
    if (allowOffsetFallback && fallbackOffset != 0) {
        uintptr_t addr = reinterpret_cast<uintptr_t>(hLua) + fallbackOffset;
        if (!sig || sigLen == 0 || VerifyBytes(addr, sig, sigLen)) {
            return addr;
        }
    }
    return 0;
}

static bool ResolveGameFunctions(std::string& errOut) {
    HMODULE hDriver = GetModuleHandleA("libSandboxEngineDriver.dll");
    HMODULE hBase   = GetModuleHandleA("libMiniBaseEngine.dll");
    HMODULE hLua    = GetModuleHandleA("liblua.dll");
    bool isLibLua   = (hLua != nullptr);
    if (!hLua) {
        hLua = GetModuleHandleA("lua51.dll");
    }

    if (!hDriver || !hBase || !hLua) {
        errOut = "Thieu DLL game (libSandboxEngineDriver / libMiniBaseEngine / liblua).";
        return false;
    }

    uintptr_t aGetDriver = reinterpret_cast<uintptr_t>(hDriver) + Offsets::DRIVER_GET_DRIVER;
    uintptr_t aGetLua    = reinterpret_cast<uintptr_t>(hDriver) + Offsets::DRIVER_GET_LUA_STATE;
    uintptr_t aIsMain    = reinterpret_cast<uintptr_t>(hBase)   + Offsets::BASE_IS_MAIN_THREAD;

    const uint8_t sigGetDriver[] = {0xA1};
    const uint8_t sigGetLua[]    = {0x8B, 0x49, 0x08};
    const uint8_t sigIsMain[]    = {0x55, 0x8B, 0xEC, 0x6A, 0xFF};

    if (!VerifyBytes(aGetDriver, sigGetDriver, sizeof(sigGetDriver)) ||
        !VerifyBytes(aGetLua,    sigGetLua,    sizeof(sigGetLua))    ||
        !VerifyBytes(aIsMain,    sigIsMain,    sizeof(sigIsMain))) {
        errOut = "Sai chu ky byte engine (Driver/Base) - Game co the da cap nhat offset.";
        return false;
    }

    const uint8_t sigGetTop[]   = {0x55, 0x8B, 0xEC, 0x8B, 0x4D, 0x08};
    const uint8_t sigSetTop[]   = {0x55, 0x8B, 0xEC, 0x8B, 0x4D, 0x0C};
    const uint8_t sigLoadStr[]  = {0x55, 0x8B, 0xEC, 0x8B, 0x55, 0x0C};
    const uint8_t sigVContext[] = {0x55, 0x8B, 0xEC, 0x8B, 0x45, 0x08};
    const uint8_t sigVPCall[]   = {0x55, 0x8B, 0xEC, 0x8B, 0x55, 0x14};

    uintptr_t aGetTop   = ResolveLuaFunc(hLua, isLibLua, "lua_gettop",      Offsets::LUA_GETTOP,     sigGetTop,   sizeof(sigGetTop));
    uintptr_t aSetTop   = ResolveLuaFunc(hLua, isLibLua, "lua_settop",      Offsets::LUA_SETTOP,     sigSetTop,   sizeof(sigSetTop));
    uintptr_t aLoadStr  = ResolveLuaFunc(hLua, isLibLua, "luaL_loadstring", Offsets::LUA_LOADSTRING, sigLoadStr,  sizeof(sigLoadStr));
    uintptr_t aVContext = ResolveLuaFunc(hLua, isLibLua, "lua_vcontext",    Offsets::LUA_VCONTEXT,   sigVContext, sizeof(sigVContext));
    uintptr_t aVPCall   = ResolveLuaFunc(hLua, isLibLua, "lua_vpcall",      Offsets::LUA_VPCALL,     sigVPCall,   sizeof(sigVPCall));
    uintptr_t aToLStr   = reinterpret_cast<uintptr_t>(GetProcAddress(hLua, "lua_tolstring"));

    if (!aGetTop || !aSetTop || !aLoadStr || !aVContext || !aVPCall) {
        errOut = "Khong tim thay day du ham Lua (GetProcAddress & Offset deu that bai).";
        return false;
    }

    g_fnGetDriver    = reinterpret_cast<FnGetDriver>(aGetDriver);
    g_fnDirectorGetL = reinterpret_cast<FnDirectorGetL>(aGetLua);
    g_fnIsMainThread = reinterpret_cast<FnIsMainThread>(aIsMain);
    g_fnLuaGetTop    = reinterpret_cast<FnLuaGetTop>(aGetTop);
    g_fnLuaSetTop    = reinterpret_cast<FnLuaSetTop>(aSetTop);
    g_fnLuaLoadStr   = reinterpret_cast<FnLuaLoadString>(aLoadStr);
    g_fnLuaVContext  = reinterpret_cast<FnLuaVContext>(aVContext);
    g_fnLuaVPCall    = reinterpret_cast<FnLuaVPCall>(aVPCall);
    g_fnLuaToLString = reinterpret_cast<FnLuaToLString>(aToLStr);

    // Các hàm Lua C-API mở rộng (tùy chọn, không fail nếu game không export)
    g_fnLuaSetHook      = reinterpret_cast<FnLuaSetHook>(GetProcAddress(hLua, "lua_sethook"));
    g_fnLuaPushCClosure = reinterpret_cast<FnLuaPushCClosure>(GetProcAddress(hLua, "lua_pushcclosure"));
    g_fnLuaSetField     = reinterpret_cast<FnLuaSetField>(GetProcAddress(hLua, "lua_setfield"));
    g_fnLuaRawSet       = reinterpret_cast<FnLuaRawSet>(GetProcAddress(hLua, "lua_rawset"));
    g_fnLuaPushLString  = reinterpret_cast<FnLuaPushLString>(GetProcAddress(hLua, "lua_pushlstring"));
    g_fnLuaError        = reinterpret_cast<FnLuaError>(GetProcAddress(hLua, "lua_error"));
    g_fnLuaLError       = reinterpret_cast<FnLuaLError>(GetProcAddress(hLua, "luaL_error"));

    // Chỉ bật C-emit nếu có đủ hàm đăng ký closure vào _G
    g_cEmitSupported = (
        g_fnLuaToLString != nullptr &&
        g_fnLuaPushCClosure != nullptr &&
        (g_fnLuaSetField != nullptr || (g_fnLuaRawSet != nullptr && g_fnLuaPushLString != nullptr))
    );
    return true;
}

// ============================================================================
// C-API CALLBACK CHO LUA: STREAMING PRINT & GUARD HOOK CHỐNG TREO
// ============================================================================
static int __cdecl LuaPipeEmitC(void* L) {
    if (!g_fnLuaGetTop || !g_fnLuaToLString) return 0;
    int nargs = g_fnLuaGetTop(L);
    if (nargs >= 1) {
        size_t len = 0;
        const char* s = g_fnLuaToLString(L, 1, &len);
        if (s) {
            PushStreamLog(s, len);
        }
    }
    return 0;
}

static bool HasCHookGuard() {
    return g_fnLuaSetHook != nullptr && (g_fnLuaLError != nullptr || (g_fnLuaPushLString != nullptr && g_fnLuaError != nullptr));
}

// Lưu ý: Không khai báo đối tượng C++ có destructor trong hàm này vì có thể longjmp
static void __cdecl LuaExecGuardHook(void* L, void* /*ar*/) {
    if (InterlockedCompareExchange(&g_cancelRequested, 0, 0) != 0) {
        if (g_fnLuaLError) {
            g_fnLuaLError(L, "[LuaBridge] Script da bi ngat theo lenh Stop All.");
        } else if (g_fnLuaPushLString && g_fnLuaError) {
            static const char kStopMsg[] = "[LuaBridge] Script da bi ngat theo lenh Stop All.";
            g_fnLuaPushLString(L, kStopMsg, sizeof(kStopMsg) - 1);
            g_fnLuaError(L);
        }
        return;
    }

    if (g_currentJobGuard && g_currentJobTimeoutMs > 0) {
        ULONGLONG elapsed = GetTickCount64() - g_execStartTick;
        if (elapsed >= static_cast<ULONGLONG>(g_currentJobTimeoutMs)) {
            if (g_fnLuaLError) {
                g_fnLuaLError(
                    L,
                    "[LuaBridge] Da ngat script: vuot qua %lu ms tren Main Thread (chong treo game).",
                    static_cast<unsigned long>(g_currentJobTimeoutMs)
                );
            } else if (g_fnLuaPushLString && g_fnLuaError) {
                static const char kTimeoutMsg[] = "[LuaBridge] Da ngat script: vuot qua gioi han thoi gian tren Main Thread.";
                g_fnLuaPushLString(L, kTimeoutMsg, sizeof(kTimeoutMsg) - 1);
                g_fnLuaError(L);
            }
        }
    }
}

// ============================================================================
// BỌC SCRIPT: SANDBOX setfenv, STREAMING print(), EPOCH on_stop(), TRACEBACK
// ============================================================================
static constexpr char kLuaRuntimeErrMarker[] = "\x01LB_ERR\x01";

struct TrackedGlobal {
    std::string name;
    std::string kind; // "flag" | "generation"
};

static bool IsStopTrackableName(const std::string& name, std::string& kindOut) {
    std::string low = name;
    for (char& c : low) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    if (low.find("generation") != std::string::npos) {
        kindOut = "generation";
        return true;
    }
    auto endsWith = [&](const char* suf) {
        size_t sl = std::strlen(suf);
        return low.size() >= sl && low.compare(low.size() - sl, sl, suf) == 0;
    };
    if (endsWith("_enabled") || endsWith("_running") || endsWith("_active") || endsWith("_loop") || endsWith("flag")) {
        kindOut = "flag";
        return true;
    }
    return false;
}

static std::vector<TrackedGlobal> ExtractTrackedStopGlobals(const std::string& code) {
    std::vector<TrackedGlobal> result;
    std::set<std::string> seen;
    try {
        static const std::regex reDot(R"(_G\s*\.\s*([A-Za-z_][A-Za-z0-9_]*)\s*=(?!=))");
        static const std::regex reIdx(R"(_G\s*\[\s*["']([A-Za-z_][A-Za-z0-9_]*)["']\s*\]\s*=(?!=))");

        auto scan = [&](const std::regex& re) {
            for (std::sregex_iterator it(code.begin(), code.end(), re), end; it != end; ++it) {
                std::string name = (*it)[1].str();
                std::string kind;
                if (IsStopTrackableName(name, kind) && seen.insert(name).second) {
                    result.push_back({name, kind});
                } else if (seen.find(name) == seen.end()) {
                    // Nhận diện dạng counter tăng dần: _G.foo = (_G.foo or 0) + 1
                    size_t afterEq = static_cast<size_t>((*it).position(0) + (*it).length(0));
                    std::string tail = code.substr(afterEq, std::min<size_t>(96, code.size() - afterEq));
                    if (tail.find("_G." + name) != std::string::npos && tail.find("+ 1") != std::string::npos) {
                        if (seen.insert(name).second) {
                            result.push_back({name, "generation"});
                        }
                    }
                }
            }
        };
        scan(reDot);
        scan(reIdx);
    } catch (...) {
        // Bỏ qua nếu regex gặp đầu vào bất thường
    }
    return result;
}

static std::string WrapUserScript(
    const std::string& code,
    bool trackStopGlobals,
    bool useStream,
    bool useLuaHookFallback,
    uint32_t guardTimeoutMs
) {
    // Toàn bộ Prologue đặt trên 1 dòng duy nhất để giữ nguyên 100% số dòng lỗi của script gốc!
    std::string prologue;
    prologue.reserve(1600);
    prologue +=
        "_G.__lb_stop_epoch=_G.__lb_stop_epoch or 0 "
        "_G.__lb_stop_cbs=_G.__lb_stop_cbs or {} "
        "local __lb_ep=_G.__lb_stop_epoch "
        "local function __lb_should_run() return _G.__lb_stop_epoch==__lb_ep end "
        "local function __lb_on_stop(cb) if type(cb)=='function' then local c=_G.__lb_stop_cbs c[#c+1]={epoch=__lb_ep,fn=cb} return cb end end "
        "local function __lb_track(n,k) __lb_on_stop(function() if k=='generation' then local v=rawget(_G,n) if type(v)=='number' then rawset(_G,n,v+1) end else rawset(_G,n,false) end end) end "
        "local function __lb_clean(v) if type(v)=='string' then return (v:gsub('%[string \\034[^\\034]*\\034%]:(%d+):%s*','line %1: ')) end return v end "
        "local __lb_o,__lb_gp={},rawget(_G,'print') "
        "local __lb_emit=rawget(_G,'__lb_pipe_emit') "
        "local __lb_sync_done=false "
        "local __lb_stream=";
    prologue += (useStream ? "true " : "false ");
    prologue +=
        "local function __lb_print(...) "
        "local n=select('#',...) local t={} "
        "for i=1,n do t[i]=tostring(__lb_clean(select(i,...))) end "
        "local s=table.concat(t,'\\t') "
        "if __lb_sync_done then "
        "if type(__lb_emit)=='function' then __lb_emit(s) elseif type(__lb_gp)=='function' then __lb_gp(s) end "
        "elseif __lb_stream and type(__lb_emit)=='function' then __lb_emit(s) "
        "else __lb_o[#__lb_o+1]=s end end "
        "local __lb_env=setmetatable({"
        "print=__lb_print,"
        "on_stop=__lb_on_stop,"
        "LuaExecOnStop=__lb_on_stop,"
        "luaexec_should_run=__lb_should_run,"
        "should_run=__lb_should_run"
        "},{__index=_G,__newindex=_G}) "
        "local function __lb_user(...) ";

    std::string epilogue;
    epilogue.reserve(1024);
    epilogue += "\nend\n";
    epilogue += "if type(setfenv)=='function' then setfenv(__lb_user,__lb_env) end\n";

    if (trackStopGlobals) {
        auto tracked = ExtractTrackedStopGlobals(code);
        for (const auto& tg : tracked) {
            epilogue += "__lb_track(\"";
            epilogue += tg.name;
            epilogue += "\",\"";
            epilogue += tg.kind;
            epilogue += "\")\n";
        }
    }

    if (useLuaHookFallback && guardTimeoutMs > 0) {
        double limitSec = static_cast<double>(guardTimeoutMs) / 1000.0;
        char buf[256] = {};
        std::snprintf(
            buf, sizeof(buf),
            "local __lb_has_dbg=(type(debug)=='table' and type(debug.sethook)=='function' and type(os)=='table' and type(os.clock)=='function')\n"
            "if __lb_has_dbg then local __lb_t0=os.clock() "
            "debug.sethook(function() if (os.clock()-__lb_t0)>=%.3f then error('[LuaBridge] Da ngat script (vuot qua gioi han thoi gian).',2) end end,'',100000) end\n",
            limitSec
        );
        epilogue += buf;
    }

    epilogue +=
        "local function __lb_fin(ok,...)\n"
        "__lb_sync_done=true\n";
    if (useLuaHookFallback && guardTimeoutMs > 0) {
        epilogue += "if __lb_has_dbg then pcall(debug.sethook) end\n";
    }
    epilogue +=
        "if not ok then\n"
        "local s=#__lb_o>0 and (table.concat(__lb_o,'\\n')..'\\n') or ''\n"
        "return '\\1LB_ERR\\1'..s..tostring(__lb_clean(select(1,...)))\n"
        "end\n"
        "local n=select('#',...) if n>0 then local t={} for i=1,n do t[i]=tostring(__lb_clean(select(i,...))) end "
        "__lb_o[#__lb_o+1]=table.concat(t,'\\t') end\n"
        "return table.concat(__lb_o,'\\n')\n"
        "end\n"
        "return __lb_fin(xpcall(__lb_user,function(e) "
        "if type(debug)=='table' and type(debug.traceback)=='function' then "
        "return __lb_clean(debug.traceback(tostring(e),2)) end "
        "return tostring(__lb_clean(e)) end))";

    std::string wrapped;
    wrapped.reserve(prologue.size() + code.size() + epilogue.size());
    wrapped.append(prologue);
    wrapped.append(code);
    wrapped.append(epilogue);
    return wrapped;
}

static std::string BuildStopAllScript() {
    return
        "local old_ep = _G.__lb_stop_epoch or 0\n"
        "_G.__lb_stop_epoch = old_ep + 1\n"
        "local cbs = _G.__lb_stop_cbs or {}\n"
        "_G.__lb_stop_cbs = {}\n"
        "local ran = 0\n"
        "for i = #cbs, 1, -1 do\n"
        "  local item = cbs[i]\n"
        "  if type(item) == 'table' and type(item.fn) == 'function' then\n"
        "    ran = ran + 1\n"
        "    pcall(item.fn)\n"
        "  end\n"
        "end\n"
        "local cleaned = {}\n"
        "if type(_G.__ORIG_ONCLICK_ANIM) == 'function' then\n"
        "  OnClickAnimation = _G.__ORIG_ONCLICK_ANIM\n"
        "  _G.__ORIG_ONCLICK_ANIM = nil\n"
        "  cleaned[#cleaned + 1] = 'OnClickAnimation'\n"
        "end\n"
        "if _G.__LIGHTNING_MOUSE_LISTENER then\n"
        "  pcall(function()\n"
        "    Director:getInstance():getEventDispatcher():removeEventListener(_G.__LIGHTNING_MOUSE_LISTENER)\n"
        "  end)\n"
        "  _G.__LIGHTNING_MOUSE_LISTENER = nil\n"
        "  cleaned[#cleaned + 1] = 'MouseListener'\n"
        "end\n"
        "if type(_G.__LIVE_ORIG) == 'table' then\n"
        "  for k, fn in pairs(_G.__LIVE_ORIG) do\n"
        "    if type(fn) == 'function' then _G[k] = fn end\n"
        "  end\n"
        "  _G.__LIVE_ORIG = nil\n"
        "  cleaned[#cleaned + 1] = 'LiveGlobals'\n"
        "end\n"
        "local msg = 'Stop All (epoch=' .. tostring(_G.__lb_stop_epoch) .. ', callbacks=' .. tostring(ran) .. ')'\n"
        "if #cleaned > 0 then msg = msg .. ' + khoi phuc: ' .. table.concat(cleaned, ', ') end\n"
        "return msg";
}

// ============================================================================
// HÀM CHẠY TRÊN MAIN THREAD GAME (BẢO VỆ SEH)
// ============================================================================
static void AssignReplyText(const char* data, size_t len) {
    if (data && len > 0) g_replyText.assign(data, len);
    else g_replyText.clear();
}

static void AssignSehError(DWORD exCode) {
    char buf[128] = {};
    std::snprintf(
        buf, sizeof(buf),
        "SEH Exception 0x%08lX: Loi truy cap bo nho khi thuc thi Lua (da chan crash).",
        static_cast<unsigned long>(exCode)
    );
    g_replyText = buf;
}

static void RegisterCEmitHelper(void* L) {
    if (!g_cEmitSupported || g_cEmitRegistered) return;
#if defined(_MSC_VER)
    __try {
#endif
        int top = g_fnLuaGetTop(L);
        g_fnLuaPushCClosure(L, reinterpret_cast<void*>(&LuaPipeEmitC), 0);
        if (g_fnLuaSetField) {
            g_fnLuaSetField(L, kLuaGlobalsIndex, "__lb_pipe_emit");
        } else if (g_fnLuaRawSet && g_fnLuaPushLString) {
            static const char kKey[] = "__lb_pipe_emit";
            // Thay stack: [fn] -> đẩy key -> swap không tiện khi thiếu lua_insert, chỉ dùng nếu có setfield
            g_fnLuaSetTop(L, top);
            g_cEmitSupported = false;
            return;
        }
        g_fnLuaSetTop(L, top);
        g_cEmitRegistered = true;
#if defined(_MSC_VER)
    } __except (EXCEPTION_EXECUTE_HANDLER) {
        g_cEmitSupported = false;
        g_cEmitRegistered = false;
    }
#endif
}

// Không khai báo biến C++ có destructor cục bộ trong hàm dùng __try/__except
static void RunLuaProtected(void* L, const char* code) {
#if defined(_MSC_VER)
    __try {
#endif
        int oldTop = g_fnLuaGetTop(L);
        int loadRes = g_fnLuaLoadStr(L, code);
        g_result = loadRes;

        if (loadRes != 0) {
            g_phase = 1; // Lỗi cú pháp / load
            if (g_fnLuaToLString) {
                size_t len = 0;
                const char* err = g_fnLuaToLString(L, -1, &len);
                AssignReplyText(err, len);
            }
        } else {
            if (HasCHookGuard() && (g_currentJobGuard || InterlockedCompareExchange(&g_cancelRequested, 0, 0) != 0)) {
                g_execStartTick = GetTickCount64();
                g_fnLuaSetHook(L, reinterpret_cast<void*>(&LuaExecGuardHook), kLuaMaskCount, Limits::LUA_HOOK_COUNT_STEP);
            }

            void* vctx = g_fnLuaVContext(L);
            int callRes = g_fnLuaVPCall(L, 0, 1, 0, vctx); // nresults = 1

            if (g_fnLuaSetHook) {
                g_fnLuaSetHook(L, nullptr, 0, 0);
            }

            g_result = callRes;
            g_phase  = (callRes == 0) ? 3 : 2;
            if (g_fnLuaToLString) {
                size_t len = 0;
                const char* out = g_fnLuaToLString(L, -1, &len);
                AssignReplyText(out, len);
            }
        }

        g_fnLuaSetTop(L, oldTop);
#if defined(_MSC_VER)
    } __except (EXCEPTION_EXECUTE_HANDLER) {
        DWORD exCode = GetExceptionCode();
        if (g_fnLuaSetHook) {
            __try { g_fnLuaSetHook(L, nullptr, 0, 0); } __except (EXCEPTION_EXECUTE_HANDLER) {}
        }
        g_result = static_cast<int32_t>(exCode ? exCode : 0xE0000001);
        g_phase  = 99;
        AssignSehError(exCode);
    }
#endif
}

extern "C" void __cdecl ExecutePendingOnMainThread() {
    g_status = STATE_RUNNING;
    g_result = 0;
    g_phase  = 0;
    g_replyText.clear();

    void* driver = g_fnGetDriver();
    if (!driver) {
        g_result = -12; g_phase = 12; g_status = STATE_ERROR;
        g_replyText = "Khong lay duoc Engine Driver.";
        SetEvent(g_doneEvent);
        return;
    }

    void* director = *reinterpret_cast<void**>(reinterpret_cast<uintptr_t>(driver) + 0x0C);
    if (!director) {
        g_result = -13; g_phase = 13; g_status = STATE_ERROR;
        g_replyText = "Khong lay duoc Director.";
        SetEvent(g_doneEvent);
        return;
    }

    void* L = g_fnDirectorGetL(director);
    if (!L) {
        g_result = -14; g_phase = 14; g_status = STATE_ERROR;
        g_replyText = "Khong lay duoc lua_State chinh.";
        SetEvent(g_doneEvent);
        return;
    }

    if (!g_fnIsMainThread(L)) {
        g_result = -11; g_phase = 11; g_status = STATE_ERROR;
        g_replyText = "Khong phai Main Thread cua game.";
        SetEvent(g_doneEvent);
        return;
    }

    RegisterCEmitHelper(L);
    RunLuaProtected(L, g_scriptBuffer.c_str());

    const size_t markerLen = sizeof(kLuaRuntimeErrMarker) - 1;
    if (g_result == 0 &&
        g_replyText.size() >= markerLen &&
        g_replyText.compare(0, markerLen, kLuaRuntimeErrMarker) == 0) {
        g_replyText.erase(0, markerLen);
        g_result = 2; // LUA_ERRRUN
        g_phase  = 2;
    }

    g_status = (g_result == 0) ? STATE_DONE : STATE_ERROR;
    SetEvent(g_doneEvent);
}

// ============================================================================
// MID-FUNCTION HOOK STUB (Bảo toàn cờ, thanh ghi & SSE)
// ============================================================================
#if defined(_MSC_VER)
__declspec(naked) void HookStub() {
    __asm {
        pushfd
        pushad

        cmp dword ptr [g_active], 1
        jne exit_original
        cmp dword ptr [g_busy], 0
        jne exit_original
        cmp dword ptr [g_status], 1
        jne exit_original

        mov dword ptr [g_busy], 1
        fxsave [g_fxState]

        mov ebp, esp
        and esp, 0FFFFFFF0h
        call ExecutePendingOnMainThread
        mov esp, ebp

        fxrstor [g_fxState]
        mov dword ptr [g_busy], 0

    exit_original:
        popad
        popfd
        jmp dword ptr [g_prevEntry]
    }
}
#else
__attribute__((naked)) void HookStub() {
    __asm__(
        "pushfl\n\t"
        "pushal\n\t"
        "cmpl $1, _g_active\n\t"
        "jne 1f\n\t"
        "cmpl $0, _g_busy\n\t"
        "jne 1f\n\t"
        "cmpl $1, _g_status\n\t"
        "jne 1f\n\t"
        "movl $1, _g_busy\n\t"
        "fxsave _g_fxState\n\t"
        "movl %esp, %ebp\n\t"
        "andl $0xFFFFFFF0, %esp\n\t"
        "call _ExecutePendingOnMainThread\n\t"
        "movl %ebp, %esp\n\t"
        "fxrstor _g_fxState\n\t"
        "movl $0, _g_busy\n\t"
        "1:\n\t"
        "popal\n\t"
        "popfl\n\t"
        "jmpl *_g_prevEntry\n\t"
    );
}
#endif

// ============================================================================
// CÀI ĐẶT & GỠ HOOK AN TOÀN ĐA LUỒNG
// ============================================================================
static bool OwnsHookJmp() {
    if (!g_hookAddr) return false;
    auto bytes = reinterpret_cast<const uint8_t*>(g_hookAddr);
    if (bytes[0] != 0xE9) return false;
    int32_t expectedRel = static_cast<int32_t>(
        reinterpret_cast<uintptr_t>(&HookStub) - (g_hookAddr + 5)
    );
    int32_t actualRel = 0;
    std::memcpy(&actualRel, bytes + 1, 4);
    return actualRel == expectedRel;
}

static bool InstallHook(std::string& errOut) {
    HMODULE hEngine = GetModuleHandleA("libSandboxEngine.dll");
    if (!hEngine) {
        errOut = "Khong tim thay libSandboxEngine.dll.";
        return false;
    }

    uintptr_t renderUI = FindExportContaining(hEngine, "DebugDataMgr", "renderUI");
    if (!renderUI) {
        errOut = "Khong tim thay export DebugDataMgr::renderUI.";
        return false;
    }

    g_hookAddr = renderUI + Offsets::HOOK_RENDERUI_OFFSET;
    std::memcpy(g_savedBytes, reinterpret_cast<const void*>(g_hookAddr), 5);

    if (std::memcmp(g_savedBytes, Offsets::HOOK_ORIG_BYTES, 5) == 0) {
        g_trampoline = VirtualAlloc(nullptr, 16, MEM_COMMIT | MEM_RESERVE, PAGE_EXECUTE_READWRITE);
        if (!g_trampoline) {
            errOut = "Khong cap phat duoc bo nho trampoline.";
            return false;
        }
        auto stub = reinterpret_cast<uint8_t*>(g_trampoline);
        std::memcpy(stub, Offsets::HOOK_ORIG_BYTES, 5);
        stub[5] = 0xE9;
        int32_t backRel = static_cast<int32_t>((g_hookAddr + 5) - (reinterpret_cast<uintptr_t>(stub) + 10));
        std::memcpy(stub + 6, &backRel, 4);
        FlushInstructionCache(GetCurrentProcess(), g_trampoline, 16);
        g_prevEntry = reinterpret_cast<uintptr_t>(g_trampoline);
    } else if (g_savedBytes[0] == 0xE9) {
        int32_t prevRel = 0;
        std::memcpy(&prevRel, g_savedBytes + 1, 4);
        g_prevEntry = g_hookAddr + 5 + prevRel;
    } else {
        errOut = "Xung dot hook: 5 byte tai renderUI+0x81 khong khop goc hoac JMP E9.";
        return false;
    }

    uint8_t patch[5];
    patch[0] = 0xE9;
    int32_t rel = static_cast<int32_t>(reinterpret_cast<uintptr_t>(&HookStub) - (g_hookAddr + 5));
    std::memcpy(patch + 1, &rel, 4);

    FrozenThreads ft;
    FreezeOtherThreads(ft);
    DWORD oldProt = 0;
    BOOL okProt = VirtualProtect(reinterpret_cast<void*>(g_hookAddr), 5, PAGE_EXECUTE_READWRITE, &oldProt);
    if (okProt) {
        std::memcpy(reinterpret_cast<void*>(g_hookAddr), patch, 5);
        FlushInstructionCache(GetCurrentProcess(), reinterpret_cast<void*>(g_hookAddr), 5);
        VirtualProtect(reinterpret_cast<void*>(g_hookAddr), 5, oldProt, &oldProt);
    }
    UnfreezeThreads(ft);

    if (!okProt) {
        errOut = "VirtualProtect that bai tai diem hook.";
        return false;
    }

    g_active = 1;
    return true;
}

static bool UninstallHook(std::string& errOut) {
    g_active = 0;
    InterlockedExchange(&g_cancelRequested, 1);
    for (int i = 0; i < 100 && g_busy; ++i) Sleep(5);

    if (g_busy) {
        g_active = 1;
        errOut = "Main thread van dang ban thuc thi Lua, hay thu lai sau giay lat.";
        return false;
    }

    if (!OwnsHookJmp()) {
        errOut = "Khong the go hook an toan: hook khac dang chong len vi tri nay.";
        return false;
    }

    FrozenThreads ft;
    FreezeOtherThreads(ft);
    DWORD oldProt = 0;
    if (VirtualProtect(reinterpret_cast<void*>(g_hookAddr), 5, PAGE_EXECUTE_READWRITE, &oldProt)) {
        std::memcpy(reinterpret_cast<void*>(g_hookAddr), g_savedBytes, 5);
        FlushInstructionCache(GetCurrentProcess(), reinterpret_cast<void*>(g_hookAddr), 5);
        VirtualProtect(reinterpret_cast<void*>(g_hookAddr), 5, oldProt, &oldProt);
    }
    UnfreezeThreads(ft);

    Sleep(60); // Đợi frame đang chạy thoát khỏi trampoline
    if (g_trampoline) {
        VirtualFree(g_trampoline, 0, MEM_RELEASE);
        g_trampoline = nullptr;
    }
    return true;
}

// ============================================================================
// KIỂM TRA GIỚI HẠN & GIAO TIẾP NAMED PIPE
// ============================================================================
static bool ValidateScript(const std::string& code, std::string& errOut) {
    if (!Limits::ALLOW_EMPTY_SCRIPT) {
        bool onlySpace = true;
        for (unsigned char c : code) {
            if (!std::isspace(c)) { onlySpace = false; break; }
        }
        if (onlySpace) { errOut = "Script Lua dang trong."; return false; }
    }
    if (code.size() >= Limits::MAX_SCRIPT_BYTES) {
        errOut = "Script vuot qua gioi han 4 MiB.";
        return false;
    }
    if (Limits::BLOCK_NULL_BYTE && code.find('\0') != std::string::npos) {
        errOut = "Script chua byte NUL (0x00).";
        return false;
    }
    return true;
}

static bool ReadExact(HANDLE h, void* buf, uint32_t len) {
    auto p = static_cast<uint8_t*>(buf);
    uint32_t got = 0;
    while (got < len) {
        DWORD n = 0;
        if (!ReadFile(h, p + got, len - got, &n, nullptr) || n == 0) return false;
        got += n;
    }
    return true;
}

static bool WriteExact(HANDLE h, const void* buf, uint32_t len) {
    auto p = static_cast<const uint8_t*>(buf);
    uint32_t sent = 0;
    while (sent < len) {
        DWORD w = 0;
        if (!WriteFile(h, p + sent, len - sent, &w, nullptr) || w == 0) return false;
        sent += w;
    }
    return true;
}

static void SendReply(HANDLE h, int32_t code, const std::string& msg) {
    uint32_t len = static_cast<uint32_t>(msg.size());
    WriteExact(h, &code, sizeof(code));
    WriteExact(h, &len, sizeof(len));
    if (len > 0) WriteExact(h, msg.data(), len);
    FlushFileBuffers(h);
}

static void ClosePipeHandle(HANDLE h) {
    if (h != INVALID_HANDLE_VALUE) {
        DisconnectNamedPipe(h);
        CloseHandle(h);
    }
}

// ============================================================================
// LUỒNG PHÁT LOG REAL-TIME (\\.\pipe\MiniGameLuaLog_<PID>)
// ============================================================================
static DWORD WINAPI LogPipeThread(LPVOID) {
    const std::string logPipeName = GetLogPipeName();

    while (InterlockedCompareExchange(&g_shuttingDown, 0, 0) == 0) {
        HANDLE hLogPipe = CreateNamedPipeA(
            logPipeName.c_str(),
            PIPE_ACCESS_OUTBOUND,
            PIPE_TYPE_BYTE | PIPE_READMODE_BYTE | PIPE_WAIT,
            1, Limits::PIPE_BUF_SIZE, Limits::PIPE_BUF_SIZE, 0, nullptr
        );
        if (hLogPipe == INVALID_HANDLE_VALUE) {
            Sleep(200);
            continue;
        }

        BOOL connected = ConnectNamedPipe(hLogPipe, nullptr)
            ? TRUE
            : (GetLastError() == ERROR_PIPE_CONNECTED);

        if (InterlockedCompareExchange(&g_shuttingDown, 0, 0) != 0) {
            ClosePipeHandle(hLogPipe);
            break;
        }

        if (connected) {
            InterlockedExchange(&g_logClientConnected, 1);

            while (InterlockedCompareExchange(&g_shuttingDown, 0, 0) == 0) {
                std::vector<std::string> batch;
                EnterCriticalSection(&g_logCs);
                while (!g_logQueue.empty()) {
                    batch.push_back(std::move(g_logQueue.front()));
                    g_logQueue.pop_front();
                }
                LeaveCriticalSection(&g_logCs);

                if (!batch.empty()) {
                    bool writeOk = true;
                    for (const auto& line : batch) {
                        uint32_t sz = static_cast<uint32_t>(line.size());
                        if (!WriteExact(hLogPipe, &sz, sizeof(sz)) ||
                            (sz > 0 && !WriteExact(hLogPipe, line.data(), sz))) {
                            writeOk = false;
                            break;
                        }
                    }
                    if (!writeOk) break;
                    FlushFileBuffers(hLogPipe);
                } else {
                    WaitForSingleObject(g_logEvent, 200);
                }
            }

            InterlockedExchange(&g_logClientConnected, 0);
        }

        ClosePipeHandle(hLogPipe);
    }
    return 0;
}

// ============================================================================
// LUỒNG HÀNG ĐỢI THỰC THI FIFO (ExecWorkerThread)
// ============================================================================
static DWORD WINAPI ExecWorkerThread(LPVOID) {
    while (InterlockedCompareExchange(&g_shuttingDown, 0, 0) == 0) {
        ExecJob job;
        bool hasJob = false;

        EnterCriticalSection(&g_execCs);
        if (!g_execQueue.empty()) {
            job = std::move(g_execQueue.front());
            g_execQueue.pop_front();
            hasJob = true;
        }
        LeaveCriticalSection(&g_execCs);

        if (!hasJob) {
            WaitForSingleObject(g_execWakeEvent, 200);
            continue;
        }

        if (InterlockedCompareExchange(&g_shuttingDown, 0, 0) != 0) {
            SendReply(job.hPipe, -7, "LuaBridge dang go bo.");
            ClosePipeHandle(job.hPipe);
            continue;
        }

        if (g_status == STATE_DONE || g_status == STATE_ERROR) {
            g_status = STATE_IDLE;
        }
        if (g_status != STATE_IDLE) {
            SendReply(job.hPipe, -4, "Bridge dang ban, hay cho script truoc chay xong.");
            ClosePipeHandle(job.hPipe);
            continue;
        }

        InterlockedExchange(&g_cancelRequested, 0);
        g_currentJobGuard = job.enableGuard && !job.isStopCmd;
        g_currentJobTimeoutMs = job.guardTimeoutMs ? job.guardTimeoutMs : Limits::DEFAULT_GUARD_MS;

        bool streamActive = (InterlockedCompareExchange(&g_logClientConnected, 0, 0) != 0) && g_cEmitSupported;
        bool needLuaHookFallback = g_currentJobGuard && !HasCHookGuard();

        if (job.isStopCmd) {
            g_scriptBuffer = BuildStopAllScript();
        } else {
            g_scriptBuffer = WrapUserScript(
                job.rawLua,
                job.trackStopGlobals,
                streamActive,
                needLuaHookFallback,
                g_currentJobTimeoutMs
            );
        }

        EnterCriticalSection(&g_jobLogCs);
        g_jobCapturedPrints.clear();
        LeaveCriticalSection(&g_jobLogCs);
        InterlockedExchange(&g_captureJobPrints, 1);

        ResetEvent(g_doneEvent);
        g_status = STATE_QUEUED;

        DWORD waitMs = std::max<DWORD>(Limits::EXEC_TIMEOUT_MS, g_currentJobTimeoutMs + 2500);
        DWORD wait = WaitForSingleObject(g_doneEvent, waitMs);

        InterlockedExchange(&g_captureJobPrints, 0);
        std::string capturedPrints;
        EnterCriticalSection(&g_jobLogCs);
        capturedPrints.swap(g_jobCapturedPrints);
        LeaveCriticalSection(&g_jobLogCs);

        if (InterlockedCompareExchange(&g_shuttingDown, 0, 0) != 0) {
            SendReply(job.hPipe, -7, "LuaBridge dang go bo.");
        } else if (wait == WAIT_TIMEOUT) {
            InterlockedExchange(&g_cancelRequested, 1);
            SendReply(job.hPipe, -5, "Het thoi gian cho (Main thread game khong render UI hoac script dang treo).");
        } else {
            std::string cleanReply = CleanLuaErrorText(g_replyText);

            std::string diskContent = capturedPrints;
            if (!cleanReply.empty()) {
                if (!diskContent.empty()) diskContent.push_back('\n');
                diskContent += cleanReply;
            }
            if (!diskContent.empty()) {
                WriteOutputToDisk(diskContent);
            }

            if (g_status == STATE_DONE) {
                if (!cleanReply.empty()) {
                    if (cleanReply.size() > Limits::MAX_PIPE_REPLY) {
                        std::string preview = cleanReply.substr(0, Limits::MAX_PIPE_REPLY) +
                            "\n... [Da cat bot - Xem day du tai logs\\last_output.txt]";
                        SendReply(job.hPipe, 0, preview);
                    } else {
                        SendReply(job.hPipe, 0, cleanReply);
                    }
                } else {
                    SendReply(job.hPipe, 0, "Thuc thi thanh cong (phase=3, result=0).");
                }
            } else {
                std::string errMsg = "Loi thuc thi Lua (phase=" + std::to_string(g_phase) +
                                     ", result=" + std::to_string(g_result) + ")";
                if (!cleanReply.empty()) {
                    errMsg += ":\n" + cleanReply;
                }
                SendReply(job.hPipe, g_result ? g_result : -6, errMsg);
            }
        }

        if (g_status == STATE_DONE || g_status == STATE_ERROR) {
            g_status = STATE_IDLE;
        }
        ClosePipeHandle(job.hPipe);
    }
    return 0;
}

// ============================================================================
// PIPE SERVER CHÍNH (\\.\pipe\MiniGameLuaBridge_<PID>)
// ============================================================================
static void StopWorkerThreadsBeforeUnload() {
    InterlockedExchange(&g_shuttingDown, 1);
    if (g_doneEvent) SetEvent(g_doneEvent);
    if (g_execWakeEvent) SetEvent(g_execWakeEvent);
    if (g_logEvent) SetEvent(g_logEvent);

    // Đánh thức LogPipeThread nếu đang chờ trong ConnectNamedPipe
    std::string logPipeName = GetLogPipeName();
    HANDLE hDummy = CreateFileA(
        logPipeName.c_str(), GENERIC_READ, 0, nullptr, OPEN_EXISTING, 0, nullptr
    );
    if (hDummy != INVALID_HANDLE_VALUE) {
        CloseHandle(hDummy);
    }

    if (g_hExecThread) {
        WaitForSingleObject(g_hExecThread, 2000);
        CloseHandle(g_hExecThread);
        g_hExecThread = nullptr;
    }
    if (g_hLogThread) {
        WaitForSingleObject(g_hLogThread, 2000);
        CloseHandle(g_hLogThread);
        g_hLogThread = nullptr;
    }

    // Xả sạch các job còn sót
    EnterCriticalSection(&g_execCs);
    while (!g_execQueue.empty()) {
        ExecJob j = std::move(g_execQueue.front());
        g_execQueue.pop_front();
        SendReply(j.hPipe, -7, "LuaBridge da go bo.");
        ClosePipeHandle(j.hPipe);
    }
    LeaveCriticalSection(&g_execCs);
}

static DWORD WINAPI PipeServerThread(LPVOID) {
    InitializeCriticalSection(&g_execCs);
    InitializeCriticalSection(&g_logCs);
    InitializeCriticalSection(&g_jobLogCs);
    g_csInitialized = true;

    g_doneEvent     = CreateEventA(nullptr, FALSE, FALSE, nullptr);
    g_execWakeEvent = CreateEventA(nullptr, FALSE, FALSE, nullptr);
    g_logEvent      = CreateEventA(nullptr, FALSE, FALSE, nullptr);

    if (!ResolveGameFunctions(g_initError) || !InstallHook(g_initError)) {
        // Vẫn mở Pipe để trả lỗi khởi tạo chi tiết cho Launcher
    }

    g_hLogThread  = CreateThread(nullptr, 0, LogPipeThread, nullptr, 0, nullptr);
    g_hExecThread = CreateThread(nullptr, 0, ExecWorkerThread, nullptr, 0, nullptr);

    const std::string pipeName = GetPipeName();
    bool running = true;

    while (running) {
        HANDLE hPipe = CreateNamedPipeA(
            pipeName.c_str(),
            PIPE_ACCESS_DUPLEX,
            PIPE_TYPE_BYTE | PIPE_READMODE_BYTE | PIPE_WAIT,
            PIPE_UNLIMITED_INSTANCES, Limits::PIPE_BUF_SIZE, Limits::PIPE_BUF_SIZE, 0, nullptr
        );
        if (hPipe == INVALID_HANDLE_VALUE) {
            Sleep(200);
            continue;
        }

        BOOL connected = ConnectNamedPipe(hPipe, nullptr)
            ? TRUE
            : (GetLastError() == ERROR_PIPE_CONNECTED);

        if (!connected) {
            CloseHandle(hPipe);
            continue;
        }

        uint32_t cmd = 0, len = 0;
        if (!ReadExact(hPipe, &cmd, 4) || !ReadExact(hPipe, &len, 4)) {
            ClosePipeHandle(hPipe);
            continue;
        }

        if (len > Limits::MAX_SCRIPT_BYTES + 16) {
            SendReply(hPipe, -100, "Payload vuot qua gioi han 4 MiB.");
            ClosePipeHandle(hPipe);
            continue;
        }

        std::string payload(len, '\0');
        bool okRead = (len == 0) || ReadExact(hPipe, &payload[0], len);
        if (!okRead) {
            SendReply(hPipe, -101, "Loi doc du lieu tu Pipe.");
            ClosePipeHandle(hPipe);
            continue;
        }

        if (cmd == CMD_PING) {
            if (!g_initError.empty()) {
                SendReply(hPipe, -1, "Hook loi: " + g_initError);
            } else {
                std::string pong =
                    "PONG - LuaBridge v4 san sang (PID=" + std::to_string(GetCurrentProcessId()) +
                    ", queue=1, logpipe=" + (g_cEmitSupported ? "1" : "0") +
                    ", chook=" + (HasCHookGuard() ? "1" : "0") + ").";
                SendReply(hPipe, 0, pong);
            }
            ClosePipeHandle(hPipe);
        } else if (cmd == CMD_UNLOAD) {
            std::string uErr;
            if (g_hookAddr && !UninstallHook(uErr)) {
                SendReply(hPipe, -2, uErr);
                ClosePipeHandle(hPipe);
            } else {
                StopWorkerThreadsBeforeUnload();
                SendReply(hPipe, 0, "Da go hook va giai phong DLL.");
                ClosePipeHandle(hPipe);
                running = false;
            }
        } else if (cmd == CMD_STOP) {
            InterlockedExchange(&g_cancelRequested, 1);
            if (!g_initError.empty()) {
                SendReply(hPipe, -1, "Hook chua san sang: " + g_initError);
                ClosePipeHandle(hPipe);
            } else {
                ExecJob stopJob;
                stopJob.hPipe = hPipe;
                stopJob.isStopCmd = true;
                stopJob.enableGuard = false;

                EnterCriticalSection(&g_execCs);
                while (!g_execQueue.empty()) {
                    ExecJob cancelled = std::move(g_execQueue.front());
                    g_execQueue.pop_front();
                    SendReply(cancelled.hPipe, -8, "Da huy lenh cho do yeu cau Stop All.");
                    ClosePipeHandle(cancelled.hPipe);
                }
                g_execQueue.push_back(std::move(stopJob));
                LeaveCriticalSection(&g_execCs);
                SetEvent(g_execWakeEvent);
                // ExecWorkerThread sẽ chịu trách nhiệm SendReply & ClosePipeHandle(hPipe)
            }
        } else if (cmd == CMD_EXEC || cmd == CMD_EXEC_EX) {
            if (!g_initError.empty()) {
                SendReply(hPipe, -1, "Hook chua san sang: " + g_initError);
                ClosePipeHandle(hPipe);
                continue;
            }

            bool enableGuard = true;
            bool trackGlobals = true;
            uint32_t guardMs = Limits::DEFAULT_GUARD_MS;
            std::string luaCode;

            if (cmd == CMD_EXEC_EX) {
                if (payload.size() < 8) {
                    SendReply(hPipe, -3, "Goi CMD_EXEC_EX thieu header tuy chon.");
                    ClosePipeHandle(hPipe);
                    continue;
                }
                uint32_t flags = 0;
                uint32_t reqMs = 0;
                std::memcpy(&flags, payload.data(), 4);
                std::memcpy(&reqMs, payload.data() + 4, 4);
                enableGuard  = (flags & EXEC_FLAG_GUARD) != 0;
                trackGlobals = (flags & EXEC_FLAG_TRACK_GLOBAL) != 0;
                if (reqMs >= 200 && reqMs <= 30000) {
                    guardMs = reqMs;
                }
                luaCode.assign(payload.data() + 8, payload.size() - 8);
            } else {
                luaCode = std::move(payload);
            }

            std::string vErr;
            if (!ValidateScript(luaCode, vErr)) {
                SendReply(hPipe, -3, vErr);
                ClosePipeHandle(hPipe);
                continue;
            }

            bool enqueued = false;
            EnterCriticalSection(&g_execCs);
            if (g_execQueue.size() < Limits::MAX_EXEC_QUEUE) {
                ExecJob job;
                job.hPipe = hPipe;
                job.rawLua = std::move(luaCode);
                job.enableGuard = enableGuard;
                job.guardTimeoutMs = guardMs;
                job.trackStopGlobals = trackGlobals;
                job.isStopCmd = false;
                g_execQueue.push_back(std::move(job));
                enqueued = true;
            }
            LeaveCriticalSection(&g_execCs);

            if (!enqueued) {
                SendReply(hPipe, -4, "Hang doi lenh da day, hay cho bot.");
                ClosePipeHandle(hPipe);
            } else {
                SetEvent(g_execWakeEvent);
                // ExecWorkerThread sẽ gửi kết quả và đóng hPipe
            }
        } else {
            SendReply(hPipe, -99, "Lenh khong hop le.");
            ClosePipeHandle(hPipe);
        }
    }

    if (g_doneEvent)     { CloseHandle(g_doneEvent);     g_doneEvent     = nullptr; }
    if (g_execWakeEvent) { CloseHandle(g_execWakeEvent); g_execWakeEvent = nullptr; }
    if (g_logEvent)      { CloseHandle(g_logEvent);      g_logEvent      = nullptr; }
    if (g_csInitialized) {
        DeleteCriticalSection(&g_execCs);
        DeleteCriticalSection(&g_logCs);
        DeleteCriticalSection(&g_jobLogCs);
        g_csInitialized = false;
    }

    FreeLibraryAndExitThread(g_hModule, 0);
    return 0;
}

BOOL APIENTRY DllMain(HMODULE hMod, DWORD reason, LPVOID) {
    if (reason == DLL_PROCESS_ATTACH) {
        g_hModule = hMod;
        DisableThreadLibraryCalls(hMod);
        HANDLE hThread = CreateThread(nullptr, 0, PipeServerThread, nullptr, 0, nullptr);
        if (hThread) CloseHandle(hThread);
    }
    return TRUE;
}
