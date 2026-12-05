#pragma once
#define WIN32_LEAN_AND_MEAN
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cstdio>
#include <filesystem>
#include <fstream>
#include <functional>
#include <memory>
#include <mutex>
#include <queue>
#include <random>
#include <sstream>
#include <string>
#include <thread>
#include <vector>

#include "lua_core.h"
#include "midi_parser.h"

enum class PlayMode { Seq = 0, LoopAll = 1, LoopOne = 2, Shuffle = 3 };

struct SongEntry {
    std::string name;
    std::string full_path;
};

struct Playlist {
    std::string name;
    std::vector<std::string> paths;
};

struct PianoSnapshot {
    bool bridge_ready = false;
    bool piano_ui_open = false;
    bool hide_native = true;
    bool auto_replace = true;
    bool auto_play = true;       // true = Tu dan | false = Chi not roi (Tap dan)
    bool loading_song = false;

    std::string play_state = "IDLE";
    float cur_time = 0.0f;
    float total_time = 0.0f;
    std::chrono::steady_clock::time_point sync_time = std::chrono::steady_clock::now();
    int note_idx = 0;
    int total_notes = 0;
    float speed = 1.0f;
    int transpose = 0;
    float gap_sec = 2.0f;
    int game_vocal_range = 3;    // Quang goc hien tai trong game (1..5)
    PlayMode play_mode = PlayMode::Seq;

    std::string current_title;
    std::string current_path;
    std::string source_badge;
    std::string status_msg;

    std::array<bool, 128> active_keys{};
    std::shared_ptr<const std::vector<MidiNote>> song_notes;
    std::vector<SongEntry> library;
    std::vector<Playlist> playlists;
    int active_playlist_idx = 0;
};

namespace str_util {

inline std::string WideToUtf8(const std::wstring& w) {
    if (w.empty()) return {};
    int len = WideCharToMultiByte(CP_UTF8, 0, w.data(), static_cast<int>(w.size()), nullptr, 0, nullptr, nullptr);
    std::string s(len, '\0');
    WideCharToMultiByte(CP_UTF8, 0, w.data(), static_cast<int>(w.size()), s.data(), len, nullptr, nullptr);
    return s;
}

inline std::wstring Utf8ToWide(const std::string& s) {
    if (s.empty()) return {};
    int len = MultiByteToWideChar(CP_UTF8, 0, s.data(), static_cast<int>(s.size()), nullptr, 0);
    std::wstring w(len, L'\0');
    MultiByteToWideChar(CP_UTF8, 0, s.data(), static_cast<int>(s.size()), w.data(), len);
    return w;
}

inline std::string StemUtf8(const std::string& path_utf8) {
    return WideToUtf8(std::filesystem::path(Utf8ToWide(path_utf8)).stem().wstring());
}

inline std::string ToLowerAscii(std::string s) {
    for (char& c : s) {
        if (c >= 'A' && c <= 'Z') c = static_cast<char>(c - 'A' + 'a');
    }
    return s;
}

} // namespace str_util

class PianoController {
public:
    bool PrepareLuaCore(HMODULE hMod) {
        wchar_t mod_buf[MAX_PATH]{};
        GetModuleFileNameW(hMod, mod_buf, MAX_PATH);
        root_dir_ = std::filesystem::path(mod_buf).parent_path().parent_path();
        songs_dir_ = root_dir_ / L"songs";
        agent_path_ = root_dir_ / L"lua" / L"piano_agent.lua";
        pl_file_ = root_dir_ / L"playlists.cfg";

        std::error_code ec;
        std::filesystem::create_directories(songs_dir_, ec);

        LoadPlaylistsFromDisk();
        ScanSongsInternal();

        std::string info;
        bool ok = LuaCore::Instance().Init(root_dir_, info);
        {
            std::lock_guard<std::mutex> lk(state_mtx_);
            snap_.status_msg = info;
        }
        return ok;
    }

    void StartWorker() {
        running_.store(true);
        worker_ = std::thread(&PianoController::WorkerLoop, this);
    }

    void Shutdown() {
        if (!running_.exchange(false)) return;
        if (worker_.joinable()) worker_.join();

        if (agent_loaded_ && LuaCore::Instance().IsReady()) {
            LuaCore::Instance().ExecLua("if _G.__MW_PIANO and _G.__MW_PIANO.unload then _G.__MW_PIANO.unload() end", 1200);
        }
        agent_loaded_ = false;
    }

