#pragma once
#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <string>

#include "imgui.h"
#include "piano_controller.h"

class PianoOverlayUI {
public:
    bool ShouldShow(const PianoSnapshot& s) {
        return s.auto_replace ? s.piano_ui_open : true;
    }

    void Render(PianoController& ctrl, const PianoSnapshot& s, bool& want_unload) {
        ImGuiIO& io = ImGui::GetIO();
        ImVec2 disp = io.DisplaySize;
        float win_w = std::min(1100.0f, disp.x - 32.0f);
        float win_h = std::min(690.0f, disp.y - 32.0f);
        ImGui::SetNextWindowSize(ImVec2(win_w, win_h), ImGuiCond_FirstUseEver);
        ImGui::SetNextWindowPos(ImVec2((disp.x - win_w) * 0.5f, (disp.y - win_h) * 0.5f), ImGuiCond_FirstUseEver);

        ImGuiWindowFlags flags =
            ImGuiWindowFlags_NoCollapse |
            ImGuiWindowFlags_NoTitleBar |
            ImGuiWindowFlags_NoFocusOnAppearing;

        if (!ImGui::Begin("MiniWorldPianoStudio", nullptr, flags)) {
            ImGui::End();
            return;
        }

        RenderTopBar(ctrl, s, want_unload);
        ImGui::Separator();

        float avail_h = std::max(300.0f, ImGui::GetContentRegionAvail().y);
        if (ImGui::BeginChild("##studio_body", ImVec2(0, avail_h), false)) {
            if (show_sidebar_) {
                float left_w = std::max(250.0f, std::min(315.0f, ImGui::GetContentRegionAvail().x * 0.29f));
                if (ImGui::BeginChild("##left_col", ImVec2(left_w, 0), true)) {
                    RenderLeftPane(ctrl, s);
                }
                ImGui::EndChild();
                ImGui::SameLine();
            }

            if (ImGui::BeginChild("##right_col", ImVec2(0, 0), false)) {
                RenderRightStage(ctrl, s);
            }
            ImGui::EndChild();
        }
        ImGui::EndChild();

        RenderNewPlaylistModal(ctrl);
        RenderExportMidiModal(ctrl, s);
        ImGui::End();
    }

private:
    enum class DragKind { None, Move, ResizeTop };

    bool show_sidebar_ = true;
    bool practice_3oct_ = true;
    bool fold_to_3oct_ = true;
    bool show_note_labels_on_bars_ = true;
    float fall_window_sec_ = 2.8f;

    // Trang thai trinh sua not tren Piano Roll
    bool edit_mode_ = false;
    int snap_idx_ = 2;             // 0=Tat, 1=0.05s, 2=0.10s, 3=0.125s, 4=0.25s
    float default_note_dur_ = 0.30f;
    DragKind drag_kind_ = DragKind::None;
    int drag_idx_ = -1;
    MidiNote drag_preview_{};
    float drag_time_offset_ = 0.0f;
    int last_preview_pitch_ = -1;

    char search_buf_[128]{};
    char new_pl_buf_[64]{};
    bool open_new_pl_popup_ = false;
    int selected_pl_song_ = -1;
    bool dragging_seek_ = false;
    float seek_preview_ = 0.0f;

    char export_name_buf_[128]{};
    bool open_export_popup_ = false;
    bool exp_bake_speed_ = true;
    bool exp_bake_tp_ = true;
    bool exp_fold_3oct_ = false;

    static void FormatTime(float sec, char* out, size_t n) {
        int s = std::max(0, static_cast<int>(sec));
        std::snprintf(out, n, "%02d:%02d", s / 60, s % 60);
    }

    static float ComputeSmoothTime(const PianoSnapshot& s) {
        if (s.play_state != "PLAYING") return s.cur_time;
        float dt = std::chrono::duration<float>(std::chrono::steady_clock::now() - s.sync_time).count();
        dt = std::max(0.0f, std::min(dt, 0.30f));
        return std::min(s.total_time, s.cur_time + dt * s.speed);
    }

    float CurrentSnapSec() const {
        static constexpr float kSnaps[5] = { 0.0f, 0.05f, 0.10f, 0.125f, 0.25f };
        return kSnaps[std::max(0, std::min(4, snap_idx_))];
    }

    float ApplySnap(float t) const {
        float g = CurrentSnapSec();
        if (g > 0.001f) t = std::round(t / g) * g;
        return std::max(0.0f, t);
    }

    static std::string MidiPitchName(int midi) {
        static constexpr const char* kNames[12] = {
            "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"
        };
        int oct = (midi / 12) - 1;
        return std::string(kNames[midi % 12]) + std::to_string(oct);
    }

    void RenderTopBar(PianoController& ctrl, const PianoSnapshot& s, bool& want_unload) {
        ImVec4 dot_col = s.bridge_ready
            ? (s.piano_ui_open ? ImVec4(0.06f, 0.73f, 0.51f, 1.0f) : ImVec4(0.96f, 0.62f, 0.04f, 1.0f))
            : ImVec4(0.96f, 0.25f, 0.37f, 1.0f);

        ImGui::TextColored(dot_col, "●");
        ImGui::SameLine(0, 6);
        ImGui::TextUnformatted("MiniWorld Piano");
        ImGui::SameLine(0, 14);

        bool is_auto = s.auto_play;
        ImGui::PushStyleColor(ImGuiCol_Button, is_auto ? ImVec4(0.02f, 0.52f, 0.78f, 1.0f) : ImVec4(0.12f, 0.16f, 0.26f, 1.0f));
        if (ImGui::Button("▶ Tự đàn")) {
            ctrl.SetAutoPlay(true);
        }
        ImGui::PopStyleColor();

        ImGui::SameLine(0, 4);
        ImGui::PushStyleColor(ImGuiCol_Button, !is_auto ? ImVec4(0.06f, 0.60f, 0.42f, 1.0f) : ImVec4(0.12f, 0.16f, 0.26f, 1.0f));
        if (ImGui::Button("Tập đàn (Chỉ nốt rơi)")) {
            ctrl.SetAutoPlay(false);
        }
        ImGui::PopStyleColor();

        float right_w = 425.0f;
        float avail = ImGui::GetContentRegionAvail().x;
        if (avail > right_w) {
            ImGui::SameLine(ImGui::GetCursorPosX() + avail - right_w);
        } else {
            ImGui::SameLine(0, 10);
        }

        if (ImGui::Button(show_sidebar_ ? "Ẩn DS" : "Hiện DS", ImVec2(66, 0))) {
            show_sidebar_ = !show_sidebar_;
        }
        ImGui::SameLine();

        bool hide_nat = s.hide_native;
        if (ImGui::Checkbox("Ẩn UI gốc", &hide_nat)) {
            ctrl.SetHideNative(hide_nat);
        }
        ImGui::SameLine();

        bool auto_rep = s.auto_replace;
        if (ImGui::Checkbox("Tự mở", &auto_rep)) {
            ctrl.SetAutoReplace(auto_rep);
        }
        ImGui::SameLine();

        if (ImGui::Button("Thoát đàn")) {
            ctrl.ClosePianoInGame();
        }
        ImGui::SameLine();

        ImGui::PushStyleColor(ImGuiCol_Button, ImVec4(0.58f, 0.14f, 0.20f, 1.0f));
        if (ImGui::Button("Gỡ DLL")) {
            want_unload = true;
        }
        ImGui::PopStyleColor();
    }

