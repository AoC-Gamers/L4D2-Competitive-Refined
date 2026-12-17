// Copyright (C) 2026 AoC-Gamers
// SPDX-License-Identifier: GPL-3.0-only

#include <ISmmPlugin.h>

#include <array>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <link.h>
#include <sys/mman.h>
#include <unistd.h>

namespace {

// The two writes use an IP-tree index that can still be -1 for a new IP.
// Match the writes and their return path, independently of the module offset.
constexpr std::array<unsigned char, 23> kPattern = {
    0x8b, 0x47, 0x04, 0xc1, 0xe6, 0x05, 0x8b, 0x4d, 0xbc, 0xc6, 0x44,
    0x30, 0x1c, 0x01, 0x8b, 0x47, 0x04, 0x89, 0x4c, 0x30, 0x14, 0x31,
    0xc9,
};
constexpr std::array<unsigned char, 5> kJump = {0xe9, 0x10, 0x00, 0x00, 0x00};
static_assert(kPattern.size() - 2 - kJump.size() == 0x10);

struct EngineModule {
    uintptr_t base = 0;
    bool found = false;
    unsigned char *match = nullptr;
    size_t matches = 0;
};

int FindEngine(dl_phdr_info *info, size_t, void *context) {
    const char *name = info->dlpi_name;
    if (!name || !*name) return 0;
    const char *baseName = std::strrchr(name, '/');
    baseName = baseName ? baseName + 1 : name;
    if (std::strcmp(baseName, "engine_srv.so") != 0) return 0;
    auto *engine = static_cast<EngineModule *>(context);
    engine->base = static_cast<uintptr_t>(info->dlpi_addr);
    engine->found = true;
    for (ElfW(Half) i = 0; i < info->dlpi_phnum; ++i) {
        const auto &segment = info->dlpi_phdr[i];
        if (segment.p_type != PT_LOAD || (segment.p_flags & (PF_R | PF_X)) != (PF_R | PF_X) ||
            segment.p_filesz < kPattern.size()) continue;
        auto *begin = reinterpret_cast<unsigned char *>(engine->base + segment.p_vaddr);
        const size_t last = static_cast<size_t>(segment.p_filesz) - kPattern.size();
        for (size_t offset = 0; offset <= last; ++offset) {
            if (std::memcmp(begin + offset, kPattern.data(), kPattern.size()) != 0) continue;
            engine->match = begin + offset;
            if (++engine->matches > 1) return 1;
        }
    }
    return 1;
}

bool WriteCode(unsigned char *target, const unsigned char *bytes,
               const unsigned char *original, size_t length) {
    const long pageSize = sysconf(_SC_PAGESIZE);
    if (pageSize <= 0) return false;
    const uintptr_t page = reinterpret_cast<uintptr_t>(target) & ~static_cast<uintptr_t>(pageSize - 1);
    const uintptr_t end = reinterpret_cast<uintptr_t>(target + length - 1) & ~static_cast<uintptr_t>(pageSize - 1);
    const size_t span = static_cast<size_t>(end - page) + static_cast<size_t>(pageSize);
    if (mprotect(reinterpret_cast<void *>(page), span, PROT_READ | PROT_WRITE | PROT_EXEC) != 0)
        return false;
    std::memcpy(target, bytes, length);
    __builtin___clear_cache(reinterpret_cast<char *>(target), reinterpret_cast<char *>(target + length));
    if (mprotect(reinterpret_cast<void *>(page), span, PROT_READ | PROT_EXEC) != 0) {
        std::memcpy(target, original, length);
        __builtin___clear_cache(reinterpret_cast<char *>(target), reinterpret_cast<char *>(target + length));
        mprotect(reinterpret_cast<void *>(page), span, PROT_READ | PROT_EXEC);
        return false;
    }
    return std::memcmp(target, bytes, length) == 0;
}

} // namespace

class QueryRateFix final : public SourceMM::ISmmPlugin {
public:
    bool Load(PluginId, SourceMM::ISmmAPI *ismm, char *error, size_t maxlen, bool late) override {
        if (late) {
            std::snprintf(error, maxlen, "Query Rate Fix requires a server restart");
            return false;
        }
        EngineModule engine;
        dl_iterate_phdr(FindEngine, &engine);
        if (!engine.found) {
            std::snprintf(error, maxlen, "engine_srv.so is not loaded");
            return false;
        }
        if (engine.matches != 1) {
            std::snprintf(error, maxlen, "Expected one engine query-limit pattern, found %zu", engine.matches);
            return false;
        }
        auto *target = engine.match;
        if (std::memcmp(target, kPattern.data(), kPattern.size()) != 0) {
            std::snprintf(error, maxlen, "Engine query-limit instructions changed during loading");
            return false;
        }
        if (!WriteCode(target, kJump.data(), kPattern.data(), kJump.size())) {
            std::snprintf(error, maxlen, "Failed to guard the engine query-limit branch");
            return false;
        }
        ismm->LogMsg(this, "Guarded the global query-limit rejection path at engine_srv.so+0x%zx",
                     static_cast<size_t>(reinterpret_cast<uintptr_t>(target) - engine.base));
        return true;
    }

    // Restoring executable instructions while SRCDS can process queries is unsafe.
    // Stop the process to remove or replace this plugin.
    bool Unload(char *error, size_t maxlen) override {
        std::snprintf(error, maxlen, "Stop SRCDS before removing Query Rate Fix");
        return false;
    }
    bool Pause(char *error, size_t maxlen) override {
        std::snprintf(error, maxlen, "Query Rate Fix cannot be paused");
        return false;
    }
    const char *GetAuthor() override { return "AoC-Gamers"; }
    const char *GetName() override { return "Query Rate Fix"; }
    const char *GetDescription() override { return "Guards the L4D2 global query-limit rejection path"; }
    const char *GetURL() override { return "https://github.com/AoC-Gamers/L4D2-Competitive-Refined"; }
    const char *GetLicense() override { return "GPLv3"; }
    const char *GetVersion() override { return "0.1.1"; }
    const char *GetDate() override { return "2026-12-17"; }
    const char *GetLogTag() override { return "QueryRateFix"; }
};

QueryRateFix g_queryRateFix;
PLUGIN_EXPOSE(QueryRateFix, g_queryRateFix);
