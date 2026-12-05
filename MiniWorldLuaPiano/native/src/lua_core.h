#pragma once
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <atomic>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <map>
#include <mutex>
#include <string>

#include "MinHook.h"
#include "aob_scanner.h"

struct LuaExecResult {
    bool ok = false;
    int32_t status = -1;
    std::string message;
};

namespace lua_core_detail {

// RVA du phong cho phien ban hien tai (dung de tu hoc AOB lan dau)
constexpr uintptr_t RVA_DRIVER_GET_DRIVER    = 0x058420;
constexpr uintptr_t RVA_DRIVER_GET_LUA_STATE = 0x20B4A0;
constexpr uintptr_t RVA_BASE_IS_MAIN_THREAD  = 0x24EE10;

constexpr uintptr_t RVA_LUA_GETTOP           = 0x17F0;
constexpr uintptr_t RVA_LUA_SETTOP           = 0x2330;
constexpr uintptr_t RVA_LUA_LOADSTRING       = 0x35B0;
constexpr uintptr_t RVA_LUA_VCONTEXT         = 0x2740;
constexpr uintptr_t RVA_LUA_VPCALL           = 0x2750;

using FnGetDriver     = void*       (__cdecl*)();
using FnDirectorGetL  = void*       (__thiscall*)(void* director);
using FnIsMainThread  = uint8_t     (__cdecl*)(void* L);
using FnLuaGetTop     = int         (__cdecl*)(void* L);
using FnLuaSetTop     = void        (__cdecl*)(void* L, int idx);
using FnLuaLoadString = int         (__cdecl*)(void* L, const char* s);
using FnLuaVContext   = void*       (__cdecl*)(void* L);
using FnLuaVPCall     = int         (__cdecl*)(void* L, int nargs, int nresults, int errfunc, void* vctx);
using FnLuaToLString  = const char* (__cdecl*)(void* L, int idx, size_t* len);

inline FnGetDriver     fnGetDriver    = nullptr;
inline FnDirectorGetL  fnDirectorGetL = nullptr;
inline FnIsMainThread  fnIsMainThread = nullptr;
inline FnLuaGetTop     fnLuaGetTop    = nullptr;
inline FnLuaSetTop     fnLuaSetTop    = nullptr;
inline FnLuaLoadString fnLuaLoadStr   = nullptr;
inline FnLuaVContext   fnLuaVContext  = nullptr;
inline FnLuaVPCall     fnLuaVPCall    = nullptr;
inline FnLuaToLString  fnLuaToLString = nullptr;

inline HANDLE      doneEvent = nullptr;
inline std::string pendingCode;
inline std::string replyText;
inline int32_t     lastStatus = 0;

inline bool VerifyLeadBytes(uintptr_t addr, const uint8_t* expected, size_t len) {
    if (!addr || !expected || len == 0) return false;
    return std::memcmp(reinterpret_cast<const void*>(addr), expected, len) == 0;
}

inline void AssignReply(const char* s, size_t len) {
    if (s && len > 0) replyText.assign(s, len);
    else replyText.clear();
}

inline void AssignSeh(DWORD ex) {
    char buf[96];
    std::snprintf(buf, sizeof(buf), "SEH 0x%08lX trong LuaCore (da chan crash)", static_cast<unsigned long>(ex));
    replyText = buf;
}

// Khong khai bao bien C++ co destructor trong ham __try/__except
inline void RunProtected(const char* code) {
#if defined(_MSC_VER)
    __try {
#endif
        void* driver = fnGetDriver ? fnGetDriver() : nullptr;
        if (!driver) {
            lastStatus = -12;
            AssignReply("Khong lay duoc EngineDriver", 27);
            return;
        }
        void* director = *reinterpret_cast<void**>(reinterpret_cast<uintptr_t>(driver) + 0x0C);
        if (!director) {
            lastStatus = -13;
            AssignReply("Khong lay duoc Director", 23);
            return;
        }
        void* L = fnDirectorGetL ? fnDirectorGetL(director) : nullptr;
        if (!L) {
            lastStatus = -14;
            AssignReply("Khong lay duoc lua_State", 24);
            return;
        }
        if (fnIsMainThread && !fnIsMainThread(L)) {
            lastStatus = -11;
            AssignReply("Khong phai Main Thread", 22);
            return;
        }

        int oldTop = fnLuaGetTop(L);
        int loadRes = fnLuaLoadStr(L, code);
        if (loadRes != 0) {
            lastStatus = loadRes;
            if (fnLuaToLString) {
                size_t len = 0;
                const char* err = fnLuaToLString(L, -1, &len);
                AssignReply(err, len);
            }
        } else {
            void* vctx = fnLuaVContext(L);
            int callRes = fnLuaVPCall(L, 0, 1, 0, vctx);
            lastStatus = callRes;
            if (fnLuaToLString) {
                size_t len = 0;
                const char* out = fnLuaToLString(L, -1, &len);
                AssignReply(out, len);
            }
        }
        fnLuaSetTop(L, oldTop);
#if defined(_MSC_VER)
    } __except (EXCEPTION_EXECUTE_HANDLER) {
        DWORD ex = GetExceptionCode();
        lastStatus = static_cast<int32_t>(ex ? ex : 0xE0000001);
        AssignSeh(ex);
    }
#endif
}

} // namespace lua_core_detail