    PianoSnapshot GetSnapshot() const {
        std::lock_guard<std::mutex> lk(state_mtx_);
        return snap_;
    }

    void RefreshSongs() { Enqueue([this]() { ScanSongsInternal(); }); }

    void PlayFromLibrary(int lib_index) {
        Enqueue([this, lib_index]() {
            std::vector<std::string> q;
            {
                std::lock_guard<std::mutex> lk(state_mtx_);
                if (lib_index < 0 || lib_index >= static_cast<int>(snap_.library.size())) return;
                for (const auto& s : snap_.library) q.push_back(s.full_path);
            }
            queue_is_playlist_ = false;
            queue_pl_name_.clear();
            play_queue_ = std::move(q);
            queue_idx_ = lib_index;
            shuffle_hist_ = { lib_index };
            StartTrackAt(lib_index);
        });
    }

    void PlayFromPlaylist(int pl_idx, int song_idx) {
        Enqueue([this, pl_idx, song_idx]() {
            std::string pl_name;
            std::vector<std::string> q;
            PlayMode pm = PlayMode::Seq;
            {
                std::lock_guard<std::mutex> lk(state_mtx_);
                if (pl_idx < 0 || pl_idx >= static_cast<int>(snap_.playlists.size())) return;
                pl_name = snap_.playlists[pl_idx].name;
                q = snap_.playlists[pl_idx].paths;
                pm = snap_.play_mode;
            }
            if (q.empty()) {
                SetStatusMsg("Danh sách phát đang trống!");
                return;
            }
            int idx = song_idx;
            if (idx < 0) {
                idx = (pm == PlayMode::Shuffle) ? RandomIndex(static_cast<int>(q.size()), -1) : 0;
            }
            if (idx >= static_cast<int>(q.size())) idx = 0;

            queue_is_playlist_ = true;
            queue_pl_name_ = pl_name;
            play_queue_ = std::move(q);
            queue_idx_ = idx;
            shuffle_hist_ = { idx };
            StartTrackAt(idx);
        });
    }

    void TogglePlayPause() {
        Enqueue([this]() {
            if (!EnsureAgentLoaded()) return;

            auto r = LuaCore::Instance().ExecLua("return _G.__MW_PIANO.resume_or_toggle()");
            if (r.ok && r.message != "NEED_LOAD") {
                was_playing_ = (r.message == "STARTED" || r.message == "RESUMED" || r.message == "PAUSED");
                return;
            }

            if (!play_queue_.empty() && queue_idx_ >= 0 && queue_idx_ < static_cast<int>(play_queue_.size())) {
                StartTrackAt(queue_idx_);
            } else {
                std::vector<std::string> q;
                {
                    std::lock_guard<std::mutex> lk(state_mtx_);
                    for (const auto& s : snap_.library) q.push_back(s.full_path);
                }
                if (!q.empty()) {
                    queue_is_playlist_ = false;
                    play_queue_ = std::move(q);
                    queue_idx_ = 0;
                    StartTrackAt(0);
                }
            }
        });
    }

    void Stop() {
        Enqueue([this]() {
            has_pending_next_ = false;
            was_playing_ = false;
            if (agent_loaded_) LuaCore::Instance().ExecLua("return _G.__MW_PIANO.stop()");
        });
    }

    void NextTrack() {
        Enqueue([this]() {
            if (play_queue_.empty()) return;
            PlayMode pm;
            {
                std::lock_guard<std::mutex> lk(state_mtx_);
                pm = snap_.play_mode;
            }
            int nxt = (pm == PlayMode::Shuffle && play_queue_.size() > 1)
                ? RandomIndex(static_cast<int>(play_queue_.size()), queue_idx_)
                : (queue_idx_ + 1) % static_cast<int>(play_queue_.size());
            shuffle_hist_.push_back(nxt);
            StartTrackAt(nxt);
        });
    }

    void PrevTrack() {
        Enqueue([this]() {
            if (play_queue_.empty()) return;
            PlayMode pm;
            {
                std::lock_guard<std::mutex> lk(state_mtx_);
                pm = snap_.play_mode;
            }
            int prv = 0;
            if (pm == PlayMode::Shuffle && shuffle_hist_.size() > 1) {
                shuffle_hist_.pop_back();
                prv = shuffle_hist_.back();
            } else {
                int n = static_cast<int>(play_queue_.size());
                prv = (queue_idx_ - 1 + n) % n;
            }
            StartTrackAt(prv);
        });
    }

