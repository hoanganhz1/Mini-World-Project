#pragma once
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <map>
#include <string>
#include <vector>
#include <cmath>

struct MidiNote {
    float start = 0.0f;
    float duration = 0.25f;
    int pitch = 60;
};

struct MidiSong {
    std::string title;
    float duration = 0.0f;
    std::vector<MidiNote> notes;
};

namespace midi_detail {

inline uint16_t ReadBE16(const uint8_t* p) {
    return static_cast<uint16_t>((p[0] << 8) | p[1]);
}

inline uint32_t ReadBE32(const uint8_t* p) {
    return (static_cast<uint32_t>(p[0]) << 24) |
           (static_cast<uint32_t>(p[1]) << 16) |
           (static_cast<uint32_t>(p[2]) << 8) |
           static_cast<uint32_t>(p[3]);
}

inline bool ReadVLQ(const uint8_t* data, size_t& pos, size_t end, uint32_t& out) {
    out = 0;
    for (int i = 0; i < 4; ++i) {
        if (pos >= end) return false;
        uint8_t b = data[pos++];
        out = (out << 7) | (b & 0x7Fu);
        if ((b & 0x80u) == 0) return true;
    }
    return false;
}

struct RawEvt {
    uint64_t tick = 0;
    int order = 0;      // 0 = tempo, 1 = note_off, 2 = note_on
    uint32_t val = 0;
};

} // namespace midi_detail