extern "C" {
    alignas(16) inline uint8_t g_pianoFxState[512] = {};
    inline volatile uint32_t   g_pianoLuaActive    = 0;
    inline volatile uint32_t   g_pianoLuaBusy      = 0;
    inline volatile int32_t    g_pianoLuaPending   = 0;
    inline void*               g_pianoOrigRenderUI = nullptr;

    inline void __cdecl PianoExecutePendingOnMainThread() {
        lua_core_detail::replyText.clear();
        lua_core_detail::lastStatus = 0;
        lua_core_detail::RunProtected(lua_core_detail::pendingCode.c_str());
        g_pianoLuaPending = 0;
        if (lua_core_detail::doneEvent) {
            SetEvent(lua_core_detail::doneEvent);
        }
    }
}

#if defined(_MSC_VER)
__declspec(naked) inline void hkPianoRenderUINaked() {
    __asm {
        pushfd
        pushad

        cmp dword ptr [g_pianoLuaActive], 1
        jne skip_piano_lua
        cmp dword ptr [g_pianoLuaBusy], 0
        jne skip_piano_lua
        cmp dword ptr [g_pianoLuaPending], 1
        jne skip_piano_lua

        mov dword ptr [g_pianoLuaBusy], 1
        fxsave [g_pianoFxState]

        mov ebp, esp
        and esp, 0FFFFFFF0h
        call PianoExecutePendingOnMainThread
        mov esp, ebp

        fxrstor [g_pianoFxState]
        mov dword ptr [g_pianoLuaBusy], 0

    skip_piano_lua:
        popad
        popfd
        jmp dword ptr [g_pianoOrigRenderUI]
    }
}
#endif

class LuaCore {
public:
    static LuaCore& Instance() {
        static LuaCore inst;
        return inst;
    }

