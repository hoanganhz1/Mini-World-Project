import ctypes
import json
import os
import queue
import re
import shutil
import struct
import subprocess
import sys
import threading
import time
import tkinter as tk
from datetime import datetime
from tkinter import filedialog, messagebox, simpledialog, ttk

# ============================================================================
# CẤU HÌNH CỐT LÕI & HẰNG SỐ WIN32
# ============================================================================
APP_TITLE        = "MiniGameApp Lua Launcher v4"
TARGET_PROCESS   = "MiniGameApp.exe"
PIPE_PREFIX      = r"\\.\pipe\MiniGameLuaBridge_"
LOG_PIPE_PREFIX  = r"\\.\pipe\MiniGameLuaLog_"
MAX_SCRIPT_BYTES = 4 * 1024 * 1024  # 4 MiB

CMD_EXEC    = 1
CMD_PING    = 2
CMD_UNLOAD  = 3
CMD_STOP    = 4
CMD_EXEC_EX = 5

EXEC_FLAG_GUARD        = 1 << 0
EXEC_FLAG_TRACK_GLOBAL = 1 << 1

SPECIAL_ACTIVE_TAB    = "__ACTIVE_TAB__"
SPECIAL_CLEANUP_HOOKS = "__CLEANUP_HOOKS__"

IS_WIN = (sys.platform == "win32")

GENERIC_READ         = 0x80000000
GENERIC_WRITE        = 0x40000000
OPEN_EXISTING        = 3
INVALID_HANDLE_VALUE = ctypes.c_void_p(-1).value
ERROR_PIPE_BUSY      = 231

if IS_WIN:
    kernel32 = ctypes.windll.kernel32
    user32   = ctypes.windll.user32

    kernel32.CreateFileW.restype = ctypes.c_void_p
    kernel32.CreateFileW.argtypes = [
        ctypes.c_wchar_p, ctypes.c_uint32, ctypes.c_uint32,
        ctypes.c_void_p, ctypes.c_uint32, ctypes.c_uint32, ctypes.c_void_p,
    ]
    kernel32.WaitNamedPipeW.argtypes = [ctypes.c_wchar_p, ctypes.c_uint32]
    kernel32.WriteFile.argtypes = [
        ctypes.c_void_p, ctypes.c_void_p, ctypes.c_uint32,
        ctypes.POINTER(ctypes.c_uint32), ctypes.c_void_p,
    ]
    kernel32.ReadFile.argtypes = [
        ctypes.c_void_p, ctypes.c_void_p, ctypes.c_uint32,
        ctypes.POINTER(ctypes.c_uint32), ctypes.c_void_p,
    ]
    kernel32.CloseHandle.argtypes = [ctypes.c_void_p]

    user32.GetAsyncKeyState.argtypes = [ctypes.c_int]
    user32.GetAsyncKeyState.restype  = ctypes.c_short
    user32.GetForegroundWindow.restype = ctypes.c_void_p
    user32.GetWindowThreadProcessId.argtypes = [ctypes.c_void_p, ctypes.POINTER(ctypes.c_uint32)]
    user32.GetWindowThreadProcessId.restype  = ctypes.c_uint32
else:
    kernel32 = None
    user32   = None


# ============================================================================
# BẢNG MÀU DARK MODE (SLATE)
# ============================================================================
THEME = {
    "bg_app":       "#0b1120",
    "bg_surface":   "#0f172a",
    "bg_panel":     "#1e293b",
    "bg_card":      "#162032",
    "bg_hover":     "#334155",
    "bg_active":    "#2563eb",
    "bg_active_hv": "#1d4ed8",
    "bg_danger":    "#7f1d1d",
    "bg_danger_hv": "#991b1b",
    "bg_success":   "#14532d",
    "border":       "#334155",
    "fg_primary":   "#f1f5f9",
    "fg_secondary": "#94a3b8",
    "fg_muted":     "#64748b",
    "accent":       "#38bdf8",
    "green":        "#4ade80",
    "red":          "#f87171",
    "yellow":       "#facc15",
    "purple":       "#c084fc",
    "orange":       "#fb923c",
}

# ============================================================================
# TÔ MÀU CÚ PHÁP LUA & SCRIPT DỌN HOOK
# ============================================================================
LUA_KEYWORDS = (
    "and", "break", "do", "else", "elseif", "end", "false", "for",
    "function", "if", "in", "local", "nil", "not", "or", "repeat",
    "return", "then", "true", "until", "while",
)
LUA_BUILTINS = (
    "_G", "pairs", "ipairs", "next", "pcall", "xpcall", "tostring", "tonumber",
    "type", "print", "select", "table", "string", "math", "io", "os", "debug",
    "CurWorld", "CurMainPlayer", "ScriptSupportTask", "SSTASKID", "AccountManager",
    "DefMgr", "APIMgrList", "HURTTYPE", "PLAYERATTR",
)

RE_KEYWORD = re.compile(r"\b(" + "|".join(LUA_KEYWORDS) + r")\b")
RE_BUILTIN = re.compile(r"\b(" + "|".join(LUA_BUILTINS) + r")\b")
RE_NUMBER  = re.compile(r"\b(?:0x[0-9a-fA-F]+|\d+(?:\.\d+)?)\b")
RE_STRING  = re.compile(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'')
RE_COMMENT = re.compile(r"--\[\[[\s\S]*?\]\]|--[^\n]*")

CLEANUP_HOOKS_LUA = """
local cleaned = {}
if type(_G.__ORIG_ONCLICK_ANIM) == "function" then
    OnClickAnimation = _G.__ORIG_ONCLICK_ANIM
    _G.__ORIG_ONCLICK_ANIM = nil
    cleaned[#cleaned + 1] = "OnClickAnimation"
end
if _G.__LIGHTNING_MOUSE_LISTENER then
    pcall(function()
        Director:getInstance():getEventDispatcher():removeEventListener(_G.__LIGHTNING_MOUSE_LISTENER)
    end)
    _G.__LIGHTNING_MOUSE_LISTENER = nil
    cleaned[#cleaned + 1] = "MouseListener"
end
if type(_G.__LIVE_ORIG) == "table" then
    for k, fn in pairs(_G.__LIVE_ORIG) do
        if type(fn) == "function" then _G[k] = fn end
    end
    _G.__LIVE_ORIG = nil
    cleaned[#cleaned + 1] = "LiveGlobals"
end
if #cleaned == 0 then
    return "Khong co hook Lua tam nao can don dep."
end
return "Da khoi phuc: " .. table.concat(cleaned, ", ")
"""

# ============================================================================
# BẢNG ÁNH XẠ PHÍM ẢO WIN32 (VK_CODE)
# ============================================================================
MODIFIER_VKS = {
    "CTRL":  0x11,
    "ALT":   0x12,
    "SHIFT": 0x10,
}
MODIFIER_ORDER = ("CTRL", "ALT", "SHIFT")

VK_NAMES: dict[int, str] = {
    0x01: "MouseLeft",
    0x02: "MouseRight",
    0x04: "MouseMiddle",
    0x05: "Mouse4",
    0x06: "Mouse5",
    0x09: "Tab",
    0x14: "CapsLock",
    0x20: "Space",
    0x21: "PageUp",
    0x22: "PageDown",
    0x23: "End",
    0x24: "Home",
    0x25: "Left",
    0x26: "Up",
    0x27: "Right",
    0x28: "Down",
    0x2D: "Insert",
    0x2E: "Delete",
    0x6A: "Num*",
    0x6B: "Num+",
    0x6D: "Num-",
    0x6E: "Num.",
    0x6F: "Num/",
    0xBA: ";",
    0xBB: "=",
    0xBC: ",",
    0xBD: "-",
    0xBE: ".",
    0xBF: "/",
    0xC0: "`",
    0xDB: "[",
    0xDC: "\\",
    0xDD: "]",
    0xDE: "'",
}
for _i in range(10):
    VK_NAMES[0x30 + _i] = str(_i)
    VK_NAMES[0x60 + _i] = f"Num{_i}"
for _i in range(26):
    VK_NAMES[0x41 + _i] = chr(ord("A") + _i)
for _i in range(12):
    VK_NAMES[0x70 + _i] = f"F{_i + 1}"

SCAN_VKS = tuple(sorted(VK_NAMES.keys()))
# Bỏ qua 3 nút chuột chính khi polling trong hộp thoại ghi phím để tránh bấm nhầm vào nút UI
CAPTURE_SKIP_VKS = {0x01, 0x02, 0x04}
PRIMARY_MOUSE_VKS = {0x01, 0x02}


def format_hotkey_label(modifiers: list[str] | tuple[str, ...], vk: int) -> str:
    if not vk:
        return "Chưa gán"
    parts = [m.title() for m in MODIFIER_ORDER if m in modifiers]
    parts.append(VK_NAMES.get(vk, f"VK_{vk:02X}"))
    return "+".join(parts)


# ============================================================================
# TIỆN ÍCH ĐƯỜNG DẪN, SCRIPT & NAMED PIPE
# ============================================================================
def app_dir() -> str:
    if getattr(sys, "frozen", False):
        return os.path.dirname(sys.executable)
    return os.path.dirname(os.path.abspath(__file__))


def pipe_name_for_pid(pid: int) -> str:
    return f"{PIPE_PREFIX}{pid}"


def log_pipe_name_for_pid(pid: int) -> str:
    return f"{LOG_PIPE_PREFIX}{pid}"


def norm_path(path: str) -> str:
    return os.path.normcase(os.path.abspath(path)) if path else ""


def extract_script_desc(path: str) -> str:
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as f:
            first_comment = ""
            for _ in range(8):
                line = f.readline()
                if not line:
                    break
                s = line.strip()
                if not s:
                    continue
                m = re.match(r"^--\s*@desc\s*:?\s*(.+)$", s, re.IGNORECASE)
                if m:
                    return m.group(1).strip()
                if s.startswith("--") and not first_comment:
                    txt = s.lstrip("-").strip()
                    if txt and txt.lower() != os.path.basename(path).lower():
                        first_comment = txt
            return first_comment or "Chưa có mô tả (thêm '-- @desc ...' ở đầu file)"
    except OSError:
        return "Không đọc được tệp"


def _read_exact(handle, size: int) -> bytes:
    buf = bytearray()
    while len(buf) < size:
        chunk = ctypes.create_string_buffer(size - len(buf))
        read_n = ctypes.c_uint32(0)
        ok = kernel32.ReadFile(handle, chunk, size - len(buf), ctypes.byref(read_n), None)
        if not ok or read_n.value == 0:
            raise OSError("Mất kết nối Pipe khi đọc dữ liệu.")
        buf.extend(chunk.raw[: read_n.value])
    return bytes(buf)


def send_pipe_command(pid: int, cmd: int, payload: bytes = b"", wait_ms: int = 1500) -> tuple[int, str]:
    if not IS_WIN or kernel32 is None:
        raise ConnectionError("Chức năng Named Pipe chỉ hỗ trợ trên Windows.")
    if not pid:
        raise ConnectionError("Chưa chọn PID tiến trình game.")
    pname = pipe_name_for_pid(pid)
    handle = INVALID_HANDLE_VALUE

    for _ in range(3):
        handle = kernel32.CreateFileW(
            pname, GENERIC_READ | GENERIC_WRITE, 0, None, OPEN_EXISTING, 0, None
        )
        if handle != INVALID_HANDLE_VALUE:
            break
        err = ctypes.GetLastError()
        if err == ERROR_PIPE_BUSY:
            kernel32.WaitNamedPipeW(pname, wait_ms)
        else:
            raise ConnectionError(f"Không kết nối được LuaBridge của PID {pid} (chưa Attach/Inject).")

    if handle == INVALID_HANDLE_VALUE:
        raise ConnectionError("Pipe đang bận hoặc không khả dụng.")

    try:
        packet = struct.pack("<II", cmd, len(payload)) + payload
        written = ctypes.c_uint32(0)
        ok = kernel32.WriteFile(handle, packet, len(packet), ctypes.byref(written), None)
        if not ok or written.value != len(packet):
            raise OSError("Gửi dữ liệu qua Pipe thất bại.")

        header = _read_exact(handle, 8)
        status, msg_len = struct.unpack("<iI", header)
        msg = _read_exact(handle, msg_len).decode("utf-8", errors="replace") if msg_len else ""
        return status, msg
    finally:
        kernel32.CloseHandle(handle)


def send_exec_command(
    pid: int,
    lua_bytes: bytes,
    enable_guard: bool = True,
    track_globals: bool = True,
    guard_timeout_ms: int = 2500,
) -> tuple[int, str]:
    flags = 0
    if enable_guard:
        flags |= EXEC_FLAG_GUARD
    if track_globals:
        flags |= EXEC_FLAG_TRACK_GLOBAL
    ex_payload = struct.pack("<II", flags, max(200, min(30000, int(guard_timeout_ms)))) + lua_bytes
    code, msg = send_pipe_command(pid, CMD_EXEC_EX, ex_payload)
    if code == -99:  # Fallback cho DLL phiên bản cũ chưa có CMD_EXEC_EX
        return send_pipe_command(pid, CMD_EXEC, lua_bytes)
    return code, msg


class LogPipeManager:
    """Đọc log streaming thời gian thực từ \\\\.\\pipe\\MiniGameLuaLog_<PID>."""

    def __init__(self, on_log_line_fn):
        self._on_log_line = on_log_line_fn
        self._lock = threading.Lock()
        self._readers: dict[int, tuple[threading.Event, threading.Thread]] = {}

    def sync_pids(self, connected_pids: set[int]):
        if not IS_WIN or kernel32 is None:
            return
        with self._lock:
            for pid in list(self._readers.keys()):
                if pid not in connected_pids:
                    evt, _th = self._readers.pop(pid)
                    evt.set()
            for pid in connected_pids:
                existing = self._readers.get(pid)
                if existing and existing[1].is_alive():
                    continue
                evt = threading.Event()
                th = threading.Thread(target=self._reader_loop, args=(pid, evt), daemon=True)
                self._readers[pid] = (evt, th)
                th.start()

    def stop_pid(self, pid: int):
        with self._lock:
            item = self._readers.pop(pid, None)
            if item:
                item[0].set()

    def stop_all(self):
        with self._lock:
            for evt, _th in self._readers.values():
                evt.set()
            self._readers.clear()

    def _reader_loop(self, pid: int, stop_evt: threading.Event):
        pname = log_pipe_name_for_pid(pid)
        while not stop_evt.is_set():
            handle = kernel32.CreateFileW(
                pname, GENERIC_READ, 0, None, OPEN_EXISTING, 0, None
            )
            if handle == INVALID_HANDLE_VALUE:
                if stop_evt.wait(0.4):
                    break
                continue
            try:
                while not stop_evt.is_set():
                    hdr = _read_exact(handle, 4)
                    (msg_len,) = struct.unpack("<I", hdr)
                    if msg_len > MAX_SCRIPT_BYTES:
                        break
                    text = _read_exact(handle, msg_len).decode("utf-8", errors="replace") if msg_len else ""
                    if not stop_evt.is_set():
                        self._on_log_line(pid, text)
            except OSError:
                pass
            finally:
                kernel32.CloseHandle(handle)
            if stop_evt.wait(0.35):
                break


def get_foreground_pid() -> int:
    if not IS_WIN or user32 is None:
        return 0
    hwnd = user32.GetForegroundWindow()
    if not hwnd:
        return 0
    pid = ctypes.c_uint32(0)
    user32.GetWindowThreadProcessId(hwnd, ctypes.byref(pid))
    return int(pid.value)


def is_vk_down(vk: int) -> bool:
    if not IS_WIN or user32 is None or not vk:
        return False
    return bool(user32.GetAsyncKeyState(vk) & 0x8000)


# ============================================================================
# LƯU TRỮ CẤU HÌNH (launcher_config.json)
# ============================================================================
DEFAULT_CONFIG = {
    "settings": {
        "auto_attach": False,
        "auto_attach_all": True,
        "unload_on_exit": True,
        "block_infinite_loop": True,
        "guard_timeout_ms": 2500,
        "track_stop_globals": True,
        "game_exe_path": "",
        "game_launch_args": "parenthwnd=0",
        "hotkey_master_enabled": True,
        "hotkey_default_scope": "game",
        "hotkey_poll_ms": 20,
        "hotkey_default_cooldown_ms": 250,
        "hotkey_prefer_tab_buffer": True,
        "editor_font_size": 11,
        "restore_session": True,
        "auto_save_on_run": False,
        "log_max_lines": 1000,
    },
    "ui": {
        "geometry": "1160x720",
        "log_collapsed": False,
        "sash_ratio": 0.70,
    },
    "session": {
        "open_files": [],
        "active_file": "",
        "recent_files": [],
        "pinned_scripts": [],
    },
    "hotkeys": [],
}


class ConfigStore:
    def __init__(self, path: str):
        self.path = path
        self.data = self._clone_default()
        self.load()

    @staticmethod
    def _clone_default() -> dict:
        return json.loads(json.dumps(DEFAULT_CONFIG))

    def load(self):
        if not os.path.exists(self.path):
            return
        try:
            with open(self.path, "r", encoding="utf-8") as f:
                raw = json.load(f)
            if not isinstance(raw, dict):
                return
            for section in ("settings", "ui", "session"):
                if isinstance(raw.get(section), dict):
                    self.data[section].update(raw[section])
            if isinstance(raw.get("hotkeys"), list):
                cleaned = []
                for item in raw["hotkeys"]:
                    if isinstance(item, dict) and item.get("id"):
                        cleaned.append({
                            "id": str(item["id"]),
                            "enabled": bool(item.get("enabled", True)),
                            "script_path": str(item.get("script_path", "")),
                            "modifiers": [m for m in item.get("modifiers", []) if m in MODIFIER_VKS],
                            "vk": int(item.get("vk", 0)),
                            "mode": item.get("mode", "run") if item.get("mode") in ("run", "toggle") else "run",
                            "off_script_path": str(item.get("off_script_path", SPECIAL_CLEANUP_HOOKS)),
                            "scope": item.get("scope", "game") if item.get("scope") in ("game", "global") else "game",
                            "cooldown_ms": max(50, int(item.get("cooldown_ms", 250))),
                        })
                self.data["hotkeys"] = cleaned
        except Exception:
            pass

    def save(self):
        tmp = self.path + ".tmp"
        try:
            with open(tmp, "w", encoding="utf-8") as f:
                json.dump(self.data, f, ensure_ascii=False, indent=2)
            os.replace(tmp, self.path)
        except OSError:
            pass

    def get_setting(self, key: str, default=None):
        return self.data["settings"].get(key, default)

    def set_setting(self, key: str, value):
        self.data["settings"][key] = value
        self.save()


# ============================================================================
# BỘ LẮNG NGHE PHÍM TOÀN CỤC WIN32 (GetAsyncKeyState)
# ============================================================================
class HotkeyEngine:
    def __init__(self, get_config_fn, get_target_pids_fn, on_trigger_fn, on_live_keys_fn=None):
        self._get_config = get_config_fn
        self._get_target_pids = get_target_pids_fn
        self._on_trigger = on_trigger_fn
        self._on_live_keys = on_live_keys_fn

        self._stop_event = threading.Event()
        self._paused = False
        self._live_monitor_active = False
        self._prev_down: dict[int, bool] = {}
        self._last_fire: dict[str, float] = {}
        self._last_live_text = ""
        self._thread: threading.Thread | None = None

    def start(self):
        if self._thread and self._thread.is_alive():
            return
        self._stop_event.clear()
        self._thread = threading.Thread(target=self._run, daemon=True)
        self._thread.start()

    def stop(self):
        self._stop_event.set()

    def set_paused(self, paused: bool):
        self._paused = paused
        if paused:
            self._prev_down.clear()
        elif IS_WIN:
            # Ghi nhận sẵn các phím/nút chuột đang giữ lúc đóng hộp thoại để tránh kích hoạt nhầm ngay lập tức
            self._prev_down = {vk: is_vk_down(vk) for vk in SCAN_VKS}

    def set_live_monitor(self, active: bool):
        self._live_monitor_active = active

    def _run(self):
        while not self._stop_event.is_set():
            cfg = self._get_config()
            poll_ms = max(10, min(100, int(cfg["settings"].get("hotkey_poll_ms", 20))))

            if not IS_WIN or self._paused:
                self._stop_event.wait(poll_ms / 1000.0)
                continue

            master_on = bool(cfg["settings"].get("hotkey_master_enabled", True))
            hotkeys = cfg.get("hotkeys", [])

            cur_mods = {m for m, mvk in MODIFIER_VKS.items() if is_vk_down(mvk)}

            # Cập nhật Live Input Monitor khi người dùng đang mở tab Phím tắt
            if self._live_monitor_active and self._on_live_keys:
                pressed_names = [m.title() for m in MODIFIER_ORDER if m in cur_mods]
                for vk in SCAN_VKS:
                    if is_vk_down(vk):
                        pressed_names.append(VK_NAMES[vk])
                live_txt = "+".join(pressed_names) if pressed_names else "Chưa nhấn phím"
                if live_txt != self._last_live_text:
                    self._last_live_text = live_txt
                    self._on_live_keys(live_txt)

            if not master_on or not hotkeys:
                self._prev_down.clear()
                self._stop_event.wait(poll_ms / 1000.0)
                continue

            watched_vks = {hk["vk"] for hk in hotkeys if hk.get("enabled") and hk.get("vk")}
            now = time.monotonic()
            fg_pid = None  # Tính lười khi thực sự có phím cạnh lên

            for vk in watched_vks:
                down = is_vk_down(vk)
                was_down = self._prev_down.get(vk, False)
                self._prev_down[vk] = down

                if down and not was_down:
                    for hk in hotkeys:
                        if not hk.get("enabled") or hk.get("vk") != vk:
                            continue
                        req_mods = set(hk.get("modifiers", []))
                        if cur_mods != req_mods:
                            continue

                        hk_id = hk["id"]
                        cd = max(50, int(hk.get("cooldown_ms", 250))) / 1000.0
                        if now - self._last_fire.get(hk_id, 0.0) < cd:
                            continue

                        scope = hk.get("scope", "game")
                        if scope == "game":
                            if fg_pid is None:
                                fg_pid = get_foreground_pid()
                            target_pids = self._get_target_pids()
                            if not target_pids or fg_pid not in target_pids:
                                continue

                        self._last_fire[hk_id] = now
                        self._on_trigger(dict(hk))

            # Xóa trạng thái cũ của VK không còn theo dõi
            for old_vk in list(self._prev_down.keys()):
                if old_vk not in watched_vks:
                    del self._prev_down[old_vk]

            self._stop_event.wait(poll_ms / 1000.0)


