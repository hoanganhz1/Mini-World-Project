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
        float win_w = std::min(1080.0f, disp.x - 32.0f);
        float win_h = std::min(680.0f, disp.y - 32.0f);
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
                float left_w = std::max(255.0f, std::min(320.0f, ImGui::GetContentRegionAvail().x * 0.30f));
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
        ImGui::End();
    }

private:
    bool show_sidebar_ = true;
    bool practice_3oct_ = true;   // true = 3 Quang (21 phim co nhan Z-M / A-J / Q-U), false = Full 7 Quang
    bool fold_to_3oct_ = true;    // Gap cac not ngoai 3 quang vao dung 3 hang phim
    bool show_note_labels_on_bars_ = true;
    float fall_window_sec_ = 2.8f; // Thoi gian not roi tu dinh xuong vach cham (giay)

    char search_buf_[128]{};
    char new_pl_buf_[64]{};
    bool open_new_pl_popup_ = false;
    int selected_pl_song_ = -1;
    bool dragging_seek_ = false;
    float seek_preview_ = 0.0f;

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

    void RenderTopBar(PianoController& ctrl, const PianoSnapshot& s, bool& want_unload) {
        ImVec4 dot_col = s.bridge_ready
            ? (s.piano_ui_open ? ImVec4(0.06f, 0.73f, 0.51f, 1.0f) : ImVec4(0.96f, 0.62f, 0.04f, 1.0f))
            : ImVec4(0.96f, 0.25f, 0.37f, 1.0f);

        ImGui::TextColored(dot_col, "●");
        ImGui::SameLine(0, 6);
        ImGui::TextUnformatted("MiniWorld Piano");
        ImGui::SameLine(0, 14);

        // Nut chuyen nhanh che do: Tu dan <-> Tap dan (Chi not roi)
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

        // Cum nut ben phai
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
                                    ctrl.PlayFromPlaylist(s.active_playlist_idx, i);
                                }
                            }
                            ImGui::PopID();
                        }
                    }
                    ImGui::EndChild();

                    ImGui::PushStyleColor(ImGuiCol_Button, ImVec4(0.06f, 0.58f, 0.40f, 1.0f));
                    if (ImGui::Button("▶ Phát DS")) {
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
        // 1. Khung dieu khien gon phia tren
        if (ImGui::BeginChild("##deck", ImVec2(0, 122.0f), true, ImGuiWindowFlags_NoScrollbar)) {
            // Hang 1: Ten bai + trang thai
            ImGui::TextColored(s.auto_play ? ImVec4(0.22f, 0.74f, 0.97f, 1.0f) : ImVec4(0.20f, 0.83f, 0.60f, 1.0f),
                               "%s", s.current_title.empty() ? "Nhấp đúp 1 bài MIDI ở cột trái để bắt đầu" : s.current_title.c_str());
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
            if (ImGui::Button(playing ? "⏸ Dừng" : (s.play_state == "PAUSED" ? "▶ Tiếp" : "▶ Phát"), ImVec2(88, 28))) {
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

            ImGui::SameLine(0, 12);
            static const char* kModeNames[4] = { "Tuần tự", "Lặp DS", "Lặp 1 bài", "Ngẫu nhiên" };
            if (ImGui::Button(kModeNames[static_cast<int>(s.play_mode)], ImVec2(84, 28))) {
                ctrl.SetPlayMode(static_cast<PlayMode>((static_cast<int>(s.play_mode) + 1) % 4));
            }

            ImGui::SameLine(0, 10);
            float sp = s.speed;
            ImGui::SetNextItemWidth(86.0f);
            if (ImGui::SliderFloat("##spd", &sp, 0.30f, 2.00f, "Tốc %.2fx")) {
                ctrl.SetSpeed(sp);
            }

            ImGui::SameLine(0, 6);
            int tp = s.transpose;
            ImGui::SetNextItemWidth(78.0f);
            if (ImGui::SliderInt("##tp", &tp, -12, 12, "Tông %+d")) {
                ctrl.SetTranspose(tp);
            }

            // Hang 4: Tuy chinh hien thi Not roi & Quang tap dan
            if (ImGui::SmallButton(practice_3oct_ ? "Khung: 3 Quãng (Phím)" : "Khung: 7 Quãng (Full)")) {
                practice_3oct_ = !practice_3oct_;
            }
            if (practice_3oct_) {
                ImGui::SameLine(0, 8);
                int fr = s.game_vocal_range;
                if (ImGui::SmallButton("-")) ctrl.SetGameVocalRange(fr - 1);
                ImGui::SameLine(0, 4);
                ImGui::Text("C%d–B%d", fr, fr + 2);
                ImGui::SameLine(0, 4);
                if (ImGui::SmallButton("+")) ctrl.SetGameVocalRange(fr + 1);

                ImGui::SameLine(0, 10);
                ImGui::Checkbox("Gấp vào 3 quãng", &fold_to_3oct_);
            }
            ImGui::SameLine(0, 10);
            ImGui::SetNextItemWidth(92.0f);
            ImGui::SliderFloat("##fall", &fall_window_sec_, 1.5f, 5.0f, "Rơi %.1fs");
            ImGui::SameLine(0, 8);
            ImGui::Checkbox("Chữ trên nốt", &show_note_labels_on_bars_);
        }
        ImGui::EndChild();

        ImGui::Spacing();

        // 2. Khu vuc chinh: Hieu ung Not roi (Piano Roll) + Ban phim chan not nhac
        if (ImGui::BeginChild("##roll_stage", ImVec2(0, 0), true, ImGuiWindowFlags_NoScrollbar | ImGuiWindowFlags_NoScrollWithMouse)) {
            RenderFallingNotesAndKeyboard(ctrl, s);
        }
        ImGui::EndChild();
    }

    // Ve hieu ung not roi 60 FPS + ban phim co nhan phim may tinh ngay chan moi cot not
    void RenderFallingNotesAndKeyboard(PianoController& ctrl, const PianoSnapshot& s) {
        static constexpr int WHITE_OFFSETS[7] = { 0, 2, 4, 5, 7, 9, 11 };
        static constexpr int BLACK_SLOTS[5]   = { 0, 1, 3, 4, 5 };
        static constexpr int BLACK_OFFSETS[5] = { 1, 3, 6, 8, 10 };
        static constexpr const char* WHITE_NOTE_NAMES[7] = { "C", "D", "E", "F", "G", "A", "B" };
        static constexpr const char* BLACK_NOTE_NAMES[5] = { "C#", "D#", "F#", "G#", "A#" };

        // Nhan phim 3 hang chuan Mini World (Tu quang thap -> quang cao)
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

        // Mau theo 3 hang phim (de nhin nhanh quang thap / giua / cao khi tap)
        static constexpr ImU32 ROW_COLORS[3] = {
            IM_COL32(139, 92, 246, 235),  // Hang duoi Z-M: Tim
            IM_COL32(56, 189, 248, 240),  // Hang giua A-J: Xanh duong sang
            IM_COL32(52, 211, 153, 240)   // Hang tren Q-U: Xanh ngoc
        };
        static constexpr ImU32 BLACK_BAR_COL = IM_COL32(245, 158, 11, 245); // Phim den: Vang cam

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

        ImVec2 p0    = ImGui::GetCursorScreenPos();
        float hit_y  = p0.y + roll_h;
        float ww     = canvas_w / static_cast<float>(total_white);
        float bw     = ww * 0.60f;
        float bh     = kb_h * 0.56f;

        // Vung tuong tac chuot chi nam o ban phim (khong chan keo cua so)
        ImGui::SetCursorScreenPos(ImVec2(p0.x, hit_y));
        ImGui::InvisibleButton("##piano_kb_footer", ImVec2(canvas_w, kb_h));
        bool kb_clicked = ImGui::IsItemHovered() && ImGui::IsMouseClicked(ImGuiMouseButton_Left);
        ImVec2 mp = ImGui::GetMousePos();

        // Bang toa do X chinh xac cho tung phim MIDI trong khung hien thi
        struct KeyGeom {
            bool valid = false;
            bool is_black = false;
            int rel_oct = 0;
            int idx_in_oct = 0; // 0..6 (trang) hoac 0..4 (den)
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

        // Xu ly click chuot danh tay tren phim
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

        ImDrawList* dl = ImGui::GetWindowDrawList();

        // === PHAN 1: NEN & LUOI COT NOT ROI ===
        dl->AddRectFilled(p0, ImVec2(p0.x + canvas_w, hit_y), IM_COL32(8, 12, 22, 245));

        // To nen nhat cho cac cot phim den + ke duong doc phan cach quang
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

        // Ke luoi ngang nhip giay troi muot theo thoi gian
        float cur_t = ComputeSmoothTime(s);
        float lookahead = std::max(1.2f, fall_window_sec_);
        float px_per_sec = roll_h / lookahead;

        float first_sec = std::floor(cur_t) + 1.0f;
        for (float gs = first_sec; gs < cur_t + lookahead; gs += 1.0f) {
            float gy = hit_y - (gs - cur_t) * px_per_sec;
            if (gy > p0.y && gy < hit_y) {
                dl->AddLine(ImVec2(p0.x, gy), ImVec2(p0.x + canvas_w, gy), IM_COL32(30, 41, 59, 110), 1.0f);
            }
        }

        // === PHAN 2: VE CAC THANH NOT ROI ===
        std::array<bool, 128> hitting_keys{};
        if (s.song_notes && !s.song_notes->empty()) {
            const auto& notes = *s.song_notes;
            float min_start_scan = std::max(0.0f, cur_t - 6.5f);
            auto it_begin = std::lower_bound(
                notes.begin(), notes.end(), min_start_scan,
                [](const MidiNote& a, float t) { return a.start < t; }
            );

            dl->PushClipRect(p0, ImVec2(p0.x + canvas_w, hit_y), true);

            // Ve 2 luot: luot 0 = phim trang, luot 1 = phim den (noi len tren)
            for (int pass = 0; pass < 2; ++pass) {
                for (auto it = it_begin; it != notes.end(); ++it) {
                    const MidiNote& nt = *it;
                    if (nt.start > cur_t + lookahead + 0.1f) break;

                    float t_start = nt.start - cur_t;
                    float t_end   = (nt.start + nt.duration) - cur_t;
                    if (t_end < -0.05f) continue;

                    int p = nt.pitch + s.transpose;
                    while (p < 24) p += 12;
                    while (p > 107) p -= 12;
                    if (practice_3oct_ && fold_to_3oct_) {
                        while (p < min_midi) p += 12;
                        while (p > max_midi) p -= 12;
                    }
                    if (p < min_midi || p > max_midi || !geom[p].valid) continue;

                    const KeyGeom& kg = geom[p];
                    if ((pass == 0 && kg.is_black) || (pass == 1 && !kg.is_black)) continue;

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

                    if (is_hit) {
                        // Vong sang khi cham vach danh
                        dl->AddRectFilled(ImVec2(a.x - 1.5f, a.y - 1.5f), ImVec2(b.x + 1.5f, b.y + 1.5f),
                                          IM_COL32(255, 255, 255, 90), 5.0f);
                    }
                    dl->AddRectFilled(a, b, fill_col, 4.0f);
                    dl->AddRect(a, b, is_hit ? IM_COL32(255, 255, 255, 240) : IM_COL32(15, 23, 42, 180), 4.0f);

                    // In ten phim ngay trong than thanh not roi (khi che do 3 Quang)
                    if (show_note_labels_on_bars_ && practice_3oct_ && (b.y - a.y) >= 16.0f && (b.x - a.x) >= 14.0f) {
                        const char* txt = kg.is_black
                            ? BLACK_NOTE_NAMES[kg.idx_in_oct]
                            : ROW_KEY_LABELS[kg.rel_oct][kg.idx_in_oct];
                        ImVec2 ts = ImGui::CalcTextSize(txt);
                        float tx = (a.x + b.x - ts.x) * 0.5f;
                        float ty = std::max(a.y + 1.0f, b.y - ts.y - 2.0f);
                        dl->AddText(ImVec2(tx, ty), IM_COL32(10, 15, 28, 255), txt);
                    }
                }
            }
            dl->PopClipRect();
        } else {
            const char* hint = "Chọn 1 bài MIDI ở cột trái — nốt nhạc sẽ rơi xuống thẳng từng phím bên dưới";
            ImVec2 ts = ImGui::CalcTextSize(hint);
            dl->AddText(ImVec2(p0.x + (canvas_w - ts.x) * 0.5f, p0.y + (roll_h - ts.y) * 0.5f),
                        IM_COL32(148, 163, 184, 180), hint);
        }

        // Vach cham (Hit Line) sang o chan vung not roi
        dl->AddLine(ImVec2(p0.x, hit_y - 1.0f), ImVec2(p0.x + canvas_w, hit_y - 1.0f),
                    s.auto_play ? IM_COL32(56, 189, 248, 220) : IM_COL32(52, 211, 153, 230), 2.5f);

        // Kiem tra phim vat ly dang duoc nguoi choi an (chi doc trang thai, KHONG chan game)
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

        // === PHAN 3: BAN PHIM O CHAN CAC COT NOT NHAC (HIEN PHIM BAM & TEN NOT) ===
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
                    bg = IM_COL32(134, 239, 172, 255); // Nguoi choi dang bam: Xanh la sang
                } else if (target_lit) {
                    bg = ROW_COLORS[practice_3oct_ ? ro : (ro % 3)];
                }

                dl->AddRectFilled(a, b, bg, 4.0f, ImDrawFlags_RoundCornersBottom);
                dl->AddRect(a, b, self_lit ? IM_COL32(22, 163, 74, 255) : IM_COL32(30, 41, 59, 255),
                            4.0f, ImDrawFlags_RoundCornersBottom);

                // Vien mau phan biet 3 hang o mep tren phim
                if (practice_3oct_) {
                    dl->AddRectFilled(ImVec2(a.x + 1.0f, a.y), ImVec2(b.x - 1.0f, a.y + 4.0f), ROW_COLORS[ro]);
                }

                if (practice_3oct_) {
                    // O phim may tinh (Z..M / A..J / Q..U) noi bat o chan phim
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

                    // Ten not nho (C3, D3...) phia tren o phim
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

        // Ve phim den de len tren + nhan thang (#) o chan phim den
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
};