    void Seek(float val, bool relative) {
        Enqueue([this, val, relative]() {
            if (!agent_loaded_) return;
            char cmd[96];
            std::snprintf(cmd, sizeof(cmd), "return _G.__MW_PIANO.seek(%.3f, %s)", val, relative ? "true" : "false");
            LuaCore::Instance().ExecLua(cmd);
        });
    }

    void SetSpeed(float sp) {
        sp = std::max(0.25f, std::min(3.0f, sp));
        {
            std::lock_guard<std::mutex> lk(state_mtx_);
            snap_.speed = sp;
        }
        Enqueue([this, sp]() {
            if (!agent_loaded_) return;
            char cmd[96];
            std::snprintf(cmd, sizeof(cmd), "return _G.__MW_PIANO.set_speed(%.4f)", sp);
            LuaCore::Instance().ExecLua(cmd);
        });
    }

    void SetTranspose(int tp) {
        tp = std::max(-12, std::min(12, tp));
        {
            std::lock_guard<std::mutex> lk(state_mtx_);
            snap_.transpose = tp;
        }
        Enqueue([this, tp]() {
            if (!agent_loaded_) return;
            char cmd[96];
            std::snprintf(cmd, sizeof(cmd), "return _G.__MW_PIANO.set_transpose(%d)", tp);
            LuaCore::Instance().ExecLua(cmd);
        });
    }

    void StepTranspose(int delta) {
        int cur = 0;
        {
            std::lock_guard<std::mutex> lk(state_mtx_);
            cur = snap_.transpose;
        }
        SetTranspose(cur + delta);
    }

    void SetPlayMode(PlayMode m) {
        std::lock_guard<std::mutex> lk(state_mtx_);
        snap_.play_mode = m;
    }

    void SetGapSeconds(float g) {
        std::lock_guard<std::mutex> lk(state_mtx_);
        snap_.gap_sec = std::max(0.0f, std::min(10.0f, g));
    }

    void SetHideNative(bool hide) {
        {
            std::lock_guard<std::mutex> lk(state_mtx_);
            snap_.hide_native = hide;
        }
        Enqueue([this, hide]() {
            if (!agent_loaded_) return;
            LuaCore::Instance().ExecLua(hide ? "return _G.__MW_PIANO.set_hide_native(true)"
                                             : "return _G.__MW_PIANO.set_hide_native(false)");
        });
    }

    void SetAutoPlay(bool enable) {
        {
            std::lock_guard<std::mutex> lk(state_mtx_);
            snap_.auto_play = enable;
            snap_.status_msg = enable ? "Chế độ: Tự động đánh đàn"
                                      : "Chế độ: Tập đàn (Chỉ nốt rơi — Tự đánh bằng phím)";
        }
        Enqueue([this, enable]() {
            if (!agent_loaded_) return;
            LuaCore::Instance().ExecLua(enable ? "return _G.__MW_PIANO.set_auto_play(true)"
                                               : "return _G.__MW_PIANO.set_auto_play(false)");
        });
    }

    void SetGameVocalRange(int fr) {
        fr = std::max(1, std::min(5, fr));
        {
            std::lock_guard<std::mutex> lk(state_mtx_);
            snap_.game_vocal_range = fr;
        }
        Enqueue([this, fr]() {
            if (!agent_loaded_) return;
            char cmd[64];
            std::snprintf(cmd, sizeof(cmd), "return _G.__MW_PIANO.set_vocal_range(%d)", fr);
            LuaCore::Instance().ExecLua(cmd);
        });
    }

    void SetAutoReplace(bool enable) {
        std::lock_guard<std::mutex> lk(state_mtx_);
        snap_.auto_replace = enable;
    }

    void ClosePianoInGame() {
        Enqueue([this]() {
            has_pending_next_ = false;
            was_playing_ = false;
            if (agent_loaded_) LuaCore::Instance().ExecLua("return _G.__MW_PIANO.close_piano()");
        });
    }