# ============================================================================
# ÁP DỤNG THEME DARK MODE CHO TTK
# ============================================================================
def apply_dark_theme(root: tk.Tk):
    root.configure(bg=THEME["bg_app"])
    style = ttk.Style(root)
    try:
        style.theme_use("clam")
    except tk.TclError:
        pass

    style.configure(".", background=THEME["bg_surface"], foreground=THEME["fg_primary"], font=("Segoe UI", 9))
    style.configure("TFrame", background=THEME["bg_surface"])
    style.configure("App.TFrame", background=THEME["bg_app"])
    style.configure("Panel.TFrame", background=THEME["bg_panel"])
    style.configure("Card.TFrame", background=THEME["bg_card"])

    style.configure("TLabel", background=THEME["bg_surface"], foreground=THEME["fg_primary"])
    style.configure("Panel.TLabel", background=THEME["bg_panel"], foreground=THEME["fg_primary"])
    style.configure("Card.TLabel", background=THEME["bg_card"], foreground=THEME["fg_primary"])
    style.configure("Muted.TLabel", background=THEME["bg_surface"], foreground=THEME["fg_secondary"])

    style.configure(
        "TButton",
        background=THEME["bg_panel"],
        foreground=THEME["fg_primary"],
        bordercolor=THEME["border"],
        lightcolor=THEME["bg_panel"],
        darkcolor=THEME["bg_panel"],
        focuscolor=THEME["bg_panel"],
        padding=(8, 4),
        relief="flat",
    )
    style.map(
        "TButton",
        background=[("active", THEME["bg_hover"]), ("disabled", THEME["bg_app"])],
        foreground=[("disabled", THEME["fg_muted"])],
    )

    style.configure(
        "Accent.TButton",
        background=THEME["bg_active"],
        foreground="#ffffff",
        bordercolor=THEME["bg_active"],
        lightcolor=THEME["bg_active"],
        darkcolor=THEME["bg_active"],
        padding=(10, 4),
    )
    style.map(
        "Accent.TButton",
        background=[("active", THEME["bg_active_hv"]), ("disabled", THEME["bg_hover"])],
    )

    style.configure(
        "Danger.TButton",
        background=THEME["bg_danger"],
        foreground="#fecaca",
        bordercolor=THEME["bg_danger"],
        lightcolor=THEME["bg_danger"],
        darkcolor=THEME["bg_danger"],
        padding=(8, 4),
    )
    style.map("Danger.TButton", background=[("active", THEME["bg_danger_hv"])])

    style.configure(
        "TEntry",
        fieldbackground=THEME["bg_app"],
        foreground=THEME["fg_primary"],
        insertcolor=THEME["fg_primary"],
        bordercolor=THEME["border"],
        lightcolor=THEME["border"],
        darkcolor=THEME["border"],
        padding=(6, 4),
    )
    style.configure(
        "TCombobox",
        fieldbackground=THEME["bg_app"],
        background=THEME["bg_panel"],
        foreground=THEME["fg_primary"],
        arrowcolor=THEME["fg_secondary"],
        bordercolor=THEME["border"],
        lightcolor=THEME["border"],
        darkcolor=THEME["border"],
        padding=(6, 3),
    )
    style.map(
        "TCombobox",
        fieldbackground=[("readonly", THEME["bg_app"])],
        foreground=[("readonly", THEME["fg_primary"])],
        selectbackground=[("readonly", THEME["bg_active"])],
        selectforeground=[("readonly", "#ffffff")],
    )

    style.configure(
        "TCheckbutton",
        background=THEME["bg_card"],
        foreground=THEME["fg_primary"],
        indicatorbackground=THEME["bg_app"],
        indicatorcolor=THEME["bg_app"],
    )
    style.map(
        "TCheckbutton",
        background=[("active", THEME["bg_card"])],
        indicatorcolor=[("selected", THEME["accent"])],
    )

    style.configure(
        "Vertical.TScrollbar",
        background=THEME["bg_panel"],
        troughcolor=THEME["bg_app"],
        bordercolor=THEME["bg_app"],
        arrowcolor=THEME["fg_secondary"],
        relief="flat",
    )
    style.configure(
        "Horizontal.TScrollbar",
        background=THEME["bg_panel"],
        troughcolor=THEME["bg_app"],
        bordercolor=THEME["bg_app"],
        arrowcolor=THEME["fg_secondary"],
        relief="flat",
    )
    style.map("Vertical.TScrollbar", background=[("active", THEME["bg_hover"])])
    style.map("Horizontal.TScrollbar", background=[("active", THEME["bg_hover"])])

    # Dropdown listbox colors cho Combobox
    root.option_add("*TCombobox*Listbox.background", THEME["bg_panel"])
    root.option_add("*TCombobox*Listbox.foreground", THEME["fg_primary"])
    root.option_add("*TCombobox*Listbox.selectBackground", THEME["bg_active"])
    root.option_add("*TCombobox*Listbox.selectForeground", "#ffffff")


# ============================================================================
# HỘP THOẠI GHI PHÍM & CHUỘT (KEY CAPTURE DIALOG)
# ============================================================================
class KeyCaptureDialog(tk.Toplevel):
    def __init__(self, parent, current_label: str = ""):
        super().__init__(parent)
        self.title("Ghi nhận phím / chuột")
        self.configure(bg=THEME["bg_panel"])
        self.resizable(False, False)
        self.transient(parent)
        self.grab_set()

        self.result: tuple[list[str], int] | None = None
        self._cancelled = False
        self._cleared = False
        self._poll_job = None
        self._initial_down: set[int] = set()
        self._current_label = current_label
        self._toggled_mods: set[str] = set()
        self._mod_btns: dict[str, tk.Button] = {}

        w, h = 420, 286
        px = parent.winfo_rootx() + (parent.winfo_width() - w) // 2
        py = parent.winfo_rooty() + (parent.winfo_height() - h) // 2
        self.geometry(f"{w}x{h}+{max(40, px)}+{max(40, py)}")

        wrap = tk.Frame(self, bg=THEME["bg_panel"], padx=18, pady=16)
        wrap.pack(fill=tk.BOTH, expand=True)

        tk.Label(
            wrap, text="Nhấn phím bất kỳ hoặc chọn nút chuột bên dưới",
            bg=THEME["bg_panel"], fg=THEME["fg_primary"], font=("Segoe UI", 10, "bold")
        ).pack(pady=(0, 8))

        self.lbl_preview = tk.Label(
            wrap, text=current_label or "Đang chờ phím...",
            bg=THEME["bg_app"], fg=THEME["accent"], font=("Consolas", 14, "bold"),
            padx=16, pady=10, relief="flat",
            highlightbackground=THEME["accent"], highlightthickness=1
        )
        self.lbl_preview.pack(fill=tk.X, pady=(0, 8))

        tk.Label(
            wrap,
            text=(
                "Hỗ trợ: F1–F12, A–Z, 0–9, Numpad, Mouse4/5, Chuột Trái/Phải/Giữa\n"
                "Giữ hoặc bật Ctrl / Alt / Shift rồi bấm nút chuột để gán tổ hợp"
            ),
            bg=THEME["bg_panel"], fg=THEME["fg_secondary"], font=("Segoe UI", 8), justify=tk.CENTER
        ).pack(pady=(0, 8))

        # Hàng chọn nhanh phím bổ trợ cho thao tác gán chuột
        mod_row = tk.Frame(wrap, bg=THEME["bg_panel"])
        mod_row.pack(fill=tk.X, pady=(0, 6))
        tk.Label(
            mod_row, text="Tổ hợp kèm:", bg=THEME["bg_panel"], fg=THEME["fg_secondary"],
            font=("Segoe UI", 8), padx=4
        ).pack(side=tk.LEFT)
        for mod in MODIFIER_ORDER:
            btn = tk.Button(
                mod_row, text=mod.title(), command=lambda m=mod: self._toggle_mod(m),
                bg=THEME["bg_app"], fg=THEME["fg_secondary"],
                activebackground=THEME["bg_hover"], activeforeground=THEME["fg_primary"],
                relief="flat", padx=12, pady=3, font=("Consolas", 8, "bold"), cursor="hand2"
            )
            btn.pack(side=tk.LEFT, padx=3)
            self._mod_btns[mod] = btn

        # Hàng chọn chuột trái / phải / giữa
        mouse_row = tk.Frame(wrap, bg=THEME["bg_panel"])
        mouse_row.pack(fill=tk.X, pady=(0, 12))
        for m_label, m_vk in (("Chuột Trái", 0x01), ("Chuột Phải", 0x02), ("Chuột Giữa", 0x04)):
            tk.Button(
                mouse_row, text=m_label, command=lambda v=m_vk: self._pick_mouse(v),
                bg=THEME["bg_card"], fg=THEME["accent"],
                activebackground=THEME["bg_active"], activeforeground="#ffffff",
                relief="flat", padx=8, pady=5, font=("Segoe UI", 9, "bold"), cursor="hand2"
            ).pack(side=tk.LEFT, expand=True, fill=tk.X, padx=2)

        btns = tk.Frame(wrap, bg=THEME["bg_panel"])
        btns.pack(fill=tk.X)
        tk.Button(
            btns, text="Xóa phím gán", command=self._on_clear,
            bg=THEME["bg_danger"], fg="#fecaca", activebackground=THEME["bg_danger_hv"],
            relief="flat", padx=10, pady=4, cursor="hand2"
        ).pack(side=tk.LEFT)
        tk.Button(
            btns, text="Hủy (Esc)", command=self._on_cancel,
            bg=THEME["bg_hover"], fg=THEME["fg_primary"], activebackground=THEME["bg_app"],
            relief="flat", padx=12, pady=4, cursor="hand2"
        ).pack(side=tk.RIGHT)

        self.bind("<Escape>", lambda _e: self._on_cancel())
        self.protocol("WM_DELETE_WINDOW", self._on_cancel)

        if IS_WIN:
            self._initial_down = {
                vk for vk in SCAN_VKS if vk not in CAPTURE_SKIP_VKS and is_vk_down(vk)
            }
            self._poll_job = self.after(30, self._poll_win32)
        else:
            self.bind("<KeyPress>", self._on_tk_key)

        self.focus_force()

    def _finish(self, mods: list[str], vk: int):
        if self._poll_job:
            self.after_cancel(self._poll_job)
            self._poll_job = None
        ordered_mods = [m for m in MODIFIER_ORDER if m in mods]
        self.result = (ordered_mods, vk)
        self.destroy()

    def _toggle_mod(self, mod: str):
        if mod in self._toggled_mods:
            self._toggled_mods.remove(mod)
        else:
            self._toggled_mods.add(mod)
        self._update_mod_buttons()
        self._refresh_preview()

    def _update_mod_buttons(self):
        for mod, btn in self._mod_btns.items():
            active = mod in self._toggled_mods
            btn.configure(
                bg=THEME["bg_active"] if active else THEME["bg_app"],
                fg="#ffffff" if active else THEME["fg_secondary"],
            )

    def _collect_active_mods(self, live_mods: list[str] | None = None) -> list[str]:
        held = live_mods if live_mods is not None else (
            [m for m in MODIFIER_ORDER if is_vk_down(MODIFIER_VKS[m])] if IS_WIN else []
        )
        combined = set(held) | self._toggled_mods
        return [m for m in MODIFIER_ORDER if m in combined]

    def _refresh_preview(self, live_mods: list[str] | None = None):
        mods = self._collect_active_mods(live_mods)
        if mods:
            self.lbl_preview.configure(text="+".join(m.title() for m in mods) + "+...")
        else:
            self.lbl_preview.configure(text=self._current_label or "Đang chờ phím...")

    def _pick_mouse(self, vk: int):
        mods = self._collect_active_mods()
        self._finish(mods, vk)

    def _poll_win32(self):
        if self._cancelled or self.result is not None:
            return
        if is_vk_down(0x1B):  # VK_ESCAPE
            self._on_cancel()
            return

        live_mods = [m for m in MODIFIER_ORDER if is_vk_down(MODIFIER_VKS[m])]
        for vk in SCAN_VKS:
            if vk in CAPTURE_SKIP_VKS:
                continue
            down = is_vk_down(vk)
            if down and vk not in self._initial_down:
                self._finish(self._collect_active_mods(live_mods), vk)
                return
            if not down and vk in self._initial_down:
                self._initial_down.discard(vk)

        self._refresh_preview(live_mods)
        self._poll_job = self.after(20, self._poll_win32)

    def _on_tk_key(self, event):
        if event.keysym == "Escape":
            self._on_cancel()
            return
        mods = list(self._toggled_mods)
        if event.state & 0x4:
            mods.append("CTRL")
        if event.state & 0x20000 or event.state & 0x8:
            mods.append("ALT")
        if event.state & 0x1:
            mods.append("SHIFT")
        ks = event.keysym.upper()
        for vk, name in VK_NAMES.items():
            if vk in CAPTURE_SKIP_VKS:
                continue
            if name.upper() == ks:
                self._finish(mods, vk)
                return

    def _on_clear(self):
        self._cleared = True
        self._finish([], 0)

    def _on_cancel(self):
        self._cancelled = True
        if self._poll_job:
            self.after_cancel(self._poll_job)
            self._poll_job = None
        self.destroy()


# ============================================================================
# HỘP MỞ NHANH SCRIPT (Ctrl+P QUICK OPEN)
# ============================================================================
class QuickOpenDialog(tk.Toplevel):
    """Hộp mở nhanh (Ctrl+P). Không dùng grab_set để tránh khóa cả ứng dụng."""

    def __init__(self, parent, items: list[dict], on_open_fn, on_run_fn):
        super().__init__(parent)
        self._parent = parent
        self.withdraw()
        self.overrideredirect(True)
        self.configure(bg=THEME["border"], padx=1, pady=1)
        self.transient(parent)

        self.all_items = items
        self.filtered: list[dict] = []
        self.on_open = on_open_fn
        self.on_run = on_run_fn

        w, h = 540, 360
        px = parent.winfo_rootx() + (parent.winfo_width() - w) // 2
        py = parent.winfo_rooty() + 72
        self.geometry(f"{w}x{h}+{max(40, px)}+{max(40, py)}")

        outer = tk.Frame(self, bg=THEME["bg_panel"], padx=10, pady=10)
        outer.pack(fill=tk.BOTH, expand=True)

        top = tk.Frame(outer, bg=THEME["bg_app"], highlightbackground=THEME["accent"], highlightthickness=1)
        top.pack(fill=tk.X, pady=(0, 8))
        tk.Label(top, text="🔍", bg=THEME["bg_app"], fg=THEME["accent"], padx=8).pack(side=tk.LEFT)
        self.var_q = tk.StringVar()
        self.entry = tk.Entry(
            top, textvariable=self.var_q, bg=THEME["bg_app"], fg=THEME["fg_primary"],
            insertbackground=THEME["fg_primary"], relief="flat", font=("Segoe UI", 11)
        )
        self.entry.pack(side=tk.LEFT, fill=tk.X, expand=True, ipady=6, padx=(0, 8))

        self.listbox = tk.Listbox(
            outer, bg=THEME["bg_surface"], fg=THEME["fg_primary"],
            selectbackground=THEME["bg_active"], selectforeground="#ffffff",
            relief="flat", highlightthickness=0, activestyle="none", font=("Consolas", 10)
        )
        self.listbox.pack(fill=tk.BOTH, expand=True)
        tk.Label(
            outer, text="Enter: Mở vào tab   •   Shift+Enter: Chạy ngay   •   ↑/↓: Chọn   •   Esc: Đóng",
            bg=THEME["bg_panel"], fg=THEME["fg_secondary"], font=("Segoe UI", 8), pady=6
        ).pack(fill=tk.X)

        self.var_q.trace_add("write", lambda *_: self._refresh())
        for widget in (self.entry, self.listbox):
            widget.bind("<Escape>", lambda _e: self.close())
        self.entry.bind("<Down>", lambda _e: self._move(1))
        self.entry.bind("<Up>", lambda _e: self._move(-1))
        self.entry.bind("<Return>", lambda _e: self._confirm(self.on_open))
        self.entry.bind("<Shift-Return>", lambda _e: self._confirm(self.on_run))
        self.listbox.bind("<Double-Button-1>", lambda _e: self._confirm(self.on_open))

        self._refresh()
        self.deiconify()
        self.lift()
        self.after(10, self._take_focus)

    def _take_focus(self):
        try:
            self.focus_force()
            self.entry.focus_force()
        except tk.TclError:
            return
        # Chỉ bắt FocusOut sau khi đã thực sự có focus
        self.bind("<FocusOut>", lambda _e: self.after(120, self._check_focus))

    def _check_focus(self):
        try:
            if not self.winfo_exists():
                return
            f = self.focus_displayof()
            if f is None or str(f.winfo_toplevel()) != str(self):
                self.close()
        except tk.TclError:
            pass

    def close(self):
        try:
            self.destroy()
        except tk.TclError:
            pass

    def _refresh(self):
        q = self.var_q.get().strip().lower()
        self.filtered = [
            it for it in self.all_items
            if not q or q in f"{it['name']} {it.get('desc', '')} {it.get('hotkey', '')}".lower()
        ]
        self.listbox.delete(0, tk.END)
        for it in self.filtered:
            hk = f"  [{it['hotkey']}]" if it.get("hotkey") else ""
            pin = "★ " if it.get("pinned") else "  "
            desc = it.get("desc", "")
            if len(desc) > 36:
                desc = desc[:33] + "..."
            self.listbox.insert(tk.END, f"{pin}{it['name']:<24}{hk:<12}  {desc}")
        if self.filtered:
            self.listbox.selection_set(0)
            self.listbox.activate(0)

    def _move(self, step: int):
        n = len(self.filtered)
        if n:
            sel = self.listbox.curselection()
            idx = (sel[0] + step) % n if sel else 0
            self.listbox.selection_clear(0, tk.END)
            self.listbox.selection_set(idx)
            self.listbox.see(idx)
        return "break"

    def _confirm(self, callback):
        sel = self.listbox.curselection()
        item = self.filtered[sel[0]] if sel else (self.filtered[0] if self.filtered else None)
        parent = self._parent
        self.close()
        if item:
            parent.after(20, lambda: callback(item["path"]))
        return "break"


