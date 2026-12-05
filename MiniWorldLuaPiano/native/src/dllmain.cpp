#define WIN32_LEAN_AND_MEAN
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <d3d11.h>
#include <dxgi.h>
#include <atomic>
#include <vector>

#include "MinHook.h"
#include "imgui.h"
#include "imgui_impl_win32.h"
#include "imgui_impl_dx11.h"

#include "piano_controller.h"
#include "piano_ui.h"

extern IMGUI_IMPL_API LRESULT ImGui_ImplWin32_WndProcHandler(
    HWND hWnd, UINT msg, WPARAM wParam, LPARAM lParam);

namespace {

using PresentFn = HRESULT(__stdcall*)(IDXGISwapChain*, UINT, UINT);
using ResizeBuffersFn = HRESULT(__stdcall*)(IDXGISwapChain*, UINT, UINT, UINT, DXGI_FORMAT, UINT);

HMODULE g_hModule = nullptr;
PresentFn g_oPresent = nullptr;
ResizeBuffersFn g_oResizeBuffers = nullptr;
void* g_pPresentTarget = nullptr;
void* g_pResizeTarget = nullptr;

ID3D11Device* g_device = nullptr;
ID3D11DeviceContext* g_context = nullptr;
ID3D11RenderTargetView* g_mainRTV = nullptr;
HWND g_gameHwnd = nullptr;
WNDPROC g_oWndProc = nullptr;

PianoController g_ctrl;
PianoOverlayUI g_ui;

std::atomic<bool> g_uiVisible{ false };
std::atomic<bool> g_wantUnload{ false };
std::atomic<bool> g_renderCleaned{ false };
bool g_imguiInit = false;

void CreateRenderTarget(IDXGISwapChain* pSwapChain) {
    if (g_mainRTV) {
        g_mainRTV->Release();
        g_mainRTV = nullptr;
    }
    ID3D11Texture2D* pBackBuffer = nullptr;
    if (SUCCEEDED(pSwapChain->GetBuffer(0, __uuidof(ID3D11Texture2D), reinterpret_cast<void**>(&pBackBuffer))) && pBackBuffer) {
        g_device->CreateRenderTargetView(pBackBuffer, nullptr, &g_mainRTV);
        pBackBuffer->Release();
    }
}

void CleanupImGuiOnRenderThread() {
    if (g_oWndProc && g_gameHwnd) {
        SetWindowLongPtrW(g_gameHwnd, GWLP_WNDPROC, reinterpret_cast<LONG_PTR>(g_oWndProc));
        g_oWndProc = nullptr;
    }
    if (g_imguiInit) {
        ImGui_ImplDX11_Shutdown();
        ImGui_ImplWin32_Shutdown();
        ImGui::DestroyContext();
        g_imguiInit = false;
    }
    if (g_mainRTV) { g_mainRTV->Release(); g_mainRTV = nullptr; }
    if (g_context) { g_context->Release(); g_context = nullptr; }
    if (g_device)  { g_device->Release();  g_device = nullptr; }
    g_renderCleaned.store(true);
}

LRESULT CALLBACK hkWndProc(HWND hWnd, UINT msg, WPARAM wParam, LPARAM lParam) {
    if (msg == WM_KEYDOWN && !(lParam & 0x40000000)) {
        switch (wParam) {
            case VK_F3:  g_ctrl.TogglePlayPause(); return 0;
            case VK_F4:  g_ctrl.NextTrack(); return 0;
            case VK_F9:  g_ctrl.StepTranspose(1); return 0;
            case VK_F10: g_ctrl.StepTranspose(-1); return 0;
            case VK_F12: g_ctrl.Stop(); return 0;
            default: break;
        }
    }

    if (g_uiVisible.load() && g_imguiInit) {
        bool isMouse = (msg >= WM_MOUSEFIRST && msg <= WM_MOUSELAST) || msg == WM_SETCURSOR;
        bool isKey   = (msg >= WM_KEYFIRST && msg <= WM_KEYLAST) ||
                       msg == WM_SYSKEYDOWN || msg == WM_SYSKEYUP || msg == WM_CHAR;

        ImGuiIO& io = ImGui::GetIO();

        // Chi gui su kien ban phim vao ImGui khi dang go vao o InputText;
        // con lai cho toan bo phim di thang xuong game de danh dan & dieu khien binh thuong.
        if (isMouse || io.WantTextInput) {
            if (ImGui_ImplWin32_WndProcHandler(hWnd, msg, wParam, lParam)) {
                return 1;
            }
        }

        if (isMouse && io.WantCaptureMouse) {
            return 1;
        }
        if (isKey && io.WantTextInput) {
            return 1;
        }
    }

    return CallWindowProcW(g_oWndProc, hWnd, msg, wParam, lParam);
}

void SetupImGuiStyle() {
    ImGuiStyle& st = ImGui::GetStyle();
    st.WindowRounding = 10.0f;
    st.ChildRounding = 8.0f;
    st.FrameRounding = 6.0f;
    st.GrabRounding = 6.0f;
    st.TabRounding = 6.0f;
    st.WindowPadding = ImVec2(12, 10);
    st.ItemSpacing = ImVec2(8, 6);

    ImVec4* c = st.Colors;
    c[ImGuiCol_WindowBg]       = ImVec4(0.05f, 0.07f, 0.13f, 0.94f);
    c[ImGuiCol_ChildBg]        = ImVec4(0.07f, 0.10f, 0.17f, 0.95f);
    c[ImGuiCol_PopupBg]        = ImVec4(0.07f, 0.10f, 0.17f, 0.98f);
    c[ImGuiCol_FrameBg]        = ImVec4(0.11f, 0.15f, 0.25f, 1.00f);
    c[ImGuiCol_FrameBgHovered] = ImVec4(0.15f, 0.21f, 0.34f, 1.00f);
    c[ImGuiCol_Button]         = ImVec4(0.12f, 0.17f, 0.28f, 1.00f);
    c[ImGuiCol_ButtonHovered]  = ImVec4(0.02f, 0.52f, 0.78f, 1.00f);
    c[ImGuiCol_ButtonActive]   = ImVec4(0.22f, 0.74f, 0.97f, 1.00f);
    c[ImGuiCol_Header]         = ImVec4(0.12f, 0.22f, 0.38f, 1.00f);
    c[ImGuiCol_HeaderHovered]  = ImVec4(0.16f, 0.30f, 0.50f, 1.00f);
    c[ImGuiCol_Tab]            = ImVec4(0.10f, 0.14f, 0.24f, 1.00f);
    c[ImGuiCol_TabHovered]     = ImVec4(0.02f, 0.52f, 0.78f, 1.00f);
    c[ImGuiCol_TabActive]      = ImVec4(0.02f, 0.44f, 0.68f, 1.00f);
    c[ImGuiCol_SliderGrab]     = ImVec4(0.22f, 0.74f, 0.97f, 1.00f);
    c[ImGuiCol_Border]         = ImVec4(0.16f, 0.22f, 0.34f, 1.00f);
}

void InitImGui(IDXGISwapChain* pSwapChain) {
    if (FAILED(pSwapChain->GetDevice(__uuidof(ID3D11Device), reinterpret_cast<void**>(&g_device))) || !g_device) {
        return;
    }
    g_device->GetImmediateContext(&g_context);

    DXGI_SWAP_CHAIN_DESC sd{};
    pSwapChain->GetDesc(&sd);
    g_gameHwnd = sd.OutputWindow;
    CreateRenderTarget(pSwapChain);

    IMGUI_CHECKVERSION();
    ImGui::CreateContext();
    ImGuiIO& io = ImGui::GetIO();
    io.IniFilename = nullptr;
    // Khong bat ImGuiConfigFlags_NavEnableKeyboard de tranh ImGui chiem phim Space/Arrow/Enter cua game

    static std::vector<ImWchar> s_vnRanges;
    if (s_vnRanges.empty()) {
        ImFontGlyphRangesBuilder builder;
        builder.AddRanges(io.Fonts->GetGlyphRangesVietnamese());
        static const ImWchar extraRanges[] = {
            0x2010, 0x2027, // — – • …
            0x2190, 0x2199, // ↑ ↓
            0
        };
        builder.AddRanges(extraRanges);
        ImVector<ImWchar> tmp;
        builder.BuildRanges(&tmp);
        s_vnRanges.assign(tmp.begin(), tmp.end());
    }

    if (GetFileAttributesW(L"C:\\Windows\\Fonts\\segoeui.ttf") != INVALID_FILE_ATTRIBUTES) {
        io.Fonts->AddFontFromFileTTF(
            "C:\\Windows\\Fonts\\segoeui.ttf", 16.0f, nullptr, s_vnRanges.data());

        if (GetFileAttributesW(L"C:\\Windows\\Fonts\\seguisym.ttf") != INVALID_FILE_ATTRIBUTES) {
            static const ImWchar s_symRanges[] = {
                0x23E9, 0x23FA, // ⏮ ⏭ ⏸ ⏹
                0x25A0, 0x25FF, // ▶ ●
                0
            };
            ImFontConfig symCfg;
            symCfg.MergeMode = true;
            symCfg.PixelSnapH = true;
            io.Fonts->AddFontFromFileTTF(
                "C:\\Windows\\Fonts\\seguisym.ttf", 16.0f, &symCfg, s_symRanges);
        }
    }

    SetupImGuiStyle();
    ImGui_ImplWin32_Init(g_gameHwnd);
    ImGui_ImplDX11_Init(g_device, g_context);

    g_oWndProc = reinterpret_cast<WNDPROC>(
        SetWindowLongPtrW(g_gameHwnd, GWLP_WNDPROC, reinterpret_cast<LONG_PTR>(hkWndProc)));
    g_imguiInit = true;
}

HRESULT __stdcall hkPresent(IDXGISwapChain* pSwapChain, UINT SyncInterval, UINT Flags) {
    if (g_wantUnload.load()) {
        if (!g_renderCleaned.load()) {
            CleanupImGuiOnRenderThread();
        }
        return g_oPresent(pSwapChain, SyncInterval, Flags);
    }

    if (!g_imguiInit) {
        InitImGui(pSwapChain);
    }

    if (g_imguiInit) {
        PianoSnapshot snap = g_ctrl.GetSnapshot();
        bool show = g_ui.ShouldShow(snap);
        g_uiVisible.store(show);

        if (show) {
            if (!g_mainRTV) CreateRenderTarget(pSwapChain);
            if (g_mainRTV) {
                ImGui_ImplDX11_NewFrame();
                ImGui_ImplWin32_NewFrame();
                ImGui::NewFrame();

                bool unload_req = false;
                g_ui.Render(g_ctrl, snap, unload_req);
                if (unload_req) g_wantUnload.store(true);

                ImGui::Render();

                ID3D11RenderTargetView* prevRTV = nullptr;
                ID3D11DepthStencilView* prevDSV = nullptr;
                g_context->OMGetRenderTargets(1, &prevRTV, &prevDSV);

                g_context->OMSetRenderTargets(1, &g_mainRTV, nullptr);
                ImGui_ImplDX11_RenderDrawData(ImGui::GetDrawData());

                g_context->OMSetRenderTargets(1, &prevRTV, prevDSV);
                if (prevRTV) prevRTV->Release();
                if (prevDSV) prevDSV->Release();
            }
        }
    }

    return g_oPresent(pSwapChain, SyncInterval, Flags);
}

HRESULT __stdcall hkResizeBuffers(
    IDXGISwapChain* pSwapChain, UINT BufferCount, UINT Width, UINT Height,
    DXGI_FORMAT NewFormat, UINT SwapChainFlags) {
    if (g_mainRTV) {
        g_mainRTV->Release();
        g_mainRTV = nullptr;
    }
    return g_oResizeBuffers(pSwapChain, BufferCount, Width, Height, NewFormat, SwapChainFlags);
}

bool GetSwapChainVTable(void** outPresent, void** outResize) {
    WNDCLASSEXW wc{};
    wc.cbSize = sizeof(wc);
    wc.style = CS_CLASSDC;
    wc.lpfnWndProc = DefWindowProcW;
    wc.hInstance = GetModuleHandleW(nullptr);
    wc.lpszClassName = L"MW_Piano_DX11_Dummy";
    RegisterClassExW(&wc);

    HWND dummyHwnd = CreateWindowExW(
        0, wc.lpszClassName, L"", WS_OVERLAPPEDWINDOW,
        0, 0, 100, 100, nullptr, nullptr, wc.hInstance, nullptr);
    if (!dummyHwnd) {
        UnregisterClassW(wc.lpszClassName, wc.hInstance);
        return false;
    }

    DXGI_SWAP_CHAIN_DESC sd{};
    sd.BufferCount = 1;
    sd.BufferDesc.Format = DXGI_FORMAT_R8G8B8A8_UNORM;
    sd.BufferUsage = DXGI_USAGE_RENDER_TARGET_OUTPUT;
    sd.OutputWindow = dummyHwnd;
    sd.SampleDesc.Count = 1;
    sd.Windowed = TRUE;
    sd.SwapEffect = DXGI_SWAP_EFFECT_DISCARD;

    D3D_FEATURE_LEVEL flOut{};
    const D3D_FEATURE_LEVEL levels[] = { D3D_FEATURE_LEVEL_11_0, D3D_FEATURE_LEVEL_10_0 };

    IDXGISwapChain* pSC = nullptr;
    ID3D11Device* pDev = nullptr;
    ID3D11DeviceContext* pCtx = nullptr;

    HRESULT hr = D3D11CreateDeviceAndSwapChain(
        nullptr, D3D_DRIVER_TYPE_HARDWARE, nullptr, 0,
        levels, 2, D3D11_SDK_VERSION, &sd, &pSC, &pDev, &flOut, &pCtx);
    if (FAILED(hr)) {
        hr = D3D11CreateDeviceAndSwapChain(
            nullptr, D3D_DRIVER_TYPE_WARP, nullptr, 0,
            levels, 2, D3D11_SDK_VERSION, &sd, &pSC, &pDev, &flOut, &pCtx);
    }

    bool ok = false;
    if (SUCCEEDED(hr) && pSC) {
        void** vtbl = *reinterpret_cast<void***>(pSC);
        *outPresent = vtbl[8];
        *outResize  = vtbl[13];
        ok = true;
    }

    if (pCtx) pCtx->Release();
    if (pDev) pDev->Release();
    if (pSC)  pSC->Release();
    DestroyWindow(dummyHwnd);
    UnregisterClassW(wc.lpszClassName, wc.hInstance);
    return ok;
}

DWORD WINAPI MainThread(LPVOID) {
    if (!GetSwapChainVTable(&g_pPresentTarget, &g_pResizeTarget)) {
        FreeLibraryAndExitThread(g_hModule, 1);
        return 1;
    }

    if (MH_Initialize() != MH_OK) {
        FreeLibraryAndExitThread(g_hModule, 2);
        return 2;
    }

    g_ctrl.PrepareLuaCore(g_hModule);

    MH_CreateHook(g_pPresentTarget, reinterpret_cast<void*>(&hkPresent), reinterpret_cast<void**>(&g_oPresent));
    MH_CreateHook(g_pResizeTarget, reinterpret_cast<void*>(&hkResizeBuffers), reinterpret_cast<void**>(&g_oResizeBuffers));
    MH_EnableHook(MH_ALL_HOOKS);

    LuaCore::Instance().SetActive(true);
    g_ctrl.StartWorker();

    while (!g_wantUnload.load()) {
        Sleep(100);
    }

    for (int i = 0; i < 30 && !g_renderCleaned.load(); ++i) {
        Sleep(50);
    }

    g_ctrl.Shutdown();

    LuaCore::Instance().Deactivate();
    MH_DisableHook(MH_ALL_HOOKS);
    MH_Uninitialize();
    Sleep(150);
    FreeLibraryAndExitThread(g_hModule, 0);
    return 0;
}

} // namespace

BOOL APIENTRY DllMain(HMODULE hModule, DWORD reason, LPVOID) {
    if (reason == DLL_PROCESS_ATTACH) {
        g_hModule = hModule;
        DisableThreadLibraryCalls(hModule);
        HANDLE hThread = CreateThread(nullptr, 0, MainThread, nullptr, 0, nullptr);
        if (hThread) CloseHandle(hThread);
    }
    return TRUE;
}