    bool Init(const std::filesystem::path& rootDir, std::string& infoOut) {
        if (ready_) return true;

        aob_cache_path_ = rootDir / L"piano_aob.cfg";
        auto cache = aob::LoadAobCache(aob_cache_path_);
        bool cacheDirty = false;

        HMODULE hEngine = GetModuleHandleA("libSandboxEngine.dll");
        HMODULE hDriver = GetModuleHandleA("libSandboxEngineDriver.dll");
        HMODULE hBase   = GetModuleHandleA("libMiniBaseEngine.dll");
        HMODULE hLua    = GetModuleHandleA("liblua.dll");
        bool isLibLua   = (hLua != nullptr);
        if (!hLua) hLua = GetModuleHandleA("lua51.dll");

        if (!hEngine || !hDriver || !hLua) {
            infoOut = "Thiếu DLL game (Engine/Driver/Lua)";
            return false;
        }

        // 1. Diem hook renderUI (luon tim qua Export -> doc lap voi +0x81 cua LuaBridge)
        uintptr_t renderUI = aob::FindExportContaining(hEngine, "DebugDataMgr", "renderUI");
        if (!renderUI) {
            infoOut = "Không tìm thấy export DebugDataMgr::renderUI";
            return false;
        }

        // Helper phan giai 3 tang: Export -> AOB Cache -> RVA du phong + tu hoc AOB
        int aobHits = 0;
        int rvaHits = 0;

        auto resolve3Tier = [&](
            const std::string& key, HMODULE mod,
            const char* exp1, const char* exp2,
            uintptr_t legacyRva, const uint8_t* leadSig, size_t leadLen,
            bool allowLegacy
        ) -> uintptr_t {
            if (!mod) return 0;

            // Tang 1: Export Table (ben vung 100% sau moi update)
            if (exp1) {
                uintptr_t p = exp2
                    ? aob::FindExportContaining(mod, exp1, exp2)
                    : reinterpret_cast<uintptr_t>(GetProcAddress(mod, exp1));
                if (p) return p;
            }

            // Tang 2: AOB Pattern tu piano_aob.cfg
            auto it = cache.find(key);
            if (it != cache.end()) {
                if (uintptr_t p = aob::ResolveSavedEntry(mod, it->second)) {
                    ++aobHits;
                    return p;
                }
            }

            // Tang 3: RVA du phong (co xac minh byte dau) + Tu sinh AOB cho lan update sau
            if (allowLegacy && legacyRva != 0) {
                uintptr_t p = reinterpret_cast<uintptr_t>(mod) + legacyRva;
                if (!leadSig || leadLen == 0 || lua_core_detail::VerifyLeadBytes(p, leadSig, leadLen)) {
                    ++rvaHits;
                    aob::SavedEntry learned;
                    if (aob::AutoExtractUniqueAob(mod, p, learned)) {
                        cache[key] = std::move(learned);
                        cacheDirty = true;
                    }
                    return p;
                }
            }
            return 0;
        };

        const uint8_t sigGetDriver[] = { 0xA1 };
        const uint8_t sigGetLua[]    = { 0x8B, 0x49, 0x08 };
        const uint8_t sigIsMain[]    = { 0x55, 0x8B, 0xEC, 0x6A, 0xFF };

        uintptr_t aGetDriver = resolve3Tier("driver.get_driver", hDriver, "GetDriver", nullptr,
            lua_core_detail::RVA_DRIVER_GET_DRIVER, sigGetDriver, sizeof(sigGetDriver), true);
        uintptr_t aGetLua = resolve3Tier("driver.get_lua_state", hDriver, "GetLuaState", nullptr,
            lua_core_detail::RVA_DRIVER_GET_LUA_STATE, sigGetLua, sizeof(sigGetLua), true);
        uintptr_t aIsMain = resolve3Tier("base.is_main_thread", hBase, "IsMainThread", nullptr,
            lua_core_detail::RVA_BASE_IS_MAIN_THREAD, sigIsMain, sizeof(sigIsMain), true);

        const uint8_t sigGetTop[]   = { 0x55, 0x8B, 0xEC, 0x8B, 0x4D, 0x08 };
        const uint8_t sigSetTop[]   = { 0x55, 0x8B, 0xEC, 0x8B, 0x4D, 0x0C };
        const uint8_t sigLoadStr[]  = { 0x55, 0x8B, 0xEC, 0x8B, 0x55, 0x0C };
        const uint8_t sigVContext[] = { 0x55, 0x8B, 0xEC, 0x8B, 0x45, 0x08 };
        const uint8_t sigVPCall[]   = { 0x55, 0x8B, 0xEC, 0x8B, 0x55, 0x14 };

        uintptr_t aGetTop   = resolve3Tier("lua.gettop",     hLua, "lua_gettop",      nullptr, lua_core_detail::RVA_LUA_GETTOP,     sigGetTop,   sizeof(sigGetTop),   isLibLua);
        uintptr_t aSetTop   = resolve3Tier("lua.settop",     hLua, "lua_settop",      nullptr, lua_core_detail::RVA_LUA_SETTOP,     sigSetTop,   sizeof(sigSetTop),   isLibLua);
        uintptr_t aLoadStr  = resolve3Tier("lua.loadstring", hLua, "luaL_loadstring", nullptr, lua_core_detail::RVA_LUA_LOADSTRING, sigLoadStr,  sizeof(sigLoadStr),  isLibLua);
        uintptr_t aVContext = resolve3Tier("lua.vcontext",   hLua, "lua_vcontext",    nullptr, lua_core_detail::RVA_LUA_VCONTEXT,   sigVContext, sizeof(sigVContext), isLibLua);
        uintptr_t aVPCall   = resolve3Tier("lua.vpcall",     hLua, "lua_vpcall",      nullptr, lua_core_detail::RVA_LUA_VPCALL,     sigVPCall,   sizeof(sigVPCall),   isLibLua);
        uintptr_t aToLStr   = reinterpret_cast<uintptr_t>(GetProcAddress(hLua, "lua_tolstring"));

        if (!aGetDriver || !aGetLua || !aGetTop || !aSetTop || !aLoadStr || !aVContext || !aVPCall) {
            infoOut = "AOB/Offset không khớp (hãy cập nhật chữ ký AOB)";
            return false;
        }

        if (cacheDirty) {
            aob::SaveAobCache(aob_cache_path_, cache);
        }

        lua_core_detail::fnGetDriver    = reinterpret_cast<lua_core_detail::FnGetDriver>(aGetDriver);
        lua_core_detail::fnDirectorGetL = reinterpret_cast<lua_core_detail::FnDirectorGetL>(aGetLua);
        lua_core_detail::fnIsMainThread = reinterpret_cast<lua_core_detail::FnIsMainThread>(aIsMain);
        lua_core_detail::fnLuaGetTop    = reinterpret_cast<lua_core_detail::FnLuaGetTop>(aGetTop);
        lua_core_detail::fnLuaSetTop    = reinterpret_cast<lua_core_detail::FnLuaSetTop>(aSetTop);
        lua_core_detail::fnLuaLoadStr   = reinterpret_cast<lua_core_detail::FnLuaLoadString>(aLoadStr);
        lua_core_detail::fnLuaVContext  = reinterpret_cast<lua_core_detail::FnLuaVContext>(aVContext);
        lua_core_detail::fnLuaVPCall    = reinterpret_cast<lua_core_detail::FnLuaVPCall>(aVPCall);
        lua_core_detail::fnLuaToLString = reinterpret_cast<lua_core_detail::FnLuaToLString>(aToLStr);

        if (!lua_core_detail::doneEvent) {
            lua_core_detail::doneEvent = CreateEventW(nullptr, FALSE, FALSE, nullptr);
        }

        render_ui_target_ = reinterpret_cast<void*>(renderUI);
        if (MH_CreateHook(render_ui_target_, reinterpret_cast<void*>(&hkPianoRenderUINaked), &g_pianoOrigRenderUI) != MH_OK) {
            infoOut = "MinHook renderUI thất bại";
            return false;
        }

        ready_ = true;
        if (aobHits > 0 && rvaHits == 0) {
            infoOut = "Lõi Lua độc lập (AOB Scan OK)";
        } else if (cacheDirty) {
            infoOut = "Lõi Lua độc lập (Đã lưu AOB cache)";
        } else {
            infoOut = "Lõi Lua độc lập sẵn sàng";
        }
        return true;
    }

