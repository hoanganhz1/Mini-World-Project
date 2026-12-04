#ifndef _WIN32_WINNT
#define _WIN32_WINNT 0x0600
#endif
#define UNICODE
#define _UNICODE
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <shellapi.h>
#include <tlhelp32.h>
#include <cwchar>
#include <iostream>
#include <string>
#include <vector>

#ifdef _MSC_VER
#pragma comment(lib, "shell32.lib")
#pragma comment(lib, "user32.lib")
#endif

static std::string WideToUtf8(const std::wstring& w) {
    if (w.empty()) return {};
    int needed = WideCharToMultiByte(CP_UTF8, 0, w.c_str(), static_cast<int>(w.size()), nullptr, 0, nullptr, nullptr);
    if (needed <= 0) return {};
    std::string out(static_cast<size_t>(needed), '\0');
    WideCharToMultiByte(CP_UTF8, 0, w.c_str(), static_cast<int>(w.size()), &out[0], needed, nullptr, nullptr);
    return out;
}

static std::vector<DWORD> FindProcessIds(const std::wstring& processName) {
    std::vector<DWORD> pids;
    HANDLE snap = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
    if (snap == INVALID_HANDLE_VALUE) return pids;

    PROCESSENTRY32W pe{};
    pe.dwSize = sizeof(pe);
    if (Process32FirstW(snap, &pe)) {
        do {
            if (_wcsicmp(pe.szExeFile, processName.c_str()) == 0) {
                pids.push_back(pe.th32ProcessID);
            }
        } while (Process32NextW(snap, &pe));
    }
    CloseHandle(snap);
    return pids;
}

static bool IsModuleLoaded(DWORD pid, const std::wstring& dllName) {
    HANDLE snap = CreateToolhelp32Snapshot(TH32CS_SNAPMODULE | TH32CS_SNAPMODULE32, pid);
    if (snap == INVALID_HANDLE_VALUE) return false;

    MODULEENTRY32W me{};
    me.dwSize = sizeof(me);
    bool found = false;

    if (Module32FirstW(snap, &me)) {
        do {
            if (_wcsicmp(me.szModule, dllName.c_str()) == 0) {
                found = true;
                break;
            }
        } while (Module32NextW(snap, &me));
    }
    CloseHandle(snap);
    return found;
}

struct WindowSearchCtx {
    DWORD        pid = 0;
    std::wstring title;
};

static BOOL CALLBACK EnumWindowsProc(HWND hwnd, LPARAM lParam) {
    auto* ctx = reinterpret_cast<WindowSearchCtx*>(lParam);
    DWORD wPid = 0;
    GetWindowThreadProcessId(hwnd, &wPid);
    if (wPid == ctx->pid && IsWindowVisible(hwnd)) {
        int len = GetWindowTextLengthW(hwnd);
        if (len > 0) {
            std::wstring buf(static_cast<size_t>(len + 1), L'\0');
            GetWindowTextW(hwnd, &buf[0], len + 1);
            buf.resize(std::wcslen(buf.c_str()));
            if (!buf.empty()) {
                ctx->title = buf;
                return FALSE;
            }
        }
    }
    return TRUE;
}

static std::wstring GetMainWindowTitle(DWORD pid) {
    WindowSearchCtx ctx{pid, L""};
    EnumWindows(EnumWindowsProc, reinterpret_cast<LPARAM>(&ctx));
    for (wchar_t& ch : ctx.title) {
        if (ch == L'|' || ch == L'\r' || ch == L'\n') ch = L' ';
    }
    return ctx.title.empty() ? L"MiniGameApp" : ctx.title;
}

static std::wstring GetProcessExePath(DWORD pid) {
    HANDLE hProc = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, pid);
    if (!hProc) return {};
    wchar_t buf[MAX_PATH * 2] = {};
    DWORD sz = static_cast<DWORD>(sizeof(buf) / sizeof(buf[0]));
    std::wstring path;
    if (QueryFullProcessImageNameW(hProc, 0, buf, &sz)) {
        path.assign(buf, sz);
    }
    CloseHandle(hProc);
    return path;
}