    void PlayManualNote(int midi) {
        Enqueue([this, midi]() {
            if (!agent_loaded_) return;
            char cmd[64];
            std::snprintf(cmd, sizeof(cmd), "return _G.__MW_PIANO.play_note(%d)", midi);
            LuaCore::Instance().ExecLua(cmd);
        });
    }

    // --- Quan ly Danh sach phat ---
    void SelectPlaylist(int idx) {
        std::lock_guard<std::mutex> lk(state_mtx_);
        if (idx >= 0 && idx < static_cast<int>(snap_.playlists.size())) {
            snap_.active_playlist_idx = idx;
        }
    }

    void CreatePlaylist(const std::string& name) {
        if (name.empty()) return;
        std::lock_guard<std::mutex> lk(state_mtx_);
        for (const auto& p : snap_.playlists) {
            if (p.name == name) return;
        }
        snap_.playlists.push_back(Playlist{ name, {} });
        snap_.active_playlist_idx = static_cast<int>(snap_.playlists.size()) - 1;
        SavePlaylistsLocked();
    }

    void DeleteActivePlaylist() {
        std::lock_guard<std::mutex> lk(state_mtx_);
        if (snap_.playlists.size() <= 1) return;
        int idx = snap_.active_playlist_idx;
        if (idx >= 0 && idx < static_cast<int>(snap_.playlists.size())) {
            snap_.playlists.erase(snap_.playlists.begin() + idx);
            snap_.active_playlist_idx = std::max(0, std::min(idx, static_cast<int>(snap_.playlists.size()) - 1));
            SavePlaylistsLocked();
        }
    }

    void AddSongToActivePlaylist(const std::string& full_path) {
        std::lock_guard<std::mutex> lk(state_mtx_);
        if (snap_.playlists.empty()) return;
        auto& pl = snap_.playlists[snap_.active_playlist_idx];
        if (std::find(pl.paths.begin(), pl.paths.end(), full_path) == pl.paths.end()) {
            pl.paths.push_back(full_path);
            SavePlaylistsLocked();
            snap_.status_msg = "Đã thêm vào '" + pl.name + "'";
        }
    }

    void RemoveFromActivePlaylist(int song_idx) {
        std::lock_guard<std::mutex> lk(state_mtx_);
        if (snap_.playlists.empty()) return;
        auto& pl = snap_.playlists[snap_.active_playlist_idx];
        if (song_idx >= 0 && song_idx < static_cast<int>(pl.paths.size())) {
            pl.paths.erase(pl.paths.begin() + song_idx);
            SavePlaylistsLocked();
        }
    }

    void MoveInActivePlaylist(int song_idx, int delta) {
        std::lock_guard<std::mutex> lk(state_mtx_);
        if (snap_.playlists.empty()) return;
        auto& pl = snap_.playlists[snap_.active_playlist_idx];
        int ni = song_idx + delta;
        if (song_idx >= 0 && song_idx < static_cast<int>(pl.paths.size()) &&
            ni >= 0 && ni < static_cast<int>(pl.paths.size())) {
            std::swap(pl.paths[song_idx], pl.paths[ni]);
            SavePlaylistsLocked();
        }
    }

private:
    std::filesystem::path root_dir_;
    std::filesystem::path songs_dir_;
    std::filesystem::path agent_path_;
    std::filesystem::path pl_file_;

    bool agent_loaded_ = false;
    bool was_playing_ = false;

    bool queue_is_playlist_ = false;
    std::string queue_pl_name_;
    std::vector<std::string> play_queue_;
    int queue_idx_ = -1;
    std::vector<int> shuffle_hist_;

    bool has_pending_next_ = false;
    int pending_next_idx_ = -1;
    std::chrono::steady_clock::time_point pending_next_at_{};

    std::atomic<bool> running_{ false };
    std::thread worker_;

    mutable std::mutex state_mtx_;
    PianoSnapshot snap_;

    std::mutex cmd_mtx_;
    std::queue<std::function<void()>> cmds_;

    void Enqueue(std::function<void()> fn) {
        std::lock_guard<std::mutex> lk(cmd_mtx_);
        cmds_.push(std::move(fn));
    }

    void SetStatusMsg(const std::string& msg) {
        std::lock_guard<std::mutex> lk(state_mtx_);
        snap_.status_msg = msg;
    }

    int RandomIndex(int count, int exclude) {
        if (count <= 1) return 0;
        static thread_local std::mt19937 rng{ std::random_device{}() };
        std::uniform_int_distribution<int> dist(0, count - 1);
        int pick = dist(rng);
        if (pick == exclude) pick = (pick + 1) % count;
        return pick;
    }