# ============================================================================
# TRÌNH SOẠN THẢO LUA (SỐ DÒNG, TÔ MÀU, TÌM/THAY THẾ, TRẠNG THÁI CHƯA LƯU)
# ============================================================================
class LuaEditorPane(tk.Frame):
    def __init__(
        self,
        master,
        file_path: str | None = None,
        title: str = "Script 1",
        initial_code: str = "",
        font_size: int = 11,
        on_dirty_change=None,
        on_cursor_change=None,
        on_font_zoom=None,
    ):
        super().__init__(master, bg=THEME["bg_surface"])
        self.file_path = file_path
        self.title = title
        self.saved_content = initial_code
        self.is_dirty = False
        self.font_size = font_size
        self._on_dirty_change = on_dirty_change
        self._on_cursor_change = on_cursor_change
        self._on_font_zoom = on_font_zoom
        self._hl_job = None
        self.use_regex = False

        self.rowconfigure(1, weight=1)
        self.columnconfigure(1, weight=1)

        # Thanh Tìm & Thay thế nội tuyến (ẩn mặc định)
        self.find_bar = tk.Frame(
            self, bg=THEME["bg_panel"], padx=8, pady=5,
            highlightbackground=THEME["border"], highlightthickness=1
        )
        self._build_find_bar()

        self.line_canvas = tk.Canvas(
            self, width=48, bg=THEME["bg_app"], highlightthickness=0, bd=0
        )
        self.line_canvas.grid(row=1, column=0, sticky="ns")

        self.text = tk.Text(
            self, wrap=tk.NONE, font=("Consolas", self.font_size), undo=True,
            bg=THEME["bg_surface"], fg=THEME["fg_primary"], insertbackground="#f8fafc",
            selectbackground="#1d4ed8", selectforeground="#ffffff",
            relief=tk.FLAT, padx=8, pady=6, tabs=("32",), maxundo=-1, autoseparators=True
        )
        self.text.grid(row=1, column=1, sticky="nsew")

        self.vbar = ttk.Scrollbar(self, orient=tk.VERTICAL, command=self._on_vscroll)
        self.vbar.grid(row=1, column=2, sticky="ns")
        self.hbar = ttk.Scrollbar(self, orient=tk.HORIZONTAL, command=self.text.xview)
        self.hbar.grid(row=2, column=1, sticky="ew")

        self.text.configure(yscrollcommand=self._on_text_yscroll, xscrollcommand=self.hbar.set)

        self.text.tag_configure("kw",        foreground=THEME["purple"])
        self.text.tag_configure("builtin",   foreground=THEME["accent"])
        self.text.tag_configure("num",       foreground=THEME["orange"])
        self.text.tag_configure("str",       foreground=THEME["green"])
        self.text.tag_configure("comment",   foreground=THEME["fg_muted"])
        self.text.tag_configure("find_hit",  background="#854d0e", foreground="#fef08a")
        self.text.tag_configure("find_cur",  background="#eab308", foreground="#0f172a")

        if initial_code:
            self.text.insert("1.0", initial_code)
            self.text.edit_reset()

        for ev in ("<KeyRelease>", "<MouseWheel>", "<ButtonRelease-1>", "<Configure>"):
            self.text.bind(ev, self._on_change)
        self.text.bind("<Control-MouseWheel>", self._on_ctrl_wheel)
        self.text.bind("<Button-3>", self._show_context_menu)
        self.text.bind("<Tab>", self._on_tab_key)
        self.text.bind("<Shift-Tab>", self._on_shift_tab)
        self.text.bind("<ISO_Left_Tab>", self._on_shift_tab)
        self.text.bind("<Return>", self._on_return_key)

        self.after(20, self.redraw_line_numbers)
        self.after(30, self.highlight_syntax)

    def _build_find_bar(self):
        self.var_find = tk.StringVar()
        self.var_replace = tk.StringVar()

        row1 = tk.Frame(self.find_bar, bg=THEME["bg_panel"])
        row1.pack(fill=tk.X)
        tk.Label(row1, text="Tìm:", bg=THEME["bg_panel"], fg=THEME["fg_secondary"], width=7, anchor="w").pack(side=tk.LEFT)
        self.ent_find = tk.Entry(
            row1, textvariable=self.var_find, width=26,
            bg=THEME["bg_app"], fg=THEME["fg_primary"], insertbackground=THEME["fg_primary"], relief="flat"
        )
        self.ent_find.pack(side=tk.LEFT, ipady=3, padx=(0, 6))
        self.ent_find.bind("<Return>", lambda _e: self.find_next())
        self.ent_find.bind("<Escape>", lambda _e: self.hide_find_bar())
        self.var_find.trace_add("write", lambda *_: self._highlight_find_matches())

        self.btn_regex = tk.Button(
            row1, text=".*", command=self._toggle_regex_search,
            bg=THEME["bg_card"], fg=THEME["fg_secondary"],
            activebackground=THEME["bg_hover"], relief="flat", padx=7, pady=1,
            font=("Consolas", 9, "bold"), cursor="hand2"
        )
        self.btn_regex.pack(side=tk.LEFT, padx=(0, 4))

        tk.Button(
            row1, text="Tiếp", command=self.find_next, bg=THEME["bg_hover"], fg=THEME["fg_primary"],
            relief="flat", padx=8, pady=1, cursor="hand2"
        ).pack(side=tk.LEFT, padx=(0, 4))
        tk.Button(
            row1, text="Trước", command=self.find_prev, bg=THEME["bg_hover"], fg=THEME["fg_primary"],
            relief="flat", padx=8, pady=1, cursor="hand2"
        ).pack(side=tk.LEFT, padx=(0, 6))
        self.lbl_find_count = tk.Label(row1, text="", bg=THEME["bg_panel"], fg=THEME["fg_secondary"], font=("Segoe UI", 8))
        self.lbl_find_count.pack(side=tk.LEFT, padx=(0, 8))
        tk.Button(
            row1, text="✕", command=self.hide_find_bar, bg=THEME["bg_panel"], fg=THEME["fg_secondary"],
            activebackground=THEME["bg_hover"], relief="flat", padx=6, cursor="hand2"
        ).pack(side=tk.RIGHT)

        self.replace_row = tk.Frame(self.find_bar, bg=THEME["bg_panel"])
        tk.Label(self.replace_row, text="Thay:", bg=THEME["bg_panel"], fg=THEME["fg_secondary"], width=7, anchor="w").pack(side=tk.LEFT)
        self.ent_replace = tk.Entry(
            self.replace_row, textvariable=self.var_replace, width=26,
            bg=THEME["bg_app"], fg=THEME["fg_primary"], insertbackground=THEME["fg_primary"], relief="flat"
        )
        self.ent_replace.pack(side=tk.LEFT, ipady=3, padx=(0, 6))
        self.ent_replace.bind("<Escape>", lambda _e: self.hide_find_bar())
        tk.Button(
            self.replace_row, text="Thay 1", command=self.replace_one, bg=THEME["bg_hover"], fg=THEME["fg_primary"],
            relief="flat", padx=8, pady=1, cursor="hand2"
        ).pack(side=tk.LEFT, padx=(0, 4))
        tk.Button(
            self.replace_row, text="Thay tất cả", command=self.replace_all, bg=THEME["bg_active"], fg="#ffffff",
            relief="flat", padx=8, pady=1, cursor="hand2"
        ).pack(side=tk.LEFT)

    def show_find_bar(self, with_replace: bool = False):
        self.find_bar.grid(row=0, column=0, columnspan=3, sticky="ew")
        if with_replace:
            self.replace_row.pack(fill=tk.X, pady=(5, 0))
        else:
            self.replace_row.pack_forget()
        try:
            sel = self.text.get(tk.SEL_FIRST, tk.SEL_LAST)
            if sel and "\n" not in sel:
                self.var_find.set(sel)
        except tk.TclError:
            pass
        self.ent_find.focus_set()
        self.ent_find.select_range(0, tk.END)
        self._highlight_find_matches()

    def hide_find_bar(self):
        self.find_bar.grid_forget()
        self.text.tag_remove("find_hit", "1.0", tk.END)
        self.text.tag_remove("find_cur", "1.0", tk.END)
        self.text.focus_set()

    def _toggle_regex_search(self):
        self.use_regex = not self.use_regex
        self.btn_regex.configure(
            bg=THEME["bg_active"] if self.use_regex else THEME["bg_card"],
            fg="#ffffff" if self.use_regex else THEME["fg_secondary"],
        )
        self._highlight_find_matches()

    def _highlight_find_matches(self):
        self.text.tag_remove("find_hit", "1.0", tk.END)
        self.text.tag_remove("find_cur", "1.0", tk.END)
        q = self.var_find.get()
        if not q:
            self.lbl_find_count.configure(text="")
            return
        count = 0
        if self.use_regex:
            try:
                rx = re.compile(q, re.IGNORECASE)
            except re.error:
                self.lbl_find_count.configure(text="Regex lỗi")
                return
            content = self.get_code()
            for m in rx.finditer(content):
                if m.start() == m.end():
                    continue
                self.text.tag_add("find_hit", f"1.0+{m.start()}c", f"1.0+{m.end()}c")
                count += 1
                if count >= 2000:
                    break
        else:
            idx = "1.0"
            while True:
                idx = self.text.search(q, idx, stopindex=tk.END, nocase=True)
                if not idx:
                    break
                end = f"{idx}+{len(q)}c"
                self.text.tag_add("find_hit", idx, end)
                idx = end
                count += 1
                if count >= 2000:
                    break
        self.lbl_find_count.configure(text=f"{count} kết quả" if count else "Không thấy")

    def find_next(self):
        q = self.var_find.get()
        if not q:
            return
        start = self.text.index(tk.INSERT)
        mlen = tk.IntVar(value=len(q))
        try:
            pos = self.text.search(q, f"{start}+1c", stopindex=tk.END, nocase=True, regexp=self.use_regex, count=mlen)
            if not pos:
                pos = self.text.search(q, "1.0", stopindex=tk.END, nocase=True, regexp=self.use_regex, count=mlen)
        except tk.TclError:
            self.lbl_find_count.configure(text="Regex lỗi")
            return
        if pos:
            step = max(1, mlen.get())
            end = f"{pos}+{step}c"
            self.text.tag_remove("find_cur", "1.0", tk.END)
            self.text.tag_add("find_cur", pos, end)
            self.text.mark_set(tk.INSERT, pos)
            self.text.see(pos)

    def find_prev(self):
        q = self.var_find.get()
        if not q:
            return
        start = self.text.index(tk.INSERT)
        mlen = tk.IntVar(value=len(q))
        try:
            pos = self.text.search(q, start, stopindex="1.0", backwards=True, nocase=True, regexp=self.use_regex, count=mlen)
            if not pos:
                pos = self.text.search(q, tk.END, stopindex="1.0", backwards=True, nocase=True, regexp=self.use_regex, count=mlen)
        except tk.TclError:
            self.lbl_find_count.configure(text="Regex lỗi")
            return
        if pos:
            step = max(1, mlen.get())
            end = f"{pos}+{step}c"
            self.text.tag_remove("find_cur", "1.0", tk.END)
            self.text.tag_add("find_cur", pos, end)
            self.text.mark_set(tk.INSERT, pos)
            self.text.see(pos)

    def replace_one(self):
        q = self.var_find.get()
        rep = self.var_replace.get()
        if not q:
            return
        ranges = self.text.tag_ranges("find_cur")
        if ranges:
            if self.use_regex:
                try:
                    matched = self.text.get(ranges[0], ranges[1])
                    rep_val = re.sub(q, rep, matched, count=1, flags=re.IGNORECASE)
                except re.error:
                    self.lbl_find_count.configure(text="Regex lỗi")
                    return
            else:
                rep_val = rep
            self.text.delete(ranges[0], ranges[1])
            self.text.insert(ranges[0], rep_val)
            self._on_change()
        self.find_next()
        self._highlight_find_matches()

    def replace_all(self):
        q = self.var_find.get()
        rep = self.var_replace.get()
        if not q:
            return
        content = self.get_code()
        if self.use_regex:
            try:
                new_content, n = re.subn(q, rep, content, flags=re.IGNORECASE)
            except re.error:
                self.lbl_find_count.configure(text="Regex lỗi")
                return
        else:
            new_content, n = re.subn(re.escape(q), lambda _m: rep, content, flags=re.IGNORECASE)
        if n > 0:
            self.text.delete("1.0", tk.END)
            self.text.insert("1.0", new_content)
            self._on_change()
            self._highlight_find_matches()
            self.lbl_find_count.configure(text=f"Đã thay {n}")

    def set_font_size(self, size: int):
        self.font_size = size
        self.text.configure(font=("Consolas", size))
        self.redraw_line_numbers()

    def _on_tab_key(self, _event):
        self.text.insert(tk.INSERT, "    ")
        self._on_change()
        return "break"

    def _on_shift_tab(self, _event):
        line_start = self.text.index("insert linestart")
        line_text = self.text.get(line_start, "insert lineend")
        removed = 0
        while removed < 4 and removed < len(line_text) and line_text[removed] == " ":
            removed += 1
        if removed:
            self.text.delete(line_start, f"{line_start}+{removed}c")
            self._on_change()
        return "break"

    def _on_return_key(self, _event):
        line = self.text.get("insert linestart", "insert")
        indent = re.match(r"^[ \t]*", line).group(0)
        stripped = line.strip()
        if re.search(r"\b(then|do|else|repeat)\s*$", stripped) or re.search(r"\bfunction\b[^)]*\)\s*$", stripped) or stripped.endswith("{"):
            indent += "    "
        self.text.insert(tk.INSERT, "\n" + indent)
        self.text.see(tk.INSERT)
        self._on_change()
        return "break"

    def _on_ctrl_wheel(self, event):
        delta = 1 if event.delta > 0 else -1
        new_size = max(8, min(22, self.font_size + delta))
        if new_size != self.font_size:
            if self._on_font_zoom:
                self._on_font_zoom(new_size)
            else:
                self.set_font_size(new_size)
        return "break"

    def _show_context_menu(self, event):
        menu = tk.Menu(
            self, tearoff=0, bg=THEME["bg_panel"], fg=THEME["fg_primary"],
            activebackground=THEME["bg_active"], activeforeground="#ffffff"
        )
        menu.add_command(label="Hoàn tác (Ctrl+Z)", command=lambda: self.text.event_generate("<<Undo>>"))
        menu.add_command(label="Làm lại (Ctrl+Y)", command=lambda: self.text.event_generate("<<Redo>>"))
        menu.add_separator()
        menu.add_command(label="Cắt (Ctrl+X)", command=lambda: self.text.event_generate("<<Cut>>"))
        menu.add_command(label="Sao chép (Ctrl+C)", command=lambda: self.text.event_generate("<<Copy>>"))
        menu.add_command(label="Dán (Ctrl+V)", command=lambda: self.text.event_generate("<<Paste>>"))
        menu.add_command(label="Xóa", command=self._delete_selection)
        menu.add_command(label="Chọn tất cả (Ctrl+A)", command=self._select_all)
        menu.tk_popup(event.x_root, event.y_root)

    def _delete_selection(self):
        try:
            self.text.delete(tk.SEL_FIRST, tk.SEL_LAST)
            self._on_change()
        except tk.TclError:
            pass

    def _select_all(self):
        self.text.tag_add(tk.SEL, "1.0", "end-1c")
        self.text.mark_set(tk.INSERT, "end-1c")
        return "break"

    def _schedule_highlight(self, delay_ms: int = 80):
        if self._hl_job:
            self.after_cancel(self._hl_job)
        self._hl_job = self.after(delay_ms, self.highlight_syntax)

    def _on_vscroll(self, *args):
        self.text.yview(*args)
        self.redraw_line_numbers()
        self._schedule_highlight(50)

    def _on_text_yscroll(self, first, last):
        self.vbar.set(first, last)
        self.redraw_line_numbers()
        self._schedule_highlight(50)

    def _on_change(self, _event=None):
        self.redraw_line_numbers()
        self._check_dirty()
        if self._on_cursor_change:
            idx = self.text.index(tk.INSERT)
            ln, col = idx.split(".")
            self._on_cursor_change(int(ln), int(col) + 1)
        self._schedule_highlight(80)

    def _check_dirty(self):
        dirty = (self.get_code() != self.saved_content)
        if dirty != self.is_dirty:
            self.is_dirty = dirty
            if self._on_dirty_change:
                self._on_dirty_change(self)

    def mark_saved(self):
        self.saved_content = self.get_code()
        if self.is_dirty:
            self.is_dirty = False
            if self._on_dirty_change:
                self._on_dirty_change(self)

    def redraw_line_numbers(self):
        self.line_canvas.delete("all")
        idx = self.text.index("@0,0")
        cur_line = self.text.index(tk.INSERT).split(".")[0]
        while True:
            dline = self.text.dlineinfo(idx)
            if dline is None:
                break
            y = dline[1]
            linenum = idx.split(".")[0]
            color = THEME["fg_primary"] if linenum == cur_line else THEME["fg_muted"]
            self.line_canvas.create_text(
                42, y, anchor="ne", text=linenum, fill=color, font=("Consolas", max(9, self.font_size - 1))
            )
            next_idx = self.text.index(f"{idx}+1line")
            if next_idx == idx:
                break
            idx = next_idx

    def highlight_syntax(self):
        self._hl_job = None
        cnt_res = self.text.count("1.0", "end-1c", "chars")
        total_chars = int(cnt_res[0]) if cnt_res else 0
        if total_chars > 45000:
            # Với tệp lớn (>45k ký tự), chỉ tô màu vùng đang hiển thị +/- 80 dòng để giữ 60fps
            h = max(200, self.text.winfo_height())
            base_idx = self.text.index("@0,0 -80 lines linestart")
            end_idx = self.text.index(f"@0,{h} +80 lines lineend")
            content = self.text.get(base_idx, end_idx)
        else:
            base_idx = "1.0"
            end_idx = tk.END
            content = self.get_code()

        for tag in ("kw", "builtin", "num", "str", "comment"):
            self.text.tag_remove(tag, base_idx, end_idx)

        def apply_regex(pattern, tag):
            for m in pattern.finditer(content):
                self.text.tag_add(tag, f"{base_idx}+{m.start()}c", f"{base_idx}+{m.end()}c")

        apply_regex(RE_KEYWORD, "kw")
        apply_regex(RE_BUILTIN, "builtin")
        apply_regex(RE_NUMBER,  "num")
        apply_regex(RE_STRING,  "str")
        apply_regex(RE_COMMENT, "comment")

    def get_code(self) -> str:
        return self.text.get("1.0", "end-1c")

    def set_code(self, code: str, reset_saved: bool = False):
        self.text.delete("1.0", tk.END)
        self.text.insert("1.0", code)
        if reset_saved:
            self.saved_content = code
            self.is_dirty = False
        self.redraw_line_numbers()
        self.highlight_syntax()
        self._check_dirty()


# ============================================================================
# BẢNG LOG & OUTPUT TÍCH HỢP TRONG TAB CODE
# ============================================================================
class LogPanel(tk.Frame):
    def __init__(self, master, logs_dir: str, on_toggle_collapse=None, get_max_lines=None):
        super().__init__(master, bg=THEME["bg_app"])
        self.logs_dir = logs_dir
        self._on_toggle_collapse = on_toggle_collapse
        self._get_max_lines = get_max_lines or (lambda: 1000)

        self.mode = "console"  # "console" | "file"
        self.filter_level = "all"  # "all" | "err" | "ok" | "hotkey"
        self.auto_scroll = tk.BooleanVar(value=True)
        self.var_search = tk.StringVar(value="")
        self.var_pid_filter = tk.StringVar(value="Mọi PID")
        self.collapsed = False
        self.entries: list[tuple[str, str, str, int | None]] = []  # (ts, level, text, pid)
        self._known_pids: list[int] = []

        # Thanh tiêu đề 1 dòng
        self.header = tk.Frame(self, bg=THEME["bg_panel"], height=30, padx=6)
        self.header.pack(fill=tk.X)
        self.header.pack_propagate(False)

        self.btn_mode_console = self._make_pill(self.header, "Console", lambda: self.set_mode("console"))
        self.btn_mode_console.pack(side=tk.LEFT, padx=(0, 3), pady=3)
        self.btn_mode_file = self._make_pill(self.header, "last_output.txt", lambda: self.set_mode("file"))
        self.btn_mode_file.pack(side=tk.LEFT, padx=(0, 10), pady=3)

        # Bộ lọc Console
        self.filter_frame = tk.Frame(self.header, bg=THEME["bg_panel"])
        self.filter_frame.pack(side=tk.LEFT, fill=tk.Y)
        self.filter_btns: dict[str, tk.Button] = {}
        for key, label in (("all", "Tất cả"), ("err", "Lỗi"), ("ok", "OK"), ("hotkey", "Hotkey")):
            b = self._make_pill(self.filter_frame, label, lambda k=key: self.set_filter(k))
            b.pack(side=tk.LEFT, padx=2, pady=3)
            self.filter_btns[key] = b

        self.pid_combo = ttk.Combobox(
            self.filter_frame, textvariable=self.var_pid_filter,
            values=("Mọi PID",), state="readonly", width=10
        )
        self.pid_combo.pack(side=tk.LEFT, padx=(6, 0), pady=3)
        self.pid_combo.bind("<<ComboboxSelected>>", lambda _e: self._rerender())

        self.ent_search = tk.Entry(
            self.filter_frame, textvariable=self.var_search, width=16,
            bg=THEME["bg_app"], fg=THEME["fg_primary"], insertbackground=THEME["fg_primary"],
            relief="flat", font=("Segoe UI", 8)
        )
        self.ent_search.pack(side=tk.LEFT, padx=(8, 4), ipady=2)
        self.var_search.trace_add("write", lambda *_: self._rerender())

        # Nút thao tác bên phải
        self.btn_collapse = self._make_pill(self.header, "▾", self.toggle_collapse)
        self.btn_collapse.pack(side=tk.RIGHT, padx=(3, 0), pady=3)
        self._make_pill(self.header, "Xóa", self.clear).pack(side=tk.RIGHT, padx=2, pady=3)
        self._make_pill(self.header, "Sao chép", self.copy_all).pack(side=tk.RIGHT, padx=2, pady=3)
        self.btn_open_ext = self._make_pill(self.header, "Mở tệp", self.open_external_output)
        self.btn_open_ext.pack(side=tk.RIGHT, padx=2, pady=3)

        self.chk_scroll = tk.Checkbutton(
            self.header, text="Cuộn", variable=self.auto_scroll,
            bg=THEME["bg_panel"], fg=THEME["fg_secondary"], selectcolor=THEME["bg_app"],
            activebackground=THEME["bg_panel"], activeforeground=THEME["fg_primary"],
            font=("Segoe UI", 8), relief="flat", bd=0
        )
        self.chk_scroll.pack(side=tk.RIGHT, padx=(4, 6))

        # Khung nội dung log
        self.body = tk.Frame(self, bg=THEME["bg_app"])
        self.body.pack(fill=tk.BOTH, expand=True)

        self.text = tk.Text(
            self.body, state=tk.DISABLED, font=("Consolas", 9),
            bg=THEME["bg_app"], fg=THEME["fg_primary"], relief=tk.FLAT,
            padx=8, pady=5, wrap=tk.WORD
        )
        sb = ttk.Scrollbar(self.body, orient=tk.VERTICAL, command=self.text.yview)
        self.text.configure(yscrollcommand=sb.set)
        self.text.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        sb.pack(side=tk.RIGHT, fill=tk.Y)

        self.text.tag_configure("ok",     foreground=THEME["green"])
        self.text.tag_configure("err",    foreground=THEME["red"])
        self.text.tag_configure("warn",   foreground=THEME["yellow"])
        self.text.tag_configure("info",   foreground=THEME["accent"])
        self.text.tag_configure("hotkey", foreground=THEME["purple"])
        self.text.tag_configure("plain",  foreground=THEME["fg_primary"])
        self.text.tag_configure("ts",     foreground=THEME["fg_muted"])

        self._update_pill_styles()

    def _make_pill(self, parent, text, cmd) -> tk.Button:
        return tk.Button(
            parent, text=text, command=cmd, bg=THEME["bg_card"], fg=THEME["fg_secondary"],
            activebackground=THEME["bg_hover"], activeforeground=THEME["fg_primary"],
            relief="flat", bd=0, padx=7, pady=1, font=("Segoe UI", 8), cursor="hand2"
        )

    def _update_pill_styles(self):
        for btn, active in ((self.btn_mode_console, self.mode == "console"), (self.btn_mode_file, self.mode == "file")):
            btn.configure(
                bg=THEME["bg_active"] if active else THEME["bg_card"],
                fg="#ffffff" if active else THEME["fg_secondary"]
            )
        for key, btn in self.filter_btns.items():
            active = (self.filter_level == key)
            btn.configure(
                bg=THEME["bg_hover"] if active else THEME["bg_card"],
                fg=THEME["fg_primary"] if active else THEME["fg_secondary"]
            )
        if self.mode == "console":
            self.filter_frame.pack(side=tk.LEFT, fill=tk.Y)
        else:
            self.filter_frame.pack_forget()

    def set_mode(self, mode: str):
        self.mode = mode
        if self.collapsed:
            self.set_collapsed(False)
        self._update_pill_styles()
        self._rerender()

    def set_filter(self, level: str):
        self.filter_level = level
        self._update_pill_styles()
        self._rerender()

    def toggle_collapse(self):
        self.set_collapsed(not self.collapsed)

    def set_collapsed(self, collapsed: bool):
        self.collapsed = collapsed
        self.btn_collapse.configure(text="▴" if collapsed else "▾")
        if collapsed:
            self.body.pack_forget()
        else:
            self.body.pack(fill=tk.BOTH, expand=True)
        if self._on_toggle_collapse:
            self._on_toggle_collapse(collapsed)

    def update_known_pids(self, pids: list[int]):
        cleaned = sorted({int(p) for p in pids if p})
        if cleaned == self._known_pids:
            return
        self._known_pids = cleaned
        vals = ["Mọi PID"] + [f"PID {p}" for p in cleaned]
        self.pid_combo["values"] = vals
        cur = self.var_pid_filter.get()
        if cur != "Mọi PID" and cur not in vals:
            self.var_pid_filter.set("Mọi PID")
            self._rerender()

    def append(self, text: str, level: str = "plain", pid: int | None = None):
        ts = datetime.now().strftime("%H:%M:%S")
        self.entries.append((ts, level, text, pid))
        if pid and pid not in self._known_pids:
            self.update_known_pids(self._known_pids + [pid])
        max_lines = max(100, int(self._get_max_lines()))
        if len(self.entries) > max_lines:
            self.entries = self.entries[-max_lines:]

        if self.mode == "console" and self._matches(level, text, pid):
            self.text.configure(state=tk.NORMAL)
            self.text.insert(tk.END, f"[{ts}] ", "ts")
            self.text.insert(tk.END, f"{text}\n", level)
            if self.auto_scroll.get():
                self.text.see(tk.END)
            self.text.configure(state=tk.DISABLED)

    def _matches(self, level: str, text: str, pid: int | None) -> bool:
        if self.filter_level != "all" and level != self.filter_level:
            return False
        pf = self.var_pid_filter.get()
        if pf.startswith("PID "):
            try:
                want_pid = int(pf[4:])
                if pid != want_pid:
                    return False
            except ValueError:
                pass
        q = self.var_search.get().strip().lower()
        if q and q not in text.lower():
            return False
        return True

    def _rerender(self):
        self.text.configure(state=tk.NORMAL)
        self.text.delete("1.0", tk.END)
        if self.mode == "console":
            for ts, level, text, pid in self.entries:
                if self._matches(level, text, pid):
                    self.text.insert(tk.END, f"[{ts}] ", "ts")
                    self.text.insert(tk.END, f"{text}\n", level)
            if self.auto_scroll.get():
                self.text.see(tk.END)
        else:
            path = os.path.join(self.logs_dir, "last_output.txt")
            if os.path.exists(path):
                try:
                    with open(path, "r", encoding="utf-8", errors="replace") as f:
                        data = f.read(512 * 1024)
                    self.text.insert("1.0", data or "(Tệp trống)", "plain")
                except OSError as e:
                    self.text.insert("1.0", f"Không đọc được last_output.txt: {e}", "err")
            else:
                self.text.insert("1.0", "Chưa có tệp logs\\last_output.txt (hãy chạy một script có output).", "warn")
        self.text.configure(state=tk.DISABLED)

    def clear(self):
        if self.mode == "console":
            self.entries.clear()
        self._rerender()

    def copy_all(self):
        data = self.text.get("1.0", "end-1c")
        self.clipboard_clear()
        self.clipboard_append(data)

    def open_external_output(self):
        path = os.path.join(self.logs_dir, "last_output.txt")
        if os.path.exists(path) and IS_WIN:
            os.startfile(path)
        else:
            self.append("Chưa có tệp logs\\last_output.txt.", "warn")