static int InjectIntoPid(DWORD pid, const std::wstring& dllInput) {
    wchar_t fullDllPath[MAX_PATH] = {};
    if (!GetFullPathNameW(dllInput.c_str(), MAX_PATH, fullDllPath, nullptr) ||
        GetFileAttributesW(fullDllPath) == INVALID_FILE_ATTRIBUTES) {
        std::cerr << "Khong tim thay file DLL: " << WideToUtf8(dllInput) << "\n";
        return 1;
    }

    const wchar_t* baseName = std::wcsrchr(fullDllPath, L'\\');
    baseName = baseName ? (baseName + 1) : fullDllPath;

    if (IsModuleLoaded(pid, baseName)) {
        std::cout << "DLL da duoc nap san vao PID " << pid << ".\n";
        return 0;
    }

    HANDLE hProc = OpenProcess(
        PROCESS_CREATE_THREAD | PROCESS_QUERY_INFORMATION |
        PROCESS_VM_OPERATION | PROCESS_VM_WRITE | PROCESS_VM_READ,
        FALSE, pid
    );
    if (!hProc) {
        std::cerr << "OpenProcess that bai (Hay chay Launcher voi quyen Administrator). Error="
                  << GetLastError() << "\n";
        return 3;
    }

    size_t pathBytes = (std::wcslen(fullDllPath) + 1) * sizeof(wchar_t);
    LPVOID remoteMem = VirtualAllocEx(hProc, nullptr, pathBytes, MEM_COMMIT | MEM_RESERVE, PAGE_READWRITE);
    if (!remoteMem) {
        std::cerr << "VirtualAllocEx that bai.\n";
        CloseHandle(hProc);
        return 4;
    }

    if (!WriteProcessMemory(hProc, remoteMem, fullDllPath, pathBytes, nullptr)) {
        std::cerr << "WriteProcessMemory that bai.\n";
        VirtualFreeEx(hProc, remoteMem, 0, MEM_RELEASE);
        CloseHandle(hProc);
        return 5;
    }

    using FnNtCreateThreadEx = LONG (NTAPI*)(
        PHANDLE ThreadHandle,
        ACCESS_MASK DesiredAccess,
        LPVOID ObjectAttributes,
        HANDLE ProcessHandle,
        LPTHREAD_START_ROUTINE StartRoutine,
        LPVOID Argument,
        ULONG CreateFlags,
        SIZE_T ZeroBits,
        SIZE_T StackSize,
        SIZE_T MaximumStackSize,
        LPVOID AttributeList
    );

    HMODULE hKernel = GetModuleHandleW(L"kernel32.dll");
    auto fnLoadLib = reinterpret_cast<LPTHREAD_START_ROUTINE>(GetProcAddress(hKernel, "LoadLibraryW"));

    HANDLE hThread = nullptr;
    const char* methodName = "NtCreateThreadEx";
    if (HMODULE hNtdll = GetModuleHandleW(L"ntdll.dll")) {
        auto fnNtCreate = reinterpret_cast<FnNtCreateThreadEx>(
            GetProcAddress(hNtdll, "NtCreateThreadEx")
        );
        if (fnNtCreate) {
            LONG status = fnNtCreate(
                &hThread, THREAD_ALL_ACCESS, nullptr, hProc,
                fnLoadLib, remoteMem, 0, 0, 0, 0, nullptr
            );
            if (status < 0) {
                hThread = nullptr;
            }
        }
    }

    if (!hThread) {
        methodName = "CreateRemoteThread";
        hThread = CreateRemoteThread(hProc, nullptr, 0, fnLoadLib, remoteMem, 0, nullptr);
    }

    if (!hThread) {
        std::cerr << "Tao luong inject that bai (" << methodName << "). Error=" << GetLastError() << "\n";
        VirtualFreeEx(hProc, remoteMem, 0, MEM_RELEASE);
        CloseHandle(hProc);
        return 6;
    }

    WaitForSingleObject(hThread, 10000);
    DWORD exitCode = 0;
    GetExitCodeThread(hThread, &exitCode);

    CloseHandle(hThread);
    VirtualFreeEx(hProc, remoteMem, 0, MEM_RELEASE);
    CloseHandle(hProc);

    if (exitCode == 0) {
        std::cerr << "LoadLibraryW tra ve 0 (Kiem tra lai DLL da build 32-bit x86 chua).\n";
        return 7;
    }

    std::cout << "Inject thanh cong vao PID " << pid << " (" << methodName << ").\n";
    return 0;
}