inline bool ParseMidiFile(const std::filesystem::path& file_path, MidiSong& out, std::string& err) {
    std::ifstream ifs(file_path, std::ios::binary | std::ios::ate);
    if (!ifs) {
        err = "Khong mo duoc file MIDI";
        return false;
    }
    std::streamsize sz = ifs.tellg();
    if (sz < 14) {
        err = "File MIDI qua nho hoac loi";
        return false;
    }
    ifs.seekg(0, std::ios::beg);
    std::vector<uint8_t> buf(static_cast<size_t>(sz));
    if (!ifs.read(reinterpret_cast<char*>(buf.data()), sz)) {
        err = "Doc file MIDI that bai";
        return false;
    }

    const uint8_t* d = buf.data();
    size_t n = buf.size();
    if (std::memcmp(d, "MThd", 4) != 0) {
        err = "Khong phai header MThd hop le";
        return false;
    }

    uint32_t hdr_len = midi_detail::ReadBE32(d + 4);
    if (hdr_len < 6 || 8 + hdr_len > n) {
        err = "Header MThd bi hong";
        return false;
    }
    uint16_t division = midi_detail::ReadBE16(d + 12);
    if (division & 0x8000u) {
        err = "Chua ho tro dinh dang SMPTE division";
        return false;
    }
    double tpb = static_cast<double>(division > 0 ? division : 480);

    std::vector<midi_detail::RawEvt> raw;
    size_t pos = 8 + hdr_len;

    while (pos + 8 <= n) {
        bool is_track = (std::memcmp(d + pos, "MTrk", 4) == 0);
        uint32_t clen = midi_detail::ReadBE32(d + pos + 4);
        pos += 8;
        size_t trk_end = (pos + clen <= n) ? (pos + clen) : n;

        if (is_track) {
            size_t p = pos;
            uint64_t tick = 0;
            uint8_t running = 0;
            while (p < trk_end) {
                uint32_t delta = 0;
                if (!midi_detail::ReadVLQ(d, p, trk_end, delta)) break;
                tick += delta;
                if (p >= trk_end) break;

                uint8_t b = d[p];
                uint8_t status = 0;
                if (b & 0x80u) {
                    status = b;
                    ++p;
                    if (status < 0xF0u) running = status;
                    else if (status == 0xF0u || status == 0xF7u || status == 0xFFu) running = 0;
                } else {
                    if (running == 0) break;
                    status = running;
                }

                if (status == 0xFFu) {
                    if (p >= trk_end) break;
                    uint8_t meta_type = d[p++];
                    uint32_t mlen = 0;
                    if (!midi_detail::ReadVLQ(d, p, trk_end, mlen)) break;
                    if (meta_type == 0x51u && mlen == 3 && p + 3 <= trk_end) {
                        uint32_t tempo = (static_cast<uint32_t>(d[p]) << 16) |
                                         (static_cast<uint32_t>(d[p + 1]) << 8) |
                                         static_cast<uint32_t>(d[p + 2]);
                        if (tempo > 0) raw.push_back({ tick, 0, tempo });
                    }
                    p = (p + mlen <= trk_end) ? (p + mlen) : trk_end;
                } else if (status == 0xF0u || status == 0xF7u) {
                    uint32_t slen = 0;
                    if (!midi_detail::ReadVLQ(d, p, trk_end, slen)) break;
                    p = (p + slen <= trk_end) ? (p + slen) : trk_end;
                } else {
                    uint8_t hi = status & 0xF0u;
                    uint8_t ch = status & 0x0Fu;
                    if (hi == 0xC0u || hi == 0xD0u) {
                        if (p + 1 > trk_end) break;
                        p += 1;
                    } else if (hi == 0x80u || hi == 0x90u || hi == 0xA0u || hi == 0xB0u || hi == 0xE0u) {
                        if (p + 2 > trk_end) break;
                        uint8_t d1 = d[p++];
                        uint8_t d2 = d[p++];
                        if (ch != 9) { // Bo kenh trong GM
                            if (hi == 0x90u && d2 > 0) {
                                raw.push_back({ tick, 2, d1 });
                            } else if (hi == 0x80u || (hi == 0x90u && d2 == 0)) {
                                raw.push_back({ tick, 1, d1 });
                            }
                        }
                    } else {
                        break;
                    }
                }
            }
        }
        pos = trk_end;
    }

    std::stable_sort(raw.begin(), raw.end(), [](const midi_detail::RawEvt& a, const midi_detail::RawEvt& b) {
        if (a.tick != b.tick) return a.tick < b.tick;
        return a.order < b.order;
    });

    uint64_t prev_tick = 0;
    double cur_sec = 0.0;
    uint32_t tempo_us = 500000;
    double max_sec = 0.0;

    out.notes.clear();
    std::array<std::vector<size_t>, 128> open_idx{};
    std::array<int, 128> last_on_ms;
    last_on_ms.fill(-99999);

    for (const auto& ev : raw) {
        if (ev.tick > prev_tick) {
            cur_sec += (static_cast<double>(ev.tick - prev_tick) / tpb) * (static_cast<double>(tempo_us) / 1000000.0);
            prev_tick = ev.tick;
        }
        if (ev.order == 0) {
            tempo_us = ev.val;
        } else if (ev.order == 2) { // note_on
            int pitch = static_cast<int>(ev.val);
            if (pitch >= 0 && pitch < 128) {
                int ms = static_cast<int>(cur_sec * 1000.0);
                if (ms != last_on_ms[pitch]) {
                    last_on_ms[pitch] = ms;
                    size_t idx = out.notes.size();
                    out.notes.push_back(MidiNote{ static_cast<float>(cur_sec), 0.25f, pitch });
                    open_idx[pitch].push_back(idx);
                    if (cur_sec > max_sec) max_sec = cur_sec;
                }
            }
        } else if (ev.order == 1) { // note_off
            int pitch = static_cast<int>(ev.val);
            if (pitch >= 0 && pitch < 128 && !open_idx[pitch].empty()) {
                for (size_t idx : open_idx[pitch]) {
                    float dur = static_cast<float>(cur_sec) - out.notes[idx].start;
                    out.notes[idx].duration = std::max(0.08f, std::min(dur, 6.0f));
                }
                open_idx[pitch].clear();
                if (cur_sec > max_sec) max_sec = cur_sec;
            }
        }
    }

    std::sort(out.notes.begin(), out.notes.end(), [](const MidiNote& a, const MidiNote& b) {
        if (a.start != b.start) return a.start < b.start;
        return a.pitch < b.pitch;
    });
    out.duration = static_cast<float>(max_sec + 0.5);
    return !out.notes.empty();
}
namespace midi_detail {

inline void WriteBE16(std::vector<uint8_t>& out, uint16_t v) {
    out.push_back(static_cast<uint8_t>((v >> 8) & 0xFFu));
    out.push_back(static_cast<uint8_t>(v & 0xFFu));
}

inline void WriteBE32(std::vector<uint8_t>& out, uint32_t v) {
    out.push_back(static_cast<uint8_t>((v >> 24) & 0xFFu));
    out.push_back(static_cast<uint8_t>((v >> 16) & 0xFFu));
    out.push_back(static_cast<uint8_t>((v >> 8) & 0xFFu));
    out.push_back(static_cast<uint8_t>(v & 0xFFu));
}

inline void WriteVLQ(std::vector<uint8_t>& out, uint32_t value) {
    uint8_t buf[5];
    int count = 0;
    buf[count++] = static_cast<uint8_t>(value & 0x7Fu);
    while ((value >>= 7) > 0) {
        buf[count++] = static_cast<uint8_t>((value & 0x7Fu) | 0x80u);
    }
    for (int i = count - 1; i >= 0; --i) {
        out.push_back(buf[i]);
    }
}

struct OutMidiEvt {
    uint64_t tick = 0;
    int type = 0; // 0 = Note Off, 1 = Note On
    uint8_t pitch = 60;
};

} // namespace midi_detail

