#pragma once
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <algorithm>
#include <cctype>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <map>
#include <sstream>
#include <string>
#include <vector>

extern "C" {
#include "hde/hde32.h"
}

namespace aob {

struct Pattern {
    std::vector<uint8_t> bytes;
    std::vector<uint8_t> mask; // 1 = so khop chinh xac, 0 = wildcard (??)
};

struct SavedEntry {
    std::string mode;    // "BODY" | "CALL"
    std::string pattern; // Chuoi IDA AOB, vd: "55 8B EC ?? ??"
};

inline bool GetCodeSection(HMODULE hMod, uintptr_t& outStart, size_t& outSize) {
    outStart = 0;
    outSize = 0;
    if (!hMod) return false;

    auto base = reinterpret_cast<uintptr_t>(hMod);
    auto dos = reinterpret_cast<const IMAGE_DOS_HEADER*>(base);
    if (dos->e_magic != IMAGE_DOS_SIGNATURE) return false;

    auto nt = reinterpret_cast<const IMAGE_NT_HEADERS32*>(base + dos->e_lfanew);
    if (nt->Signature != IMAGE_NT_SIGNATURE) return false;

    auto sec = IMAGE_FIRST_SECTION(nt);
    for (WORD i = 0; i < nt->FileHeader.NumberOfSections; ++i, ++sec) {
        if (std::strncmp(reinterpret_cast<const char*>(sec->Name), ".text", 5) == 0) {
            outStart = base + sec->VirtualAddress;
            outSize = sec->Misc.VirtualSize ? sec->Misc.VirtualSize : sec->SizeOfRawData;
            return outSize > 0;
        }
    }

    sec = IMAGE_FIRST_SECTION(nt);
    for (WORD i = 0; i < nt->FileHeader.NumberOfSections; ++i, ++sec) {
        if (sec->Characteristics & IMAGE_SCN_MEM_EXECUTE) {
            outStart = base + sec->VirtualAddress;
            outSize = sec->Misc.VirtualSize ? sec->Misc.VirtualSize : sec->SizeOfRawData;
            return outSize > 0;
        }
    }
    return false;
}

inline uintptr_t FindExportContaining(HMODULE hMod, const char* part1, const char* part2 = nullptr) {
    if (!hMod || !part1) return 0;
    auto base = reinterpret_cast<uintptr_t>(hMod);
    auto dos = reinterpret_cast<const IMAGE_DOS_HEADER*>(base);
    if (dos->e_magic != IMAGE_DOS_SIGNATURE) return 0;

    auto nt = reinterpret_cast<const IMAGE_NT_HEADERS32*>(base + dos->e_lfanew);
    if (nt->Signature != IMAGE_NT_SIGNATURE) return 0;

    auto& dir = nt->OptionalHeader.DataDirectory[IMAGE_DIRECTORY_ENTRY_EXPORT];
    if (!dir.VirtualAddress) return 0;

    auto exp = reinterpret_cast<const IMAGE_EXPORT_DIRECTORY*>(base + dir.VirtualAddress);
    auto names = reinterpret_cast<const uint32_t*>(base + exp->AddressOfNames);
    auto ordinals = reinterpret_cast<const uint16_t*>(base + exp->AddressOfNameOrdinals);
    auto functions = reinterpret_cast<const uint32_t*>(base + exp->AddressOfFunctions);

    for (DWORD i = 0; i < exp->NumberOfNames; ++i) {
        const char* name = reinterpret_cast<const char*>(base + names[i]);
        if (std::strstr(name, part1) && (!part2 || std::strstr(name, part2))) {
            return base + functions[ordinals[i]];
        }
    }
    return 0;
}

inline Pattern ParsePattern(const std::string& text) {
    Pattern p;
    std::istringstream iss(text);
    std::string tok;
    while (iss >> tok) {
        if (tok == "?" || tok == "??") {
            p.bytes.push_back(0);
            p.mask.push_back(0);
        } else {
            char* endp = nullptr;
            unsigned long val = std::strtoul(tok.c_str(), &endp, 16);
            if (endp != tok.c_str() && val <= 0xFF) {
                p.bytes.push_back(static_cast<uint8_t>(val));
                p.mask.push_back(1);
            }
        }
    }
    return p;
}

inline std::string FormatPattern(const Pattern& p) {
    std::string out;
    out.reserve(p.bytes.size() * 3);
    char buf[4];
    for (size_t i = 0; i < p.bytes.size(); ++i) {
        if (i > 0) out.push_back(' ');
        if (p.mask[i]) {
            std::snprintf(buf, sizeof(buf), "%02X", p.bytes[i]);
            out.append(buf);
        } else {
            out.append("??");
        }
    }
    return out;
}

inline std::vector<uintptr_t> FindAllMatches(uintptr_t start, size_t size, const Pattern& pat, size_t maxResults = 4) {
    std::vector<uintptr_t> hits;
    const size_t plen = pat.bytes.size();
    if (plen == 0 || size < plen) return hits;

    const auto* mem = reinterpret_cast<const uint8_t*>(start);
    const size_t limit = size - plen;

    // Tim byte co dinh dau tien de bo qua nhanh
    size_t anchor = 0;
    while (anchor < plen && pat.mask[anchor] == 0) ++anchor;
    if (anchor == plen) return hits;
    const uint8_t anchorByte = pat.bytes[anchor];

    for (size_t i = 0; i <= limit; ++i) {
        if (mem[i + anchor] != anchorByte) continue;
        bool ok = true;
        for (size_t j = 0; j < plen; ++j) {
            if (pat.mask[j] && mem[i + j] != pat.bytes[j]) {
                ok = false;
                break;
            }
        }
        if (ok) {
            hits.push_back(start + i);
            if (hits.size() >= maxResults) break;
        }
    }
    return hits;
}

inline uintptr_t ResolveSavedEntry(HMODULE hMod, const SavedEntry& entry) {
    uintptr_t codeStart = 0;
    size_t codeSize = 0;
    if (!GetCodeSection(hMod, codeStart, codeSize)) return 0;

    Pattern pat = ParsePattern(entry.pattern);
    auto hits = FindAllMatches(codeStart, codeSize, pat, 2);
    if (hits.size() != 1) return 0;

    if (entry.mode == "BODY") {
        return hits[0];
    }
    if (entry.mode == "CALL") {
        const auto* p = reinterpret_cast<const uint8_t*>(hits[0]);
        if (p[0] != 0xE8) return 0;
        int32_t rel = 0;
        std::memcpy(&rel, p + 1, 4);
        uintptr_t target = hits[0] + 5 + rel;
        if (target >= codeStart && target < codeStart + codeSize) {
            return target;
        }
    }
    return 0;
}

// Giai ma bang HDE32 va tu dat wildcard ?? cho dia chi tuyet doi/tuong doi (disp32, imm32, rel32)
inline Pattern BuildRelocSafePattern(uintptr_t addr, size_t maxBytes) {
    Pattern p;
    const auto* code = reinterpret_cast<const uint8_t*>(addr);
    size_t off = 0;

    while (off < maxBytes) {
        hde32s hs{};
        unsigned int ilen = hde32_disasm(code + off, &hs);
        if (ilen == 0 || (hs.flags & F_ERROR) || off + ilen > maxBytes) break;

        size_t immSz = (hs.flags & F_IMM32) ? 4 : ((hs.flags & F_IMM16) ? 2 : ((hs.flags & F_IMM8) ? 1 : 0));
        size_t dispSz = (hs.flags & F_DISP32) ? 4 : ((hs.flags & F_DISP16) ? 2 : ((hs.flags & F_DISP8) ? 1 : 0));

        bool maskImm = (immSz == 4) || ((hs.flags & F_RELATIVE) != 0);
        bool maskDisp = (dispSz == 4);

        size_t immStart = (immSz <= ilen) ? (ilen - immSz) : ilen;
        size_t dispStart = (dispSz <= immStart) ? (immStart - dispSz) : immStart;

        for (size_t k = 0; k < ilen; ++k) {
            bool wildcard = false;
            if (maskImm && k >= immStart) wildcard = true;
            if (maskDisp && k >= dispStart && k < immStart) wildcard = true;
            p.bytes.push_back(wildcard ? 0 : code[off + k]);
            p.mask.push_back(wildcard ? 0 : 1);
        }

        off += ilen;
        // Dung o cuoi ham (ret / int3)
        if (hs.opcode == 0xC3 || hs.opcode == 0xC2 || hs.opcode == 0xCC) break;
    }
    return p;
}

// Tu sinh AOB duy nhat cho ham (uu tien BODY, neu ham qua ngan thi tu chuyen sang CALL XREF)
inline bool AutoExtractUniqueAob(HMODULE hMod, uintptr_t funcAddr, SavedEntry& outEntry) {
    uintptr_t codeStart = 0;
    size_t codeSize = 0;
    if (!GetCodeSection(hMod, codeStart, codeSize)) return false;
    if (funcAddr < codeStart || funcAddr + 5 >= codeStart + codeSize) return false;

    // 1. Thu tao Body AOB (do dai tang dan 16 -> 40 byte den khi duy nhat)
    for (size_t maxB : { size_t(18), size_t(26), size_t(36), size_t(48) }) {
        Pattern pat = BuildRelocSafePattern(funcAddr, maxB);
        if (pat.bytes.size() < 8) break;
        auto hits = FindAllMatches(codeStart, codeSize, pat, 2);
        if (hits.size() == 1 && hits[0] == funcAddr) {
            outEntry.mode = "BODY";
            outEntry.pattern = FormatPattern(pat);
            return true;
        }
    }

    // 2. Fallback: Ham qua ngan (vd: GetDriver 6 byte) -> quet vi tri CALL E8 duy nhat
    const auto* mem = reinterpret_cast<const uint8_t*>(codeStart);
    const size_t scanLimit = (codeSize > 48) ? (codeSize - 48) : 0;
    for (size_t i = 0; i < scanLimit; ++i) {
        if (mem[i] != 0xE8) continue;
        int32_t rel = 0;
        std::memcpy(&rel, mem + i + 1, 4);
        uintptr_t callAddr = codeStart + i;
        if (callAddr + 5 + rel != funcAddr) continue;

        Pattern pat = BuildRelocSafePattern(callAddr, 32);
        if (pat.bytes.size() < 14) continue;
        auto hits = FindAllMatches(codeStart, codeSize, pat, 2);
        if (hits.size() == 1 && hits[0] == callAddr) {
            outEntry.mode = "CALL";
            outEntry.pattern = FormatPattern(pat);
            return true;
        }
    }
    return false;
}

inline std::map<std::string, SavedEntry> LoadAobCache(const std::filesystem::path& filePath) {
    std::map<std::string, SavedEntry> out;
    std::ifstream ifs(filePath);
    if (!ifs) return out;

    std::string line;
    while (std::getline(ifs, line)) {
        if (!line.empty() && line.back() == '\r') line.pop_back();
        if (line.empty() || line[0] == '#') continue;
        size_t eq = line.find('=');
        size_t bar = line.find('|', eq == std::string::npos ? 0 : eq + 1);
        if (eq == std::string::npos || bar == std::string::npos) continue;

        std::string key = line.substr(0, eq);
        SavedEntry e;
        e.mode = line.substr(eq + 1, bar - eq - 1);
        e.pattern = line.substr(bar + 1);
        if (!key.empty() && !e.pattern.empty()) {
            out[key] = std::move(e);
        }
    }
    return out;
}

inline void SaveAobCache(const std::filesystem::path& filePath, const std::map<std::string, SavedEntry>& entries) {
    std::filesystem::path tmp = filePath;
    tmp += L".tmp";
    {
        std::ofstream ofs(tmp, std::ios::binary | std::ios::trunc);
        if (!ofs) return;
        ofs << "# MiniWorld Piano - Tu dong sinh chu ky AOB (khong can sua tay)\n";
        for (const auto& kv : entries) {
            ofs << kv.first << "=" << kv.second.mode << "|" << kv.second.pattern << "\n";
        }
    }
    MoveFileExW(tmp.c_str(), filePath.c_str(), MOVEFILE_REPLACE_EXISTING);
}

} // namespace aob