int main() {
    SetConsoleOutputCP(CP_UTF8);

    int wargc = 0;
    LPWSTR* wargv = CommandLineToArgvW(GetCommandLineW(), &wargc);
    if (!wargv) {
        std::cerr << "Khong doc duoc tham so dong lenh.\n";
        return 1;
    }

    std::vector<std::wstring> args;
    args.reserve(static_cast<size_t>(wargc));
    for (int i = 0; i < wargc; ++i) {
        args.emplace_back(wargv[i]);
    }
    LocalFree(wargv);

    // Chế độ 1: Liệt kê tất cả tiến trình phù hợp
    // Cú pháp: Injector.exe --list [ProcessName] [DllBaseName]
    if (args.size() >= 2 && _wcsicmp(args[1].c_str(), L"--list") == 0) {
        std::wstring procName = (args.size() >= 3) ? args[2] : L"MiniGameApp.exe";
        std::wstring dllName  = (args.size() >= 4) ? args[3] : L"LuaBridge.dll";
        auto pids = FindProcessIds(procName);
        for (DWORD pid : pids) {
            bool loaded = IsModuleLoaded(pid, dllName);
            std::wstring title = GetMainWindowTitle(pid);
            std::cout << "PID|" << pid << "|" << (loaded ? 1 : 0) << "|" << WideToUtf8(title) << "\n";
        }
        return 0;
    }

    // Chế độ 1b: Lấy đường dẫn file exe của tiến trình đang chạy
    // Cú pháp: Injector.exe --game-path [ProcessName]
    if (args.size() >= 2 && _wcsicmp(args[1].c_str(), L"--game-path") == 0) {
        std::wstring procName = (args.size() >= 3) ? args[2] : L"MiniGameApp.exe";
        auto pids = FindProcessIds(procName);
        for (DWORD pid : pids) {
            std::wstring exePath = GetProcessExePath(pid);
            if (!exePath.empty()) {
                std::cout << WideToUtf8(exePath) << "\n";
                return 0;
            }
        }
        return 2;
    }

    // Chế độ 2: Inject theo PID cụ thể
    // Cú pháp: Injector.exe --pid <PID> <DllPath>
    if (args.size() >= 4 && _wcsicmp(args[1].c_str(), L"--pid") == 0) {
        DWORD pid = static_cast<DWORD>(std::wcstoul(args[2].c_str(), nullptr, 10));
        if (pid == 0) {
            std::cerr << "PID khong hop le.\n";
            return 2;
        }
        return InjectIntoPid(pid, args[3]);
    }

    // Chế độ 3 (tương thích cũ): Injector.exe [ProcessName] [DllPath]
    std::wstring procName = (args.size() >= 2) ? args[1] : L"MiniGameApp.exe";
    std::wstring dllInput = (args.size() >= 3) ? args[2] : L"LuaBridge.dll";

    auto pids = FindProcessIds(procName);
    if (pids.empty()) {
        std::cerr << WideToUtf8(procName) << " chua chay.\n";
        return 2;
    }
    return InjectIntoPid(pids[0], dllInput);
}