    void RenderLeftPane(PianoController& ctrl, const PianoSnapshot& s) {
        if (ImGui::BeginTabBar("##left_tabs")) {
            if (ImGui::BeginTabItem("Thư viện")) {
                ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x - 66.0f);
                ImGui::InputTextWithHint("##search", "Tìm bài MIDI...", search_buf_, sizeof(search_buf_));
                ImGui::SameLine();
                if (ImGui::Button("Quét")) ctrl.RefreshSongs();

                std::string q = str_util::ToLowerAscii(search_buf_);
                if (ImGui::BeginChild("##lib_list", ImVec2(0, 0), false)) {
                    if (s.library.empty()) {
                        ImGui::TextDisabled("Chưa có file .mid trong songs/");
                    }
                    for (int i = 0; i < static_cast<int>(s.library.size()); ++i) {
                        const auto& item = s.library[i];
                        if (!q.empty() && str_util::ToLowerAscii(item.name).find(q) == std::string::npos) continue;

                        ImGui::PushID(i);
                        bool is_cur = (item.full_path == s.current_path && s.play_state != "IDLE");
                        float btn_w = 42.0f;
                        ImGui::PushStyleColor(ImGuiCol_Text, is_cur ? ImVec4(0.22f, 0.74f, 0.97f, 1.0f) : ImVec4(0.93f, 0.95f, 0.98f, 1.0f));
                        std::string lbl = (is_cur ? "▶ " : "") + item.name;
                        if (ImGui::Selectable(lbl.c_str(), is_cur, ImGuiSelectableFlags_AllowDoubleClick,
                                              ImVec2(ImGui::GetContentRegionAvail().x - btn_w - 6.0f, 21.0f))) {
                            if (ImGui::IsMouseDoubleClicked(0)) {
                                drag_kind_ = DragKind::None;
                                drag_idx_ = -1;
                                ctrl.PlayFromLibrary(i);
                            }
                        }
                        ImGui::PopStyleColor();

                        ImGui::SameLine();
                        if (ImGui::SmallButton("+DS")) {
                            ctrl.AddSongToActivePlaylist(item.full_path);
                        }
                        ImGui::PopID();
                    }
                }
                ImGui::EndChild();
                ImGui::EndTabItem();
            }

            if (ImGui::BeginTabItem("Danh sách phát")) {
                if (!s.playlists.empty()) {
                    const auto& active_pl = s.playlists[s.active_playlist_idx];
                    ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x - 94.0f);
                    if (ImGui::BeginCombo("##pl_combo", active_pl.name.c_str())) {
                        for (int i = 0; i < static_cast<int>(s.playlists.size()); ++i) {
                            bool sel = (i == s.active_playlist_idx);
                            if (ImGui::Selectable(s.playlists[i].name.c_str(), sel)) {
                                ctrl.SelectPlaylist(i);
                                selected_pl_song_ = -1;
                            }
                        }
                        ImGui::EndCombo();
                    }
                    ImGui::SameLine();
                    if (ImGui::Button("+Mới")) {
                        new_pl_buf_[0] = '\0';
                        open_new_pl_popup_ = true;
                    }
                    ImGui::SameLine();
                    if (ImGui::Button("Xóa") && s.playlists.size() > 1) {
                        ctrl.DeleteActivePlaylist();
                        selected_pl_song_ = -1;
                    }

                    float list_h = ImGui::GetContentRegionAvail().y - 34.0f;
                    if (ImGui::BeginChild("##pl_items", ImVec2(0, list_h), false)) {
                        if (active_pl.paths.empty()) {
                            ImGui::TextDisabled("Chưa có bài. Qua tab Thư viện bấm '+DS'.");
                        }
                        for (int i = 0; i < static_cast<int>(active_pl.paths.size()); ++i) {
                            ImGui::PushID(i);
                            bool is_cur = (active_pl.paths[i] == s.current_path && s.play_state != "IDLE");
                            std::string row_txt = std::to_string(i + 1) + ". " +
                                                  (is_cur ? "▶ " : "") + str_util::StemUtf8(active_pl.paths[i]);
                            bool sel = (selected_pl_song_ == i);
                            if (ImGui::Selectable(row_txt.c_str(), sel, ImGuiSelectableFlags_AllowDoubleClick)) {
                                selected_pl_song_ = i;
                                if (ImGui::IsMouseDoubleClicked(0)) {
                                    drag_kind_ = DragKind::None;
                                    drag_idx_ = -1;
                                    ctrl.PlayFromPlaylist(s.active_playlist_idx, i);
                                }
                            }
                            ImGui::PopID();
                        }
                    }
                    ImGui::EndChild();

                    ImGui::PushStyleColor(ImGuiCol_Button, ImVec4(0.06f, 0.58f, 0.40f, 1.0f));
                    if (ImGui::Button("▶ Phát DS")) {
                        drag_kind_ = DragKind::None;
                        drag_idx_ = -1;
                        ctrl.PlayFromPlaylist(s.active_playlist_idx, -1);
                    }
                    ImGui::PopStyleColor();
                    ImGui::SameLine();
                    if (ImGui::Button("↑") && selected_pl_song_ > 0) {
                        ctrl.MoveInActivePlaylist(selected_pl_song_, -1);
                        --selected_pl_song_;
                    }
                    ImGui::SameLine();
                    if (ImGui::Button("↓") && selected_pl_song_ >= 0 &&
                        selected_pl_song_ + 1 < static_cast<int>(active_pl.paths.size())) {
                        ctrl.MoveInActivePlaylist(selected_pl_song_, 1);
                        ++selected_pl_song_;
                    }
                    ImGui::SameLine();
                    if (ImGui::Button("Bỏ") && selected_pl_song_ >= 0) {
                        ctrl.RemoveFromActivePlaylist(selected_pl_song_);
                        selected_pl_song_ = -1;
                    }
                }
                ImGui::EndTabItem();
            }
            ImGui::EndTabBar();
        }
    }

    void RenderRightStage(PianoController& ctrl, const PianoSnapshot& s) {
        float deck_h = edit_mode_ ? 148.0f : 122.0f;
        if (ImGui::BeginChild("##deck", ImVec2(0, deck_h), true, ImGuiWindowFlags_NoScrollbar)) {
            // Hang 1: Ten bai + trang thai
            ImGui::TextColored(s.auto_play ? ImVec4(0.22f, 0.74f, 0.97f, 1.0f) : ImVec4(0.20f, 0.83f, 0.60f, 1.0f),
                               "%s", s.current_title.empty() ? "Nhấp đúp 1 bài MIDI hoặc bấm '+ Bài mới' để tự soạn" : s.current_title.c_str());
            ImGui::SameLine(0, 12);
            ImGui::TextDisabled("— %s", s.status_msg.c_str());

            // Hang 2: Thanh tua thoi gian
            float smooth_t = ComputeSmoothTime(s);
            char t_cur[16], t_tot[16];
            float shown_t = dragging_seek_ ? seek_preview_ : smooth_t;
            FormatTime(shown_t, t_cur, sizeof(t_cur));
            FormatTime(s.total_time, t_tot, sizeof(t_tot));

            ImGui::TextUnformatted(t_cur);
            ImGui::SameLine();
            ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x - 50.0f);
            float max_t = std::max(1.0f, s.total_time);
            float slider_val = std::min(max_t, shown_t);
            if (ImGui::SliderFloat("##seek", &slider_val, 0.0f, max_t, "")) {
                dragging_seek_ = true;
                seek_preview_ = slider_val;
            }
            if (ImGui::IsItemDeactivatedAfterEdit()) {
                dragging_seek_ = false;
                ctrl.Seek(seek_preview_, false);
            } else if (!ImGui::IsItemActive()) {
                dragging_seek_ = false;
            }
            ImGui::SameLine();
            ImGui::TextDisabled("%s", t_tot);

            // Hang 3: Transport + Che do lap + Toc do + Tong
            if (ImGui::Button("⏮", ImVec2(32, 28))) ctrl.PrevTrack();
            ImGui::SameLine(0, 4);
            if (ImGui::Button("-5s", ImVec2(38, 28))) ctrl.Seek(-5.0f, true);
            ImGui::SameLine(0, 4);

            bool playing = (s.play_state == "PLAYING");
            ImGui::PushStyleColor(ImGuiCol_Button, playing ? ImVec4(0.85f, 0.55f, 0.04f, 1.0f)
                                                           : ImVec4(0.06f, 0.62f, 0.42f, 1.0f));
            if (ImGui::Button(playing ? "⏸ Dừng" : (s.play_state == "PAUSED" ? "▶ Tiếp" : "▶ Phát"), ImVec2(84, 28))) {
                ctrl.TogglePlayPause();
            }
            ImGui::PopStyleColor();
            ImGui::SameLine(0, 4);

            ImGui::PushStyleColor(ImGuiCol_Button, ImVec4(0.75f, 0.18f, 0.28f, 1.0f));
            if (ImGui::Button("⏹", ImVec2(32, 28))) ctrl.Stop();
            ImGui::PopStyleColor();
            ImGui::SameLine(0, 4);
            if (ImGui::Button("+5s", ImVec2(38, 28))) ctrl.Seek(5.0f, true);
            ImGui::SameLine(0, 4);
            if (ImGui::Button("⏭", ImVec2(32, 28))) ctrl.NextTrack();

            ImGui::SameLine(0, 10);
            static const char* kModeNames[4] = { "Tuần tự", "Lặp DS", "Lặp 1 bài", "Ngẫu nhiên" };
            if (ImGui::Button(kModeNames[static_cast<int>(s.play_mode)], ImVec2(80, 28))) {
                ctrl.SetPlayMode(static_cast<PlayMode>((static_cast<int>(s.play_mode) + 1) % 4));
            }

            ImGui::SameLine(0, 8);
            float sp = s.speed;
            ImGui::SetNextItemWidth(84.0f);
            if (ImGui::SliderFloat("##spd", &sp, 0.30f, 2.00f, "Tốc %.2fx")) {
                ctrl.SetSpeed(sp);
            }

            ImGui::SameLine(0, 6);
            int tp = s.transpose;
            ImGui::SetNextItemWidth(76.0f);
            if (ImGui::SliderInt("##tp", &tp, -12, 12, "Tông %+d")) {
                ctrl.SetTranspose(tp);
            }

            // Hang 4: Khung quãng + Nốt rơi + Sửa nốt + Bài mới + Lưu .mid
            if (ImGui::SmallButton(practice_3oct_ ? "3 Quãng" : "7 Quãng")) {
                practice_3oct_ = !practice_3oct_;
            }
            if (practice_3oct_) {
                ImGui::SameLine(0, 5);
                int fr = s.game_vocal_range;
                if (ImGui::SmallButton("-")) ctrl.SetGameVocalRange(fr - 1);
                ImGui::SameLine(0, 3);
                ImGui::Text("C%d–B%d", fr, fr + 2);
                ImGui::SameLine(0, 3);
                if (ImGui::SmallButton("+")) ctrl.SetGameVocalRange(fr + 1);
                ImGui::SameLine(0, 6);
                ImGui::Checkbox("Gấp 3Q", &fold_to_3oct_);
            }
            ImGui::SameLine(0, 6);
            ImGui::SetNextItemWidth(78.0f);
            ImGui::SliderFloat("##fall", &fall_window_sec_, 1.5f, 5.0f, "Rơi %.1fs");
            ImGui::SameLine(0, 6);
            ImGui::Checkbox("Chữ", &show_note_labels_on_bars_);

            ImGui::SameLine(0, 8);
            ImGui::PushStyleColor(ImGuiCol_Button, edit_mode_ ? ImVec4(0.76f, 0.34f, 0.05f, 1.0f)
                                                              : ImVec4(0.18f, 0.24f, 0.38f, 1.0f));
            if (ImGui::SmallButton(edit_mode_ ? "● Đang sửa nốt" : "Sửa nốt")) {
                edit_mode_ = !edit_mode_;
                drag_kind_ = DragKind::None;
                drag_idx_ = -1;
                if (edit_mode_) ctrl.PauseIfPlaying();
            }
            ImGui::PopStyleColor();

            ImGui::SameLine(0, 5);
            if (ImGui::SmallButton("+ Bài mới")) {
                ctrl.CreateBlankSong();
                edit_mode_ = true;
                drag_kind_ = DragKind::None;
                drag_idx_ = -1;
            }

            ImGui::SameLine(0, 5);
            ImGui::PushStyleColor(ImGuiCol_Button, ImVec4(0.18f, 0.45f, 0.85f, 1.0f));
            if (ImGui::SmallButton("Lưu .mid")) {
                std::string def_name = s.current_title.empty() ? "custom_song" : (s.current_title + "_custom");
                std::snprintf(export_name_buf_, sizeof(export_name_buf_), "%s", def_name.c_str());
                exp_fold_3oct_ = practice_3oct_ && fold_to_3oct_;
                open_export_popup_ = true;
            }
            ImGui::PopStyleColor();

            // Hang 5 (chi hien khi dang bat che do Sua not)
            if (edit_mode_) {
                static const char* kSnapLabels[5] = { "Lưới: Tắt", "Lưới: 0.05s", "Lưới: 0.10s", "Lưới: 0.125s", "Lưới: 0.25s" };
                if (ImGui::SmallButton(kSnapLabels[snap_idx_])) {
                    snap_idx_ = (snap_idx_ + 1) % 5;
                }
                ImGui::SameLine(0, 8);
                ImGui::SetNextItemWidth(92.0f);
                ImGui::SliderFloat("##defdur", &default_note_dur_, 0.10f, 1.50f, "Dài %.2fs");
                ImGui::SameLine(0, 10);
                ImGui::TextColored(ImVec4(0.98f, 0.75f, 0.25f, 1.0f),
                                   "Trái: Thêm/Kéo • Mép trên: Đổi độ dài • Phải: Xóa • Lăn chuột: Tua");
            }
        }
        ImGui::EndChild();

        ImGui::Spacing();

        if (ImGui::BeginChild("##roll_stage", ImVec2(0, 0), true, ImGuiWindowFlags_NoScrollbar | ImGuiWindowFlags_NoScrollWithMouse)) {
            RenderFallingNotesAndKeyboard(ctrl, s);
        }
        ImGui::EndChild();
    }

    void RenderFallingNotesAndKeyboard(PianoController& ctrl, const PianoSnapshot& s) {
        static constexpr int WHITE_OFFSETS[7] = { 0, 2, 4, 5, 7, 9, 11 };
        static constexpr int BLACK_SLOTS[5]   = { 0, 1, 3, 4, 5 };
        static constexpr int BLACK_OFFSETS[5] = { 1, 3, 6, 8, 10 };
        static constexpr const char* WHITE_NOTE_NAMES[7] = { "C", "D", "E", "F", "G", "A", "B" };
        static constexpr const char* BLACK_NOTE_NAMES[5] = { "C#", "D#", "F#", "G#", "A#" };

        static constexpr const char* ROW_KEY_LABELS[3][7] = {
            { "Z", "X", "C", "V", "B", "N", "M" },
            { "A", "S", "D", "F", "G", "H", "J" },
            { "Q", "W", "E", "R", "T", "Y", "U" }
        };
        static constexpr int ROW_VK_CODES[3][7] = {
            { 'Z', 'X', 'C', 'V', 'B', 'N', 'M' },
            { 'A', 'S', 'D', 'F', 'G', 'H', 'J' },
            { 'Q', 'W', 'E', 'R', 'T', 'Y', 'U' }
        };
        static constexpr ImU32 ROW_COLORS[3] = {
            IM_COL32(139, 92, 246, 235),
            IM_COL32(56, 189, 248, 240),
            IM_COL32(52, 211, 153, 240)
        };
        static constexpr ImU32 BLACK_BAR_COL = IM_COL32(245, 158, 11, 245);

        const int num_octaves = practice_3oct_ ? 3 : 7;
        const int start_oct   = practice_3oct_ ? std::max(1, std::min(5, s.game_vocal_range)) : 1;
        const int min_midi    = (start_oct + 1) * 12;
        const int max_midi    = min_midi + num_octaves * 12 - 1;
        const int total_white = num_octaves * 7;

        ImVec2 avail = ImGui::GetContentRegionAvail();
        float canvas_w = std::max(320.0f, avail.x);
        float canvas_h = std::max(220.0f, avail.y);
        float kb_h     = std::max(88.0f, std::min(118.0f, canvas_h * 0.28f));
        float roll_h   = canvas_h - kb_h;

        ImVec2 p0   = ImGui::GetCursorScreenPos();
        float hit_y = p0.y + roll_h;
        float ww    = canvas_w / static_cast<float>(total_white);
        float bw    = ww * 0.60f;
        float bh    = kb_h * 0.56f;

        // 1. Hai vung nhan chuot tach biet: Khung not roi (tren) & Ban phim (duoi)
        ImGui::SetCursorScreenPos(p0);
        ImGui::InvisibleButton("##piano_roll_canvas", ImVec2(canvas_w, roll_h));
        bool roll_hovered = ImGui::IsItemHovered();

        ImGui::SetCursorScreenPos(ImVec2(p0.x, hit_y));
        ImGui::InvisibleButton("##piano_kb_footer", ImVec2(canvas_w, kb_h));
        bool kb_clicked = ImGui::IsItemHovered() && ImGui::IsMouseClicked(ImGuiMouseButton_Left);
        ImVec2 mp = ImGui::GetMousePos();

        // Toa do X cho tung phim MIDI
        struct KeyGeom {
            bool valid = false;
            bool is_black = false;
            int rel_oct = 0;
            int idx_in_oct = 0;
            float x0 = 0.0f;
            float x1 = 0.0f;
        };
        std::array<KeyGeom, 128> geom{};
        for (int ro = 0; ro < num_octaves; ++ro) {
            int base_m = min_midi + ro * 12;
            for (int w = 0; w < 7; ++w) {
                int wi = ro * 7 + w;
                int m = base_m + WHITE_OFFSETS[w];
                if (m >= 0 && m < 128) {
                    geom[m] = { true, false, ro, w, p0.x + wi * ww, p0.x + (wi + 1) * ww };
                }
            }
            for (int b = 0; b < 5; ++b) {
                int wi = ro * 7 + BLACK_SLOTS[b];
                int m = base_m + BLACK_OFFSETS[b];
                float cx = p0.x + (wi + 1) * ww;
                if (m >= 0 && m < 128) {
                    geom[m] = { true, true, ro, b, cx - bw * 0.5f, cx + bw * 0.5f };
                }
            }
        }

        auto pitchFromX = [&](float x) -> int {
            for (int m = min_midi; m <= max_midi; ++m) {
                if (geom[m].valid && geom[m].is_black && x >= geom[m].x0 && x <= geom[m].x1) {
                    return m;
                }
            }
            for (int m = min_midi; m <= max_midi; ++m) {
                if (geom[m].valid && !geom[m].is_black && x >= geom[m].x0 && x <= geom[m].x1) {
                    return m;
                }
            }
            return -1;
        };

        auto mapVisualPitch = [&](int raw_pitch) -> int {
            int p = raw_pitch + s.transpose;
            while (p < 24) p += 12;
            while (p > 107) p -= 12;
            if (practice_3oct_ && fold_to_3oct_) {
                while (p < min_midi) p += 12;
                while (p > max_midi) p -= 12;
            }
            return p;
        };

        // Xu ly click chuot danh tay tren ban phim duoi
        if (kb_clicked) {
            int clicked_midi = -1;
            for (int m = min_midi; m <= max_midi && clicked_midi < 0; ++m) {
                if (geom[m].valid && geom[m].is_black &&
                    mp.x >= geom[m].x0 && mp.x <= geom[m].x1 &&
                    mp.y >= hit_y && mp.y <= hit_y + bh) {
                    clicked_midi = m;
                }
            }
            if (clicked_midi < 0) {
                for (int m = min_midi; m <= max_midi; ++m) {
                    if (geom[m].valid && !geom[m].is_black &&
                        mp.x >= geom[m].x0 && mp.x <= geom[m].x1 &&
                        mp.y >= hit_y && mp.y <= hit_y + kb_h) {
                        clicked_midi = m;
                        break;
                    }
                }
            }
            if (clicked_midi >= 24 && clicked_midi <= 107) {
                ctrl.PlayManualNote(clicked_midi);
            }
        }

        float cur_t = ComputeSmoothTime(s);
        float lookahead = std::max(1.2f, fall_window_sec_);
        float px_per_sec = roll_h / lookahead;

        // Lan chuot tren khung not roi de tua nhanh tien/lui
        if (roll_hovered) {
            float wheel = ImGui::GetIO().MouseWheel;
            if (std::fabs(wheel) > 0.01f) {
                float step = ImGui::GetIO().KeyShift ? 1.5f : 0.40f;
                ctrl.Seek(wheel * step, true);
                cur_t = std::max(0.0f, std::min(std::max(1.0f, s.total_time), cur_t + wheel * step));
            }
        }

        // === XU LY TUONG TAC SUA NOT (THEM / KEO / DOI DO DAI / XOA) ===
        int hovered_note_idx = -1;
        DragKind hovered_kind = DragKind::None;

        if (edit_mode_ && s.song_notes) {
            const auto& notes = *s.song_notes;
            if (drag_idx_ >= static_cast<int>(notes.size())) {
                drag_kind_ = DragKind::None;
                drag_idx_ = -1;
            }

            // Tim not dang bi chuot tro vao (uu tien phim den truoc vi ve de len tren)
            if (roll_hovered && drag_kind_ == DragKind::None) {
                float min_scan = std::max(0.0f, cur_t - 6.5f);
                auto it_begin = std::lower_bound(
                    notes.begin(), notes.end(), min_scan,
                    [](const MidiNote& a, float t) { return a.start < t; }
                );
                for (int pass = 1; pass >= 0 && hovered_note_idx < 0; --pass) {
                    for (auto it = it_begin; it != notes.end(); ++it) {
                        if (it->start > cur_t + lookahead + 0.1f) break;
                        float t_start = it->start - cur_t;
                        float t_end   = (it->start + it->duration) - cur_t;
                        if (t_end < -0.05f) continue;

                        int p = mapVisualPitch(it->pitch);
                        if (p < min_midi || p > max_midi || !geom[p].valid) continue;
                        const KeyGeom& kg = geom[p];
                        if ((pass == 0 && kg.is_black) || (pass == 1 && !kg.is_black)) continue;

                        float y_bot = hit_y - t_start * px_per_sec;
                        float y_top = hit_y - t_end * px_per_sec;
                        if (y_bot - y_top < 14.0f) y_top = y_bot - 14.0f;

                        float pad = kg.is_black ? 1.0f : 2.0f;
                        if (mp.x >= kg.x0 + pad - 1.5f && mp.x <= kg.x1 - pad + 1.5f &&
                            mp.y >= y_top - 4.0f && mp.y <= y_bot + 3.0f) {
                            hovered_note_idx = static_cast<int>(it - notes.begin());
                            hovered_kind = (mp.y <= y_top + 7.5f) ? DragKind::ResizeTop : DragKind::Move;
                            break;
                        }
                    }
                }
            }

            // Hien con tro chuot truc quan
            if (drag_kind_ == DragKind::ResizeTop || hovered_kind == DragKind::ResizeTop) {
                ImGui::SetMouseCursor(ImGuiMouseCursor_ResizeNS);
            } else if (drag_kind_ == DragKind::Move || hovered_kind == DragKind::Move) {
                ImGui::SetMouseCursor(ImGuiMouseCursor_Hand);
            }

            // Click phai vao not -> Xoa not
            if (roll_hovered && drag_kind_ == DragKind::None && hovered_note_idx >= 0 &&
                ImGui::IsMouseClicked(ImGuiMouseButton_Right)) {
                ctrl.DeleteNote(static_cast<size_t>(hovered_note_idx));
                hovered_note_idx = -1;
            }
            // Click trai vao not -> Bat dau keo di chuyen hoac doi do dai
            else if (roll_hovered && drag_kind_ == DragKind::None && hovered_note_idx >= 0 &&
                     ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
                drag_kind_ = hovered_kind;
                drag_idx_ = hovered_note_idx;
                drag_preview_ = notes[static_cast<size_t>(drag_idx_)];
                float mouse_t = cur_t + (hit_y - mp.y) / px_per_sec;
                drag_time_offset_ = mouse_t - drag_preview_.start;
                last_preview_pitch_ = mapVisualPitch(drag_preview_.pitch);
                ctrl.PlayManualNote(last_preview_pitch_);
            }
            // Click trai vao khoang trong -> Them not moi ngay tai cho
            else if (roll_hovered && drag_kind_ == DragKind::None && hovered_note_idx < 0 &&
                     ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
                int vis_p = pitchFromX(mp.x);
                if (vis_p >= 24 && vis_p <= 107) {
                    float raw_t = cur_t + (hit_y - mp.y) / px_per_sec;
                    float snapped_t = ApplySnap(raw_t);
                    int store_p = std::max(24, std::min(107, vis_p - s.transpose));
                    ctrl.AddNote(MidiNote{ snapped_t, default_note_dur_, store_p });
                    ctrl.PlayManualNote(vis_p);
                }
            }

            // Dang giu chuot keo not
            if (drag_kind_ != DragKind::None && drag_idx_ >= 0) {
                if (ImGui::IsMouseDown(ImGuiMouseButton_Left)) {
                    float mouse_t = cur_t + (hit_y - mp.y) / px_per_sec;
                    if (drag_kind_ == DragKind::Move) {
                        drag_preview_.start = ApplySnap(mouse_t - drag_time_offset_);
                        int vis_p = pitchFromX(mp.x);
                        if (vis_p >= 24 && vis_p <= 107) {
                            drag_preview_.pitch = std::max(24, std::min(107, vis_p - s.transpose));
                            if (vis_p != last_preview_pitch_) {
                                last_preview_pitch_ = vis_p;
                                ctrl.PlayManualNote(vis_p);
                            }
                        }
                    } else if (drag_kind_ == DragKind::ResizeTop) {
                        float end_t = ApplySnap(mouse_t);
                        float min_dur = std::max(0.08f, CurrentSnapSec());
                        drag_preview_.duration = std::max(min_dur, std::min(6.0f, end_t - drag_preview_.start));
                    }
                } else {
                    // Nha chuot -> Luu vi tri/do dai moi
                    ctrl.UpdateNote(static_cast<size_t>(drag_idx_), drag_preview_);
                    drag_kind_ = DragKind::None;
                    drag_idx_ = -1;
                }
            }
        } else {
            drag_kind_ = DragKind::None;
            drag_idx_ = -1;
        }

        ImDrawList* dl = ImGui::GetWindowDrawList();

        // === PHAN 1: NEN & LUOI COT NOT ROI ===
        dl->AddRectFilled(p0, ImVec2(p0.x + canvas_w, hit_y), IM_COL32(8, 12, 22, 245));
        if (edit_mode_) {
            dl->AddRect(p0, ImVec2(p0.x + canvas_w, hit_y), IM_COL32(245, 158, 11, 175), 0.0f, 0, 1.5f);
        }

        for (int ro = 0; ro < num_octaves; ++ro) {
            int base_m = min_midi + ro * 12;
            for (int w = 0; w < 7; ++w) {
                int m = base_m + WHITE_OFFSETS[w];
                ImU32 line_col = (w == 0) ? IM_COL32(51, 65, 85, 165) : IM_COL32(30, 41, 59, 95);
                dl->AddLine(ImVec2(geom[m].x0, p0.y), ImVec2(geom[m].x0, hit_y), line_col, (w == 0) ? 1.5f : 1.0f);
            }
            for (int b = 0; b < 5; ++b) {
                int m = base_m + BLACK_OFFSETS[b];
                dl->AddRectFilled(ImVec2(geom[m].x0, p0.y), ImVec2(geom[m].x1, hit_y), IM_COL32(4, 7, 14, 130));
            }
        }

        // Luoi ngang theo giay (va luoi phu 0.25s khi dang o che do Sua not)
        float grid_step = edit_mode_ ? 0.25f : 1.0f;
        float first_g = std::floor(cur_t / grid_step) * grid_step + grid_step;
        for (float gs = first_g; gs < cur_t + lookahead; gs += grid_step) {
            float gy = hit_y - (gs - cur_t) * px_per_sec;
            if (gy > p0.y && gy < hit_y) {
                bool whole_sec = std::fabs(gs - std::round(gs)) < 0.01f;
                ImU32 gcol = whole_sec ? IM_COL32(51, 65, 85, 145) : IM_COL32(30, 41, 59, 65);
                dl->AddLine(ImVec2(p0.x, gy), ImVec2(p0.x + canvas_w, gy), gcol, whole_sec ? 1.2f : 1.0f);
                if (edit_mode_ && whole_sec) {
                    char slbl[16];
                    FormatTime(gs, slbl, sizeof(slbl));
                    dl->AddText(ImVec2(p0.x + 4.0f, gy - 14.0f), IM_COL32(100, 116, 139, 175), slbl);
                }
            }
        }

        // === PHAN 2: VE CAC THANH NOT ROI ===
        std::array<bool, 128> hitting_keys{};
        dl->PushClipRect(p0, ImVec2(p0.x + canvas_w, hit_y), true);

        if (s.song_notes && !s.song_notes->empty()) {
            const auto& notes = *s.song_notes;
            float min_start_scan = std::max(0.0f, cur_t - 6.5f);
            auto it_begin = std::lower_bound(
                notes.begin(), notes.end(), min_start_scan,
                [](const MidiNote& a, float t) { return a.start < t; }
            );

            auto drawSingleNote = [&](const MidiNote& nt, int idx, int pass) {
                float t_start = nt.start - cur_t;
                float t_end   = (nt.start + nt.duration) - cur_t;
                if (t_end < -0.05f || t_start > lookahead + 0.1f) return;

                int p = mapVisualPitch(nt.pitch);
                if (p < min_midi || p > max_midi || !geom[p].valid) return;

                const KeyGeom& kg = geom[p];
                if ((pass == 0 && kg.is_black) || (pass == 1 && !kg.is_black)) return;

                bool is_hit = (t_start <= 0.04f && t_end >= -0.05f);
                if (is_hit) hitting_keys[p] = true;

                float y_bot = hit_y - t_start * px_per_sec;
                float y_top = hit_y - t_end * px_per_sec;
                if (y_bot - y_top < 14.0f) y_top = y_bot - 14.0f;

                float pad = kg.is_black ? 1.0f : 2.0f;
                ImVec2 a(kg.x0 + pad, y_top);
                ImVec2 b(kg.x1 - pad, y_bot);

                ImU32 fill_col = kg.is_black
                    ? BLACK_BAR_COL
                    : ROW_COLORS[practice_3oct_ ? kg.rel_oct : (kg.rel_oct % 3)];

                bool is_sel = edit_mode_ && (idx == drag_idx_ || idx == hovered_note_idx);
                if (is_hit || is_sel) {
                    dl->AddRectFilled(ImVec2(a.x - 1.5f, a.y - 1.5f), ImVec2(b.x + 1.5f, b.y + 1.5f),
                                      is_sel ? IM_COL32(255, 255, 255, 130) : IM_COL32(255, 255, 255, 85), 5.0f);
                }
                dl->AddRectFilled(a, b, fill_col, 4.0f);
                dl->AddRect(a, b, (is_hit || is_sel) ? IM_COL32(255, 255, 255, 245) : IM_COL32(15, 23, 42, 180),
                            4.0f, 0, is_sel ? 2.0f : 1.0f);

                // Tay nam keo do dai o mep tren khi o che do Sua not
                if (edit_mode_ && (b.x - a.x) >= 8.0f) {
                    dl->AddRectFilled(ImVec2(a.x + 2.0f, a.y + 1.0f), ImVec2(b.x - 2.0f, a.y + 4.0f),
                                      is_sel ? IM_COL32(255, 255, 255, 255) : IM_COL32(255, 255, 255, 115), 2.0f);
                }

                if (show_note_labels_on_bars_ && practice_3oct_ && (b.y - a.y) >= 16.0f && (b.x - a.x) >= 14.0f) {
                    const char* txt = kg.is_black
                        ? BLACK_NOTE_NAMES[kg.idx_in_oct]
                        : ROW_KEY_LABELS[kg.rel_oct][kg.idx_in_oct];
                    ImVec2 ts = ImGui::CalcTextSize(txt);
                    float tx = (a.x + b.x - ts.x) * 0.5f;
                    float ty = std::max(a.y + 4.0f, b.y - ts.y - 2.0f);
                    dl->AddText(ImVec2(tx, ty), IM_COL32(10, 15, 28, 255), txt);
                }
            };

            for (int pass = 0; pass < 2; ++pass) {
                for (auto it = it_begin; it != notes.end(); ++it) {
                    int idx = static_cast<int>(it - notes.begin());
                    if (drag_kind_ != DragKind::None && idx == drag_idx_) continue;
                    if (it->start > cur_t + lookahead + 0.1f) break;
                    drawSingleNote(*it, idx, pass);
                }
                if (drag_kind_ != DragKind::None && drag_idx_ >= 0) {
                    drawSingleNote(drag_preview_, drag_idx_, pass);
                }
            }
        } else {
            const char* hint = edit_mode_
                ? "Click trái vào bất kỳ cột phím nào để thêm nốt mới • Lăn chuột để tua thời gian"
                : "Chọn 1 bài MIDI ở cột trái hoặc bấm 'Sửa nốt' / '+ Bài mới' để tự soạn";
            ImVec2 ts = ImGui::CalcTextSize(hint);
            dl->AddText(ImVec2(p0.x + (canvas_w - ts.x) * 0.5f, p0.y + (roll_h - ts.y) * 0.5f),
                        IM_COL32(148, 163, 184, 185), hint);
        }

        // Bong xem truoc (Ghost Note) khi re chuot len khoang trong o che do Sua not
        if (edit_mode_ && roll_hovered && drag_kind_ == DragKind::None && hovered_note_idx < 0) {
            int vis_p = pitchFromX(mp.x);
            if (vis_p >= min_midi && vis_p <= max_midi && geom[vis_p].valid) {
                float raw_t = cur_t + (hit_y - mp.y) / px_per_sec;
                float snapped_t = ApplySnap(raw_t);
                float y_bot = hit_y - (snapped_t - cur_t) * px_per_sec;
                float y_top = hit_y - (snapped_t + default_note_dur_ - cur_t) * px_per_sec;
                if (y_bot - y_top < 14.0f) y_top = y_bot - 14.0f;

                const KeyGeom& kg = geom[vis_p];
                float pad = kg.is_black ? 1.0f : 2.0f;
                dl->AddRectFilled(ImVec2(kg.x0 + pad, y_top), ImVec2(kg.x1 - pad, y_bot),
                                  IM_COL32(255, 255, 255, 55), 4.0f);
                dl->AddRect(ImVec2(kg.x0 + pad, y_top), ImVec2(kg.x1 - pad, y_bot),
                            IM_COL32(245, 158, 11, 220), 4.0f, 0, 1.5f);

                char tip[48];
                std::snprintf(tip, sizeof(tip), "+ %s @ %.2fs", MidiPitchName(vis_p).c_str(), snapped_t);
                dl->AddText(ImVec2(mp.x + 12.0f, mp.y - 18.0f), IM_COL32(253, 224, 71, 240), tip);
            }
        }
        // Hien thong so khi dang keo not
        if (edit_mode_ && drag_kind_ != DragKind::None) {
            int vis_p = mapVisualPitch(drag_preview_.pitch);
            char tip[64];
            std::snprintf(tip, sizeof(tip), "%s | %.2fs (dài %.2fs)",
                          MidiPitchName(vis_p).c_str(), drag_preview_.start, drag_preview_.duration);
            dl->AddText(ImVec2(mp.x + 12.0f, mp.y - 18.0f), IM_COL32(255, 255, 255, 245), tip);
        }

        dl->PopClipRect();

        // Vach cham (Hit Line)
        dl->AddLine(ImVec2(p0.x, hit_y - 1.0f), ImVec2(p0.x + canvas_w, hit_y - 1.0f),
                    edit_mode_ ? IM_COL32(245, 158, 11, 235)
                               : (s.auto_play ? IM_COL32(56, 189, 248, 220) : IM_COL32(52, 211, 153, 230)),
                    2.5f);

        // Doc phim vat ly dang bam (khong chan game)
        bool allow_key_read = !ImGui::GetIO().WantTextInput;
        std::array<bool, 128> user_pressed{};
        if (practice_3oct_ && allow_key_read) {
            for (int ro = 0; ro < 3; ++ro) {
                int base_m = min_midi + ro * 12;
                for (int w = 0; w < 7; ++w) {
                    if (GetAsyncKeyState(ROW_VK_CODES[ro][w]) & 0x8000) {
                        int m = base_m + WHITE_OFFSETS[w];
                        if (m >= 0 && m < 128) user_pressed[m] = true;
                    }
                }
            }
        }

        // === PHAN 3: BAN PHIM O CHAN CAC COT NOT NHAC ===
        for (int ro = 0; ro < num_octaves; ++ro) {
            int base_m = min_midi + ro * 12;
            for (int w = 0; w < 7; ++w) {
                int m = base_m + WHITE_OFFSETS[w];
                const KeyGeom& kg = geom[m];
                bool target_lit = hitting_keys[m] || (s.auto_play && s.active_keys[m]);
                bool self_lit   = user_pressed[m];

                ImVec2 a(kg.x0 + 0.6f, hit_y);
                ImVec2 b(kg.x1 - 0.6f, hit_y + kb_h);

                ImU32 bg = IM_COL32(236, 242, 250, 255);
                if (self_lit) {
                    bg = IM_COL32(134, 239, 172, 255);
                } else if (target_lit) {
                    bg = ROW_COLORS[practice_3oct_ ? ro : (ro % 3)];
                }

                dl->AddRectFilled(a, b, bg, 4.0f, ImDrawFlags_RoundCornersBottom);
                dl->AddRect(a, b, self_lit ? IM_COL32(22, 163, 74, 255) : IM_COL32(30, 41, 59, 255),
                            4.0f, ImDrawFlags_RoundCornersBottom);

                if (practice_3oct_) {
                    dl->AddRectFilled(ImVec2(a.x + 1.0f, a.y), ImVec2(b.x - 1.0f, a.y + 4.0f), ROW_COLORS[ro]);

                    const char* klbl = ROW_KEY_LABELS[ro][w];
                    float cap_h = 22.0f;
                    float cap_w = std::min(ww - 6.0f, 26.0f);
                    float cx = (a.x + b.x) * 0.5f;
                    ImVec2 ca(cx - cap_w * 0.5f, b.y - cap_h - 5.0f);
                    ImVec2 cb(cx + cap_w * 0.5f, b.y - 5.0f);

                    ImU32 cap_bg = (target_lit || self_lit)
                        ? IM_COL32(15, 23, 42, 230)
                        : IM_COL32(30, 41, 59, 220);
                    dl->AddRectFilled(ca, cb, cap_bg, 4.0f);
                    ImVec2 ks = ImGui::CalcTextSize(klbl);
                    dl->AddText(ImVec2(cx - ks.x * 0.5f, ca.y + (cap_h - ks.y) * 0.5f),
                                (target_lit || self_lit) ? IM_COL32(255, 255, 255, 255) : ROW_COLORS[ro], klbl);

                    char nlbl[8];
                    std::snprintf(nlbl, sizeof(nlbl), "%s%d", WHITE_NOTE_NAMES[w], start_oct + ro);
                    ImVec2 ns = ImGui::CalcTextSize(nlbl);
                    if (ns.x <= ww - 2.0f) {
                        dl->AddText(ImVec2(cx - ns.x * 0.5f, ca.y - ns.y - 2.0f),
                                    (target_lit || self_lit) ? IM_COL32(15, 23, 42, 235) : IM_COL32(100, 116, 139, 220),
                                    nlbl);
                    }
                } else if (w == 0) {
                    char c_lbl[8];
                    std::snprintf(c_lbl, sizeof(c_lbl), "C%d", start_oct + ro);
                    dl->AddText(ImVec2(a.x + 2.0f, b.y - 18.0f),
                                target_lit ? IM_COL32(11, 17, 32, 255) : IM_COL32(100, 116, 139, 255), c_lbl);
                }
            }
        }

        for (int ro = 0; ro < num_octaves; ++ro) {
            int base_m = min_midi + ro * 12;
            for (int b = 0; b < 5; ++b) {
                int m = base_m + BLACK_OFFSETS[b];
                const KeyGeom& kg = geom[m];
                bool target_lit = hitting_keys[m] || (s.auto_play && s.active_keys[m]);

                ImVec2 a(kg.x0, hit_y);
                ImVec2 c(kg.x1, hit_y + bh);
                ImU32 col = target_lit ? BLACK_BAR_COL : IM_COL32(15, 23, 42, 255);
                dl->AddRectFilled(a, c, col, 3.0f, ImDrawFlags_RoundCornersBottom);
                dl->AddRect(a, c, target_lit ? IM_COL32(255, 255, 255, 220) : IM_COL32(51, 65, 85, 255),
                            3.0f, ImDrawFlags_RoundCornersBottom);

                if (practice_3oct_ && (c.x - a.x) >= 15.0f) {
                    const char* blbl = BLACK_NOTE_NAMES[b];
                    ImVec2 bs = ImGui::CalcTextSize(blbl);
                    if (bs.x <= (c.x - a.x) + 2.0f) {
                        dl->AddText(ImVec2((a.x + c.x - bs.x) * 0.5f, c.y - bs.y - 3.0f),
                                    target_lit ? IM_COL32(15, 23, 42, 255) : IM_COL32(203, 213, 225, 215), blbl);
                    }
                }
            }
        }
    }

    void RenderNewPlaylistModal(PianoController& ctrl) {
        if (open_new_pl_popup_) {
            ImGui::OpenPopup("Tạo danh sách phát mới");
            open_new_pl_popup_ = false;
        }
        if (ImGui::BeginPopupModal("Tạo danh sách phát mới", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) {
            ImGui::InputTextWithHint("##pl_name", "Nhập tên danh sách...", new_pl_buf_, sizeof(new_pl_buf_));
            ImGui::Spacing();
            if (ImGui::Button("Tạo", ImVec2(90, 0))) {
                if (new_pl_buf_[0] != '\0') ctrl.CreatePlaylist(new_pl_buf_);
                ImGui::CloseCurrentPopup();
            }
            ImGui::SameLine();
            if (ImGui::Button("Hủy", ImVec2(90, 0))) {
                ImGui::CloseCurrentPopup();
            }
            ImGui::EndPopup();
        }
    }

    void RenderExportMidiModal(PianoController& ctrl, const PianoSnapshot& s) {
        if (open_export_popup_) {
            ImGui::OpenPopup("Xuất file MIDI tùy chỉnh");
            open_export_popup_ = false;
        }
        if (ImGui::BeginPopupModal("Xuất file MIDI tùy chỉnh", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) {
            ImGui::TextUnformatted("Tên file lưu trong thư mục songs/ (.mid):");
            ImGui::SetNextItemWidth(320.0f);
            ImGui::InputTextWithHint("##exp_name", "ten_bai_nhac", export_name_buf_, sizeof(export_name_buf_));

            ImGui::Spacing();
            char lbl_sp[64], lbl_tp[64], lbl_oct[64];
            std::snprintf(lbl_sp, sizeof(lbl_sp), "Lưu cứng tốc độ hiện tại (%.2fx)", s.speed);
            std::snprintf(lbl_tp, sizeof(lbl_tp), "Lưu cứng dịch tông hiện tại (%+d)", s.transpose);
            std::snprintf(lbl_oct, sizeof(lbl_oct), "Gấp toàn bộ nốt vào 3 quãng (C%d–B%d)",
                          s.game_vocal_range, s.game_vocal_range + 2);

            ImGui::Checkbox(lbl_sp, &exp_bake_speed_);
            ImGui::Checkbox(lbl_tp, &exp_bake_tp_);
            ImGui::Checkbox(lbl_oct, &exp_fold_3oct_);

            ImGui::Spacing();
            if (ImGui::Button("Lưu .mid", ImVec2(120, 0))) {
                ctrl.ExportCurrentSongToMidi(export_name_buf_, exp_bake_speed_, exp_bake_tp_,
                                             exp_fold_3oct_, s.game_vocal_range);
                ImGui::CloseCurrentPopup();
            }
            ImGui::SameLine();
            if (ImGui::Button("Hủy", ImVec2(90, 0))) {
                ImGui::CloseCurrentPopup();
            }
            ImGui::EndPopup();
        }
    }
};