# ============================================================================
# HỘP CHỌN NHIỀU TIẾN TRÌNH (MULTI-PID SELECTOR POPOVER)
# ============================================================================
class MultiPidDialog(tk.Toplevel):
    def __init__(self, parent, processes: list[dict], connected_pids: set[int], selected_pids: set[int], multi_enabled: bool, on_apply, on_attach_selected, on_launch_game=None):
        super().__init__(parent)
        self.title("Chọn nhiều tiến trình (Multi-PID)")
        self.configure(bg=THEME["bg_panel"])
        self.resizable(False, False)
        self.transient(parent)
        self.grab_set()

        self._on_apply = on_apply
        self._on_attach_selected = on_attach_selected
        self._on_launch_game = on_launch_game
        self._vars: dict[int, tk.BooleanVar] = {}

        w, h = 440, 320
        px = parent.winfo_rootx() + (parent.winfo_width() - w) // 2
        py = parent.winfo_rooty() + (parent.winfo_height() - h) // 2
        self.geometry(f"{w}x{h}+{max(40, px)}+{max(40, py)}")

        wrap = tk.Frame(self, bg=THEME["bg_panel"], padx=14, pady=12)
        wrap.pack(fill=tk.BOTH, expand=True)

        tk.Label(
            wrap, text="Chọn các cửa sổ MiniGameApp.exe để điều khiển cùng lúc",
            bg=THEME["bg_panel"], fg=THEME["fg_primary"], font=("Segoe UI", 9, "bold")
        ).pack(anchor="w", pady=(0, 8))

        list_box = tk.Frame(wrap, bg=THEME["bg_app"], highlightbackground=THEME["border"], highlightthickness=1, padx=8, pady=6)
        list_box.pack(fill=tk.BOTH, expand=True, pady=(0, 10))

        if not processes:
            tk.Label(
                list_box, text="Chưa phát hiện tiến trình MiniGameApp.exe nào đang chạy.",
                bg=THEME["bg_app"], fg=THEME["fg_secondary"], font=("Segoe UI", 9)
            ).pack(pady=24)
        else:
            for p in processes:
                pid = p["pid"]
                is_conn = pid in connected_pids
                checked = (pid in selected_pids) if multi_enabled else is_conn or (len(processes) == 1)
                var = tk.BooleanVar(value=checked)
                self._vars[pid] = var
                status_txt = "Đã kết nối" if is_conn else ("Đã nạp DLL" if p["loaded"] else "Chưa nạp")
                lbl = f"PID {pid} — {p['title']}  [{status_txt}]"
                tk.Checkbutton(
                    list_box, text=lbl, variable=var,
                    bg=THEME["bg_app"], fg=THEME["green"] if is_conn else THEME["fg_primary"],
                    selectcolor=THEME["bg_panel"], activebackground=THEME["bg_app"],
                    activeforeground=THEME["fg_primary"], font=("Consolas", 9), anchor="w"
                ).pack(fill=tk.X, pady=2)

        top_btns = tk.Frame(wrap, bg=THEME["bg_panel"])
        top_btns.pack(fill=tk.X, pady=(0, 8))
        tk.Button(
            top_btns, text="Chọn tất cả", command=lambda: self._set_all(True),
            bg=THEME["bg_card"], fg=THEME["fg_primary"], activebackground=THEME["bg_hover"],
            relief="flat", padx=8, pady=3, font=("Segoe UI", 8), cursor="hand2"
        ).pack(side=tk.LEFT, padx=(0, 4))
        tk.Button(
            top_btns, text="Bỏ chọn hết", command=lambda: self._set_all(False),
            bg=THEME["bg_card"], fg=THEME["fg_secondary"], activebackground=THEME["bg_hover"],
            relief="flat", padx=8, pady=3, font=("Segoe UI", 8), cursor="hand2"
        ).pack(side=tk.LEFT, padx=(0, 4))
        tk.Button(
            top_btns, text="Chỉ dùng 1 PID", command=self._use_single,
            bg=THEME["bg_card"], fg=THEME["yellow"], activebackground=THEME["bg_hover"],
            relief="flat", padx=8, pady=3, font=("Segoe UI", 8), cursor="hand2"
        ).pack(side=tk.RIGHT)

        bot_btns = tk.Frame(wrap, bg=THEME["bg_panel"])
        bot_btns.pack(fill=tk.X)
        tk.Button(
            bot_btns, text="Attach các PID đã chọn", command=self._apply_and_attach,
            bg=THEME["bg_success"], fg=THEME["green"], activebackground=THEME["bg_hover"],
            relief="flat", padx=10, pady=5, font=("Segoe UI", 9, "bold"), cursor="hand2"
        ).pack(side=tk.LEFT, padx=(0, 6))
        if self._on_launch_game:
            tk.Button(
                bot_btns, text="+ Mở tab game", command=self._launch_new_tab_game,
                bg=THEME["bg_card"], fg=THEME["accent"], activebackground=THEME["bg_hover"],
                relief="flat", padx=10, pady=5, font=("Segoe UI", 9, "bold"), cursor="hand2"
            ).pack(side=tk.LEFT)
        tk.Button(
            bot_btns, text="Áp dụng", command=self._apply_only,
            bg=THEME["bg_active"], fg="#ffffff", activebackground=THEME["bg_active_hv"],
            relief="flat", padx=14, pady=5, font=("Segoe UI", 9, "bold"), cursor="hand2"
        ).pack(side=tk.RIGHT)

        self.bind("<Escape>", lambda _e: self.destroy())
        self.focus_force()

    def _launch_new_tab_game(self):
        self.destroy()
        if self._on_launch_game:
            self._on_launch_game()

    def _set_all(self, val: bool):
        for v in self._vars.values():
            v.set(val)

    def _chosen(self) -> set[int]:
        return {pid for pid, v in self._vars.items() if v.get()}

    def _use_single(self):
        self._on_apply(False, set())
        self.destroy()

    def _apply_only(self):
        chosen = self._chosen()
        self._on_apply(len(chosen) > 0, chosen)
        self.destroy()

    def _apply_and_attach(self):
        chosen = self._chosen()
        self._on_apply(len(chosen) > 0, chosen)
        self.destroy()
        if chosen:
            self._on_attach_selected(sorted(chosen))