inline bool WriteMidiFile(const std::filesystem::path& file_path,
                          const std::vector<MidiNote>& notes,
                          std::string& err) {
    if (notes.empty()) {
        err = "Khong co not nhac nao de luu";
        return false;
    }

    // 480 TPB @ 120 BPM (500,000 us/beat) => 960 ticks/giay
    constexpr uint16_t kTpb = 480;
    constexpr double kTicksPerSec = 960.0;

    std::vector<midi_detail::OutMidiEvt> evts;
    evts.reserve(notes.size() * 2);

    for (const auto& nt : notes) {
        int p = std::max(0, std::min(127, nt.pitch));
        double t0 = std::max(0.0, static_cast<double>(nt.start));
        double dur = std::max(0.05, static_cast<double>(nt.duration));

        uint64_t tick_on = static_cast<uint64_t>(std::llround(t0 * kTicksPerSec));
        uint64_t tick_off = static_cast<uint64_t>(std::llround((t0 + dur) * kTicksPerSec));
        if (tick_off <= tick_on) tick_off = tick_on + 48;

        evts.push_back({ tick_on, 1, static_cast<uint8_t>(p) });
        evts.push_back({ tick_off, 0, static_cast<uint8_t>(p) });
    }

    std::sort(evts.begin(), evts.end(), [](const midi_detail::OutMidiEvt& a, const midi_detail::OutMidiEvt& b) {
        if (a.tick != b.tick) return a.tick < b.tick;
        if (a.type != b.type) return a.type < b.type; // Note Off truoc Note On o cung 1 tick
        return a.pitch < b.pitch;
    });

    std::vector<uint8_t> trk;
    trk.reserve(evts.size() * 6 + 32);

    // Meta Tempo: 500000 us/quarter (0x07A120 = 120 BPM)
    midi_detail::WriteVLQ(trk, 0);
    trk.insert(trk.end(), { 0xFF, 0x51, 0x03, 0x07, 0xA1, 0x20 });

    // Program Change kenh 0 -> Acoustic Grand Piano (0)
    midi_detail::WriteVLQ(trk, 0);
    trk.insert(trk.end(), { 0xC0, 0x00 });

    uint64_t prev_tick = 0;
    for (const auto& ev : evts) {
        uint32_t delta = static_cast<uint32_t>(ev.tick - prev_tick);
        prev_tick = ev.tick;
        midi_detail::WriteVLQ(trk, delta);
        if (ev.type == 1) {
            trk.push_back(0x90);
            trk.push_back(ev.pitch);
            trk.push_back(96); // Velocity mac dinh
        } else {
            trk.push_back(0x80);
            trk.push_back(ev.pitch);
            trk.push_back(0);
        }
    }

    // End of Track
    midi_detail::WriteVLQ(trk, 0);
    trk.insert(trk.end(), { 0xFF, 0x2F, 0x00 });

    std::vector<uint8_t> file_bytes;
    file_bytes.reserve(22 + trk.size());

    // Header MThd (Format 0, 1 Track, 480 TPB)
    file_bytes.insert(file_bytes.end(), { 'M', 'T', 'h', 'd' });
    midi_detail::WriteBE32(file_bytes, 6);
    midi_detail::WriteBE16(file_bytes, 0);
    midi_detail::WriteBE16(file_bytes, 1);
    midi_detail::WriteBE16(file_bytes, kTpb);

    // Track MTrk
    file_bytes.insert(file_bytes.end(), { 'M', 'T', 'r', 'k' });
    midi_detail::WriteBE32(file_bytes, static_cast<uint32_t>(trk.size()));
    file_bytes.insert(file_bytes.end(), trk.begin(), trk.end());

    std::ofstream ofs(file_path, std::ios::binary | std::ios::trunc);
    if (!ofs) {
        err = "Khong tao duoc file .mid dau ra";
        return false;
    }
    ofs.write(reinterpret_cast<const char*>(file_bytes.data()), static_cast<std::streamsize>(file_bytes.size()));
    if (!ofs.good()) {
        err = "Loi ghi du lieu ra dia";
        return false;
    }
    return true;
}