    void ScanSongsInternal() {
        std::vector<SongEntry> list;
        std::error_code ec;
        if (std::filesystem::exists(songs_dir_, ec)) {
            for (const auto& entry : std::filesystem::directory_iterator(songs_dir_, ec)) {
                if (!entry.is_regular_file()) continue;
                std::string ext = str_util::ToLowerAscii(str_util::WideToUtf8(entry.path().extension().wstring()));
                if (ext == ".mid" || ext == ".midi") {
                    list.push_back(SongEntry{
                        str_util::WideToUtf8(entry.path().stem().wstring()),
                        str_util::WideToUtf8(entry.path().wstring())
                    });
                }
            }
        }
        std::sort(list.begin(), list.end(), [](const SongEntry& a, const SongEntry& b) {
            return str_util::ToLowerAscii(a.name) < str_util::ToLowerAscii(b.name);
        });
        std::lock_guard<std::mutex> lk(state_mtx_);
        snap_.library = std::move(list);
    }

    void LoadPlaylistsFromDisk() {
        std::vector<Playlist> pls;
        std::ifstream ifs(pl_file_);
        if (ifs) {
            std::string line;
            while (std::getline(ifs, line)) {
                if (!line.empty() && line.back() == '\r') line.pop_back();
                if (line.empty()) continue;
                if (line.front() == '[' && line.back() == ']' && line.size() > 2) {
                    pls.push_back(Playlist{ line.substr(1, line.size() - 2), {} });
                } else if (!pls.empty()) {
                    pls.back().paths.push_back(line);
                }
            }
        }
        if (pls.empty()) {
            pls.push_back(Playlist{ "Yêu thích", {} });
        }
        std::lock_guard<std::mutex> lk(state_mtx_);
        snap_.playlists = std::move(pls);
        snap_.active_playlist_idx = 0;
    }

    void SavePlaylistsLocked() {
        std::filesystem::path tmp = pl_file_;
        tmp += L".tmp";
        {
            std::ofstream ofs(tmp, std::ios::binary | std::ios::trunc);
            if (!ofs) return;
            for (const auto& pl : snap_.playlists) {
                ofs << "[" << pl.name << "]\n";
                for (const auto& p : pl.paths) ofs << p << "\n";
            }
        }
        MoveFileExW(tmp.c_str(), pl_file_.c_str(), MOVEFILE_REPLACE_EXISTING);
    }

    bool EnsureAgentLoaded() {
        if (agent_loaded_) return true;
        if (!LuaCore::Instance().IsReady()) return false;

        std::ifstream ifs(agent_path_, std::ios::binary);
        if (!ifs) {
            SetStatusMsg("Không tìm thấy lua/piano_agent.lua");
            return false;
        }
        std::string agent_code((std::istreambuf_iterator<char>(ifs)), std::istreambuf_iterator<char>());
        if (agent_code.size() >= 3 &&
            static_cast<unsigned char>(agent_code[0]) == 0xEF &&
            static_cast<unsigned char>(agent_code[1]) == 0xBB &&
            static_cast<unsigned char>(agent_code[2]) == 0xBF) {
            agent_code.erase(0, 3);
        }

        auto r = LuaCore::Instance().ExecLua(agent_code, 3000);
        if (!r.ok) {
            SetStatusMsg("Đang chờ nạp Lua đàn: " + r.message);
            return false;
        }

        bool hide_nat = true;
        bool auto_pl = true;
        {
            std::lock_guard<std::mutex> lk(state_mtx_);
            hide_nat = snap_.hide_native;
            auto_pl = snap_.auto_play;
            snap_.bridge_ready = true;
        }
        LuaCore::Instance().ExecLua(hide_nat ? "return _G.__MW_PIANO.set_hide_native(true)"
                                             : "return _G.__MW_PIANO.set_hide_native(false)");
        LuaCore::Instance().ExecLua(auto_pl ? "return _G.__MW_PIANO.set_auto_play(true)"
                                            : "return _G.__MW_PIANO.set_auto_play(false)");
        agent_loaded_ = true;
        return true;
    }