# ============================================================================
# ỨNG DỤNG CHÍNH: ZERO-SIDEBAR 4-TAB WORKSPACE
# ============================================================================
class LuaLauncherApp:
    def __init__(self, root: tk.Tk):
        self.root = root
        self.root.title(APP_TITLE)
        self.root.minsize(900, 560)
        apply_dark_theme(self.root)

        base = app_dir()
        self.bin_dir       = os.path.join(base, "bin")
        self.scripts_dir   = os.path.join(base, "scripts")
        self.logs_dir      = os.path.join(base, "logs")
        self.injector_path = os.path.join(self.bin_dir, "Injector.exe")
        self.dll_path      = os.path.join(self.bin_dir, "LuaBridge.dll")
        self.config_path   = os.path.join(base, "launcher_config.json")

        os.makedirs(self.scripts_dir, exist_ok=True)
        os.makedirs(self.logs_dir, exist_ok=True)

        self.cfg = ConfigStore(self.config_path)
        self.root.geometry(self.cfg.data["ui"].get("geometry", "1160x720"))

        # Trạng thái runtime
        self.ui_queue: queue.Queue = queue.Queue()
        self.processes: list[dict] = []
        self.selected_pid: int | None = None
        self.multi_enabled = False
        self.multi_pids: set[int] = set()
        self.connected_pids: set[int] = set()
        self.connected = False
        self.active_exec_count = 0
        self.is_attaching = False
        self.auto_attach_backoff_map: dict[int, int] = {}
        self.log_pipe_mgr = LogPipeManager(
            on_log_line_fn=lambda pid, txt: self._post_ui(self._on_stream_log, pid, txt)
        )

        # Quản lý tab & view
        self.active_section = "code"  # "code" | "hotkeys" | "library" | "settings"
        self.unread_errors = 0
        self.editor_tabs: list[LuaEditorPane] = []
        self.active_tab: LuaEditorPane | None = None
        self.closed_stack: list[dict] = []
        self.tab_counter = 0

        # Trạng thái Toggle của từng hotkey id
        self.hotkey_toggle_state: dict[str, bool] = {}

        # Biến giao diện
        self.var_proc_choice = tk.StringVar(value="")
        self.var_lib_search  = tk.StringVar(value="")
        self.lib_filter      = "all"  # "all" | "pinned" | "hotkey"
        self._lib_cols       = 0
        self._lib_resize_job = None

        self._build_shell()
        self._build_code_log_section()
        self._build_hotkeys_section()
        self._build_library_section()
        self._build_settings_section()

        self._bind_global_shortcuts()
        self.root.protocol("WM_DELETE_WINDOW", self.on_close_app)

        # Khôi phục phiên tab làm việc
        self._restore_session_tabs()
        self.switch_section("code")

        # Khởi động Hotkey Engine
        self.hotkey_engine = HotkeyEngine(
            get_config_fn=lambda: self.cfg.data,
            get_target_pids_fn=self._get_hotkey_target_pids,
            on_trigger_fn=lambda hk: self._post_ui(self._on_hotkey_triggered, hk),
            on_live_keys_fn=lambda txt: self._post_ui(self._update_live_key_display, txt),
        )
        self.hotkey_engine.start()
        self._refresh_hotkey_status_ui()

        self._poll_ui_queue()
        self._schedule_health_check(first=True)

    # ========================================================================
    # KHUNG CHÍNH (TOP BAR + CONTENT STACK + BOTTOM STATUS BAR)
    # ========================================================================
    def _build_shell(self):
        # 1. Thanh đỉnh hợp nhất (1 hàng duy nhất)
        topbar = tk.Frame(self.root, bg=THEME["bg_app"], height=44, padx=10)
        topbar.pack(fill=tk.X)
        topbar.pack_propagate(False)

        nav_wrap = tk.Frame(topbar, bg=THEME["bg_app"])
        nav_wrap.pack(side=tk.LEFT, fill=tk.Y)

        self.nav_buttons: dict[str, tk.Button] = {}
        self.nav_underlines: dict[str, tk.Frame] = {}
        nav_specs = (
            ("code",     "Code & Log"),
            ("hotkeys",  "Phím tắt"),
            ("library",  "Thư viện"),
            ("settings", "Cài đặt"),
        )
        for key, label in nav_specs:
            cell = tk.Frame(nav_wrap, bg=THEME["bg_app"])
            cell.pack(side=tk.LEFT, fill=tk.Y, padx=(0, 4))
            btn = tk.Button(
                cell, text=label, command=lambda k=key: self.switch_section(k),
                bg=THEME["bg_app"], fg=THEME["fg_secondary"],
                activebackground=THEME["bg_panel"], activeforeground=THEME["fg_primary"],
                relief="flat", bd=0, padx=12, font=("Segoe UI", 9, "bold"), cursor="hand2"
            )
            btn.pack(fill=tk.BOTH, expand=True)
            line = tk.Frame(cell, bg=THEME["bg_app"], height=2)
            line.pack(fill=tk.X, side=tk.BOTTOM)
            self.nav_buttons[key] = btn
            self.nav_underlines[key] = line

        # Cụm điều khiển tiến trình bên phải thanh đỉnh
        proc_wrap = tk.Frame(topbar, bg=THEME["bg_app"])
        proc_wrap.pack(side=tk.RIGHT, fill=tk.Y, pady=7)

        self.lbl_conn_dot = tk.Label(
            proc_wrap, text="●", bg=THEME["bg_app"], fg=THEME["red"], font=("Segoe UI", 11)
        )
        self.lbl_conn_dot.pack(side=tk.LEFT, padx=(0, 4))

        self.proc_combo = ttk.Combobox(
            proc_wrap, textvariable=self.var_proc_choice, state="readonly", width=26
        )
        self.proc_combo.pack(side=tk.LEFT, padx=(0, 4))
        self.proc_combo.bind("<<ComboboxSelected>>", self._on_proc_selected)

        tk.Button(
            proc_wrap, text="↻", command=self.refresh_processes_async, width=3,
            bg=THEME["bg_panel"], fg=THEME["fg_primary"], activebackground=THEME["bg_hover"],
            relief="flat", cursor="hand2"
        ).pack(side=tk.LEFT, padx=(0, 4), fill=tk.Y)

        self.btn_multi = tk.Button(
            proc_wrap, text="1 PID", command=self.open_multi_pid_dialog,
            bg=THEME["bg_panel"], fg=THEME["fg_secondary"], activebackground=THEME["bg_hover"],
            relief="flat", padx=8, font=("Segoe UI", 8, "bold"), cursor="hand2"
        )
        self.btn_multi.pack(side=tk.LEFT, padx=(0, 4), fill=tk.Y)

        self.btn_launch_game = tk.Button(
            proc_wrap, text="+ Game", command=self.on_launch_game_instance,
            bg=THEME["bg_panel"], fg=THEME["accent"], activebackground=THEME["bg_hover"],
            relief="flat", padx=8, font=("Segoe UI", 8, "bold"), cursor="hand2"
        )
        self.btn_launch_game.pack(side=tk.LEFT, padx=(0, 4), fill=tk.Y)

        self.btn_conn_action = tk.Button(
            proc_wrap, text="Attach", command=self.on_toggle_attach,
            bg=THEME["bg_active"], fg="#ffffff", activebackground=THEME["bg_active_hv"],
            relief="flat", padx=10, font=("Segoe UI", 9, "bold"), cursor="hand2"
        )
        self.btn_conn_action.pack(side=tk.LEFT, padx=(0, 4), fill=tk.Y)

        self.btn_stop_all = tk.Button(
            proc_wrap, text="■ Stop All", command=self.on_stop_all,
            bg=THEME["bg_panel"], fg=THEME["orange"], activebackground=THEME["bg_danger"],
            activeforeground="#ffffff", relief="flat", padx=9, font=("Segoe UI", 8, "bold"), cursor="hand2"
        )
        self.btn_stop_all.pack(side=tk.LEFT, fill=tk.Y)

        # Đường kẻ mỏng dưới thanh đỉnh
        tk.Frame(self.root, bg=THEME["border"], height=1).pack(fill=tk.X)

        # 2. Vùng nội dung chính (100% chiều rộng, không sidebar)
        self.content_stack = tk.Frame(self.root, bg=THEME["bg_surface"])
        self.content_stack.pack(fill=tk.BOTH, expand=True)
        self.content_stack.rowconfigure(0, weight=1)
        self.content_stack.columnconfigure(0, weight=1)

        self.sections: dict[str, tk.Frame] = {}

        # 3. Thanh trạng thái đáy (26px)
        tk.Frame(self.root, bg=THEME["border"], height=1).pack(fill=tk.X)
        statusbar = tk.Frame(self.root, bg=THEME["bg_app"], height=26, padx=10)
        statusbar.pack(fill=tk.X)
        statusbar.pack_propagate(False)

        self.btn_status_hk = tk.Button(
            statusbar, text="⌨ Hotkey: BẬT", command=self.toggle_master_hotkey,
            bg=THEME["bg_app"], fg=THEME["green"], activebackground=THEME["bg_panel"],
            relief="flat", bd=0, font=("Segoe UI", 8, "bold"), cursor="hand2"
        )
        self.btn_status_hk.pack(side=tk.LEFT)

        tk.Label(statusbar, text="  |  ", bg=THEME["bg_app"], fg=THEME["border"]).pack(side=tk.LEFT)

        self.lbl_last_event = tk.Label(
            statusbar, text="Sẵn sàng", bg=THEME["bg_app"], fg=THEME["fg_secondary"],
            font=("Segoe UI", 8), cursor="hand2"
        )
        self.lbl_last_event.pack(side=tk.LEFT)
        self.lbl_last_event.bind("<Button-1>", lambda _e: self.switch_section("code"))

        self.lbl_shortcuts_hint = tk.Label(
            statusbar, text="Ctrl+P: Mở nhanh   •   Ctrl+`: Log   •   F5: Chạy   •   Shift+F5: Stop All",
            bg=THEME["bg_app"], fg=THEME["fg_muted"], font=("Segoe UI", 8)
        )
        self.lbl_shortcuts_hint.pack(side=tk.RIGHT)

        self.lbl_cursor_pos = tk.Label(
            statusbar, text="Ln 1, Col 1   |   ", bg=THEME["bg_app"], fg=THEME["fg_secondary"], font=("Consolas", 8)
        )
        self.lbl_cursor_pos.pack(side=tk.RIGHT)

    def switch_section(self, key: str):
        self.active_section = key
        for k, frame in self.sections.items():
            if k == key:
                frame.grid(row=0, column=0, sticky="nsew")
                frame.tkraise()
            else:
                frame.grid_forget()

        if key == "code":
            self.unread_errors = 0
        if key == "hotkeys":
            self._render_hotkeys_list()
        elif key == "library":
            self._render_library_cards()

        if hasattr(self, "hotkey_engine"):
            self.hotkey_engine.set_live_monitor(key == "hotkeys")

        self._update_nav_styles()

    def _update_nav_styles(self):
        hk_active = sum(1 for h in self.cfg.data["hotkeys"] if h.get("enabled") and h.get("vk"))
        labels = {
            "code":     f"Code & Log  ●{self.unread_errors}" if self.unread_errors else "Code & Log",
            "hotkeys":  f"Phím tắt ({hk_active})" if hk_active else "Phím tắt",
            "library":  "Thư viện",
            "settings": "Cài đặt",
        }
        for k, btn in self.nav_buttons.items():
            is_cur = (k == self.active_section)
            fg = THEME["fg_primary"] if is_cur else (THEME["red"] if (k == "code" and self.unread_errors) else THEME["fg_secondary"])
            btn.configure(text=labels[k], fg=fg, bg=THEME["bg_panel"] if is_cur else THEME["bg_app"])
            self.nav_underlines[k].configure(bg=THEME["accent"] if is_cur else THEME["bg_app"])

    # ========================================================================
    # TAB 1: CODE & LOG (ZERO-SIDEBAR SPLIT WORKSPACE)
    # ========================================================================
    def _build_code_log_section(self):
        sec = tk.Frame(self.content_stack, bg=THEME["bg_surface"])
        self.sections["code"] = sec

        # Thanh tab tùy biến
        tab_strip = tk.Frame(sec, bg=THEME["bg_panel"], height=36, padx=6)
        tab_strip.pack(fill=tk.X)
        tab_strip.pack_propagate(False)

        # Nút thả xuống mở nhanh scripts\ thay thế sidebar
        self.btn_file_menu = tk.Button(
            tab_strip, text="📂 ▾", command=self._show_quick_file_menu,
            bg=THEME["bg_card"], fg=THEME["fg_primary"], activebackground=THEME["bg_hover"],
            relief="flat", padx=8, pady=2, font=("Segoe UI", 9), cursor="hand2"
        )
        self.btn_file_menu.pack(side=tk.LEFT, padx=(0, 6), pady=4)

        # Khu vực chứa các thẻ tab + nút [+]
        self.tabs_container = tk.Frame(tab_strip, bg=THEME["bg_panel"])
        self.tabs_container.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        self.tabs_container.bind("<Double-Button-1>", lambda _e: self.add_new_tab())

        # Nút Lưu & Chạy ở góc phải thanh tab
        actions = tk.Frame(tab_strip, bg=THEME["bg_panel"])
        actions.pack(side=tk.RIGHT, fill=tk.Y, pady=4)

        self.btn_save = tk.Button(
            actions, text="Lưu", command=self.on_save_file,
            bg=THEME["bg_card"], fg=THEME["fg_secondary"], activebackground=THEME["bg_hover"],
            relief="flat", padx=10, font=("Segoe UI", 9), cursor="hand2"
        )
        self.btn_save.pack(side=tk.LEFT, padx=(4, 4), fill=tk.Y)

        self.btn_run = tk.Button(
            actions, text="▶ Chạy (F5)", command=self.on_execute_active_tab,
            bg=THEME["bg_active"], fg="#ffffff", activebackground=THEME["bg_active_hv"],
            relief="flat", padx=12, font=("Segoe UI", 9, "bold"), cursor="hand2"
        )
        self.btn_run.pack(side=tk.LEFT, fill=tk.Y)

        # PanedWindow dọc: Editor trên / Log dưới
        self.code_paned = tk.PanedWindow(
            sec, orient=tk.VERTICAL, bg=THEME["border"], sashwidth=4, sashrelief="flat", bd=0
        )
        self.code_paned.pack(fill=tk.BOTH, expand=True)

        self.editor_host = tk.Frame(self.code_paned, bg=THEME["bg_surface"])
        self.editor_host.rowconfigure(0, weight=1)
        self.editor_host.columnconfigure(0, weight=1)

        self.log_panel = LogPanel(
            self.code_paned,
            logs_dir=self.logs_dir,
            on_toggle_collapse=self._on_log_collapse_change,
            get_max_lines=lambda: self.cfg.get_setting("log_max_lines", 1000),
        )

        self.code_paned.add(self.editor_host, minsize=180, stretch="always")
        self.code_paned.add(self.log_panel, minsize=30, stretch="never")

        self._saved_sash_ratio = float(self.cfg.data["ui"].get("sash_ratio", 0.70))
        self.root.after(120, self._apply_initial_log_layout)

    def _apply_initial_log_layout(self):
        if self.cfg.data["ui"].get("log_collapsed", False):
            self.log_panel.set_collapsed(True)
        else:
            h = self.code_paned.winfo_height()
            if h > 100:
                self.code_paned.sash_place(0, 0, int(h * self._saved_sash_ratio))

    def _on_log_collapse_change(self, collapsed: bool):
        h = self.code_paned.winfo_height()
        if collapsed:
            if h > 100:
                try:
                    _, sy = self.code_paned.sash_coord(0)
                    if 0.2 < sy / h < 0.92:
                        self._saved_sash_ratio = sy / h
                except Exception:
                    pass
                self.code_paned.sash_place(0, 0, max(120, h - 32))
        else:
            if h > 100:
                self.code_paned.sash_place(0, 0, int(h * self._saved_sash_ratio))
        self.cfg.data["ui"]["log_collapsed"] = collapsed
        self.cfg.data["ui"]["sash_ratio"] = round(self._saved_sash_ratio, 3)
        self.cfg.save()

    def _show_quick_file_menu(self):
        menu = tk.Menu(
            self.root, tearoff=0, bg=THEME["bg_panel"], fg=THEME["fg_primary"],
            activebackground=THEME["bg_active"], activeforeground="#ffffff", bd=1
        )
        menu.add_command(label="🔍 Mở nhanh... (Ctrl+P)", command=self.open_quick_palette)
        menu.add_command(label="+ Tạo file .lua mới...", command=self.on_new_script_file)
        menu.add_command(label="📂 Mở file từ máy... (Ctrl+O)", command=self.on_open_file_dialog)
        menu.add_separator()

        files = self.list_script_files()
        hk_map = self._script_hotkey_map()
        if not files:
            menu.add_command(label="(Thư mục scripts\\ đang trống)", state=tk.DISABLED)
        else:
            for path in files[:25]:
                name = os.path.basename(path)
                hk = hk_map.get(norm_path(path), "")
                lbl = f"{name}   [{hk}]" if hk else name
                menu.add_command(label=lbl, command=lambda p=path: self.open_script_in_tab(p))
            if len(files) > 25:
                menu.add_separator()
                menu.add_command(
                    label=f"Xem tất cả ({len(files)} file) trong Thư viện...",
                    command=lambda: self.switch_section("library")
                )

        x = self.btn_file_menu.winfo_rootx()
        y = self.btn_file_menu.winfo_rooty() + self.btn_file_menu.winfo_height()
        menu.tk_popup(x, y)

    def _render_tab_bar(self):
        for w in self.tabs_container.winfo_children():
            w.destroy()

        for tab in self.editor_tabs:
            is_active = (tab is self.active_tab)
            bg = THEME["bg_surface"] if is_active else THEME["bg_card"]
            fg = THEME["fg_primary"] if is_active else THEME["fg_secondary"]

            pill = tk.Frame(
                self.tabs_container, bg=bg,
                highlightbackground=THEME["accent"] if is_active else THEME["border"],
                highlightthickness=1 if is_active else 0
            )
            pill.pack(side=tk.LEFT, padx=(0, 3), pady=(4, 0), fill=tk.Y)

            dot = "● " if tab.is_dirty else ""
            title_lbl = tk.Label(
                pill, text=f"{dot}{tab.title}", bg=bg,
                fg=THEME["yellow"] if (tab.is_dirty and not is_active) else fg,
                font=("Segoe UI", 9, "bold" if is_active else "normal"),
                padx=8, cursor="hand2"
            )
            title_lbl.pack(side=tk.LEFT, fill=tk.Y)

            close_btn = tk.Label(
                pill, text="×", bg=bg, fg=THEME["fg_muted"],
                font=("Segoe UI", 10, "bold"), padx=6, cursor="hand2"
            )
            close_btn.pack(side=tk.LEFT, fill=tk.Y)

            title_lbl.bind("<Button-1>", lambda _e, t=tab: self.select_tab(t))
            title_lbl.bind("<Button-2>", lambda _e, t=tab: self.close_tab(t))
            title_lbl.bind("<Button-3>", lambda e, t=tab: self._show_tab_context_menu(e, t))
            close_btn.bind("<Button-1>", lambda _e, t=tab: self.close_tab(t))
            close_btn.bind("<Enter>", lambda _e, b=close_btn: b.configure(fg=THEME["red"]))
            close_btn.bind("<Leave>", lambda _e, b=close_btn: b.configure(fg=THEME["fg_muted"]))

        add_btn = tk.Button(
            self.tabs_container, text="+", command=lambda: self.add_new_tab(),
            bg=THEME["bg_panel"], fg=THEME["fg_secondary"],
            activebackground=THEME["bg_hover"], activeforeground=THEME["fg_primary"],
            relief="flat", bd=0, padx=9, font=("Segoe UI", 11, "bold"), cursor="hand2"
        )
        add_btn.pack(side=tk.LEFT, padx=(2, 0), pady=4, fill=tk.Y)

        if len(self.editor_tabs) > 1:
            self.btn_tab_overflow = tk.Button(
                self.tabs_container, text="▾", command=self._show_open_tabs_menu,
                bg=THEME["bg_panel"], fg=THEME["fg_secondary"],
                activebackground=THEME["bg_hover"], activeforeground=THEME["fg_primary"],
                relief="flat", bd=0, padx=7, font=("Segoe UI", 9, "bold"), cursor="hand2"
            )
            self.btn_tab_overflow.pack(side=tk.LEFT, padx=(2, 0), pady=4, fill=tk.Y)

        self._update_save_btn_state()

    def _show_open_tabs_menu(self):
        menu = tk.Menu(
            self.root, tearoff=0, bg=THEME["bg_panel"], fg=THEME["fg_primary"],
            activebackground=THEME["bg_active"], activeforeground="#ffffff"
        )
        for tab in self.editor_tabs:
            prefix = "✓ " if tab is self.active_tab else ("● " if tab.is_dirty else "   ")
            menu.add_command(label=f"{prefix}{tab.title}", command=lambda t=tab: self.select_tab(t))
        x = self.btn_tab_overflow.winfo_rootx()
        y = self.btn_tab_overflow.winfo_rooty() + self.btn_tab_overflow.winfo_height()
        menu.tk_popup(x, y)

    def _update_save_btn_state(self):
        dirty = bool(self.active_tab and self.active_tab.is_dirty)
        self.btn_save.configure(
            text="Lưu ●" if dirty else "Lưu",
            bg=THEME["bg_success"] if dirty else THEME["bg_card"],
            fg=THEME["green"] if dirty else THEME["fg_secondary"],
        )

    def _show_tab_context_menu(self, event, tab: LuaEditorPane):
        self.select_tab(tab)
        menu = tk.Menu(
            self.root, tearoff=0, bg=THEME["bg_panel"], fg=THEME["fg_primary"],
            activebackground=THEME["bg_active"], activeforeground="#ffffff"
        )
        menu.add_command(label="Lưu (Ctrl+S)", command=self.on_save_file)
        menu.add_command(label="Lưu thành... (Ctrl+Shift+S)", command=self.on_save_as_file)
        menu.add_separator()
        if tab.file_path:
            menu.add_command(label="⌨ Gán phím tắt cho file này", command=lambda: self.add_hotkey_for_script(tab.file_path))
            if IS_WIN:
                menu.add_command(label="📂 Mở vị trí tệp", command=lambda: self._reveal_in_explorer(tab.file_path))
            menu.add_separator()
        menu.add_command(label="Đóng tab (Ctrl+W)", command=lambda: self.close_tab(tab))
        menu.add_command(label="Đóng các tab khác", command=lambda: self.close_other_tabs(tab))
        menu.add_command(label="Đóng tất cả tab", command=self.close_all_tabs)
        menu.tk_popup(event.x_root, event.y_root)

    def add_new_tab(self, title: str | None = None, file_path: str | None = None, code: str = "") -> LuaEditorPane:
        if file_path:
            np = norm_path(file_path)
            for existing in self.editor_tabs:
                if existing.file_path and norm_path(existing.file_path) == np:
                    self.select_tab(existing)
                    return existing

        self.tab_counter += 1
        lbl = title or (os.path.basename(file_path) if file_path else f"Script {self.tab_counter}.lua")
        tab = LuaEditorPane(
            self.editor_host,
            file_path=file_path,
            title=lbl,
            initial_code=code,
            font_size=int(self.cfg.get_setting("editor_font_size", 11)),
            on_dirty_change=lambda _t: self._render_tab_bar(),
            on_cursor_change=lambda ln, col: self.lbl_cursor_pos.configure(text=f"Ln {ln}, Col {col}   |   "),
            on_font_zoom=self._zoom_editor_font,
        )
        self.editor_tabs.append(tab)
        self.select_tab(tab)
        if file_path:
            self._record_recent_file(file_path)
        return tab

    def select_tab(self, tab: LuaEditorPane):
        if tab not in self.editor_tabs:
            return
        for t in self.editor_tabs:
            if t is tab:
                t.grid(row=0, column=0, sticky="nsew")
                t.tkraise()
            else:
                t.grid_forget()
        self.active_tab = tab
        self._render_tab_bar()
        tab.text.focus_set()

    def select_adjacent_tab(self, delta: int):
        if len(self.editor_tabs) < 2 or not self.active_tab:
            return
        idx = self.editor_tabs.index(self.active_tab)
        self.select_tab(self.editor_tabs[(idx + delta) % len(self.editor_tabs)])

    def close_tab(self, tab: LuaEditorPane | None = None) -> bool:
        tab = tab or self.active_tab
        if not tab or tab not in self.editor_tabs:
            return False

        if tab.is_dirty:
            ans = messagebox.askyesnocancel(
                "Chưa lưu thay đổi",
                f"Tệp '{tab.title}' có thay đổi chưa lưu. Lưu trước khi đóng?"
            )
            if ans is None:
                return False
            if ans:
                self.select_tab(tab)
                if not self.on_save_file():
                    return False

        self.closed_stack.append({
            "file_path": tab.file_path,
            "title": tab.title,
            "code": tab.get_code(),
        })
        if len(self.closed_stack) > 15:
            self.closed_stack.pop(0)

        idx = self.editor_tabs.index(tab)
        self.editor_tabs.remove(tab)
        tab.destroy()

        if self.editor_tabs:
            self.select_tab(self.editor_tabs[min(idx, len(self.editor_tabs) - 1)])
        else:
            self.active_tab = None
            self.add_new_tab(title="Script 1.lua", code="")
        return True

    def close_other_tabs(self, keep: LuaEditorPane):
        for t in list(self.editor_tabs):
            if t is not keep:
                if not self.close_tab(t):
                    break

    def close_all_tabs(self):
        for t in list(self.editor_tabs):
            if not self.close_tab(t):
                break

    def reopen_last_closed_tab(self):
        if not self.closed_stack:
            return
        item = self.closed_stack.pop()
        fp = item.get("file_path")
        if fp and os.path.exists(fp):
            self.open_script_in_tab(fp)
        else:
            self.add_new_tab(title=item.get("title"), code=item.get("code", ""))

    def open_script_in_tab(self, path: str):
        if not path or not os.path.exists(path):
            self.log(f"Không tìm thấy tệp: {path}", "err")
            return
        try:
            with open(path, "r", encoding="utf-8", errors="replace") as f:
                code = f.read()
        except OSError as e:
            self.log(f"Lỗi đọc tệp {os.path.basename(path)}: {e}", "err")
            return
        self.switch_section("code")
        # Nếu chỉ đang có 1 tab trống chưa sửa chưa có file, thay thế nó luôn cho gọn
        if (
            len(self.editor_tabs) == 1
            and self.active_tab
            and not self.active_tab.file_path
            and not self.active_tab.is_dirty
            and not self.active_tab.get_code().strip()
        ):
            self.active_tab.file_path = path
            self.active_tab.title = os.path.basename(path)
            self.active_tab.set_code(code, reset_saved=True)
            self._render_tab_bar()
            self._record_recent_file(path)
        else:
            self.add_new_tab(file_path=path, code=code)
        self.log(f"Đã mở: {os.path.basename(path)}", "info")

    def on_open_file_dialog(self):
        path = filedialog.askopenfilename(
            initialdir=self.scripts_dir,
            filetypes=[("Lua Script", "*.lua"), ("All Files", "*.*")]
        )
        if path:
            self.open_script_in_tab(path)

    def on_save_file(self) -> bool:
        tab = self.active_tab
        if not tab:
            return False
        if not tab.file_path:
            return self.on_save_as_file()
        try:
            with open(tab.file_path, "w", encoding="utf-8") as f:
                f.write(tab.get_code())
            tab.mark_saved()
            self._render_tab_bar()
            self.log(f"Đã lưu: {tab.title}", "ok")
            if self.active_section == "library":
                self._render_library_cards()
            return True
        except OSError as e:
            messagebox.showerror("Lỗi lưu tệp", str(e))
            return False

    def on_save_as_file(self) -> bool:
        tab = self.active_tab
        if not tab:
            return False
        path = filedialog.asksaveasfilename(
            initialdir=self.scripts_dir,
            initialfile=tab.title if tab.title.endswith(".lua") else f"{tab.title}.lua",
            defaultextension=".lua",
            filetypes=[("Lua Script", "*.lua")]
        )
        if not path:
            return False
        tab.file_path = path
        tab.title = os.path.basename(path)
        self._record_recent_file(path)
        return self.on_save_file()

    def open_quick_palette(self):
        dlg = getattr(self, "_quick_dlg", None)
        try:
            if dlg is not None and dlg.winfo_exists():
                dlg.focus_force()
                return
        except tk.TclError:
            pass

        hk_map = self._script_hotkey_map()
        pinned = {norm_path(p) for p in self.cfg.data["session"].get("pinned_scripts", [])}
        cache = self.__dict__.setdefault("_desc_cache", {})
        items = []
        for p in self.list_script_files():
            np_ = norm_path(p)
            try:
                mtime = os.path.getmtime(p)
            except OSError:
                mtime = 0
            hit = cache.get(np_)
            if not hit or hit[0] != mtime:
                hit = (mtime, extract_script_desc(p))
                cache[np_] = hit
            items.append({
                "path": p, "name": os.path.basename(p), "desc": hit[1],
                "hotkey": hk_map.get(np_, ""), "pinned": np_ in pinned,
            })
        items.sort(key=lambda x: (not x["pinned"], not x["hotkey"], x["name"].lower()))
        self._quick_dlg = QuickOpenDialog(self.root, items, self.open_script_in_tab, self.execute_script_path)

    # ========================================================================
    # TAB 2: PHÍM TẮT (KEYBOARD TRIGGERS)
    # ========================================================================
    def _build_hotkeys_section(self):
        sec = tk.Frame(self.content_stack, bg=THEME["bg_surface"], padx=14, pady=12)
        self.sections["hotkeys"] = sec

        # Thanh điều khiển đầu tab
        top = tk.Frame(sec, bg=THEME["bg_surface"])
        top.pack(fill=tk.X, pady=(0, 10))

        self.btn_hk_master = tk.Button(
            top, text="● Hotkey: ĐANG BẬT", command=self.toggle_master_hotkey,
            bg=THEME["bg_success"], fg=THEME["green"], activebackground=THEME["bg_hover"],
            relief="flat", padx=12, pady=6, font=("Segoe UI", 9, "bold"), cursor="hand2"
        )
        self.btn_hk_master.pack(side=tk.LEFT, padx=(0, 8))

        tk.Button(
            top, text="+ Thêm phím tắt", command=lambda: self.add_hotkey_for_script(""),
            bg=THEME["bg_active"], fg="#ffffff", activebackground=THEME["bg_active_hv"],
            relief="flat", padx=12, pady=6, font=("Segoe UI", 9, "bold"), cursor="hand2"
        ).pack(side=tk.LEFT, padx=(0, 12))

        self.lbl_hk_conflict = tk.Label(
            top, text="", bg=THEME["bg_surface"], fg=THEME["red"], font=("Segoe UI", 9, "bold")
        )
        self.lbl_hk_conflict.pack(side=tk.LEFT)

        # Bộ kiểm tra bàn phím trực tiếp
        live_box = tk.Frame(top, bg=THEME["bg_panel"], padx=10, pady=5)
        live_box.pack(side=tk.RIGHT)
        tk.Label(
            live_box, text="⌨ Test phím:", bg=THEME["bg_panel"], fg=THEME["fg_secondary"], font=("Segoe UI", 8)
        ).pack(side=tk.LEFT, padx=(0, 6))
        self.lbl_live_key = tk.Label(
            live_box, text="Chưa nhấn phím", bg=THEME["bg_app"], fg=THEME["accent"],
            font=("Consolas", 9, "bold"), padx=8, pady=2, width=18
        )
        self.lbl_live_key.pack(side=tk.LEFT)

        # Tiêu đề cột
        hdr = tk.Frame(sec, bg=THEME["bg_panel"], padx=10, pady=6)
        hdr.pack(fill=tk.X, pady=(0, 4))
        for txt, w in (
            ("Bật", 4), ("Tổ hợp phím", 16), ("Script kích hoạt", 26),
            ("Chế độ", 12), ("Script tắt (Toggle)", 22), ("Phạm vi", 12), ("Trễ(ms)", 8)
        ):
            tk.Label(
                hdr, text=txt, width=w, anchor="w", bg=THEME["bg_panel"],
                fg=THEME["fg_secondary"], font=("Segoe UI", 8, "bold")
            ).pack(side=tk.LEFT, padx=3)

        # Danh sách cuộn các dòng phím tắt
        list_wrap = tk.Frame(sec, bg=THEME["bg_surface"])
        list_wrap.pack(fill=tk.BOTH, expand=True)

        self.hk_canvas = tk.Canvas(list_wrap, bg=THEME["bg_surface"], highlightthickness=0, bd=0)
        sb = ttk.Scrollbar(list_wrap, orient=tk.VERTICAL, command=self.hk_canvas.yview)
        self.hk_list_frame = tk.Frame(self.hk_canvas, bg=THEME["bg_surface"])
        self.hk_list_frame.bind(
            "<Configure>", lambda _e: self.hk_canvas.configure(scrollregion=self.hk_canvas.bbox("all"))
        )
        self._hk_win = self.hk_canvas.create_window((0, 0), window=self.hk_list_frame, anchor="nw")
        self.hk_canvas.bind(
            "<Configure>", lambda e: self.hk_canvas.itemconfigure(self._hk_win, width=e.width)
        )
        self.hk_canvas.configure(yscrollcommand=sb.set)
        self.hk_canvas.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        self._bind_canvas_mousewheel(self.hk_canvas)
        sb.pack(side=tk.RIGHT, fill=tk.Y)

    def _bind_canvas_mousewheel(self, canvas: tk.Canvas):
        def _on_wheel(event):
            if IS_WIN:
                canvas.yview_scroll(int(-1 * (event.delta / 120)), "units")
            else:
                canvas.yview_scroll(-1 if event.delta > 0 else 1, "units")

        def _enter(_e):
            canvas.bind_all("<MouseWheel>", _on_wheel)

        def _leave(_e):
            canvas.unbind_all("<MouseWheel>")

        canvas.bind("<Enter>", _enter)
        canvas.bind("<Leave>", _leave)

    def _update_live_key_display(self, txt: str):
        if hasattr(self, "lbl_live_key"):
            self.lbl_live_key.configure(text=txt)

    def _available_script_choices(self, include_cleanup: bool = False) -> list[tuple[str, str]]:
        choices: list[tuple[str, str]] = []
        if include_cleanup:
            choices.append(("Dọn Hook Lua (mặc định)", SPECIAL_CLEANUP_HOOKS))
        else:
            choices.append(("[Tab đang mở]", SPECIAL_ACTIVE_TAB))
        for p in self.list_script_files():
            choices.append((os.path.basename(p), p))
        return choices

    def _find_hotkey_conflicts(self) -> set[tuple[tuple[str, ...], int]]:
        seen: dict[tuple[tuple[str, ...], int], int] = {}
        for hk in self.cfg.data["hotkeys"]:
            if not hk.get("enabled") or not hk.get("vk"):
                continue
            sig = (tuple(sorted(hk.get("modifiers", []))), hk["vk"])
            seen[sig] = seen.get(sig, 0) + 1
        return {sig for sig, c in seen.items() if c > 1}

    def _render_hotkeys_list(self):
        for w in self.hk_list_frame.winfo_children():
            w.destroy()

        hotkeys = self.cfg.data["hotkeys"]
        conflicts = self._find_hotkey_conflicts()
        self.lbl_hk_conflict.configure(
            text="⚠ Phát hiện phím tắt bị trùng nhau!" if conflicts else ""
        )

        if not hotkeys:
            empty = tk.Frame(self.hk_list_frame, bg=THEME["bg_card"], padx=24, pady=32)
            empty.pack(fill=tk.X, pady=12)
            tk.Label(
                empty, text="Chưa có phím tắt nào được thiết lập.",
                bg=THEME["bg_card"], fg=THEME["fg_primary"], font=("Segoe UI", 11, "bold")
            ).pack()
            tk.Label(
                empty, text="Nhấn '+ Thêm phím tắt' để gán phím bàn phím hoặc chuột (F1–F12, Alt+Q, Chuột Trái/Phải/Giữa, Mouse4/5...) kích hoạt script ngay trong game.",
                bg=THEME["bg_card"], fg=THEME["fg_secondary"], font=("Segoe UI", 9), pady=6
            ).pack()
            self._refresh_hotkey_status_ui()
            return

        main_choices = self._available_script_choices(include_cleanup=False)
        off_choices  = self._available_script_choices(include_cleanup=True)
        main_labels = [c[0] for c in main_choices]
        main_by_lbl = {c[0]: c[1] for c in main_choices}
        off_labels  = [c[0] for c in off_choices]
        off_by_lbl  = {c[0]: c[1] for c in off_choices}

        for hk in hotkeys:
            row = tk.Frame(
                self.hk_list_frame, bg=THEME["bg_card"], padx=10, pady=7,
                highlightbackground=THEME["border"], highlightthickness=1
            )
            row.pack(fill=tk.X, pady=3)

            # 1. Checkbox Bật
            var_en = tk.BooleanVar(value=hk["enabled"])
            tk.Checkbutton(
                row, variable=var_en, bg=THEME["bg_card"], selectcolor=THEME["bg_app"],
                activebackground=THEME["bg_card"],
                command=lambda h=hk, v=var_en: self._update_hotkey_field(h, "enabled", v.get())
            ).pack(side=tk.LEFT, padx=(0, 8))

            # 2. Keycap nút ghi phím
            sig = (tuple(sorted(hk.get("modifiers", []))), hk.get("vk", 0))
            is_conf = sig in conflicts and hk.get("enabled")
            key_lbl = format_hotkey_label(hk.get("modifiers", []), hk.get("vk", 0))
            tk.Button(
                row, text=key_lbl, width=15,
                command=lambda h=hk: self._capture_hotkey_for_item(h),
                bg=THEME["bg_danger"] if is_conf else THEME["bg_app"],
                fg="#fecaca" if is_conf else (THEME["accent"] if hk.get("vk") else THEME["fg_muted"]),
                activebackground=THEME["bg_hover"], relief="flat",
                font=("Consolas", 9, "bold"), pady=3, cursor="hand2"
            ).pack(side=tk.LEFT, padx=(0, 8))

            # 3. Chọn Script chính
            cur_main_lbl = self._path_to_choice_label(hk["script_path"], main_choices)
            var_main = tk.StringVar(value=cur_main_lbl)
            cb_main = ttk.Combobox(row, textvariable=var_main, values=main_labels, state="readonly", width=24)
            cb_main.pack(side=tk.LEFT, padx=(0, 8))
            cb_main.bind(
                "<<ComboboxSelected>>",
                lambda _e, h=hk, v=var_main: self._update_hotkey_field(h, "script_path", main_by_lbl.get(v.get(), ""))
            )

            # 4. Chế độ Run / Toggle
            mode_lbl = "Bật/Tắt" if hk["mode"] == "toggle" else "1 chạm"
            var_mode = tk.StringVar(value=mode_lbl)
            cb_mode = ttk.Combobox(row, textvariable=var_mode, values=("1 chạm", "Bật/Tắt"), state="readonly", width=9)
            cb_mode.pack(side=tk.LEFT, padx=(0, 8))
            cb_mode.bind(
                "<<ComboboxSelected>>",
                lambda _e, h=hk, v=var_mode: self._update_hotkey_field(
                    h, "mode", "toggle" if v.get() == "Bật/Tắt" else "run"
                )
            )

            # 5. Script tắt (khi ở chế độ Toggle)
            if hk["mode"] == "toggle":
                cur_off_lbl = self._path_to_choice_label(hk.get("off_script_path", SPECIAL_CLEANUP_HOOKS), off_choices)
                var_off = tk.StringVar(value=cur_off_lbl)
                cb_off = ttk.Combobox(row, textvariable=var_off, values=off_labels, state="readonly", width=20)
                cb_off.pack(side=tk.LEFT, padx=(0, 8))
                cb_off.bind(
                    "<<ComboboxSelected>>",
                    lambda _e, h=hk, v=var_off: self._update_hotkey_field(
                        h, "off_script_path", off_by_lbl.get(v.get(), SPECIAL_CLEANUP_HOOKS)
                    )
                )
            else:
                tk.Label(
                    row, text="—", width=22, anchor="center",
                    bg=THEME["bg_card"], fg=THEME["fg_muted"]
                ).pack(side=tk.LEFT, padx=(0, 8))

            # 6. Phạm vi (Chỉ trong game / Toàn cục)
            scope_lbl = "Trong game" if hk["scope"] == "game" else "Toàn cục"
            var_scope = tk.StringVar(value=scope_lbl)
            cb_scope = ttk.Combobox(row, textvariable=var_scope, values=("Trong game", "Toàn cục"), state="readonly", width=10)
            cb_scope.pack(side=tk.LEFT, padx=(0, 8))
            cb_scope.bind(
                "<<ComboboxSelected>>",
                lambda _e, h=hk, v=var_scope: self._update_hotkey_field(
                    h, "scope", "game" if v.get() == "Trong game" else "global"
                )
            )

            # 7. Cooldown ms
            var_cd = tk.StringVar(value=str(hk.get("cooldown_ms", 250)))
            ent_cd = tk.Entry(
                row, textvariable=var_cd, width=6, bg=THEME["bg_app"], fg=THEME["fg_primary"],
                insertbackground=THEME["fg_primary"], relief="flat", justify="center", font=("Consolas", 9)
            )
            ent_cd.pack(side=tk.LEFT, padx=(0, 8), ipady=3)
            ent_cd.bind("<FocusOut>", lambda _e, h=hk, v=var_cd: self._save_hotkey_cooldown(h, v))
            ent_cd.bind("<Return>", lambda _e, h=hk, v=var_cd: self._save_hotkey_cooldown(h, v))

            # 8. Trạng thái Toggle + Nút Xóa
            if hk["mode"] == "toggle":
                is_on = self.hotkey_toggle_state.get(hk["id"], False)
                tk.Label(
                    row, text="ON" if is_on else "OFF", width=4,
                    bg=THEME["bg_success"] if is_on else THEME["bg_panel"],
                    fg=THEME["green"] if is_on else THEME["fg_muted"],
                    font=("Consolas", 8, "bold"), pady=2
                ).pack(side=tk.LEFT, padx=(0, 6))

            tk.Button(
                row, text="✕", command=lambda h=hk: self._delete_hotkey(h["id"]),
                bg=THEME["bg_card"], fg=THEME["fg_muted"],
                activebackground=THEME["bg_danger"], activeforeground="#ffffff",
                relief="flat", padx=7, pady=2, cursor="hand2"
            ).pack(side=tk.RIGHT)

        self._refresh_hotkey_status_ui()

    @staticmethod
    def _path_to_choice_label(path: str, choices: list[tuple[str, str]]) -> str:
        if path in (SPECIAL_ACTIVE_TAB, SPECIAL_CLEANUP_HOOKS):
            for lbl, val in choices:
                if val == path:
                    return lbl
        np = norm_path(path)
        for lbl, val in choices:
            if val not in (SPECIAL_ACTIVE_TAB, SPECIAL_CLEANUP_HOOKS) and norm_path(val) == np:
                return lbl
        return os.path.basename(path) if path else choices[0][0]

    def _update_hotkey_field(self, hk: dict, key: str, value):
        if (
            key == "scope"
            and value == "global"
            and hk.get("vk") in PRIMARY_MOUSE_VKS
            and not hk.get("modifiers")
        ):
            lbl = format_hotkey_label([], hk.get("vk", 0))
            ok = messagebox.askyesno(
                "Cảnh báo phạm vi Toàn cục",
                f"Phím '{lbl}' đơn lẻ ở chế độ 'Toàn cục' sẽ kích hoạt script trên mọi cú click ngoài Windows.\n\n"
                "Bạn vẫn muốn chuyển sang 'Toàn cục'?"
            )
            if not ok:
                self._render_hotkeys_list()
                return
        hk[key] = value
        self.cfg.save()
        self._render_hotkeys_list()

    def _save_hotkey_cooldown(self, hk: dict, var_cd: tk.StringVar):
        try:
            val = max(50, int(var_cd.get().strip()))
        except ValueError:
            val = 250
        hk["cooldown_ms"] = val
        var_cd.set(str(val))
        self.cfg.save()

    def _capture_hotkey_for_item(self, hk: dict):
        self.hotkey_engine.set_paused(True)
        try:
            cur_lbl = format_hotkey_label(hk.get("modifiers", []), hk.get("vk", 0))
            dlg = KeyCaptureDialog(self.root, current_label=cur_lbl)
            self.root.wait_window(dlg)
            if dlg.result is not None:
                mods, vk = dlg.result
                hk["modifiers"] = mods
                hk["vk"] = vk
                if vk in PRIMARY_MOUSE_VKS and not mods and hk.get("scope") == "global":
                    hk["scope"] = "game"
                    self.log(
                        f"Đã tự chuyển '{format_hotkey_label(mods, vk)}' sang phạm vi 'Trong game' để tránh bấm nhầm ngoài Windows.",
                        "warn"
                    )
                self.cfg.save()
        finally:
            self.hotkey_engine.set_paused(False)
        self._render_hotkeys_list()

    def add_hotkey_for_script(self, script_path: str):
        default_script = script_path or SPECIAL_ACTIVE_TAB
        new_hk = {
            "id": f"hk_{int(time.time() * 1000)}_{len(self.cfg.data['hotkeys'])}",
            "enabled": True,
            "script_path": default_script,
            "modifiers": [],
            "vk": 0,
            "mode": "run",
            "off_script_path": SPECIAL_CLEANUP_HOOKS,
            "scope": self.cfg.get_setting("hotkey_default_scope", "game"),
            "cooldown_ms": int(self.cfg.get_setting("hotkey_default_cooldown_ms", 250)),
        }
        self.cfg.data["hotkeys"].append(new_hk)
        self.cfg.save()
        self.switch_section("hotkeys")
        self._capture_hotkey_for_item(new_hk)

    def _delete_hotkey(self, hk_id: str):
        self.cfg.data["hotkeys"] = [h for h in self.cfg.data["hotkeys"] if h["id"] != hk_id]
        self.hotkey_toggle_state.pop(hk_id, None)
        self.cfg.save()
        self._render_hotkeys_list()

    def toggle_master_hotkey(self):
        cur = bool(self.cfg.get_setting("hotkey_master_enabled", True))
        self.cfg.set_setting("hotkey_master_enabled", not cur)
        self._refresh_hotkey_status_ui()
        self.log(f"Hệ thống phím tắt đã {'BẬT' if not cur else 'TẮT'}.", "hotkey")

    def _refresh_hotkey_status_ui(self):
        on = bool(self.cfg.get_setting("hotkey_master_enabled", True))
        active_n = sum(1 for h in self.cfg.data["hotkeys"] if h.get("enabled") and h.get("vk"))
        scope_txt = "Trong game" if self.cfg.get_setting("hotkey_default_scope", "game") == "game" else "Toàn cục"

        if hasattr(self, "btn_hk_master"):
            self.btn_hk_master.configure(
                text="● Hotkey: ĐANG BẬT" if on else "○ Hotkey: ĐÃ TẮT",
                bg=THEME["bg_success"] if on else THEME["bg_panel"],
                fg=THEME["green"] if on else THEME["fg_muted"],
            )
        self.btn_status_hk.configure(
            text=f"⌨ Hotkey: {'BẬT' if on else 'TẮT'} ({active_n} phím • {scope_txt})",
            fg=THEME["green"] if on else THEME["fg_muted"],
        )
        self._update_nav_styles()

    def _on_hotkey_triggered(self, hk: dict):
        key_lbl = format_hotkey_label(hk.get("modifiers", []), hk.get("vk", 0))
        if hk.get("mode") == "toggle":
            cur_on = self.hotkey_toggle_state.get(hk["id"], False)
            next_on = not cur_on
            target = hk["script_path"] if next_on else hk.get("off_script_path", SPECIAL_CLEANUP_HOOKS)
            tag = f"Hotkey {key_lbl} → {'BẬT' if next_on else 'TẮT'}"
            self.hotkey_toggle_state[hk["id"]] = next_on
            if self.active_section == "hotkeys":
                self._render_hotkeys_list()
        else:
            target = hk["script_path"]
            tag = f"Hotkey {key_lbl}"

        self.log(f"[{tag}] Đang kích hoạt...", "hotkey")
        self.execute_script_path(target, source_tag=tag)

    # ========================================================================
    # TAB 3: THƯ VIỆN & CHẠY NHANH (LIBRARY / QUICK DECK)
    # ========================================================================
    def _build_library_section(self):
        sec = tk.Frame(self.content_stack, bg=THEME["bg_surface"], padx=14, pady=12)
        self.sections["library"] = sec

        top = tk.Frame(sec, bg=THEME["bg_surface"])
        top.pack(fill=tk.X, pady=(0, 10))

        search_box = tk.Frame(top, bg=THEME["bg_app"], highlightbackground=THEME["border"], highlightthickness=1)
        search_box.pack(side=tk.LEFT, padx=(0, 10))
        tk.Label(search_box, text="🔍", bg=THEME["bg_app"], fg=THEME["fg_muted"], padx=6).pack(side=tk.LEFT)
        tk.Entry(
            search_box, textvariable=self.var_lib_search, width=28,
            bg=THEME["bg_app"], fg=THEME["fg_primary"], insertbackground=THEME["fg_primary"],
            relief="flat", font=("Segoe UI", 9)
        ).pack(side=tk.LEFT, ipady=4, padx=(0, 6))
        self.var_lib_search.trace_add("write", lambda *_: self._render_library_cards())

        self.lib_filter_btns: dict[str, tk.Button] = {}
        for key, lbl in (("all", "Tất cả"), ("pinned", "★ Đã ghim"), ("hotkey", "⌨ Có phím tắt")):
            b = tk.Button(
                top, text=lbl, command=lambda k=key: self._set_lib_filter(k),
                bg=THEME["bg_panel"], fg=THEME["fg_secondary"],
                activebackground=THEME["bg_hover"], relief="flat", padx=10, pady=5,
                font=("Segoe UI", 8, "bold"), cursor="hand2"
            )
            b.pack(side=tk.LEFT, padx=(0, 4))
            self.lib_filter_btns[key] = b

        tk.Button(
            top, text="↻", command=self._render_library_cards, width=3,
            bg=THEME["bg_panel"], fg=THEME["fg_primary"], activebackground=THEME["bg_hover"],
            relief="flat", pady=5, cursor="hand2"
        ).pack(side=tk.RIGHT, padx=(4, 0))
        tk.Button(
            top, text="Mở thư mục", command=self._open_scripts_folder,
            bg=THEME["bg_panel"], fg=THEME["fg_secondary"], activebackground=THEME["bg_hover"],
            relief="flat", padx=10, pady=5, cursor="hand2"
        ).pack(side=tk.RIGHT, padx=(4, 0))
        tk.Button(
            top, text="Nhập .lua", command=self._import_script_file,
            bg=THEME["bg_panel"], fg=THEME["fg_primary"], activebackground=THEME["bg_hover"],
            relief="flat", padx=10, pady=5, cursor="hand2"
        ).pack(side=tk.RIGHT, padx=(4, 0))
        tk.Button(
            top, text="+ Script mới", command=self.on_new_script_file,
            bg=THEME["bg_active"], fg="#ffffff", activebackground=THEME["bg_active_hv"],
            relief="flat", padx=12, pady=5, font=("Segoe UI", 9, "bold"), cursor="hand2"
        ).pack(side=tk.RIGHT)

        # Vùng lưới thẻ có thanh cuộn
        grid_wrap = tk.Frame(sec, bg=THEME["bg_surface"])
        grid_wrap.pack(fill=tk.BOTH, expand=True)

        self.lib_canvas = tk.Canvas(grid_wrap, bg=THEME["bg_surface"], highlightthickness=0, bd=0)
        sb = ttk.Scrollbar(grid_wrap, orient=tk.VERTICAL, command=self.lib_canvas.yview)
        self.lib_grid = tk.Frame(self.lib_canvas, bg=THEME["bg_surface"])
        self.lib_grid.bind(
            "<Configure>", lambda _e: self.lib_canvas.configure(scrollregion=self.lib_canvas.bbox("all"))
        )
        self._lib_win = self.lib_canvas.create_window((0, 0), window=self.lib_grid, anchor="nw")
        self.lib_canvas.bind("<Configure>", self._on_lib_canvas_resize)
        self.lib_canvas.configure(yscrollcommand=sb.set)
        self.lib_canvas.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        self._bind_canvas_mousewheel(self.lib_canvas)
        sb.pack(side=tk.RIGHT, fill=tk.Y)

        self._update_lib_filter_styles()

    def _on_lib_canvas_resize(self, event):
        self.lib_canvas.itemconfigure(self._lib_win, width=event.width)
        cols = max(1, event.width // 320)
        if cols != self._lib_cols:
            self._lib_cols = cols
            if self._lib_resize_job:
                self.root.after_cancel(self._lib_resize_job)
            self._lib_resize_job = self.root.after(80, self._render_library_cards)

    def _set_lib_filter(self, key: str):
        self.lib_filter = key
        self._update_lib_filter_styles()
        self._render_library_cards()

    def _update_lib_filter_styles(self):
        for k, b in self.lib_filter_btns.items():
            active = (k == self.lib_filter)
            b.configure(
                bg=THEME["bg_active"] if active else THEME["bg_panel"],
                fg="#ffffff" if active else THEME["fg_secondary"]
            )

    def _render_library_cards(self):
        for w in self.lib_grid.winfo_children():
            w.destroy()

        files = self.list_script_files()
        hk_map = self._script_hotkey_map()
        pinned_set = {norm_path(p) for p in self.cfg.data["session"].get("pinned_scripts", [])}
        q = self.var_lib_search.get().strip().lower()

        filtered = []
        for p in files:
            np = norm_path(p)
            is_pin = np in pinned_set
            hk = hk_map.get(np, "")
            if self.lib_filter == "pinned" and not is_pin:
                continue
            if self.lib_filter == "hotkey" and not hk:
                continue
            desc = extract_script_desc(p)
            name = os.path.basename(p)
            if q and q not in (name + " " + desc + " " + hk).lower():
                continue
            filtered.append((p, name, desc, hk, is_pin))

        filtered.sort(key=lambda x: (not x[4], x[1].lower()))

        if not filtered:
            empty = tk.Frame(self.lib_grid, bg=THEME["bg_card"], padx=24, pady=32)
            empty.pack(fill=tk.X, pady=12)
            tk.Label(
                empty, text="Không có script nào phù hợp trong thư mục scripts\\.",
                bg=THEME["bg_card"], fg=THEME["fg_secondary"], font=("Segoe UI", 10)
            ).pack()
            return

        cols = max(1, self._lib_cols or 3)
        for c in range(cols):
            self.lib_grid.columnconfigure(c, weight=1, uniform="libcard")

        for idx, (path, name, desc, hk, is_pin) in enumerate(filtered):
            r, c = divmod(idx, cols)
            card = tk.Frame(
                self.lib_grid, bg=THEME["bg_card"], padx=12, pady=10,
                highlightbackground=THEME["border"], highlightthickness=1
            )
            card.grid(row=r, column=c, sticky="nsew", padx=5, pady=5)

            top = tk.Frame(card, bg=THEME["bg_card"])
            top.pack(fill=tk.X)
            tk.Label(
                top, text=name, bg=THEME["bg_card"], fg=THEME["fg_primary"],
                font=("Consolas", 10, "bold"), anchor="w"
            ).pack(side=tk.LEFT, fill=tk.X, expand=True)

            if hk:
                tk.Label(
                    top, text=hk, bg=THEME["bg_app"], fg=THEME["accent"],
                    font=("Consolas", 8, "bold"), padx=6, pady=1
                ).pack(side=tk.RIGHT, padx=(4, 0))

            tk.Button(
                top, text="★" if is_pin else "☆", command=lambda p=path: self._toggle_pin_script(p),
                bg=THEME["bg_card"], fg=THEME["yellow"] if is_pin else THEME["fg_muted"],
                activebackground=THEME["bg_hover"], relief="flat", bd=0, font=("Segoe UI", 11), cursor="hand2"
            ).pack(side=tk.RIGHT)

            tk.Label(
                card, text=desc, bg=THEME["bg_card"], fg=THEME["fg_secondary"],
                font=("Segoe UI", 8), anchor="w", justify=tk.LEFT, wraplength=270
            ).pack(fill=tk.X, pady=(6, 10))

            bar = tk.Frame(card, bg=THEME["bg_card"])
            bar.pack(fill=tk.X)

            tk.Button(
                bar, text="▶ Chạy", command=lambda p=path: self.execute_script_path(p),
                bg=THEME["bg_active"], fg="#ffffff", activebackground=THEME["bg_active_hv"],
                relief="flat", padx=10, pady=3, font=("Segoe UI", 8, "bold"), cursor="hand2"
            ).pack(side=tk.LEFT, padx=(0, 5))

            tk.Button(
                bar, text="✎ Sửa", command=lambda p=path: self.open_script_in_tab(p),
                bg=THEME["bg_panel"], fg=THEME["fg_primary"], activebackground=THEME["bg_hover"],
                relief="flat", padx=10, pady=3, font=("Segoe UI", 8), cursor="hand2"
            ).pack(side=tk.LEFT, padx=(0, 5))

            more_btn = tk.Button(
                bar, text="⋯", bg=THEME["bg_panel"], fg=THEME["fg_secondary"],
                activebackground=THEME["bg_hover"], relief="flat", padx=8, pady=3, cursor="hand2"
            )
            more_btn.configure(command=lambda b=more_btn, p=path: self._show_script_card_menu(b, p))
            more_btn.pack(side=tk.RIGHT)

    def _show_script_card_menu(self, btn, path: str):
        menu = tk.Menu(
            self.root, tearoff=0, bg=THEME["bg_panel"], fg=THEME["fg_primary"],
            activebackground=THEME["bg_active"], activeforeground="#ffffff"
        )
        menu.add_command(label="⌨ Gán phím tắt", command=lambda: self.add_hotkey_for_script(path))
        menu.add_command(label="Đổi tên...", command=lambda: self.rename_script_file(path))
        menu.add_command(label="Nhân bản (Duplicate)", command=lambda: self.duplicate_script_file(path))
        menu.add_separator()
        menu.add_command(label="Xóa tệp", command=lambda: self.delete_script_file(path))
        menu.tk_popup(btn.winfo_rootx(), btn.winfo_rooty() + btn.winfo_height())

    def _toggle_pin_script(self, path: str):
        pins = self.cfg.data["session"].get("pinned_scripts", [])
        np = norm_path(path)
        new_pins = [p for p in pins if norm_path(p) != np]
        if len(new_pins) == len(pins):
            new_pins.append(path)
        self.cfg.data["session"]["pinned_scripts"] = new_pins
        self.cfg.save()
        self._render_library_cards()

    def on_new_script_file(self):
        name = simpledialog.askstring("Tạo script mới", "Nhập tên tệp (ví dụ: skill.lua):", parent=self.root)
        if not name:
            return
        name = name.strip()
        if not name.lower().endswith(".lua"):
            name += ".lua"
        path = os.path.join(self.scripts_dir, name)
        if not os.path.exists(path):
            with open(path, "w", encoding="utf-8") as f:
                f.write(f"-- @desc Mô tả ngắn cho {name}\nprint(\"{name} OK\")\n")
        self.open_script_in_tab(path)
        if self.active_section == "library":
            self._render_library_cards()

    def _import_script_file(self):
        src = filedialog.askopenfilename(filetypes=[("Lua Script", "*.lua"), ("All Files", "*.*")])
        if not src:
            return
        dst = os.path.join(self.scripts_dir, os.path.basename(src))
        if norm_path(src) != norm_path(dst):
            if os.path.exists(dst) and not messagebox.askyesno("Ghi đè", f"'{os.path.basename(dst)}' đã tồn tại. Ghi đè?"):
                return
            try:
                shutil.copy2(src, dst)
            except OSError as e:
                messagebox.showerror("Lỗi nhập tệp", str(e))
                return
        self._render_library_cards()
        self.log(f"Đã nhập vào thư viện: {os.path.basename(dst)}", "ok")

    def rename_script_file(self, old_path: str):
        old_name = os.path.basename(old_path)
        new_name = simpledialog.askstring("Đổi tên script", "Tên tệp mới:", initialvalue=old_name, parent=self.root)
        if not new_name or new_name.strip() == old_name:
            return
        new_name = new_name.strip()
        if not new_name.lower().endswith(".lua"):
            new_name += ".lua"
        new_path = os.path.join(os.path.dirname(old_path), new_name)
        try:
            os.rename(old_path, new_path)
        except OSError as e:
            messagebox.showerror("Lỗi đổi tên", str(e))
            return

        old_np = norm_path(old_path)
        # Đồng bộ tab đang mở
        for tab in self.editor_tabs:
            if tab.file_path and norm_path(tab.file_path) == old_np:
                tab.file_path = new_path
                tab.title = new_name
        # Đồng bộ phím tắt
        for hk in self.cfg.data["hotkeys"]:
            if norm_path(hk.get("script_path", "")) == old_np:
                hk["script_path"] = new_path
            if norm_path(hk.get("off_script_path", "")) == old_np:
                hk["off_script_path"] = new_path
        # Đồng bộ ghim
        self.cfg.data["session"]["pinned_scripts"] = [
            new_path if norm_path(p) == old_np else p
            for p in self.cfg.data["session"].get("pinned_scripts", [])
        ]
        self.cfg.save()
        self._render_tab_bar()
        self._render_library_cards()
        self.log(f"Đã đổi tên: {old_name} → {new_name}", "info")

    def duplicate_script_file(self, path: str):
        stem, ext = os.path.splitext(os.path.basename(path))
        idx = 2
        while True:
            cand = os.path.join(os.path.dirname(path), f"{stem}_{idx}{ext}")
            if not os.path.exists(cand):
                break
            idx += 1
        try:
            shutil.copy2(path, cand)
            self._render_library_cards()
            self.log(f"Đã nhân bản thành: {os.path.basename(cand)}", "info")
        except OSError as e:
            messagebox.showerror("Lỗi nhân bản", str(e))

    def delete_script_file(self, path: str):
        name = os.path.basename(path)
        if not messagebox.askyesno("Xác nhận xóa", f"Xóa tệp '{name}' khỏi thư mục scripts\\?"):
            return
        try:
            os.remove(path)
        except OSError as e:
            messagebox.showerror("Lỗi xóa tệp", str(e))
            return

        np = norm_path(path)
        for tab in self.editor_tabs:
            if tab.file_path and norm_path(tab.file_path) == np:
                tab.file_path = None
                tab.is_dirty = True
        self.cfg.data["session"]["pinned_scripts"] = [
            p for p in self.cfg.data["session"].get("pinned_scripts", []) if norm_path(p) != np
        ]
        self.cfg.save()
        self._render_tab_bar()
        self._render_library_cards()
        self.log(f"Đã xóa tệp: {name}", "warn")

    def _open_scripts_folder(self):
        if IS_WIN:
            os.startfile(self.scripts_dir)

    def _reveal_in_explorer(self, path: str):
        if IS_WIN and os.path.exists(path):
            subprocess.Popen(["explorer", "/select,", os.path.normpath(path)])

    # ========================================================================
    # TAB 4: CÀI ĐẶT (SETTINGS)
    # ========================================================================
    def _build_settings_section(self):
        sec = tk.Frame(self.content_stack, bg=THEME["bg_surface"], padx=24, pady=16)
        self.sections["settings"] = sec

        container = tk.Frame(sec, bg=THEME["bg_surface"])
        container.pack(fill=tk.BOTH, expand=True)

        # Khởi tạo biến setting
        s = self.cfg.data["settings"]
        self.var_set_auto_attach     = tk.BooleanVar(value=s.get("auto_attach", False))
        self.var_set_auto_attach_all = tk.BooleanVar(value=s.get("auto_attach_all", True))
        self.var_set_unload_exit     = tk.BooleanVar(value=s.get("unload_on_exit", True))
        self.var_set_block_loop      = tk.BooleanVar(value=s.get("block_infinite_loop", True))
        self.var_set_guard_ms        = tk.StringVar(value=str(s.get("guard_timeout_ms", 2500)))
        self.var_set_track_globals   = tk.BooleanVar(value=s.get("track_stop_globals", True))
        self.var_set_game_exe        = tk.StringVar(value=str(s.get("game_exe_path", "")))
        self.var_set_game_args       = tk.StringVar(value=str(s.get("game_launch_args", "parenthwnd=0")))
        self.var_set_hk_scope        = tk.StringVar(value="Chỉ trong game" if s.get("hotkey_default_scope", "game") == "game" else "Toàn cục")
        self.var_set_hk_poll         = tk.StringVar(value=str(s.get("hotkey_poll_ms", 20)))
        self.var_set_hk_cd           = tk.StringVar(value=str(s.get("hotkey_default_cooldown_ms", 250)))
        self.var_set_hk_prefer_tab   = tk.BooleanVar(value=s.get("hotkey_prefer_tab_buffer", True))
        self.var_set_font_size       = tk.StringVar(value=str(s.get("editor_font_size", 11)))
        self.var_set_restore         = tk.BooleanVar(value=s.get("restore_session", True))
        self.var_set_autosave_run    = tk.BooleanVar(value=s.get("auto_save_on_run", False))
        self.var_set_log_max         = tk.StringVar(value=str(s.get("log_max_lines", 1000)))

        # Nhóm 1: Kết nối, Hook & Multi-Tab Game
        c1 = self._make_settings_card(container, "Kết nối, Hook & Bảo vệ Thực thi")
        self._add_setting_check(c1, "Tự động Attach/Inject khi phát hiện MiniGameApp.exe", self.var_set_auto_attach, "auto_attach")
        self._add_setting_check(c1, "Tự động Attach tất cả cửa sổ MiniGameApp mới mở (Multi-Tab)", self.var_set_auto_attach_all, "auto_attach_all")
        self._add_setting_check(c1, "Tự động gỡ Hook (CMD_UNLOAD) khi đóng Launcher", self.var_set_unload_exit, "unload_on_exit")
        self._add_setting_check(c1, "Bảo vệ chống treo game (Lua Hook Guard ngắt script vượt ngưỡng frame)", self.var_set_block_loop, "block_infinite_loop")
        self._add_setting_number(c1, "Ngưỡng ngắt Main Thread mỗi frame (ms, 500–15000):", self.var_set_guard_ms, "guard_timeout_ms", 500, 15000)
        self._add_setting_check(c1, "Tự động theo dõi biến cờ (_G.*_enabled / generation) để tắt khi nhấn Stop All", self.var_set_track_globals, "track_stop_globals")

        exe_row = tk.Frame(c1, bg=THEME["bg_card"])
        exe_row.pack(fill=tk.X, pady=(6, 2))
        tk.Label(exe_row, text="Đường dẫn MiniGameApp.exe:", bg=THEME["bg_card"], fg=THEME["fg_primary"], font=("Segoe UI", 9)).pack(side=tk.LEFT)
        tk.Button(
            exe_row, text="Chọn...", command=self._browse_game_exe,
            bg=THEME["bg_panel"], fg=THEME["fg_primary"], activebackground=THEME["bg_hover"],
            relief="flat", padx=8, pady=2, font=("Segoe UI", 8), cursor="hand2"
        ).pack(side=tk.RIGHT, padx=(4, 0))
        ent_exe = tk.Entry(
            exe_row, textvariable=self.var_set_game_exe, width=36,
            bg=THEME["bg_app"], fg=THEME["fg_primary"], insertbackground=THEME["fg_primary"],
            relief="flat", font=("Consolas", 8)
        )
        ent_exe.pack(side=tk.RIGHT, ipady=3)
        ent_exe.bind("<FocusOut>", lambda _e: self._apply_setting("game_exe_path", self.var_set_game_exe.get().strip()))
        ent_exe.bind("<Return>", lambda _e: self._apply_setting("game_exe_path", self.var_set_game_exe.get().strip()))

        arg_row = tk.Frame(c1, bg=THEME["bg_card"])
        arg_row.pack(fill=tk.X, pady=4)
        tk.Label(arg_row, text="Tham số mở nhiều cửa sổ game:", bg=THEME["bg_card"], fg=THEME["fg_primary"], font=("Segoe UI", 9)).pack(side=tk.LEFT)
        ent_arg = tk.Entry(
            arg_row, textvariable=self.var_set_game_args, width=22,
            bg=THEME["bg_app"], fg=THEME["fg_primary"], insertbackground=THEME["fg_primary"],
            relief="flat", font=("Consolas", 9)
        )
        ent_arg.pack(side=tk.RIGHT, ipady=3)
        ent_arg.bind("<FocusOut>", lambda _e: self._apply_setting("game_launch_args", self.var_set_game_args.get().strip()))
        ent_arg.bind("<Return>", lambda _e: self._apply_setting("game_launch_args", self.var_set_game_args.get().strip()))

        # Nhóm 2: Bàn phím & Hotkey
        c2 = self._make_settings_card(container, "Bàn phím & Kích hoạt Script")
        self._add_setting_combo(
            c2, "Phạm vi mặc định cho phím tắt mới:", self.var_set_hk_scope,
            ("Chỉ trong game", "Toàn cục"),
            lambda v: self._apply_setting("hotkey_default_scope", "game" if v == "Chỉ trong game" else "global")
        )
        self._add_setting_number(c2, "Chu kỳ quét phím Win32 (ms, 10–100):", self.var_set_hk_poll, "hotkey_poll_ms", 10, 100)
        self._add_setting_number(c2, "Cooldown chống dội mặc định (ms):", self.var_set_hk_cd, "hotkey_default_cooldown_ms", 50, 5000)
        self._add_setting_check(
            c2, "Ưu tiên chạy mã đang sửa trong Tab nếu file đó đang được mở",
            self.var_set_hk_prefer_tab, "hotkey_prefer_tab_buffer"
        )

        # Nhóm 3: Trình soạn thảo & Phiên
        c3 = self._make_settings_card(container, "Trình soạn thảo & Phiên làm việc")
        self._add_setting_number(c3, "Cỡ chữ mã Lua (pt, 8–22):", self.var_set_font_size, "editor_font_size", 8, 22, on_change=self._apply_editor_font_size)
        self._add_setting_number(c3, "Số dòng tối đa lưu trong Console:", self.var_set_log_max, "log_max_lines", 100, 5000)
        self._add_setting_check(c3, "Khôi phục các tab đang mở ở lần khởi động tiếp theo", self.var_set_restore, "restore_session")
        self._add_setting_check(c3, "Tự động lưu tab trước khi nhấn Chạy (F5)", self.var_set_autosave_run, "auto_save_on_run")

    def _make_settings_card(self, parent, title: str) -> tk.Frame:
        card = tk.Frame(
            parent, bg=THEME["bg_card"], padx=16, pady=12,
            highlightbackground=THEME["border"], highlightthickness=1
        )
        card.pack(fill=tk.X, pady=(0, 12))
        tk.Label(
            card, text=title, bg=THEME["bg_card"], fg=THEME["accent"], font=("Segoe UI", 10, "bold")
        ).pack(anchor="w", pady=(0, 8))
        return card

    def _add_setting_check(self, parent, text: str, var: tk.BooleanVar, key: str):
        tk.Checkbutton(
            parent, text=text, variable=var,
            bg=THEME["bg_card"], fg=THEME["fg_primary"], selectcolor=THEME["bg_app"],
            activebackground=THEME["bg_card"], activeforeground=THEME["fg_primary"],
            font=("Segoe UI", 9), anchor="w",
            command=lambda: self._apply_setting(key, var.get())
        ).pack(fill=tk.X, pady=2)

    def _add_setting_combo(self, parent, label: str, var: tk.StringVar, values, on_select):
        row = tk.Frame(parent, bg=THEME["bg_card"])
        row.pack(fill=tk.X, pady=4)
        tk.Label(row, text=label, bg=THEME["bg_card"], fg=THEME["fg_primary"], font=("Segoe UI", 9)).pack(side=tk.LEFT)
        cb = ttk.Combobox(row, textvariable=var, values=values, state="readonly", width=18)
        cb.pack(side=tk.RIGHT)
        cb.bind("<<ComboboxSelected>>", lambda _e: on_select(var.get()))

    def _add_setting_number(self, parent, label: str, var: tk.StringVar, key: str, lo: int, hi: int, on_change=None):
        row = tk.Frame(parent, bg=THEME["bg_card"])
        row.pack(fill=tk.X, pady=4)
        tk.Label(row, text=label, bg=THEME["bg_card"], fg=THEME["fg_primary"], font=("Segoe UI", 9)).pack(side=tk.LEFT)
        ent = tk.Entry(
            row, textvariable=var, width=8, bg=THEME["bg_app"], fg=THEME["fg_primary"],
            insertbackground=THEME["fg_primary"], relief="flat", justify="center", font=("Consolas", 9)
        )
        ent.pack(side=tk.RIGHT, ipady=3)

        def commit(_e=None):
            try:
                v = max(lo, min(hi, int(var.get().strip())))
            except ValueError:
                v = int(self.cfg.get_setting(key, lo))
            var.set(str(v))
            self._apply_setting(key, v)
            if on_change:
                on_change(v)

        ent.bind("<FocusOut>", commit)
        ent.bind("<Return>", commit)

    def _browse_game_exe(self):
        path = filedialog.askopenfilename(
            title=f"Chọn tệp {TARGET_PROCESS}",
            filetypes=[("Game Executable", "*.exe"), ("All Files", "*.*")],
        )
        if path:
            self.var_set_game_exe.set(path)
            self._apply_setting("game_exe_path", path)

    def _apply_setting(self, key: str, value):
        self.cfg.set_setting(key, value)
        self._refresh_hotkey_status_ui()

    def _apply_editor_font_size(self, size: int):
        for tab in self.editor_tabs:
            tab.set_font_size(size)

    def _zoom_editor_font(self, size: int):
        size = max(8, min(22, int(size)))
        self.var_set_font_size.set(str(size))
        self.cfg.set_setting("editor_font_size", size)
        self._apply_editor_font_size(size)

    # ========================================================================
    # PHÍM TẮT GIAO DIỆN TOÀN ỨNG DỤNG
    # ========================================================================
    def _bind_global_shortcuts(self):
        self.root.bind("<F5>", lambda _e: self.on_execute_active_tab())
        self.root.bind("<Shift-F5>", lambda _e: self.on_stop_all())
        self.root.bind("<Control-KeyPress>", self._on_ctrl_shortcut)

    def _on_ctrl_shortcut(self, event):
        ks = event.keysym.lower()
        shift = bool(event.state & 0x1)

        if ks == "p":
            self.open_quick_palette()
            return "break"
        if ks == "s":
            if shift:
                self.on_save_as_file()
            else:
                self.on_save_file()
            return "break"
        if ks == "n":
            self.switch_section("code")
            self.add_new_tab()
            return "break"
        if ks == "o":
            self.on_open_file_dialog()
            return "break"
        if ks == "w":
            if self.active_section == "code":
                self.close_tab()
            return "break"
        if ks == "t" and shift:
            self.switch_section("code")
            self.reopen_last_closed_tab()
            return "break"
        if ks in ("tab", "iso_left_tab"):
            if self.active_section == "code":
                self.select_adjacent_tab(-1 if shift else 1)
            return "break"
        if ks == "f":
            if self.active_section == "code" and self.active_tab:
                self.active_tab.show_find_bar(with_replace=False)
            return "break"
        if ks == "h":
            if self.active_section == "code" and self.active_tab:
                self.active_tab.show_find_bar(with_replace=True)
            return "break"
        if ks in ("grave", "asciitilde"):
            if self.active_section == "code":
                self.log_panel.toggle_collapse()
            return "break"
        if ks == "l":
            if self.active_section == "code":
                self.log_panel.clear()
            return "break"
        if ks in ("equal", "plus", "kp_add"):
            if self.active_section == "code":
                self._zoom_editor_font(int(self.cfg.get_setting("editor_font_size", 11)) + 1)
            return "break"
        if ks in ("minus", "kp_subtract"):
            if self.active_section == "code":
                self._zoom_editor_font(int(self.cfg.get_setting("editor_font_size", 11)) - 1)
            return "break"
        return None

    # ========================================================================
    # HÀNG ĐỢI ĐA LUỒNG, LOG & QUẢN LÝ TIẾN TRÌNH
    # ========================================================================
    def _post_ui(self, fn, *args, **kwargs):
        self.ui_queue.put((fn, args, kwargs))

    def _poll_ui_queue(self):
        try:
            while True:
                fn, args, kwargs = self.ui_queue.get_nowait()
                fn(*args, **kwargs)
        except queue.Empty:
            pass
        self.root.after(40, self._poll_ui_queue)

    def log(self, text: str, level: str = "plain", pid: int | None = None):
        self.log_panel.append(text, level, pid=pid)
        first_line = text.splitlines()[0] if text else ""
        if len(first_line) > 72:
            first_line = first_line[:69] + "..."
        color_map = {
            "ok": THEME["green"],
            "err": THEME["red"],
            "warn": THEME["yellow"],
            "hotkey": THEME["purple"],
            "info": THEME["accent"],
        }
        self.lbl_last_event.configure(text=first_line, fg=color_map.get(level, THEME["fg_secondary"]))
        if level == "err" and self.active_section != "code":
            self.unread_errors += 1
            self._update_nav_styles()

    def list_script_files(self) -> list[str]:
        try:
            names = sorted(
                f for f in os.listdir(self.scripts_dir)
                if f.lower().endswith(".lua") and os.path.isfile(os.path.join(self.scripts_dir, f))
            )
            return [os.path.join(self.scripts_dir, n) for n in names]
        except OSError:
            return []

    def _script_hotkey_map(self) -> dict[str, str]:
        mapping: dict[str, str] = {}
        for hk in self.cfg.data["hotkeys"]:
            if not hk.get("enabled") or not hk.get("vk"):
                continue
            sp = hk.get("script_path", "")
            if sp and sp != SPECIAL_ACTIVE_TAB:
                np = norm_path(sp)
                lbl = format_hotkey_label(hk.get("modifiers", []), hk["vk"])
                mapping[np] = f"{mapping[np]}, {lbl}" if np in mapping else lbl
        return mapping

    def _record_recent_file(self, path: str):
        rec = self.cfg.data["session"].get("recent_files", [])
        np = norm_path(path)
        rec = [path] + [p for p in rec if norm_path(p) != np]
        self.cfg.data["session"]["recent_files"] = rec[:12]

    def _restore_session_tabs(self):
        opened = False
        if self.cfg.get_setting("restore_session", True):
            open_files = self.cfg.data["session"].get("open_files", [])
            active_fp = norm_path(self.cfg.data["session"].get("active_file", ""))
            active_target = None
            for fp in open_files:
                if fp and os.path.exists(fp):
                    try:
                        with open(fp, "r", encoding="utf-8", errors="replace") as f:
                            code = f.read()
                        t = self.add_new_tab(file_path=fp, code=code)
                        opened = True
                        if norm_path(fp) == active_fp:
                            active_target = t
                    except OSError:
                        pass
            if active_target:
                self.select_tab(active_target)

        if not opened:
            self.add_new_tab(
                title="Script 1.lua",
                code='-- @desc Script mặc định kiểm tra LuaBridge\nprint("Lua Bridge v4 OK")\nreturn AccountManager and AccountManager:getUin() or "Ready"\n'
            )

    def _get_target_pids(self) -> list[int]:
        if self.multi_enabled and self.multi_pids:
            return sorted(self.multi_pids)
        if self.selected_pid:
            return [self.selected_pid]
        return []

    def _get_hotkey_target_pids(self) -> set[int]:
        return set(self._get_target_pids())

    def _update_multi_button_ui(self):
        if self.multi_enabled and self.multi_pids:
            self.btn_multi.configure(
                text=f"Multi ({len(self.multi_pids)})",
                bg=THEME["bg_active"], fg="#ffffff"
            )
        else:
            cnt = len(self.processes)
            self.btn_multi.configure(
                text=f"1 PID ({cnt})" if cnt > 1 else "1 PID",
                bg=THEME["bg_panel"], fg=THEME["fg_secondary"]
            )

    def open_multi_pid_dialog(self):
        MultiPidDialog(
            self.root,
            processes=self.processes,
            connected_pids=self.connected_pids,
            selected_pids=self.multi_pids,
            multi_enabled=self.multi_enabled,
            on_apply=self._apply_multi_pid_selection,
            on_attach_selected=lambda pids: self.on_attach(auto=False, pids_override=pids),
            on_launch_game=self.on_launch_game_instance,
        )

    def _detect_game_exe_path_sync(self) -> str:
        saved = str(self.cfg.get_setting("game_exe_path", "") or "").strip()
        if saved and os.path.isfile(saved):
            return saved
        if IS_WIN and os.path.exists(self.injector_path):
            try:
                res = subprocess.run(
                    [self.injector_path, "--game-path", TARGET_PROCESS],
                    capture_output=True, text=True, encoding="utf-8", errors="replace",
                    creationflags=subprocess.CREATE_NO_WINDOW
                )
                found = (res.stdout or "").strip().splitlines()
                if res.returncode == 0 and found and os.path.isfile(found[0].strip()):
                    return found[0].strip()
            except Exception:
                pass
        appdata = os.environ.get("APPDATA", "")
        if appdata:
            for folder in ("miniworldOverseasgame", "miniworldgame"):
                cand = os.path.join(appdata, folder, TARGET_PROCESS)
                if os.path.isfile(cand):
                    return cand
        return ""

    def on_launch_game_instance(self):
        exe_path = self._detect_game_exe_path_sync()
        if not exe_path:
            exe_path = filedialog.askopenfilename(
                title=f"Chọn tệp {TARGET_PROCESS} để mở thêm cửa sổ game",
                filetypes=[(TARGET_PROCESS, "*.exe"), ("All Files", "*.*")],
            )
            if not exe_path:
                return
        if exe_path != self.cfg.get_setting("game_exe_path", ""):
            self.cfg.set_setting("game_exe_path", exe_path)
            if hasattr(self, "var_set_game_exe"):
                self.var_set_game_exe.set(exe_path)

        raw_args = str(self.cfg.get_setting("game_launch_args", "parenthwnd=0") or "").strip()
        args = raw_args.split() if raw_args else []
        try:
            flags = subprocess.CREATE_NEW_PROCESS_GROUP if IS_WIN else 0
            proc = subprocess.Popen(
                [exe_path, *args],
                cwd=os.path.dirname(exe_path),
                creationflags=flags,
            )
            self.log(f"Đã mở thêm cửa sổ {TARGET_PROCESS} (PID={proc.pid}, args={' '.join(args) or 'none'}).", "ok", pid=proc.pid)
            self.root.after(1200, lambda: self.refresh_processes_async(silent=True))
        except OSError as e:
            self.log(f"Không thể khởi chạy {TARGET_PROCESS}: {e}", "err")

    def _apply_multi_pid_selection(self, multi_enabled: bool, chosen_pids: set[int]):
        self.multi_enabled = bool(multi_enabled and chosen_pids)
        self.multi_pids = set(chosen_pids) if self.multi_enabled else set()
        if self.multi_enabled and self.selected_pid not in self.multi_pids:
            self.selected_pid = sorted(self.multi_pids)[0]
        self._update_multi_button_ui()
        self._set_connection_ui(any(p in self.connected_pids for p in self._get_target_pids()))

    def _on_stream_log(self, pid: int, text: str):
        prefix = f"[Lua PID {pid}] " if (len(self.connected_pids) > 1 or self.multi_enabled) else "[Lua] "
        level = "err" if (text.startswith("ERR:") or text.startswith("[LuaBridge]")) else "plain"
        self.log(f"{prefix}{text}", level, pid=pid)

    def _schedule_health_check(self, first: bool = False):
        self.refresh_processes_async(silent=not first)
        self.root.after(1500, self._schedule_health_check)

    def _list_processes_sync(self) -> list[dict]:
        if not IS_WIN or not os.path.exists(self.injector_path):
            return []
        res = subprocess.run(
            [self.injector_path, "--list", TARGET_PROCESS, "LuaBridge.dll"],
            capture_output=True, text=True, encoding="utf-8", errors="replace",
            creationflags=subprocess.CREATE_NO_WINDOW
        )
        items = []
        for line in res.stdout.splitlines():
            parts = line.strip().split("|", 3)
            if len(parts) == 4 and parts[0] == "PID":
                try:
                    items.append({
                        "pid": int(parts[1]),
                        "loaded": parts[2] == "1",
                        "title": parts[3].strip() or TARGET_PROCESS,
                    })
                except ValueError:
                    pass
        return items

    def refresh_processes_async(self, silent: bool = False):
        def worker():
            procs = self._list_processes_sync()
            detected_exe = ""
            if procs and not str(self.cfg.get_setting("game_exe_path", "") or "").strip():
                detected_exe = self._detect_game_exe_path_sync()

            target_pid = self.selected_pid
            pids = [p["pid"] for p in procs]
            if target_pid not in pids:
                target_pid = pids[0] if pids else None

            probe_pids = {p["pid"] for p in procs if p["loaded"]}
            if target_pid:
                probe_pids.add(target_pid)
            probe_pids.update(p for p in self.multi_pids if p in pids)

            conn_pids: set[int] = set()
            for p_id in sorted(probe_pids):
                try:
                    code, _msg = send_pipe_command(p_id, CMD_PING, wait_ms=250)
                    if code == 0:
                        conn_pids.add(p_id)
                except Exception:
                    pass

            self._post_ui(self._apply_health_state, procs, target_pid, conn_pids, detected_exe, silent)

        threading.Thread(target=worker, daemon=True).start()

    def _apply_health_state(self, procs: list[dict], target_pid: int | None, conn_pids: set[int], detected_exe: str, silent: bool):
        if detected_exe and not str(self.cfg.get_setting("game_exe_path", "") or "").strip():
            self.cfg.set_setting("game_exe_path", detected_exe)
            if hasattr(self, "var_set_game_exe"):
                self.var_set_game_exe.set(detected_exe)

        self.processes = procs
        self.selected_pid = target_pid
        self.connected_pids = set(conn_pids)
        self.log_pipe_mgr.sync_pids(self.connected_pids)

        live_pids = {p["pid"] for p in procs}
        self.log_panel.update_known_pids(sorted(live_pids | self.connected_pids))

        for old_p in list(self.auto_attach_backoff_map.keys()):
            if old_p not in live_pids:
                del self.auto_attach_backoff_map[old_p]

        if self.multi_enabled:
            self.multi_pids &= live_pids
            if not self.multi_pids:
                self.multi_enabled = False

        labels = [
            f"{p['pid']} - {p['title']} [{'Kết nối' if p['pid'] in conn_pids else ('Đã nạp' if p['loaded'] else 'Chưa nạp')}]"
            for p in procs
        ]
        self.proc_combo["values"] = labels
        if target_pid is not None:
            for i, p in enumerate(procs):
                if p["pid"] == target_pid:
                    self.var_proc_choice.set(labels[i])
                    break
        else:
            self.var_proc_choice.set(f"Chưa thấy {TARGET_PROCESS}")

        self._update_multi_button_ui()
        any_conn = any(p in conn_pids for p in self._get_target_pids())
        self._set_connection_ui(any_conn)

        if self.cfg.get_setting("auto_attach", False) and procs and not self.is_attaching:
            if self.cfg.get_setting("auto_attach_all", True):
                candidates = [p["pid"] for p in procs]
            else:
                candidates = [target_pid] if target_pid else []

            to_attach: list[int] = []
            for p_id in candidates:
                if p_id in conn_pids:
                    self.auto_attach_backoff_map[p_id] = 0
                else:
                    left = self.auto_attach_backoff_map.get(p_id, 0)
                    if left <= 0:
                        self.auto_attach_backoff_map[p_id] = 3
                        to_attach.append(p_id)
                    else:
                        self.auto_attach_backoff_map[p_id] = left - 1

            if to_attach:
                self.on_attach(auto=True, pids_override=to_attach)
        else:
            for p_id in conn_pids:
                self.auto_attach_backoff_map[p_id] = 0

        if not silent and not procs:
            self.log(f"Không tìm thấy tiến trình {TARGET_PROCESS} đang chạy.", "warn")

    def _set_connection_ui(self, connected: bool):
        self.connected = connected
        self.lbl_conn_dot.configure(fg=THEME["green"] if connected else THEME["red"])
        if connected:
            self.btn_conn_action.configure(
                text="Gỡ Hook", bg=THEME["bg_danger"], fg="#fecaca", activebackground=THEME["bg_danger_hv"]
            )
        else:
            self.btn_conn_action.configure(
                text="Attach", bg=THEME["bg_active"], fg="#ffffff", activebackground=THEME["bg_active_hv"]
            )

    def _on_proc_selected(self, _event=None):
        idx = self.proc_combo.current()
        if 0 <= idx < len(self.processes):
            self.selected_pid = self.processes[idx]["pid"]
            self.refresh_processes_async(silent=True)

    # ========================================================================
    # ATTACH / UNLOAD / STOP ALL / THỰC THI LUA
    # ========================================================================
    def on_toggle_attach(self):
        if self.connected:
            self.on_unload()
        else:
            self.on_attach(auto=False)

    def _attach_single_pid_sync(self, cur_pid: int) -> tuple[bool, int, str]:
        try:
            code, msg = send_pipe_command(cur_pid, CMD_PING, wait_ms=400)
            if code == 0:
                return True, cur_pid, f"[PID {cur_pid}] Đã kết nối sẵn: {msg}"
        except Exception:
            pass

        res = subprocess.run(
            [self.injector_path, "--pid", str(cur_pid), self.dll_path],
            capture_output=True, text=True, encoding="utf-8", errors="replace",
            creationflags=subprocess.CREATE_NO_WINDOW if IS_WIN else 0
        )
        out = (res.stdout + res.stderr).strip()
        if res.returncode != 0:
            return False, cur_pid, f"[PID {cur_pid}] Inject lỗi (code={res.returncode}): {out}"

        if out:
            self._post_ui(self.log, out, "info")

        last_err = f"[PID {cur_pid}] Pipe không phản hồi sau khi nạp DLL."
        for _ in range(10):
            time.sleep(0.15)
            try:
                code, msg = send_pipe_command(cur_pid, CMD_PING, wait_ms=500)
                if code == 0:
                    return True, cur_pid, f"[PID {cur_pid}] {msg}"
                return False, cur_pid, f"[PID {cur_pid}] Lỗi khởi tạo hook: {msg}"
            except Exception as e:
                last_err = f"[PID {cur_pid}] {e}"
        return False, cur_pid, last_err

    def on_attach(self, auto: bool = False, pids_override: list[int] | None = None):
        if self.is_attaching:
            return
        if not os.path.exists(self.injector_path) or not os.path.exists(self.dll_path):
            if not auto:
                messagebox.showerror(
                    "Thiếu file build",
                    f"Không tìm thấy Injector.exe hoặc LuaBridge.dll trong:\n{self.bin_dir}"
                )
            return

        self.is_attaching = True
        self.btn_conn_action.configure(state=tk.DISABLED)
        requested_pids = list(pids_override) if pids_override else self._get_target_pids()

        def worker():
            try:
                targets = requested_pids
                if not targets:
                    procs = self._list_processes_sync()
                    if not procs:
                        self._post_ui(self._finish_attach_batch, [], f"{TARGET_PROCESS} chưa chạy.")
                        return
                    targets = [procs[0]["pid"]]

                results: list[tuple[bool, int, str]] = []
                lock = threading.Lock()

                def run_one(p_id: int):
                    r = self._attach_single_pid_sync(p_id)
                    with lock:
                        results.append(r)

                threads = [threading.Thread(target=run_one, args=(p,), daemon=True) for p in targets]
                for th in threads:
                    th.start()
                for th in threads:
                    th.join()

                self._post_ui(self._finish_attach_batch, results, "")
            finally:
                self._post_ui(self._unlock_conn_btn)

        threading.Thread(target=worker, daemon=True).start()

    def _unlock_conn_btn(self):
        self.is_attaching = False
        self.btn_conn_action.configure(state=tk.NORMAL)

    def _finish_attach_batch(self, results: list[tuple[bool, int, str]], empty_err: str):
        if empty_err:
            self._set_connection_ui(False)
            self.log(empty_err, "err")
            return
        for ok, pid, msg in results:
            if ok:
                self.connected_pids.add(pid)
                if not self.selected_pid:
                    self.selected_pid = pid
            self.log(msg, "ok" if ok else "err", pid=pid)
        self.log_pipe_mgr.sync_pids(self.connected_pids)
        self._set_connection_ui(any(p in self.connected_pids for p in self._get_target_pids()))

    def on_unload(self):
        targets = [p for p in self._get_target_pids() if p in self.connected_pids]
        if not targets and self.selected_pid:
            targets = [self.selected_pid]
        if not targets:
            self.log("Chưa có PID đang kết nối để gỡ hook.", "warn")
            return

        def worker():
            for pid in targets:
                try:
                    code, msg = send_pipe_command(pid, CMD_UNLOAD)
                    self._post_ui(self._finish_unload_one, pid, code, msg)
                except Exception as e:
                    self._post_ui(self._finish_unload_one, pid, -1, str(e))

        threading.Thread(target=worker, daemon=True).start()

    def _finish_unload_one(self, pid: int, code: int, msg: str):
        self.connected_pids.discard(pid)
        self.log_pipe_mgr.stop_pid(pid)
        self.log(f"[PID {pid}] Gỡ hook (code={code}): {msg}", "ok" if code == 0 else "err", pid=pid)
        self._set_connection_ui(any(p in self.connected_pids for p in self._get_target_pids()))

    def on_stop_all(self):
        targets = [p for p in self._get_target_pids() if p in self.connected_pids]
        if not targets:
            targets = sorted(self.connected_pids) if self.connected_pids else self._get_target_pids()
        if not targets:
            self.log("Chưa có tiến trình game nào đang kết nối để Stop All.", "warn")
            return

        def worker():
            for pid in targets:
                try:
                    code, msg = send_pipe_command(pid, CMD_STOP, wait_ms=1500)
                    if code == -99:
                        # DLL cũ chưa có CMD_STOP -> fallback sang dọn hook Lua
                        code, msg = send_pipe_command(pid, CMD_EXEC, CLEANUP_HOOKS_LUA.encode("utf-8"))
                    self._post_ui(self._finish_stop_one, pid, code, msg)
                except Exception as e:
                    self._post_ui(self._finish_stop_one, pid, -999, str(e))

        threading.Thread(target=worker, daemon=True).start()

    def _finish_stop_one(self, pid: int, code: int, msg: str):
        if code == -999:
            self.connected_pids.discard(pid)
            self.log_pipe_mgr.stop_pid(pid)
            self._set_connection_ui(any(p in self.connected_pids for p in self._get_target_pids()))
            self.log(f"[Stop All • PID {pid}] Lỗi Pipe: {msg}", "err", pid=pid)
        else:
            self.log(f"[Stop All • PID {pid}] {msg}", "ok" if code == 0 else "err", pid=pid)
        if self.hotkey_toggle_state:
            self.hotkey_toggle_state.clear()
            if self.active_section == "hotkeys":
                self._render_hotkeys_list()

    def validate_lua(self, script: str) -> tuple[bool, bytes | str]:
        if not script.strip():
            return False, "Script đang trống."
        raw = script.encode("utf-8")
        if len(raw) >= MAX_SCRIPT_BYTES:
            return False, "Script vượt quá giới hạn 4 MiB."
        if b"\x00" in raw:
            return False, "Script chứa byte NUL."
        return True, raw

    def execute_lua_async(self, script: str, source_tag: str = ""):
        ok, data_or_err = self.validate_lua(script)
        if not ok:
            self.log(f"Lỗi: {data_or_err}", "err")
            return

        targets = self._get_target_pids()
        if not targets:
            self.log("Chưa chọn/kết nối tiến trình MiniGameApp.exe.", "err")
            return

        enable_guard = bool(self.cfg.get_setting("block_infinite_loop", True))
        track_globals = bool(self.cfg.get_setting("track_stop_globals", True))
        guard_ms = int(self.cfg.get_setting("guard_timeout_ms", 2500))

        self.active_exec_count += 1
        self.btn_run.configure(text=f"▶ Đang chạy ({self.active_exec_count})")

        def worker():
            def run_for_pid(pid: int):
                try:
                    code, msg = send_exec_command(
                        pid, data_or_err,
                        enable_guard=enable_guard,
                        track_globals=track_globals,
                        guard_timeout_ms=guard_ms,
                    )
                    self._post_ui(self._finish_exec_one, pid, code, msg, source_tag, len(targets) > 1)
                except Exception as e:
                    self._post_ui(self._finish_exec_one, pid, -999, str(e), source_tag, len(targets) > 1)

            threads = [threading.Thread(target=run_for_pid, args=(p,), daemon=True) for p in targets]
            for th in threads:
                th.start()
            for th in threads:
                th.join()
            self._post_ui(self._finish_exec_batch)

        threading.Thread(target=worker, daemon=True).start()

    def _finish_exec_one(self, pid: int, code: int, msg: str, source_tag: str, multi: bool):
        tag_parts = [p for p in (source_tag, f"PID {pid}" if multi else "") if p]
        prefix = f"[{' • '.join(tag_parts)}] " if tag_parts else ""
        if code == -999:
            self.connected_pids.discard(pid)
            self.log_pipe_mgr.stop_pid(pid)
            self._set_connection_ui(any(p in self.connected_pids for p in self._get_target_pids()))
            self.log(f"{prefix}Lỗi Pipe: {msg}", "err", pid=pid)
        else:
            level = "ok" if code == 0 else "err"
            self.log(f"{prefix}[code={code}] {msg}", level, pid=pid)
            if self.log_panel.mode == "file":
                self.log_panel._rerender()

    def _finish_exec_batch(self):
        self.active_exec_count = max(0, self.active_exec_count - 1)
        if self.active_exec_count > 0:
            self.btn_run.configure(text=f"▶ Đang chạy ({self.active_exec_count})")
        else:
            self.btn_run.configure(text="▶ Chạy (F5)")

    def on_execute_active_tab(self):
        tab = self.active_tab
        if not tab:
            return
        if self.cfg.get_setting("auto_save_on_run", False) and tab.file_path and tab.is_dirty:
            self.on_save_file()
        self.execute_lua_async(tab.get_code(), source_tag=tab.title)

    def execute_script_path(self, target: str, source_tag: str = ""):
        if target == SPECIAL_CLEANUP_HOOKS:
            self.execute_lua_async(CLEANUP_HOOKS_LUA, source_tag=source_tag or "Dọn Hook")
            return
        if target == SPECIAL_ACTIVE_TAB:
            if self.active_tab:
                self.execute_lua_async(
                    self.active_tab.get_code(),
                    source_tag=source_tag or self.active_tab.title
                )
            else:
                self.log("Không có tab nào đang mở.", "warn")
            return

        # Ưu tiên bộ đệm trên tab nếu file đang mở & cài đặt cho phép
        if self.cfg.get_setting("hotkey_prefer_tab_buffer", True):
            np = norm_path(target)
            for tab in self.editor_tabs:
                if tab.file_path and norm_path(tab.file_path) == np:
                    self.execute_lua_async(
                        tab.get_code(),
                        source_tag=source_tag or tab.title
                    )
                    return

        if not os.path.exists(target):
            self.log(f"Không tìm thấy tệp script: {target}", "err")
            return
        try:
            with open(target, "r", encoding="utf-8", errors="replace") as f:
                code = f.read()
        except OSError as e:
            self.log(f"Lỗi đọc tệp {os.path.basename(target)}: {e}", "err")
            return
        self.execute_lua_async(code, source_tag=source_tag or os.path.basename(target))

    def on_cleanup_lua_hooks(self):
        self.execute_lua_async(CLEANUP_HOOKS_LUA, source_tag="Dọn Hook")

    # ========================================================================
    # THOÁT AN TOÀN & LƯU PHIÊN LÀM VIỆC
    # ========================================================================
    def on_close_app(self):
        for tab in list(self.editor_tabs):
            if tab.is_dirty:
                self.switch_section("code")
                self.select_tab(tab)
                ans = messagebox.askyesnocancel(
                    "Chưa lưu thay đổi",
                    f"Tệp '{tab.title}' có thay đổi chưa lưu. Lưu trước khi thoát?"
                )
                if ans is None:
                    return
                if ans and not self.on_save_file():
                    return

        self.hotkey_engine.stop()
        self.log_pipe_mgr.stop_all()

        # Lưu phiên & trạng thái giao diện
        self.cfg.data["ui"]["geometry"] = self.root.geometry()
        self.cfg.data["session"]["open_files"] = [t.file_path for t in self.editor_tabs if t.file_path]
        self.cfg.data["session"]["active_file"] = (
            self.active_tab.file_path if (self.active_tab and self.active_tab.file_path) else ""
        )
        self.cfg.save()

        if self.cfg.get_setting("unload_on_exit", True):
            for pid in list(self.connected_pids):
                try:
                    send_pipe_command(pid, CMD_UNLOAD, wait_ms=800)
                except Exception:
                    pass
        self.root.destroy()


if __name__ == "__main__":
    root = tk.Tk()
    LuaLauncherApp(root)
    root.mainloop()