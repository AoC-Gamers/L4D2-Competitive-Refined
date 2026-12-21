// Run the production SourcePawn code with a single human and a deterministic clock.
#include "../sourcepawn/runner.h"

static cell_t noop(IPluginContext*, const cell_t*) { return 0; }
static cell_t yes(IPluginContext*, const cell_t*) { return 1; }
static cell_t survivor(IPluginContext*, const cell_t*) { return 2; }
static cell_t timer(IPluginContext*, const cell_t*) {
    static int id = 100;
    return ++id;
}
static char* str(IPluginContext* ctx, cell_t offset) {
    char* s = nullptr;
    ctx->LocalToString(offset, &s);
    return s;
}
static cell_t copy(IPluginContext* ctx, const cell_t* p) {
    const char* src = str(ctx, p[3]);
    ctx->StringToLocal(p[1], p[2], src);
    return std::strlen(src);
}
static cell_t trim(IPluginContext* ctx, const cell_t* p) {
    char* dest = str(ctx, p[1]);
    char* start = dest + std::strspn(dest, " \t\r\n");
    size_t length = std::strlen(start);
    while (length && std::strchr(" \t\r\n", start[length - 1])) --length;
    std::memmove(dest, start, length);
    dest[length] = 0;
    return length;
}
static cell_t compare(IPluginContext* ctx, const cell_t* p) {
    return std::strcmp(str(ctx, p[1]), str(ctx, p[2]));
}

// Simulate the panel's clock formats. Keep phrase keys visible to the tests.
static cell_t phrase(IPluginContext* ctx, const cell_t* p) {
    const char* format = str(ctx, p[3]);
    char buffer[256] = {};
    if (std::strcmp(format, "%T") == 0) {
        const char* key = str(ctx, p[4]);
        if (std::strncmp(key, "PanelWaiting", 12) == 0 && p[0] >= 6)
            std::snprintf(buffer, sizeof(buffer), "%s: %s", key, str(ctx, p[6]));
        else
            std::snprintf(buffer, sizeof(buffer), "%s", key);
    } else if (!std::strcmp(format, "%02d:%02d") || !std::strcmp(format, "%s · %02d:%02d")) {
        cell_t *minutes, *seconds;
        if (ctx->LocalToPhysAddr(p[p[0]-1], &minutes) != SP_ERROR_NONE ||
            ctx->LocalToPhysAddr(p[p[0]], &seconds) != SP_ERROR_NONE) return 0;
        if (p[0] == 6)
            std::snprintf(buffer, sizeof(buffer), "%s · %02d:%02d", str(ctx, p[4]), *minutes, *seconds);
        else
            std::snprintf(buffer, sizeof(buffer), "%02d:%02d", *minutes, *seconds);
    }
    ctx->StringToLocal(p[1], p[2], buffer);
    return std::strlen(buffer);
}

// The fixture passes the requested vote type as its synthetic request ID.
static cell_t request(IPluginContext* ctx, const cell_t* p) {
    // CallVoteCoreRequest contains six scalar cells and a packed 128-byte argument.
    cell_t *snapshot;
    if (p[0] != 3 || p[3] != 6 + 128 / sizeof(cell_t) ||
        ctx->LocalToPhysAddr(p[2], &snapshot) != SP_ERROR_NONE) return 0;
    snapshot[0] = 1;     // caller
    snapshot[2] = p[1];  // type
    snapshot[3] = 2;     // target
    return 1;
}

int main(int argc, char** argv) {
    const Binding bindings[] = {
        {"CallVoteCore_GetRequest", request}, {"GetUserAdmin", yes}, {"CanAdminTarget", noop},
        {"IsClientInGame", yes}, {"IsFakeClient", noop}, {"GetClientTeam", survivor},
        {"FindConVar", noop}, {"GetEngineTime", noop}, {"ConVar.BoolValue.get", yes}, {"ConVar.BoolValue.set", noop}, {"ConVar.IntValue.get", noop},
        {"FakeClientCommand", noop}, {"SetEntPropFloat", noop}, {"HookEvent", noop},
        {"UnhookEvent", noop}, {"AddCommandListener", noop}, {"RemoveCommandListener", noop},
        {"Handle.~Handle", yes}, {"PrintHintText", noop}, {"SetGlobalTransTarget", noop}, {"VFormat", noop},
        {"PrintHintTextToAll", noop}, {"CreateTimer", timer}, {"CloseHandle", yes},
        {"FormatEx", phrase}, {"strcopy", copy}, {"strcmp", compare}, {"TrimString", trim}
    };
    return runFixture(argc, argv, bindings, 1);
}