    void StartTrackAt(int idx) {
        if (!EnsureAgentLoaded()) return;
        if (idx < 0 || idx >= static_cast<int>(play_queue_.size())) return;

        has_pending_next_ = false;
        queue_idx_ = idx;
        const std::string& path_u8 = play_queue_[idx];
        std::string title = str_util::StemUtf8(path_u8);

        float sp = 1.0f;
        int tp = 0;
        bool auto_pl = true;
        {
            std::lock_guard<std::mutex> lk(state_mtx_);
            sp = snap_.speed;
            tp = snap_.transpose;
            auto_pl = snap_.auto_play;
            snap_.loading_song = true;
            snap_.current_title = title;
            snap_.current_path = path_u8;
            char badge[160];
            if (queue_is_playlist_) {
                std::snprintf(badge, sizeof(badge), "DANH SÁCH: %s  •  BÀI %d/%zu",
                              queue_pl_name_.c_str(), idx + 1, play_queue_.size());
            } else {
                std::snprintf(badge, sizeof(badge), "THƯ VIỆN MIDI  •  BÀI %d/%zu",
                              idx + 1, play_queue_.size());
            }
            snap_.source_badge = badge;
            snap_.status_msg = "Đang nạp MIDI...";
        }

        MidiSong song;
        std::string err;
        if (!ParseMidiFile(std::filesystem::path(str_util::Utf8ToWide(path_u8)), song, err)) {
            std::lock_guard<std::mutex> lk(state_mtx_);
            snap_.loading_song = false;
            snap_.status_msg = "Lỗi MIDI: " + err;
            return;
        }

        auto shared_notes = std::make_shared<std::vector<MidiNote>>(song.notes);

        char reset_cmd[128];
        std::snprintf(reset_cmd, sizeof(reset_cmd),
                      "return _G.__MW_PIANO.reset(%.4f, %d, %.4f)", sp, tp, song.duration);
        auto r = LuaCore::Instance().ExecLua(reset_cmd);
        if (!r.ok) {
            std::lock_guard<std::mutex> lk(state_mtx_);
            snap_.loading_song = false;
            snap_.status_msg = "Lỗi Reset: " + r.message;
            return;
        }

        constexpr size_t CHUNK = 450;
        for (size_t i = 0; i < song.notes.size(); i += CHUNK) {
            std::string lua;
            lua.reserve(CHUNK * 16 + 48);
            lua += "return _G.__MW_PIANO.push({";
            size_t end = std::min(song.notes.size(), i + CHUNK);
            char item[32];
            for (size_t k = i; k < end; ++k) {
                if (k > i) lua += ',';
                std::snprintf(item, sizeof(item), "{%.4f,%d}", song.notes[k].start, song.notes[k].pitch);
                lua += item;
            }
            lua += "})";
            r = LuaCore::Instance().ExecLua(lua);
            if (!r.ok) {
                std::lock_guard<std::mutex> lk(state_mtx_);
                snap_.loading_song = false;
                snap_.status_msg = "Lỗi nạp nốt: " + r.message;
                return;
            }
        }

        LuaCore::Instance().ExecLua(auto_pl ? "return _G.__MW_PIANO.set_auto_play(true)"
                                            : "return _G.__MW_PIANO.set_auto_play(false)");
        r = LuaCore::Instance().ExecLua("return _G.__MW_PIANO.start(0)");
        was_playing_ = r.ok;
        {
            std::lock_guard<std::mutex> lk(state_mtx_);
            snap_.loading_song = false;
            snap_.song_notes = shared_notes;
            snap_.cur_time = 0.0f;
            snap_.sync_time = std::chrono::steady_clock::now();
            snap_.total_time = song.duration;
            snap_.total_notes = static_cast<int>(song.notes.size());
            snap_.status_msg = was_playing_
                ? (std::string(auto_pl ? "Đang tự đàn (" : "Đang tập nốt rơi (") + std::to_string(song.notes.size()) + " nốt)")
                : "Không thể bắt đầu phát";
        }
    }