    void SetActive(bool active) {
        g_pianoLuaActive = active ? 1u : 0u;
    }

    bool IsReady() const { return ready_; }

    LuaExecResult ExecLua(const std::string& code, DWORD timeoutMs = 3000) {
        LuaExecResult res{};
        if (!ready_ || g_pianoLuaActive == 0) {
            res.message = "LuaCore chưa sẵn sàng";
            return res;
        }

        std::lock_guard<std::mutex> lk(exec_mtx_);
        if (g_pianoLuaActive == 0) {
            res.message = "LuaCore đang tắt";
            return res;
        }

        lua_core_detail::pendingCode = code;
        ResetEvent(lua_core_detail::doneEvent);
        g_pianoLuaPending = 1;

        DWORD wait = WaitForSingleObject(lua_core_detail::doneEvent, timeoutMs);
        if (wait == WAIT_TIMEOUT) {
            g_pianoLuaPending = 0;
            res.status = -5;
            res.message = "Timeout chờ Main Thread";
            return res;
        }

        res.status = lua_core_detail::lastStatus;
        res.message = lua_core_detail::replyText;
        res.ok = (res.status == 0);
        return res;
    }

    void Deactivate() {
        g_pianoLuaActive = 0;
        g_pianoLuaPending = 0;
        for (int i = 0; i < 100 && g_pianoLuaBusy; ++i) {
            Sleep(5);
        }
        if (lua_core_detail::doneEvent) {
            SetEvent(lua_core_detail::doneEvent);
            CloseHandle(lua_core_detail::doneEvent);
            lua_core_detail::doneEvent = nullptr;
        }
        ready_ = false;
    }

private:
    bool ready_ = false;
    void* render_ui_target_ = nullptr;
    std::filesystem::path aob_cache_path_;
    std::mutex exec_mtx_;
};