    void PollStatusOnce() {
        if (!agent_loaded_) return;
        auto r = LuaCore::Instance().ExecLua("return _G.__MW_PIANO and _G.__MW_PIANO.status() or 'NO_AGENT'", 1000);
        if (!r.ok) return;
        if (r.message == "NO_AGENT") {
            agent_loaded_ = false;
            return;
        }

        std::vector<std::string> parts;
        std::stringstream ss(r.message);
        std::string tok;
        while (std::getline(ss, tok, '|')) parts.push_back(tok);
        if (parts.size() < 9) return;

        std::array<bool, 128> keys{};
        if (parts.size() >= 10 && !parts[9].empty()) {
            std::stringstream ks(parts[9]);
            std::string kt;
            while (std::getline(ks, kt, ',')) {
                int p = std::atoi(kt.c_str());
                if (p >= 0 && p < 128) keys[p] = true;
            }
        }

        bool finished_song = false;
        PlayMode pm = PlayMode::Seq;
        float gap = 2.0f;
        {
            std::lock_guard<std::mutex> lk(state_mtx_);
            snap_.play_state = parts[0];
            snap_.cur_time = std::strtof(parts[1].c_str(), nullptr);
            snap_.sync_time = std::chrono::steady_clock::now();
            snap_.total_time = std::strtof(parts[2].c_str(), nullptr);
            snap_.note_idx = std::atoi(parts[3].c_str());
            snap_.total_notes = std::atoi(parts[4].c_str());
            snap_.piano_ui_open = (parts[7] == "1");
            snap_.hide_native = (parts[8] == "1");
            snap_.active_keys = keys;
            if (parts.size() >= 11) snap_.auto_play = (parts[10] == "1");
            if (parts.size() >= 12) {
                int fr = std::atoi(parts[11].c_str());
                if (fr >= 1 && fr <= 5) snap_.game_vocal_range = fr;
            }
            pm = snap_.play_mode;
            gap = snap_.gap_sec;

            if (snap_.play_state == "IDLE" && was_playing_ &&
                snap_.total_notes > 0 && snap_.note_idx >= snap_.total_notes) {
                finished_song = true;
            }
        }

        if (finished_song) {
            was_playing_ = false;
            ScheduleAutoNext(pm, gap);
        }
    }

    void ScheduleAutoNext(PlayMode pm, float gap_sec) {
        if (play_queue_.empty()) return;
        int nxt = -1;
        if (pm == PlayMode::LoopOne) {
            nxt = queue_idx_;
        } else if (pm == PlayMode::Shuffle) {
            nxt = RandomIndex(static_cast<int>(play_queue_.size()), queue_idx_);
            shuffle_hist_.push_back(nxt);
        } else if (pm == PlayMode::LoopAll) {
            nxt = (queue_idx_ + 1) % static_cast<int>(play_queue_.size());
        } else if (queue_idx_ + 1 < static_cast<int>(play_queue_.size())) {
            nxt = queue_idx_ + 1;
        }

        if (nxt >= 0) {
            has_pending_next_ = true;
            pending_next_idx_ = nxt;
            pending_next_at_ = std::chrono::steady_clock::now() +
                std::chrono::milliseconds(std::max(100, static_cast<int>(gap_sec * 1000.0f)));
            SetStatusMsg("Chuẩn bị chuyển sang: " + str_util::StemUtf8(play_queue_[nxt]));
        } else {
            SetStatusMsg("Đã phát hết danh sách.");
        }
    }

    void WorkerLoop() {
        using clock = std::chrono::steady_clock;
        auto last_poll = clock::now();
        auto last_load = clock::now() - std::chrono::seconds(5);

        while (running_.load()) {
            while (true) {
                std::function<void()> fn;
                {
                    std::lock_guard<std::mutex> lk(cmd_mtx_);
                    if (cmds_.empty()) break;
                    fn = std::move(cmds_.front());
                    cmds_.pop();
                }
                if (fn) fn();
            }

            auto now = clock::now();
            if (!agent_loaded_) {
                if (now - last_load >= std::chrono::milliseconds(1500)) {
                    last_load = now;
                    EnsureAgentLoaded();
                }
            } else {
                if (has_pending_next_ && now >= pending_next_at_) {
                    has_pending_next_ = false;
                    StartTrackAt(pending_next_idx_);
                }
                int poll_ms = 320;
                {
                    std::lock_guard<std::mutex> lk(state_mtx_);
                    if (snap_.piano_ui_open) {
                        poll_ms = (snap_.play_state == "PLAYING") ? 80 : 220;
                    }
                }
                if (now - last_poll >= std::chrono::milliseconds(poll_ms)) {
                    last_poll = now;
                    PollStatusOnce();
                }
            }
            Sleep(15);
        }
    }
};